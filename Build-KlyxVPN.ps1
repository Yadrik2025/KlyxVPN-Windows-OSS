param(
  [switch]$SkipTests,
  [switch]$RequireSigned,
  [string]$SigningThumbprint = $env:KLYX_CODESIGN_THUMBPRINT
)
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $project
if ($RequireSigned -and [string]::IsNullOrWhiteSpace($SigningThumbprint)) {
  throw 'PUBLIC_RELEASE_BLOCKED: no trusted Code Signing certificate configured.'
}
$flutter = Join-Path $env:USERPROFILE 'tools\flutter\bin\flutter.bat'
if (-not (Test-Path $flutter)) { throw "Flutter SDK not found at $flutter" }
$vswhere = 'C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe'
if (-not (Test-Path $vswhere)) {
  throw 'Visual Studio 2022/2026 with Desktop development with C++ is required before building .exe.'
}
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (-not $vs) { throw 'Missing Visual Studio Desktop development with C++ and Windows SDK.' }
if (-not $SkipTests) {
  & $flutter pub get
  if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
  & $flutter analyze --no-pub --no-fatal-infos
  if ($LASTEXITCODE -ne 0) { throw "Analysis failed; aborting release" }
  & $flutter test --no-pub
  if ($LASTEXITCODE -ne 0) { throw 'Tests failed; aborting release' }
}
& $flutter build windows --release --dart-define=API_BASE_URL=https://klyx.life
if ($LASTEXITCODE -ne 0) { throw 'Release build failed' }
$binary = Join-Path $project 'build\windows\x64\runner\Release'
if (-not (Test-Path "$binary\KlyxVPN-Classic.exe")) {
  throw 'Executable missing; do not publish an incomplete release.'
}
# Sign the executable itself to avoid an unknown publisher on each elevated launch.
# In local QA (no certificate) this remains unsigned and is not publishable.
if ($RequireSigned -or $SigningThumbprint) {
  $appSignParams = @{ FilePath = "$binary\KlyxVPN-Classic.exe" }
  if ($SigningThumbprint) { $appSignParams.Thumbprint = $SigningThumbprint }
  if ($RequireSigned) { $appSignParams.RequireSigned = $true }
  & (Join-Path $project 'installer\custom\Sign-KlyxVPN.ps1') @appSignParams
}
if (Test-Path "$binary\klyxvpn_windows.exe") { Remove-Item "$binary\klyxvpn_windows.exe" -Force }
$dist = Join-Path $project 'dist'
New-Item -ItemType Directory -Path $dist -Force | Out-Null
$archive = Join-Path $dist 'KlyxVPN-0.5.30-Windows.zip'
if (Test-Path $archive) { Remove-Item $archive -Force }
# Flutter executables require their DLLs and the data directory alongside.
Compress-Archive -Path "$binary\*" -DestinationPath $archive -CompressionLevel Optimal
Get-FileHash "$binary\KlyxVPN-Classic.exe" -Algorithm SHA256
Write-Output "RELEASE_READY: $binary"
Write-Output "PACKAGE: $archive"
# Build one self-contained Windows installer including the original official WireGuard MSI.
$setupParams = @{}
if ($RequireSigned) { $setupParams.RequireSigned = $true }
if ($SigningThumbprint) { $setupParams.SigningThumbprint = $SigningThumbprint }
& (Join-Path $project 'installer\custom\Build-Custom-Setup.ps1') @setupParams
if (-not $?) { throw 'Custom setup build failed.' }
if ($RequireSigned) {
  $setup = Join-Path $project 'dist\KlyxVPN-Setup-0.5.30.exe'
  if ((Get-AuthenticodeSignature -LiteralPath $setup).Status -ne 'Valid') {
    throw 'PUBLIC_RELEASE_BLOCKED: final installer signature is not trusted.'
  }
} else {
  Write-Warning 'Build is for QA unless a valid trusted signature was verified. Do not publish an unsigned EXE.'
}

param([switch]$SkipFlutterBuild)
$ErrorActionPreference = 'Stop'
$installer = Split-Path -Parent $MyInvocation.MyCommand.Path
$project = Split-Path -Parent $installer
$release = Join-Path $project 'build\windows\x64\runner\Release'
$exe = Join-Path $release 'KlyxVPN-Classic.exe'
$dist = Join-Path $project 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null

if (-not $SkipFlutterBuild) {
  $flutter = Join-Path $env:USERPROFILE 'tools\flutter\bin\flutter.bat'
  if (-not (Test-Path $flutter)) { throw 'Flutter SDK is missing.' }
  Push-Location $project
  try {
    & $flutter build windows --release --dart-define=API_BASE_URL=https://klyx.life
    if ($LASTEXITCODE -ne 0) { throw 'Flutter release compilation failed.' }
  } finally { Pop-Location }
}
if (-not (Test-Path $exe)) { throw "KlyxVPN Flutter release was not found at $exe" }

# Prevent accidentally distributing a non-elevating EXE. The installer is
# already admin, but the desktop shortcut launches the app separately.
$kits = Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10\bin'
$mtCandidates = @()
if (Test-Path $kits) {
  $mtCandidates = @(Get-ChildItem $kits -Directory | Sort-Object Name -Descending |
      ForEach-Object { Join-Path $_.FullName 'x64\mt.exe' } |
      Where-Object { Test-Path $_ })
}
if ($mtCandidates.Count -eq 0) {
  $onPath = Get-Command mt.exe -ErrorAction SilentlyContinue
  if (-not $onPath) { throw 'Windows SDK mt.exe is required to verify KlyxVPN UAC manifest.' }
  $mtCandidates = @($onPath.Source)
}
$manifestFile = Join-Path $env:TEMP ('klyx-setup-manifest-' + [guid]::NewGuid().ToString('N') + '.xml')
try {
  & $mtCandidates[0] "-inputresource:$exe;#1" "-out:$manifestFile" | Out-Null
  if ($LASTEXITCODE -ne 0) { throw 'Cannot read the KlyxVPN executable manifest.' }
  [xml]$manifest = Get-Content $manifestFile -Raw -Encoding UTF8
  $request = $manifest.SelectSingleNode("//*[local-name()='requestedExecutionLevel']")
  if (-not $request -or $request.GetAttribute('level') -ne 'requireAdministrator') {
    throw 'SECURITY CHECK FAILED: KlyxVPN.exe must embed requireAdministrator before packaging.'
  }
  Write-Output 'APP_UAC_MANIFEST_VERIFIED=requireAdministrator'
} finally {
  Remove-Item $manifestFile -Force -ErrorAction SilentlyContinue
}

# Download precisely the official 64-bit WireGuard 1.1.1 MSI, never a mirror.
$wgMsi = Join-Path $installer 'third_party\wireguard-amd64-1.1.1.msi'
$expectedMsiHash = '7BFED60AD61B785C914B38B61555A975488E1D3EC472DBFB2FCDF498FCA75242'
New-Item -ItemType Directory -Force -Path (Split-Path $wgMsi) | Out-Null
if (-not (Test-Path $wgMsi)) {
  Invoke-WebRequest -UseBasicParsing -Uri 'https://download.wireguard.com/windows-client/wireguard-amd64-1.1.1.msi' -OutFile $wgMsi
}
if ((Get-FileHash -LiteralPath $wgMsi -Algorithm SHA256).Hash -ne $expectedMsiHash) {
  throw 'WireGuard MSI hash mismatch. Do not publish.'
}
$signature = Get-AuthenticodeSignature -LiteralPath $wgMsi
if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch '(^|,\s*)O=WireGuard LLC(,|$)') {
  throw 'WireGuard MSI publisher signature is invalid. Do not publish.'
}

# The portable NSIS compiler is not distributed in the final customer installer.
$toolDir = Join-Path $installer 'tools'
$nsis = Join-Path $toolDir 'nsis\nsis-3.13\makensis.exe'
if (-not (Test-Path $nsis)) {
  New-Item -ItemType Directory -Force -Path $toolDir | Out-Null
  $archive = Join-Path $toolDir 'nsis-3.13-tauri.zip'
  if (-not (Test-Path $archive)) {
    Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/tauri-apps/binary-releases/releases/download/nsis-3.13/nsis-3.13.zip' -OutFile $archive
  }
  $expectedToolHash = 'BA63DFFC4410EE89193E1CB5A41989991BD77C61068DA17E3156D136B7B0B3D8'
  if ((Get-FileHash $archive -Algorithm SHA256).Hash -ne $expectedToolHash) {
    throw 'NSIS tool archive failed SHA256 verification.'
  }
  Expand-Archive -Path $archive -DestinationPath (Join-Path $toolDir 'nsis') -Force
}
if (-not (Test-Path $nsis)) { throw 'NSIS compiler missing.' }
$expectedCompilerHash = '4EC390D0F96F9728507FBC2F4E91311DD90BFC6C8DDFE2159357B3651AE151C0'
if ((Get-FileHash $nsis -Algorithm SHA256).Hash -ne $expectedCompilerHash) {
  throw 'NSIS compiler failed SHA256 verification.'
}

# Regenerate the branded pages from our original logo each time.
$artGenerator = Join-Path $installer 'Generate-BrandedArtwork.ps1'
if (-not (Test-Path $artGenerator)) { throw 'KlyxVPN artwork generator missing.' }
& powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $artGenerator
if ($LASTEXITCODE -ne 0) { throw 'Branded installer graphics generation failed.' }

# NSIS defaults to the active system codepage, which can garble Ukrainian.
# Explicit UTF8 is necessary for our bilingual installer.
& $nsis /INPUTCHARSET UTF8 /V3 (Join-Path $installer 'KlyxVPN-Setup.nsi')
if ($LASTEXITCODE -ne 0) { throw "NSIS installer failed with error $LASTEXITCODE" }
$setup = Join-Path $dist 'KlyxVPN-Setup-0.5.30-Core.exe'
if (-not (Test-Path $setup)) { throw "Missing $setup" }
Write-Output ('SETUP_READY=' + $setup)
Write-Output ('SETUP_SIZE=' + (Get-Item $setup).Length)
Write-Output ('SETUP_SHA256=' + (Get-FileHash $setup -Algorithm SHA256).Hash)

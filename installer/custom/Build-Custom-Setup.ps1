param(
  [switch]$SkipBackend,
  [switch]$RequireSigned,
  [string]$SigningThumbprint = $env:KLYX_CODESIGN_THUMBPRINT,
  [string]$OutputPath
)
$ErrorActionPreference = 'Stop'
$custom = Split-Path -Parent $MyInvocation.MyCommand.Path
$installer = Split-Path -Parent $custom
$project = Split-Path -Parent $installer
$dist = Join-Path $project 'dist'
$signer = Join-Path $custom 'Sign-KlyxVPN.ps1'
if (-not (Test-Path $signer)) { throw 'KlyxVPN SignTool workflow is missing.' }
if ($RequireSigned -and [string]::IsNullOrWhiteSpace($SigningThumbprint)) {
  throw 'PUBLIC_RELEASE_BLOCKED: trusted Code Signing certificate not configured.'
}
$backend = Join-Path $dist 'KlyxVPN-Setup-0.5.30-Core.exe'
if (-not $SkipBackend) {
  & (Join-Path $installer 'Build-Setup.ps1') -SkipFlutterBuild
  if ($LASTEXITCODE -ne 0) { throw 'NSIS backend build failed.' }
}
if (-not (Test-Path $backend)) { throw 'Missing NSIS backend.' }
# The nested elevation-enabled NSIS installer must be signed before embedding.
$backendSignParams = @{ FilePath = $backend }
if ($SigningThumbprint) { $backendSignParams.Thumbprint = $SigningThumbprint }
if ($RequireSigned) { $backendSignParams.RequireSigned = $true }
& $signer @backendSignParams
$logo = Join-Path $project 'assets\brand\klyx_shield_256.png'
$xaml = Join-Path $custom 'KlyxInstaller.xaml'
$source = Join-Path $custom 'KlyxInstaller.cs'
$strings = Join-Path $custom 'KlyxInstallerStrings.cs'
$versionInfo = Join-Path $custom 'KlyxInstallerAssemblyInfo.cs'
$manifest = Join-Path $custom 'KlyxInstaller.manifest'
$icon = Join-Path $project 'windows\runner\resources\app_icon.ico'
$compiler = 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $compiler)) { throw 'Windows C# compiler missing.' }
$out = if ($OutputPath) { [System.IO.Path]::GetFullPath($OutputPath) } else { Join-Path $dist 'KlyxVPN-Setup-0.5.30.exe' }
New-Item -ItemType Directory -Path (Split-Path -Parent $out) -Force | Out-Null
# Derive the exact application version and build from the source manifest.
$versionLine = Get-Content (Join-Path $project 'pubspec.yaml') | Where-Object { $_ -match '^version:\s*\d+\.\d+\.\d+\+\d+\s*$' }
if (@($versionLine).Count -ne 1) { throw 'Invalid application version manifest.' }
$expected = ($versionLine -replace '^version:\s*','').Trim()
$appExe = Join-Path $project 'build\windows\x64\runner\Release\KlyxVPN-Classic.exe'
if ((Get-Item -LiteralPath $appExe).VersionInfo.FileVersion -cne $expected) { throw 'Application build does not match pubspec version.' }
$expectedVersionFile = Join-Path $dist 'KlyxExpectedVersion.txt'
[IO.File]::WriteAllText($expectedVersionFile, $expected, [Text.Encoding]::ASCII)
$compileArgs = @(
  '/nologo', '/target:winexe', '/platform:x64', '/optimize+', '/utf8output',
  "/win32manifest:$manifest", "/win32icon:$icon", "/out:$out",
  '/reference:Microsoft.CSharp.dll', '/reference:System.Core.dll', '/reference:System.dll',
  "/resource:$xaml,KlyxInstaller.xaml", "/resource:$logo,KlyxLogo.png",
  "/resource:$backend,KlyxBackend.exe", "/resource:$expectedVersionFile,KlyxExpectedVersion.txt", "$source", "$strings", "$versionInfo"
)
foreach ($assembly in @('PresentationCore','PresentationFramework','WindowsBase','System.Xaml')) {
  $candidate = @(
    (Get-ChildItem "C:\Windows\Microsoft.NET\assembly\GAC_MSIL\$assembly" -Recurse -Filter "$assembly.dll" -ErrorAction SilentlyContinue),
    (Get-ChildItem "C:\Windows\Microsoft.NET\assembly\GAC_64\$assembly" -Recurse -Filter "$assembly.dll" -ErrorAction SilentlyContinue)
  ) | Where-Object { $_ -ne $null } | Select-Object -First 1
  if (-not $candidate) { throw "Missing Windows .NET assembly: $assembly" }
  $compileArgs += "/reference:$($candidate.FullName)"
}
& $compiler $compileArgs
if ($LASTEXITCODE -ne 0) { throw 'Custom WPF setup compilation failed.' }
$version=(Get-Item -LiteralPath $out).VersionInfo
if ($version.FileVersion -ne '0.5.30.0' -or
    $version.ProductName -ne 'KlyxVPN' -or $version.CompanyName -ne 'KlyxVPN' -or
    [string]::IsNullOrWhiteSpace($version.FileDescription)) {
  throw "Installer version metadata invalid: version=$($version.FileVersion), product=$($version.ProductName), company=$($version.CompanyName)"
}
Write-Output "VERSION_METADATA_VERIFIED=$($version.FileVersion)"
# Sign the outer downloaded EXE separately from the NSIS payload.
$outerSignParams = @{ FilePath = $out }
if ($SigningThumbprint) { $outerSignParams.Thumbprint = $SigningThumbprint }
if ($RequireSigned) { $outerSignParams.RequireSigned = $true }
& $signer @outerSignParams
if ((Get-AuthenticodeSignature -LiteralPath $out).Status -ne 'Valid') {
  Write-Warning 'UNSIGNED_LOCAL_QA: do not upload to the public site; SmartScreen may warn.'
} else {
  Write-Output 'DISTRIBUTION_SIGNATURE_VERIFIED'
}
$size=(Get-Item $out).Length
if ($size -lt 10000000) { throw 'Installer too small; embedded backend may be missing.' }
Write-Output "CUSTOM_SETUP_READY=$out"
Write-Output "CUSTOM_SETUP_SIZE=$size"
Write-Output ("CUSTOM_SETUP_SHA256="+(Get-FileHash $out -Algorithm SHA256).Hash)
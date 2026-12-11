[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path))
$signer = Join-Path $project 'installer\custom\Sign-KlyxVPN.ps1'
$builder = Join-Path $project 'installer\custom\Build-Custom-Setup.ps1'
$existing = Join-Path $project 'dist\KlyxVPN-Setup-0.5.1.exe'
foreach ($script in @($signer, $builder, (Join-Path $project 'Build-KlyxVPN.ps1'))) {
  $tokens = $null
  $errors = $null
  [System.Management.Automation.Language.Parser]::ParseFile($script, [ref]$tokens, [ref]$errors) | Out-Null
  if ($errors.Count -gt 0) { throw "PowerShell syntax errors in $script" }
}
Write-Output 'SIGNING_SCRIPT_PARSER_OK'

$before = (Get-FileHash -LiteralPath $existing -Algorithm SHA256).Hash
$metadata = (Get-Item -LiteralPath $existing).VersionInfo
if ($metadata.FileVersion -ne '0.5.1.0' -or $metadata.ProductName -ne 'KlyxVPN') {
  throw 'Expected existing KlyxVPN 0.5.1 release metadata missing.'
}
if ((Get-AuthenticodeSignature $existing).Status -ne 'NotSigned') {
  throw 'Release-guard test expects an unsigned original KlyxVPN installer.'
}
$env:KLYX_CODESIGN_THUMBPRINT = $null
$blocked = $false
try {
  & $signer -FilePath $existing -RequireSigned | Out-Null
} catch {
  if ($_.Exception.Message -match 'PUBLIC_RELEASE_BLOCKED') { $blocked = $true }
  else { throw }
}
if (-not $blocked) { throw 'SECURITY REGRESSION: unsigned public release was accepted.' }
Write-Output 'UNSIGNED_PUBLIC_RELEASE_BLOCKED'

$blocked = $false
try {
  & $builder -SkipBackend -RequireSigned -OutputPath (Join-Path $project 'dist\qa\should-not-be-created.exe') | Out-Null
} catch {
  if ($_.Exception.Message -match 'PUBLIC_RELEASE_BLOCKED') { $blocked = $true }
  else { throw }
}
if (-not $blocked) { throw 'SECURITY REGRESSION: installer builder allowed public release without certificate.' }
if (Test-Path (Join-Path $project 'dist\qa\should-not-be-created.exe')) {
  throw 'The blocked release unexpectedly wrote an executable.'
}
Write-Output 'INSTALLER_BUILDER_RELEASE_GUARD_OK'

$after = (Get-FileHash -LiteralPath $existing -Algorithm SHA256).Hash
if ($before -ne $after) { throw 'Signing guard unexpectedly changed the existing public binary.' }
Write-Output 'EXISTING_RELEASE_UNMODIFIED'
Write-Output 'SECURITY_GUARD_TESTS_PASSED'

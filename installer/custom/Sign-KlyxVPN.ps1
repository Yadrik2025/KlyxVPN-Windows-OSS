[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)][string]$FilePath,
  [string]$Thumbprint = $env:KLYX_CODESIGN_THUMBPRINT,
  [switch]$RequireSigned,
  [string]$TimestampUrl = 'http://timestamp.digicert.com'
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) {
  throw "Cannot sign missing installer: $FilePath"
}
$target = (Resolve-Path -LiteralPath $FilePath).ProviderPath
$metadata = (Get-Item -LiteralPath $target).VersionInfo
if ($metadata.ProductName -ne 'KlyxVPN' -or
    $metadata.CompanyName -ne 'KlyxVPN' -or
    [string]::IsNullOrWhiteSpace($metadata.FileDescription) -or
    $metadata.FileVersion -notmatch '^\d+\.\d+\.\d+') {
  throw "INVALID_KLYXVPN_METADATA: $target"
}

$prior = Get-AuthenticodeSignature -LiteralPath $target
$cleanThumbprint = ($Thumbprint -replace '[^0-9a-fA-F]', '').ToUpperInvariant()
if ($cleanThumbprint -and $cleanThumbprint -notmatch '^[0-9A-F]{40}$') {
  throw 'KLYX_CODESIGN_THUMBPRINT must be a 40-character SHA-1 certificate thumbprint.'
}
if ($prior.Status -eq 'Valid') {
  if ($cleanThumbprint -and $prior.SignerCertificate.Thumbprint -ne $cleanThumbprint) {
    throw 'The existing valid signature does not match the requested certificate.'
  }
  Write-Output ('TRUSTED_SIGNATURE_ALREADY_VALID=' + $prior.SignerCertificate.Subject)
  Write-Output ('SIGNED_FILE_SHA256=' + (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash)
  return
}
if (-not $cleanThumbprint) {
  if ($RequireSigned) {
    throw 'PUBLIC_RELEASE_BLOCKED: no trusted Code Signing certificate configured. Set KLYX_CODESIGN_THUMBPRINT to the code-signing certificate in the Windows certificate store.'
  }
  Write-Warning ('UNSIGNED_QA_ONLY: ' + $target + '. SmartScreen may warn when downloaded. Do not publish.')
  Write-Output 'DIGITAL_SIGNATURE_STATUS=NOT_SIGNED'
  return
}

$cert = $null
$store = $null
foreach ($candidate in @('Cert:\CurrentUser\My', 'Cert:\LocalMachine\My')) {
  $possible = Get-Item -Path ($candidate + '\' + $cleanThumbprint) -ErrorAction SilentlyContinue
  if ($possible) {
    $cert = $possible
    $store = $candidate
    break
  }
}
if (-not $cert) { throw 'Code Signing certificate not found in CurrentUser/My or LocalMachine/My.' }
if (-not $cert.HasPrivateKey) { throw 'Code Signing certificate has no accessible private key.' }
if ($cert.NotBefore -gt (Get-Date) -or $cert.NotAfter -le (Get-Date)) {
  throw 'Code Signing certificate is not currently valid.'
}
$validEku = $false
foreach ($extension in $cert.Extensions) {
  if ($extension.Oid.Value -eq '2.5.29.37') {
    $eku = New-Object System.Security.Cryptography.X509Certificates.X509EnhancedKeyUsageExtension($extension, $extension.Critical)
    foreach ($oid in $eku.EnhancedKeyUsages) {
      if ($oid.Value -eq '1.3.6.1.5.5.7.3.3') { $validEku = $true }
    }
  }
}
if (-not $validEku) { throw 'Selected certificate is not authorized for Code Signing.' }

$kits = 'C:\Program Files (x86)\Windows Kits\10\bin'
$signTool = Get-ChildItem -LiteralPath $kits -Filter signtool.exe -Recurse -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -match '\\x64\\signtool\.exe$' } |
  Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
if (-not $signTool) { throw 'Microsoft Windows SDK SignTool not installed.' }

# Only sign with a real certificate from the Windows store; never generate an
# untrusted self-signed certificate to silence Windows security warnings.
$storeFlag = if ($store -like '*LocalMachine*') { '/sm' } else { '' }
$arguments = @('sign', '/sha1', $cleanThumbprint, '/s', 'My', '/fd', 'SHA256',
  '/tr', $TimestampUrl, '/td', 'SHA256')
if ($storeFlag) { $arguments += $storeFlag }
$arguments += $target
& $signTool @arguments
if ($LASTEXITCODE -ne 0) { throw "SignTool failed (exit code $LASTEXITCODE)." }

& $signTool verify /pa /v $target
if ($LASTEXITCODE -ne 0) { throw "SignTool trust verification failed (exit code $LASTEXITCODE)." }
$result = Get-AuthenticodeSignature -LiteralPath $target
if ($result.Status -ne 'Valid') { throw ('Digital signature is not trusted: ' + $result.Status) }
if ($result.SignerCertificate.Thumbprint -ne $cleanThumbprint) {
  throw 'Certificate mismatch after signing.'
}
Write-Output ('TRUSTED_PUBLISHER=' + $result.SignerCertificate.Subject)
Write-Output ('SIGNED_FILE_SHA256=' + (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash)

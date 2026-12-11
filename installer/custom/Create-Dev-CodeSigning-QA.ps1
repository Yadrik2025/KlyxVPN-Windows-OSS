[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path))
$qa = Join-Path $project 'dist\qa'
$source = Join-Path $qa 'KlyxVPN-Setup-0.5.0-UNSIGNED-QA-NEW.exe'
$target = Join-Path $qa 'KlyxVPN-Setup-0.5.0-DEV-SIGNED.exe'
$publicCert = Join-Path $qa 'KlyxVPN-Development-CodeSigning-PUBLIC.cer'
$subject = 'CN=KlyxVPN Development Code Signing'
if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw 'QA input missing.' }
if (Test-Path -LiteralPath $target) { throw 'QA target already exists: refusing to overwrite.' }
if (Test-Path -LiteralPath $publicCert) { throw 'Previous QA public certificate exists: refusing to overwrite.' }
if ((Get-AuthenticodeSignature -LiteralPath $source).Status -ne 'NotSigned') {
  throw 'Expected an unsigned QA source. Aborting.'
}
$sourceHash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
$certs = @(Get-ChildItem 'Cert:\CurrentUser\My' | Where-Object {
  $_.Subject -eq $subject -and $_.HasPrivateKey -and $_.NotAfter -gt (Get-Date)
})
if ($certs.Count -gt 1) { throw 'Multiple development certificates exist: select manually before retrying.' }
if ($certs.Count -eq 1) {
  $cert = $certs[0]
  Write-Output 'REUSING_EXISTING_DEVELOPMENT_CERTIFICATE'
} else {
  $cert = New-SelfSignedCertificate -Type CodeSigningCert -Subject $subject `
    -CertStoreLocation 'Cert:\CurrentUser\My' -KeyExportPolicy NonExportable `
    -KeyAlgorithm RSA -KeyLength 3072 -HashAlgorithm SHA256 `
    -NotAfter (Get-Date).AddMonths(6)
  Write-Output 'CREATED_NON_EXPORTABLE_DEVELOPMENT_CERTIFICATE'
}
if (-not $cert.HasPrivateKey) { throw 'Development certificate lacks a private key.' }
if (-not $cert.EnhancedKeyUsageList -or
  -not @($cert.EnhancedKeyUsageList | Where-Object { $_.ObjectId -eq '1.3.6.1.5.5.7.3.3' }).Count) {
  throw 'Development certificate lacks Code Signing EKU.'
}
$signTool = 'C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64\signtool.exe'
if (-not (Test-Path -LiteralPath $signTool)) { throw 'Windows SDK SignTool missing.' }
Copy-Item -LiteralPath $source -Destination $target
try {
  & $signTool sign /v /fd SHA256 /sha1 $cert.Thumbprint /s My $target
  if ($LASTEXITCODE -ne 0) { throw "SignTool sign failed: $LASTEXITCODE" }
  $signed = Get-AuthenticodeSignature -LiteralPath $target
  if (-not $signed.SignerCertificate -or $signed.SignerCertificate.Thumbprint -ne $cert.Thumbprint) {
    throw 'The signed QA file has no matching embedded signer certificate.'
  }
  if ($signed.Status -eq 'Valid') {
    throw 'Unexpected trust: this development certificate must not be accepted as a trusted public publisher.'
  }
  $stillUnsigned = (Get-AuthenticodeSignature -LiteralPath $source).Status
  if ($stillUnsigned -ne 'NotSigned') { throw 'Original QA source unexpectedly changed.' }
  if ((Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash -ne $sourceHash) {
    throw 'Original QA source checksum unexpectedly changed.'
  }
  Export-Certificate -Cert $cert -FilePath $publicCert -Force | Out-Null
  Write-Output ('DEVELOPMENT_CERT_THUMBPRINT=' + $cert.Thumbprint)
  Write-Output ('DEVELOPMENT_CERT_EXPIRY=' + $cert.NotAfter.ToString('yyyy-MM-dd'))
  Write-Output ('QA_EXE_SIGNATURE_STATUS=' + $signed.Status)
  Write-Output ('QA_SIGNER=' + $signed.SignerCertificate.Subject)
  Write-Output ('QA_FILE_SHA256=' + (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash)
  Write-Output ('QA_FILE=' + $target)
  Write-Output ('PUBLIC_CERTIFICATE=' + $publicCert)
  Write-Output 'NO_CERTIFICATE_ADDED_TO_TRUSTED_ROOTS'
  Write-Output 'UNTRUSTED_DEV_SIGNATURE_ONLY_NOT_FOR_PUBLIC_DISTRIBUTION'
} catch {
  Remove-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue
  throw
}

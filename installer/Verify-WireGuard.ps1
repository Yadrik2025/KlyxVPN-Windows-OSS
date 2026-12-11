param([Parameter(Mandatory=$true)][string]$MsiPath)
$ErrorActionPreference = 'Stop'
$ExpectedSha256 = '7BFED60AD61B785C914B38B61555A975488E1D3EC472DBFB2FCDF498FCA75242'
if (-not (Test-Path -LiteralPath $MsiPath -PathType Leaf)) { exit 11 }
$hash = (Get-FileHash -LiteralPath $MsiPath -Algorithm SHA256).Hash
if ($hash -ne $ExpectedSha256) { exit 12 }
$signature = Get-AuthenticodeSignature -LiteralPath $MsiPath
if ($signature.Status -ne 'Valid') { exit 13 }
$subject = $signature.SignerCertificate.Subject
if ($subject -notmatch '(^|,\s*)O=WireGuard LLC(,|$)') { exit 14 }
exit 0

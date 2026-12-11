
$ErrorActionPreference = 'Stop'
$source = Join-Path (Split-Path $PSScriptRoot -Parent) 'assets/shield-dns.ps1'
$tokens = $null
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($source, [ref]$tokens, [ref]$errors)
if ($errors.Count) { throw $errors[0].Message }
$definition = $ast.Find({param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Restore-Dns'}, $false)
. ([scriptblock]::Create($definition.Extent.Text))

$testRoot = Join-Path $PSScriptRoot ('shield-dns-test-' + [Guid]::NewGuid().ToString('N'))
New-Item -Path $testRoot -ItemType Directory | Out-Null
$journal = Join-Path $testRoot 'dns.json'
$script:attempts = [Collections.Generic.List[object]]::new()
$script:fail = $false
$script:addresses = @{}
function Get-AdapterIndex($entry) { [int]$entry.index }
function Read-StaticDns($family, $guid) { $script:addresses[[string]$guid] }
function Get-DnsClientServerAddress($InterfaceIndex, $AddressFamily) {
    $key = @{'2'='two';'3'='three';'4'='four'}[[string]$InterfaceIndex]
    [PSCustomObject]@{ServerAddresses=$script:addresses[$key]}
}
function Set-AdapterDns($index, $family, $servers) {
    if ($script:fail) { throw 'Simulated failure' }
    $script:attempts.Add([PSCustomObject]@{Index=$index;Family=$family;Servers=@($servers)})
}
function Clear-DnsClientCache {}

try {
    $records = @(
        @{index=2;guid='two';family='ipv4';loopback='127.0.0.1';original=@('192.0.2.10','192.0.2.11')},
        @{index=3;guid='three';family='ipv6';loopback='::1';original=@()},
        @{index=4;guid='four';family='ipv4';loopback='127.0.0.1';original=@('192.0.2.12')}
    )
    $script:addresses = @{two=@('127.0.0.1');three=@('::1');four=@('192.0.2.42')}
    ConvertTo-Json -InputObject $records -Depth 5 | Set-Content -LiteralPath $journal
    $script:fail = $true
    $failed = $false
    try { Restore-Dns } catch { $failed = $true }
    if (-not $failed -or -not (Test-Path -LiteralPath $journal)) { throw 'Failure must retain recovery journal' }

    $script:fail = $false
    Restore-Dns
    if (Test-Path -LiteralPath $journal) { throw 'Recovery journal not cleared' }
    if ($script:attempts.Count -ne 2) { throw 'Overwrote DNS owned by another tool or skipped a Shield adapter' }
    if (($script:attempts[0].Servers -join ',') -ne '192.0.2.10,192.0.2.11') { throw 'Static DNS order changed' }
    if ($script:attempts[1].Family -ne 'ipv6' -or $script:attempts[1].Servers.Count) { throw 'Automatic DNS not restored' }
    Write-Output 'PASS static DNS order, automatic DNS, external edits, failed restoration retry'
} finally {
    if (Test-Path -LiteralPath $journal) { Remove-Item -LiteralPath $journal -Force }
    Remove-Item -LiteralPath $testRoot
}


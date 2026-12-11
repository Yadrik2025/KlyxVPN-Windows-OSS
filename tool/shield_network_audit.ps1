# Klyx Shield 0.4.0 - read-only Windows DNS/IPv6 preflight.
# This does not start, stop, install, or reconfigure VPN/network services.
param([switch]$SelfTest)
$ErrorActionPreference = 'Stop'

function Get-KlyxIpv6Risk {
  param([bool]$TunnelUp, [object[]]$DefaultV6Routes, [string]$TunnelAlias = 'KlyxVPN')
  if (-not $TunnelUp) { return 'not-testable-disconnected' }
  $external = @($DefaultV6Routes | Where-Object {
    $_ -and $_.DestinationPrefix -eq '::/0' -and
    $_.InterfaceAlias -ne $TunnelAlias -and
    $_.InterfaceAlias -notlike 'Loopback*'
  })
  if ($external.Count -gt 0) { return 'potential-ipv6-bypass' }
  return 'no-external-ipv6-default-route-at-check'
}

if ($SelfTest) {
  $cases = @(
    @{ Tunnel=$false; Routes=@(); Expected='not-testable-disconnected' },
    @{ Tunnel=$true; Routes=@(); Expected='no-external-ipv6-default-route-at-check' },
    @{ Tunnel=$true; Routes=@([pscustomobject]@{DestinationPrefix='::/0';InterfaceAlias='Wi-Fi'}); Expected='potential-ipv6-bypass' },
    @{ Tunnel=$true; Routes=@([pscustomobject]@{DestinationPrefix='::/0';InterfaceAlias='KlyxVPN'}); Expected='no-external-ipv6-default-route-at-check' },
    @{ Tunnel=$true; Routes=@([pscustomobject]@{DestinationPrefix='fe80::/64';InterfaceAlias='Wi-Fi'}); Expected='no-external-ipv6-default-route-at-check' }
  )
  foreach ($case in $cases) {
    $actual = Get-KlyxIpv6Risk -TunnelUp $case.Tunnel -DefaultV6Routes $case.Routes
    if ($actual -ne $case.Expected) { throw "IPv6 risk self-test failed: expected $($case.Expected), received $actual" }
  }
  Write-Output "PASS: 5 read-only IPv6 risk tests"
  exit 0
}

$wg = Get-Service -Name 'WireGuardTunnel$KlyxVPN' -ErrorAction SilentlyContinue
$adapter = @(Get-NetAdapter -IncludeHidden -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -eq 'KlyxVPN' -and $_.Status -eq 'Up' })
$tunnelUp = ($null -ne $wg -and $wg.Status -eq 'Running') -or ($adapter.Count -gt 0)
$defaultV6 = @(Get-NetRoute -AddressFamily IPv6 -ErrorAction SilentlyContinue |
  Where-Object { $_.DestinationPrefix -eq '::/0' -and $_.State -eq 'Alive' })
$risk = Get-KlyxIpv6Risk -TunnelUp $tunnelUp -DefaultV6Routes $defaultV6
$report = [ordered]@{
  schema = 1
  feature = 'Klyx Shield pre-release network audit'
  tunnel_connected = [bool]$tunnelUp
  ipv6_bypass_risk = $risk
  dns_leak_test = 'not-run; requires authorized active real VPN tunnel'
  private_dns_and_doh = 'not-verified'
  changes_made = $false
  safe_to_claim_leak_protection = $false
}
$report | ConvertTo-Json -Depth 4
if ($risk -eq 'potential-ipv6-bypass') { exit 2 }
if (-not $tunnelUp) { exit 3 }
exit 0

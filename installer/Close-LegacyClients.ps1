param([switch]$CloseOld)
$ErrorActionPreference = 'Stop'

# The tunnel service survives a GUI process exit. Never terminate the old GUI
# during an active KlyxVPN tunnel without explicit user disconnect.
$active = Get-Service -Name 'WireGuardTunnel$KlyxVPN' -ErrorAction SilentlyContinue |
    Where-Object { $_.Status -eq 'Running' }
if ($active) { exit 44 }

$old = @(Get-Process -Name 'KlyxVPN-Classic', 'KlyxVPN-Flat' -ErrorAction SilentlyContinue)
if (-not $CloseOld) {
    if ($old.Count -gt 0) { exit 3 }
    exit 0
}

foreach ($process in $old) {
    # The elevated KlyxVPN installer can clean up obsolete tray processes.
    # All VPN credentials and WireGuard services remain untouched.
    Stop-Process -Id $process.Id -Force -ErrorAction Stop
}
exit 0

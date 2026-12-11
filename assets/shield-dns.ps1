
param()
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$state = [Environment]::GetEnvironmentVariable('KLYX_SHIELD_STATE')
$journal = Join-Path $state 'dns.json'
$mutex = [Threading.Mutex]::new($false, 'Global\KlyxVPN.Shield.Dns')
$locked = $false
$stage = 'LOCK'

function Get-AdapterIndex($entry) {
    $adapter = Get-NetAdapter -IncludeHidden | Where-Object {
        [string]$_.InterfaceGuid -eq [string]$entry.guid
    } | Select-Object -First 1
    if ($adapter) { return [int]$adapter.ifIndex }
    return 0
}

function Read-StaticDns($family, $guid) {
    $service = if ($family -eq 'ipv4') {'Tcpip'} else {'Tcpip6'}
    $key = "HKLM:\SYSTEM\CurrentControlSet\Services\$service\Parameters\Interfaces\$guid"
    $values = Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
    @(
        foreach ($part in ($values.NameServer -split '[,;\s]+')) {
            if (-not $part) { continue }
            $address = [Net.IPAddress]::None
            if (-not [Net.IPAddress]::TryParse($part, [ref]$address)) { throw 'Invalid DNS snapshot' }
            $expected = if ($family -eq 'ipv4') {'InterNetwork'} else {'InterNetworkV6'}
            if ($address.AddressFamily.ToString() -ne $expected) { throw 'Invalid DNS family' }
            $part
        }
    )
}

function Set-AdapterDns($index, $family, $servers) {
    if ($index -le 1 -or $family -notin @('ipv4','ipv6')) { throw 'Invalid adapter' }
    $netsh = Join-Path ([Environment]::SystemDirectory) 'netsh.exe'
    if ($servers.Count -eq 0) {
        & $netsh interface $family set dnsservers "name=$index" source=dhcp | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Failed to restore automatic DNS' }
        return
    }
    & $netsh interface $family set dnsservers "name=$index" source=static "address=$($servers[0])" validate=no | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Failed to set DNS' }
    for ($n=1; $n -lt $servers.Count; $n++) {
        & $netsh interface $family add dnsservers "name=$index" "address=$($servers[$n])" "index=$($n+1)" validate=no | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'Failed to restore DNS order' }
    }
}

function Restore-Dns {
    if (-not (Test-Path -LiteralPath $journal)) { return }
    # Windows PowerShell 5.1 emits the JSON array as a single pipeline object.
    $records = Get-Content -LiteralPath $journal -Raw | ConvertFrom-Json
    $pending = @()
    foreach ($record in $records) {
        try {
            $index = Get-AdapterIndex $record
            if ($index -eq 0) { $pending += $record; continue }
            $addressFamily = if ($record.family -eq 'ipv4') {'IPv4'} else {'IPv6'}
            $current = @((Get-DnsClientServerAddress -InterfaceIndex $index -AddressFamily $addressFamily).ServerAddresses)
            # Preserve any settings updated by the administrator since Shield took over.
            if ($current.Count -ne 1 -or $current[0] -ne $record.loopback) { continue }
            Set-AdapterDns $index $record.family @($record.original)
        } catch {
            $pending += $record
        }
    }
    if ($pending.Count) { throw 'DNS restoration pending' }
    Remove-Item -LiteralPath $journal -Force
    Clear-DnsClientCache -ErrorAction SilentlyContinue
}

try {
    try {$locked = $mutex.WaitOne(0)} catch [Threading.AbandonedMutexException] {$locked = $true}
    if (-not $locked) { throw 'Shield DNS is already managed' }
    $stage = 'RESTORE'
    Restore-Dns
    Write-Output 'RESTORED'
    exit 0
} catch {
    Write-Output "FAILED_$stage"
    if ($locked) {
        try {
            Restore-Dns
            Write-Output 'RESTORED'
        } catch { Write-Output 'RESTORE_PENDING'; exit 2 }
    }
    exit 1
} finally {
    if ($locked) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}


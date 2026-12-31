param(
    [string]$IphoneIp = "",
    [int]$Port = 22,
    [string]$User = "root"
)

$coreDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir = Split-Path -Parent $coreDir
$iproxyJob = $null

if (-not $IphoneIp -or $IphoneIp -match "[<>]") {
    Write-Host "Scanning local Wi-Fi subnet for jailbroken iPhone OpenSSH (Port $Port)..." -ForegroundColor Cyan
    $localIp = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notmatch "Loopback|vEthernet|WSL" -and $_.IPAddress -match "^(192\.168\.|10\.|172\.)" } | Select-Object -First 1).IPAddress
    if ($localIp) {
        $prefix = ($localIp -split '\.')[0..2] -join '.'
        $probes = foreach ($i in 1..254) {
            $ip = "$prefix.$i"
            $tcp = New-Object System.Net.Sockets.TcpClient
            [PSCustomObject]@{ Ip = $ip; Client = $tcp; Task = $tcp.ConnectAsync($ip, $Port) }
        }
        Start-Sleep -Milliseconds 400
        foreach ($p in $probes) {
            if ($p.Task.IsCompleted -and $p.Client.Connected -and -not $IphoneIp) {
                $IphoneIp = $p.Ip
            }
            $p.Client.Dispose()
        }
    }
}

# Fallback to USB iproxy tunnel via WSL2 if Wi-Fi port 22 is unreachable
if (-not $IphoneIp) {
    Write-Host "Wi-Fi port 22 not detected; attempting USB Lightning/USB-C iproxy tunnel via WSL2..." -ForegroundColor Yellow
    wsl -u root -- bash -c "apt-get update -qq && apt-get install -y -qq libusbmuxd-tools usbmuxd && service usbmuxd start 2>/dev/null || true"
    $iproxyJob = Start-Job -ScriptBlock { wsl -u root -- iproxy 2222 22 }
    Start-Sleep -Seconds 2
    $usbTest = New-Object System.Net.Sockets.TcpClient
    if ($usbTest.ConnectAsync("127.0.0.1", 2222).Wait(500) -and $usbTest.Connected) {
        $IphoneIp = "127.0.0.1"
        $Port = 2222
    }
    $usbTest.Dispose()
}

if (-not $IphoneIp) {
    if ($iproxyJob) { Stop-Job $iproxyJob -ErrorAction SilentlyContinue; Remove-Job $iproxyJob -ErrorAction SilentlyContinue }
    Write-Host "[WAITING] Open Sileo on your jailbroken iPhone -> install OpenSSH -> connect to Wi-Fi or USB and re-run." -ForegroundColor Yellow
    exit 1
}

Write-Host "[CONNECTED] iPhone SSH Target: $IphoneIp`:$Port (Default password: alpine)" -ForegroundColor Green
scp -o StrictHostKeyChecking=no -P $Port "$coreDir\install_ubuntu_ios.sh" "${User}@${IphoneIp}:/var/mobile/install_ubuntu_ios.sh"
if (Test-Path "$rootDir\saga_ubuntu_server.py") {
    scp -o StrictHostKeyChecking=no -P $Port "$rootDir\saga_ubuntu_server.py" "${User}@${IphoneIp}:/var/mobile/saga_ubuntu_server.py"
}
ssh -o StrictHostKeyChecking=no -p $Port "${User}@${IphoneIp}" "chmod +x /var/mobile/install_ubuntu_ios.sh && /var/mobile/install_ubuntu_ios.sh"

if ($iproxyJob) {
    Stop-Job $iproxyJob -ErrorAction SilentlyContinue
    Remove-Job $iproxyJob -ErrorAction SilentlyContinue
}

param(
    [string]$IphoneIp = "",
    [int]$Port = 22,
    [string]$User = "root"
)

$coreDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir = Split-Path -Parent $coreDir

if (-not $IphoneIp -or $IphoneIp -match "[<>]") {
    Write-Host "Scanning local Wi-Fi subnet for checkm8 iPhone OpenSSH (Port $Port)..." -ForegroundColor Cyan
    $localIp = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notmatch "Loopback|vEthernet|WSL" -and $_.IPAddress -match "^(192\.168\.|10\.|172\.)" } | Select-Object -First 1).IPAddress
    if ($localIp) {
        $prefix = ($localIp -split '\.')[0..2] -join '.'
        $probes = foreach ($i in 1..254) {
            $ip = "$prefix.$i"
            $tcp = New-Object System.Net.Sockets.TcpClient
            [PSCustomObject]@{ Ip = $ip; Client = $tcp; Task = $tcp.ConnectAsync($ip, $Port) }
        }
        Start-Sleep -Milliseconds 350
        foreach ($p in $probes) {
            if ($p.Task.IsCompleted -and $p.Client.Connected -and -not $IphoneIp) {
                $IphoneIp = $p.Ip
            }
            $p.Client.Dispose()
        }
    }
}

if (-not $IphoneIp) {
    Write-Host "[NOT FOUND] No open SSH port ($Port) detected on local Wi-Fi. Ensure iPhone 7 Plus is jailbroken with palera1n and OpenSSH is installed via Sileo." -ForegroundColor Yellow
    exit 1
}

Write-Host "[DETECTED] checkm8 iPhone SSH Target: $IphoneIp`:$Port" -ForegroundColor Green
scp -o StrictHostKeyChecking=no -P $Port "$coreDir\install_ubuntu_ios.sh" "${User}@${IphoneIp}:/var/mobile/install_ubuntu_ios.sh"
if (Test-Path "$rootDir\saga_ubuntu_server.py") {
    scp -o StrictHostKeyChecking=no -P $Port "$rootDir\saga_ubuntu_server.py" "${User}@${IphoneIp}:/var/mobile/saga_ubuntu_server.py"
}
ssh -o StrictHostKeyChecking=no -p $Port "${User}@${IphoneIp}" "chmod +x /var/mobile/install_ubuntu_ios.sh && /var/mobile/install_ubuntu_ios.sh"
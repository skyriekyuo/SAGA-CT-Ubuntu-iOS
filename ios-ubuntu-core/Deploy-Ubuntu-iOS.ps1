param(
    [Parameter(Mandatory=$true)]
    [string]$IphoneIp,
    [int]$Port = 22,
    [string]$User = "root"
)
$coreDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir = Split-Path -Parent $coreDir
Write-Host "Deploying Ubuntu 22.04.5 ARM64 to checkm8 iPhone ($IphoneIp)..." -ForegroundColor Cyan
scp -P $Port "$coreDir\install_ubuntu_ios.sh" "${User}@${IphoneIp}:/var/mobile/install_ubuntu_ios.sh"
if (Test-Path "$rootDir\saga_ubuntu_server.py") {
    scp -P $Port "$rootDir\saga_ubuntu_server.py" "${User}@${IphoneIp}:/var/mobile/saga_ubuntu_server.py"
}
ssh -p $Port "${User}@${IphoneIp}" "chmod +x /var/mobile/install_ubuntu_ios.sh && /var/mobile/install_ubuntu_ios.sh"
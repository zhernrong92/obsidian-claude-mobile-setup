# update-wsl-proxy.ps1
# Run as Administrator after every Windows reboot to fix WSL2 port proxy.
# WSL2 gets a new IP on each boot, breaking the port forward for SSH.

$wslIP = (wsl hostname -I).Trim().Split()[0]

if (-not $wslIP) {
    Write-Error "Could not get WSL IP. Is WSL running?"
    exit 1
}

netsh interface portproxy delete v4tov4 listenport=2222 listenaddress=0.0.0.0
netsh interface portproxy add v4tov4 listenport=2222 listenaddress=0.0.0.0 connectport=2222 connectaddress=$wslIP

Write-Host "Port proxy updated to WSL IP: $wslIP"
Write-Host "Verify with: netsh interface portproxy show all"

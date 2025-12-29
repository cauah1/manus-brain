$ErrorActionPreference = "Stop"

$VM_IP = "163.176.141.160"
$VM_USER = "ubuntu"
$KEY_PATH = "$HOME\.gemini\id_rsa_oracle"

Write-Host ">>> Establishing Resilient SSH Tunnel to Manus Sandbox..."
Write-Host "    Target: $VM_USER@$VM_IP"
Write-Host "    Ports: 8081, 5902, 9223 -> localhost"

# Robust SSH Command
# -N: Do not execute a remote command (forwarding only)
# -T: Disable pseudo-tty allocation
# -o ServerAliveInterval=15: Send keepalive every 15s
# -o ServerAliveCountMax=3: Disconnect after 3 failed keepalives
# -o ExitOnForwardFailure=yes: Exit if port forwarding fails (don't hang)
# -L: Local port forwarding

ssh -i $KEY_PATH `
    -N -T `
    -o ServerAliveInterval=15 `
    -o ServerAliveCountMax=3 `
    -o TCPKeepAlive=yes `
    -o ExitOnForwardFailure=yes `
    -o StrictHostKeyChecking=no `
    -L 8081:127.0.0.1:8081 `
    -L 5902:127.0.0.1:5902 `
    -L 9223:127.0.0.1:9223 `
    "${VM_USER}@${VM_IP}"

if ($LASTEXITCODE -ne 0) {
    Write-Error "SSH Tunnel exited with error code $LASTEXITCODE"
}

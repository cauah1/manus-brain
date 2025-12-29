$ErrorActionPreference = "Stop"

$VM_IP = "163.176.141.160"
$VM_USER = "ubuntu"
$KEY_PATH = "$HOME\.gemini\id_rsa_oracle"

Write-Host ">>> Establishing Secure SSH Tunnel to Manus Sandbox..."
Write-Host "    Mapping Local Ports -> Remote Localhost Ports"
Write-Host "    8081 (API) -> 8081"
Write-Host "    5902 (VNC) -> 5902"
Write-Host "    9223 (CDP) -> 9223"

# -N: Do not execute a remote command (just forward ports)
# -L: Local port forwarding
ssh -N -i $KEY_PATH -o StrictHostKeyChecking=no `
    -L 8081:127.0.0.1:8081 `
    -L 5902:127.0.0.1:5902 `
    -L 9223:127.0.0.1:9223 `
    "${VM_USER}@${VM_IP}" 

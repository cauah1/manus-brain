$ErrorActionPreference = "Stop"

$VM_IP = "163.176.141.160"
$VM_USER = "ubuntu"
$KEY_PATH = "$HOME\.gemini\id_rsa_oracle"
$LOCAL_SANDBOX_PATH = ".\sandbox"
$REMOTE_DIR = "/home/$VM_USER/sandbox"

Write-Host ">>> Deploying Manus Sandbox to Oracle VM ($VM_IP)..."

# Check if key exists
if (-not (Test-Path $KEY_PATH)) {
    Write-Error "SSH Key not found at $KEY_PATH"
}

# 1. Copy Sandbox Files
Write-Host ">>> Copying sandbox files (scp)..."
# We exclude node_modules or other junk if present? scp -r does everything.
# Using standard scp.
scp -i $KEY_PATH -o StrictHostKeyChecking=no -r $LOCAL_SANDBOX_PATH "${VM_USER}@${VM_IP}:${REMOTE_DIR}"

# 2. Copy Setup Script
Write-Host ">>> Copying setup script..."
scp -i $KEY_PATH -o StrictHostKeyChecking=no .\setup_vm_agent.sh "${VM_USER}@${VM_IP}:${REMOTE_DIR}/setup.sh"

# 3. Execute Setup Script
Write-Host ">>> Executing remote setup script..."
ssh -i $KEY_PATH -o StrictHostKeyChecking=no "${VM_USER}@${VM_IP}" "cd ${REMOTE_DIR} && chmod +x setup.sh && ./setup.sh"

Write-Host ">>> Deployment Finished!"
Write-Host "Now update your local .env file with: SANDBOX_ADDRESS=$VM_IP"

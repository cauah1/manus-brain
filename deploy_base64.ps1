$ErrorActionPreference = "Stop"
$VM_IP = "163.176.141.160"
$VM_USER = "ubuntu"
$KEY_PATH = "$HOME\.gemini\id_rsa_oracle"
$LOCAL_TAR = "sandbox.tar.gz"
$REMOTE_DIR = "/home/$VM_USER/sandbox"

Write-Host ">>> Robust Deploy to Oracle VM ($VM_IP)..."

# 1. Read File as Base64
Write-Host ">>> Reading $LOCAL_TAR as Base64..."
$Bytes = [IO.File]::ReadAllBytes($LOCAL_TAR)
$Base64 = [Convert]::ToBase64String($Bytes)

Write-Host ">>> Uploading via SSH (Base64)..."
# We inject the base64 string directly into a remote command that decodes it
$RemoteScript = "echo '$Base64' | base64 -d > sandbox.tar.gz"
$SshCommand = "ssh -i $KEY_PATH -o StrictHostKeyChecking=no ${VM_USER}@${VM_IP} `"$RemoteScript`""

Invoke-Expression $SshCommand

# 3. Setup Remote
Write-Host ">>> Executing remote setup..."
ssh -i $KEY_PATH -o StrictHostKeyChecking=no "${VM_USER}@${VM_IP}" "
    rm -rf ${REMOTE_DIR} && 
    mkdir -p ${REMOTE_DIR} && 
    tar -xzf sandbox.tar.gz -C /home/${VM_USER} && 
    cd ${REMOTE_DIR} && 
    chmod +x ../setup_vm_agent.sh && 
    mv ../setup_vm_agent.sh . &&
    chmod +x setup_vm_agent.sh && 
    sudo ./setup_vm_agent.sh
"

Write-Host ">>> Deployment Finished!"

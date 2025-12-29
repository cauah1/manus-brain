$ErrorActionPreference = "Stop"

$VM_IP = "163.176.141.160"
$VM_USER = "ubuntu"
$KEY_PATH = "$HOME\.gemini\id_rsa_oracle"
$LOCAL_TAR = "sandbox.tar.gz"
$REMOTE_DIR = "/home/$VM_USER/sandbox"

Write-Host ">>> Fast Deploy to Oracle VM ($VM_IP)..."

# 1. Compress Sandbox
Write-Host ">>> Compressing sandbox folder..."
# Exclude standard junk if present
tar --exclude='__pycache__' --exclude='node_modules' --exclude='.git' -czf $LOCAL_TAR sandbox setup_vm_agent.sh

# 2. Copy Tarball
Write-Host ">>> Copying tarball (scp)..."
scp -i $KEY_PATH -o StrictHostKeyChecking=no $LOCAL_TAR "${VM_USER}@${VM_IP}:/home/${VM_USER}/$LOCAL_TAR"

# 3. Setup Remote
Write-Host ">>> Executing remote setup..."
ssh -i $KEY_PATH -o StrictHostKeyChecking=no "${VM_USER}@${VM_IP}" "
    rm -rf ${REMOTE_DIR} && 
    mkdir -p ${REMOTE_DIR} && 
    tar -xzf $LOCAL_TAR -C /home/${VM_USER} && 
    cd ${REMOTE_DIR} && 
    chmod +x ../setup_vm_agent.sh && 
    mv ../setup_vm_agent.sh . &&
    chmod +x setup_vm_agent.sh && 
    sudo ./setup_vm_agent.sh
"

Write-Host ">>> Deployment Finished!"
Remove-Item $LOCAL_TAR -ErrorAction SilentlyContinue

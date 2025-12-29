
import subprocess
import os
import sys
import time

VM_IP = "163.176.141.160"
VM_USER = "ubuntu"
KEY_PATH = os.path.expanduser("~/.gemini/id_rsa_oracle")
LOCAL_FILE = "sandbox.tar.gz"
REMOTE_PATH = f"/home/{VM_USER}/sandbox.tar.gz"

def run_ssh_command(command, check=True):
    full_cmd = [
        "ssh", "-i", KEY_PATH,
        "-o", "StrictHostKeyChecking=no",
        f"{VM_USER}@{VM_IP}",
        command
    ]
    print(f"Running remote: {command}")
    subprocess.run(full_cmd, check=check)

def upload_file():
    print(f"Uploading {LOCAL_FILE} to {VM_IP}...")
    
    with open(LOCAL_FILE, 'rb') as f:
        file_content = f.read()

    # Stream content to remote 'cat' command
    ssh_cmd = [
        "ssh", "-i", KEY_PATH,
        "-o", "StrictHostKeyChecking=no",
        f"{VM_USER}@{VM_IP}",
        f"cat > {REMOTE_PATH}"
    ]
    
    process = subprocess.Popen(ssh_cmd, stdin=subprocess.PIPE)
    process.communicate(input=file_content)
    
    if process.returncode != 0:
        raise Exception("Upload failed")
    print("Upload complete.")

def main():
    if not os.path.exists(LOCAL_FILE):
        print(f"Error: {LOCAL_FILE} not found. Run deploy_fast.ps1 setup first to generate it (or tar manually).")
        # Retry tarring
        print("Creating tarball...")
        subprocess.run(["tar", "--exclude=__pycache__", "--exclude=node_modules", "--exclude=.git", "-czf", LOCAL_FILE, "sandbox", "setup_vm_agent.sh"], check=True)

    try:
        upload_file()
        
        setup_script = f"""
        set -e
        cd /home/{VM_USER}
        rm -rf sandbox
        mkdir -p sandbox
        tar -xzf sandbox.tar.gz -C /home/{VM_USER}
        cd sandbox
        chmod +x ../setup_vm_agent.sh
        mv ../setup_vm_agent.sh .
        chmod +x setup_vm_agent.sh
        echo "Starting setup script..."
        sudo ./setup_vm_agent.sh
        """
        
        run_ssh_command(setup_script)
        print("Deployment successful!")
        
    except Exception as e:
        print(f"Deployment failed: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()

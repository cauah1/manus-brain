#!/bin/bash
set -e

echo ">>> Setting up Manus Agent on Remote VM..."

# 1. Install Docker if not present
if ! command -v docker &> /dev/null; then
    echo "Docker not found. Installing..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    sudo usermod -aG docker $USER
    echo "Docker installed. You might need to re-login for group changes to take effect."
else
    echo "Docker is already installed."
fi

# 2. Build the Sandbox Image
echo ">>> Building Sandbox Image (this may take a while)..."
# Check if we are in the sandbox directory
if [ ! -f Dockerfile ]; then
    echo "Error: Dockerfile not found. Please run this script inside the 'sandbox' directory."
    exit 1
fi

docker build -t manus-sandbox .

# 3. Run the Container
echo ">>> Starting Sandbox Container..."
# Stop existing container if any
docker rm -f manus-remote-sandbox 2>/dev/null || true

# Run with ports mapped as expected by local backend
# Backend expects: http://IP:8081 -> 8080 (API)
#                  ws://IP:5902 -> 5901 (VNC)
#                  http://IP:9223 -> 9222 (CDP)
docker run -d \
  --name manus-remote-sandbox \
  --restart unless-stopped \
  -p 127.0.0.1:8081:8080 \
  -p 127.0.0.1:5902:5901 \
  -p 127.0.0.1:9223:9222 \
  manus-sandbox

echo ">>> Setup Complete!"
echo "Agent is running on ports 8081, 5902, 9223."
echo "Ensure these ports are allowed in your Oracle Cloud Security List (Ingress Rules)."

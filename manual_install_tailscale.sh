#!/bin/bash
# Script para configurar Tailscale e Docker na Oracle Cloud (Ubuntu/Oracle Linux)
set -e

echo ">>> Instalando Docker..."
if command -v docker >/dev/null 2>&1; then
    echo "Docker ja instalado."
else
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER || true
    echo "Docker instalado."
fi

echo ">>> Instalando Tailscale..."
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up

echo ">>> CONFIGURAÇÃO CONCLUÍDA!"
echo "1. Clique no link acima para autorizar."
echo "2. Copie o IP que aparecer no painel do Tailscale (100.x.x.x)."
echo "3. Volte para o AI Manus e informe esse IP."

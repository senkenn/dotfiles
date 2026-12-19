#!/bin/bash
set -euo pipefail

echo "=== Installing Ghostty ==="

sudo mkdir -p /etc/apt/keyrings
wget -qO- https://release.files.ghostty.org/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/ghostty.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/ghostty.gpg] https://release.files.ghostty.org/apt stable main" | sudo tee /etc/apt/sources.list.d/ghostty.list > /dev/null
sudo apt update
sudo apt install -y ghostty

echo "=== Ghostty installation complete ==="

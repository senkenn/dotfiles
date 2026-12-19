#!/bin/bash
set -euo pipefail

echo "=== Installing Docker ==="

if [[ "$OSTYPE" == "darwin"* ]]; then
  brew install --cask docker
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
  # Add Docker's official GPG key:
  sudo apt-get update
  sudo apt-get install -y ca-certificates curl gnupg
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc

  # Add the repository to Apt sources:
  # shellcheck source=/dev/null
  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
    $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" |
    sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt-get update

  # Install Docker
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

  # Use docker command without sudo
  sudo usermod -aG docker "$(whoami)"

  # Enable Docker service
  sudo systemctl enable docker
  sudo systemctl start docker
  newgrp docker
else
  echo "Unsupported OS: $OSTYPE"
  exit 1
fi

echo "=== Docker installation complete ==="

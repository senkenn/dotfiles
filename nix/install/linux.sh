#!/bin/bash
set -euo pipefail

echo "=== Installing Nix and Home Manager ==="

repo=$(realpath "$(dirname "$(realpath "$0")")/../..")

if [ ! -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
  curl --proto '=https' --tlsv1.2 -sSfL https://nixos.org/nix/install | sh -s -- --daemon --yes
fi
if ! grep -q '^experimental-features = nix-command flakes$' /etc/nix/nix.conf; then
  echo "experimental-features = nix-command flakes" | sudo tee -a /etc/nix/nix.conf >/dev/null
  sudo systemctl restart nix-daemon
fi
# shellcheck source=/dev/null
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

sudo apt install -y libnotify-bin

nix run "$repo#home-manager" -- switch --impure --flake "$repo#linux"

echo "=== Home Manager installation complete ==="

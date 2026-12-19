#!/bin/bash
set -euo pipefail

echo "=== Installing Nix and the dotfiles CLI tools ==="

if [ ! -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
  curl --proto '=https' --tlsv1.2 -sSfL https://nixos.org/nix/install | sh -s -- --daemon --yes
fi
if ! grep -q '^experimental-features = nix-command flakes$' /etc/nix/nix.conf; then
  echo "experimental-features = nix-command flakes" | sudo tee -a /etc/nix/nix.conf >/dev/null
  sudo systemctl restart nix-daemon
fi
# shellcheck source=/dev/null
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

if nix profile list --json | grep -qF 'github:senkenn/dotfiles'; then
  nix profile upgrade --refresh --all
else
  nix profile add github:senkenn/dotfiles
fi
sudo apt install -y libnotify-bin

# systemctl link refuses a unit file that is itself a symlink, as every file in a Nix profile is.
mkdir -p "$HOME/.config/systemd/user"
ln -sfn "$HOME/.nix-profile/share/systemd/user/dotfiles-update."{service,timer} "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
systemctl --user enable --now dotfiles-update.timer

echo "=== Nix installation complete ==="

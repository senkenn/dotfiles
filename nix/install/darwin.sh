#!/bin/bash
set -euo pipefail

echo "=== Installing Nix and nix-darwin ==="

repo=$(realpath "$(dirname "$(realpath "$0")")/../..")

if [ ! -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
  curl --proto '=https' --tlsv1.2 -sSfL https://nixos.org/nix/install | sh -s -- --daemon --yes
fi
# shellcheck source=/dev/null
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

# nix-darwin manages these files and aborts when they hold content it does not recognize.
moved=()
for f in /etc/bashrc /etc/zshrc /etc/zprofile /etc/nix/nix.conf; do
  if [ -f "$f" ] && [ ! -L "$f" ]; then
    sudo mv "$f" "$f.before-nix-darwin"
    moved+=("$f")
  fi
done
restore() {
  for f in ${moved[@]+"${moved[@]}"}; do
    sudo mv "$f.before-nix-darwin" "$f"
  done
}
trap restore ERR

# nix refuses to read a git repository that root does not own.
if ! sudo grep -qsF "directory = $repo" /var/root/.gitconfig; then
  printf '[safe]\n\tdirectory = %s\n' "$repo" | sudo tee -a /var/root/.gitconfig >/dev/null
fi

sudo GIT_SSH_COMMAND="/usr/bin/ssh -i $HOME/.ssh/id_ed25519 -o UserKnownHostsFile=$HOME/.ssh/known_hosts" nix --extra-experimental-features "nix-command flakes" \
  run "$repo#darwin-rebuild" -- switch --impure --flake "$repo#mac"
trap - ERR

echo "=== nix-darwin installation complete ==="

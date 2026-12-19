#!/usr/bin/env bash
set -e

dotfiles=$(dirname "$(realpath "$0")")
case "$(uname -s)" in
  Linux) os=linux ;;
  Darwin) os=macos ;;
  *) echo "Unsupported OS: $(uname -s)"; exit 1 ;;
esac
# Home Manager links the config files into this checkout.
if [ "$dotfiles" != "$(realpath "$HOME/senkenn/dotfiles")" ]; then
  echo "Clone this repository into ~/senkenn/dotfiles."
  exit 1
fi

# 1. Nix, which installs every tool in nix/ and links the config files
if [ "$os" = linux ]; then
  sudo apt update && sudo apt install -y curl xz-utils zsh openssh-client zip build-essential
  bash "$dotfiles/nix/install/linux.sh"
  # shellcheck source=/dev/null
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
else
  bash "$dotfiles/nix/install/darwin.sh"
  export PATH="/run/current-system/sw/bin:$PATH"
fi

# 2. What Nix does not install, and OS settings
for script in "$dotfiles/install-scripts/common"/*.sh "$dotfiles/install-scripts/$os"/*.sh; do
  bash "$script" || { echo "$script failed."; exit 1; }
done

echo "dotfiles installer: Done!"
zsh

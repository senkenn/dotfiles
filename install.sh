#!/usr/bin/env bash
set -e

dotfiles=$(dirname "$(realpath "$0")")
case "$(uname -s)" in
  Linux) os=linux ;;
  Darwin) os=macos ;;
  *) echo "Unsupported OS: $(uname -s)"; exit 1 ;;
esac

# 1. Nix, which installs every tool in nix/
if [ "$os" = linux ]; then
  sudo apt update && sudo apt install -y curl xz-utils zsh openssh-client zip build-essential
  bash "$dotfiles/nix/install/linux.sh"
  # shellcheck source=/dev/null
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
else
  bash "$dotfiles/nix/install/darwin.sh"
  export PATH="/run/current-system/sw/bin:$PATH"
fi

# 2. Config files: config/ into ~/.config, and zsh's startup files into ~
mkdir -p "$HOME/.config"
for config in "$dotfiles/config/common"/* "$dotfiles/config/$os"/*; do
  target="$HOME/.config/$(basename "$config")"
  [ -e "$target" ] || ln -s "$config" "$target"
done
for file in .zshenv .zprofile .zpreztorc .zlogin .zlogout; do
  [ -e "$HOME/$file" ] || ln -s "$HOME/.config/zsh/$file" "$HOME/$file"
done
line="source $HOME/.config/zsh/.zshrc"
grep -qxF "$line" "$HOME/.zshrc" 2>/dev/null || echo "$line" >>"$HOME/.zshrc"
gitconfig="$dotfiles/config/common/git/dotfiles.gitconfig"
git config --global --get-all include.path | grep -qxF "$gitconfig" || git config --global --add include.path "$gitconfig"

# 3. What Nix does not install, and OS settings
for script in "$dotfiles/install-scripts/common"/*.sh "$dotfiles/install-scripts/$os"/*.sh; do
  bash "$script" || { echo "$script failed."; exit 1; }
done

echo "dotfiles installer: Done!"
zsh

#!/usr/bin/env bash
set -euo pipefail

if [ "${CI:-}" != true ]; then
  echo "Runs only on a CI runner: it replaces the system configuration of this Mac." >&2
  exit 1
fi
cd "$(dirname "$(realpath "$0")")/.."
mkdir -p "$HOME/.local/state/dotfiles"
echo "$PWD" >"$HOME/.local/state/dotfiles/path"

bash nix/install/darwin.sh
bash nix/install/darwin.sh

# An empty HOME keeps the runner's own shell files out, leaving what nix-darwin puts in /etc.
for c in adb bt-handoff claude fzf gcloud git-lfs nvim op psql rg rustup terraform trash-put uv; do
  path=$(HOME=$(mktemp -d) zsh -lc "command -v $c" || true)
  [ "$path" = "/run/current-system/sw/bin/$c" ] || {
    echo "$c resolves to $path" >&2
    exit 1
  }
done

gh=$(HOME=$(mktemp -d) zsh -lc "command -v gh")
test "$gh" = "/etc/profiles/per-user/$USER/bin/gh"
for e in actions-lock markdown-preview poi stack; do
  "$gh" "$e" --help >/dev/null
done

for app in Clipy Ghostty Honyo Neru "Scroll Reverser"; do
  test -d "/Applications/Nix Apps/$app.app"
done
codesign --verify --deep --strict "/Library/Input Methods/azooKeyMac.app"
sudo launchctl print system/org.nixos.dotfiles-update >/dev/null
for agent in Clipy Honyo ScrollReverser neru; do
  launchctl print "gui/$(id -u)/org.nixos.$agent" >/dev/null
done
test "$(readlink -f "$HOME/.config/zsh")" = "$PWD/config/common/zsh"
test "$(readlink -f "$HOME/.config/neru")" = "$PWD/config/macos/neru"
test "$(readlink -f "$HOME/.zshenv")" = "$PWD/config/common/zsh/.zshenv"
test ! -e "$HOME/.config/xremap"
grep -qF /.config/zsh/.zshrc "$HOME/.zshrc"
test "$(git config --global --get-all include.path)" = "$PWD/config/common/git/dotfiles.gitconfig"
echo "=== macOS install: OK ==="

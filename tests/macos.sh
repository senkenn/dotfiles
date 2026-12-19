#!/usr/bin/env bash
set -euo pipefail

if [ "${CI:-}" != true ]; then
  echo "Runs only on a CI runner: it replaces the system configuration of this Mac." >&2
  exit 1
fi
cd "$(dirname "$(realpath "$0")")/.."

bash install-scripts/macos/nix-darwin.sh
bash install-scripts/macos/nix-darwin.sh

# An empty HOME keeps the runner's own shell files out, leaving what nix-darwin puts in /etc.
for c in adb claude fzf gcloud gh nvim op psql rg rustup terraform trash-put uv; do
  path=$(HOME=$(mktemp -d) zsh -lc "command -v $c" || true)
  [ "$path" = "/run/current-system/sw/bin/$c" ] || {
    echo "$c resolves to $path" >&2
    exit 1
  }
done

for app in Clipy Ghostty Honyo Neru "Scroll Reverser"; do
  test -d "/Applications/Nix Apps/$app.app"
done
sudo launchctl print system/org.nixos.dotfiles-update >/dev/null
for agent in Clipy Honyo ScrollReverser display-idle-off neru; do
  launchctl print "gui/$(id -u)/org.nixos.$agent" >/dev/null
done
echo "=== macOS install: OK ==="

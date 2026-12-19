#!/usr/bin/env bash
set -euo pipefail

state="$HOME/.local/state/dotfiles-update.rev"

notify() {
  notify-send "dotfiles update" "$1"
}
trap 'notify "Failed. See: journalctl --user -u dotfiles-update"' ERR

# Offline (for example just after boot) is not a failure; the next hourly run retries.
if ! getent hosts github.com >/dev/null; then
  exit 0
fi

rev=$(git ls-remote https://github.com/senkenn/dotfiles.git main | cut -f1)
if [ "$rev" = "$(cat "$state" 2>/dev/null)" ]; then
  exit 0
fi

nix=/nix/var/nix/profiles/default/bin/nix
"$nix" profile upgrade --refresh --all
"$nix" profile wipe-history --older-than 60d
"$nix" store gc
mkdir -p "$(dirname "$state")"
echo "$rev" >"$state"
notify "Updated."

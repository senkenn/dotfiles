#!/usr/bin/env bash
set -Eeuo pipefail

state_dir="$HOME/.local/state"
state="$state_dir/dotfiles-update.rev"
failed_state="$state_dir/dotfiles-update.failed-rev"
mkdir -p "$state_dir"

notify() {
  notify-send "dotfiles update" "$1"
}
# Retry every hour, but notify once per revision.
on_error() {
  local key="${rev:-lookup}"
  if [ "$key" != "$(cat "$failed_state" 2>/dev/null)" ]; then
    echo "$key" >"$failed_state"
    notify "Failed. See: journalctl --user -u dotfiles-update"
  fi
}
trap on_error ERR

# Offline (for example just after boot) is not a failure; the next hourly run retries.
if ! getent hosts github.com >/dev/null; then
  exit 0
fi

rev=$(git ls-remote https://github.com/senkenn/dotfiles.git main | cut -f1)
if [ "$rev" = "$(cat "$state" 2>/dev/null)" ]; then
  rm -f "$failed_state"
  exit 0
fi

# home-manager runs nix from PATH, which a systemd user service does not have.
PATH="/nix/var/nix/profiles/default/bin:$PATH"
home-manager switch --impure --flake "github:senkenn/dotfiles/$rev#linux"
home-manager expire-generations "-60 days"
nix profile wipe-history --older-than 60d
nix store gc
echo "$rev" >"$state"
rm -f "$failed_state"
notify "Updated."

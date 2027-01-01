#!/usr/bin/env bash
set -Eeuo pipefail

log=/var/log/dotfiles-update.log
state=/var/db/dotfiles-update.rev
failed_state=/var/db/dotfiles-update.failed-rev

exec >>"$log" 2>&1

notify() {
  timeout 30 launchctl asuser "$(id -u "$DOTFILES_USER")" sudo -u "$DOTFILES_USER" \
    terminal-notifier -title "dotfiles update" -message "$1" -open "file://$log" ||
    echo "Could not show the notification: $1"
}
# Retry every hour, but notify once per revision.
on_error() {
  local key="${rev:-lookup}"
  if [ "$key" != "$(cat "$failed_state" 2>/dev/null)" ]; then
    echo "$key" >"$failed_state"
    if tail -n 20 "$log" | grep -q 'permission denied when trying to update apps'; then
      notify "Failed. Grant $DOTFILES_LAUNCHER Full Disk Access in Privacy & Security."
    else
      notify "Failed. Click to open the log."
    fi
  fi
}
trap on_error ERR

trimmed=$(tail -n 1000 "$log")
echo "$trimmed" >"$log"

# Apps without a Developer ID lose their privacy permissions when their binary changes.
adhoc_apps() {
  for app in "/Applications/Nix Apps"/*.app; do
    info=$(codesign -dvvv "$app" 2>&1)
    if grep -q Signature=adhoc <<<"$info"; then
      echo "$(basename "$app" .app) $(grep ^CDHash= <<<"$info")"
    fi
  done
}

app_versions() {
  home_packages=$(nix-store --query --references "$(readlink -f "/etc/profiles/per-user/$DOTFILES_USER")")
  nix-store --query --references /run/current-system "$(readlink -f /run/current-system/sw)" "$home_packages" |
    cut -d- -f2- | sed -E 's/-(bin|info|man|terminfo)$//' | grep -v ^darwin- | sort -u
}

# Offline (for example just after wake) is not a failure; the next hourly run retries.
if ! /usr/sbin/scutil -r github.com | grep -q ^Reachable; then
  exit 0
fi

rev=$(nix flake metadata --refresh --json github:senkenn/dotfiles | jq -r .revision)
if [ "$rev" = "$(cat "$state" 2>/dev/null)" ]; then
  rm -f "$failed_state"
  exit 0
fi
echo "--- $(date) $rev"
before=$(adhoc_apps)
versions_before=$(app_versions)
SUDO_USER="$DOTFILES_USER" darwin-rebuild switch --impure --flake "github:senkenn/dotfiles/$rev#mac"
echo "$rev" >"$state"
rm -f "$failed_state"
updated=$(comm -13 <(echo "$versions_before") <(app_versions))
count=$(grep -c . <<<"$updated" || true)
echo "$count updated"
echo "$updated"
regrant=$(comm -13 <(echo "$before") <(adhoc_apps) | cut -d' ' -f1 | paste -s -d, -)
if [ -n "$regrant" ]; then
  notify "$count updated. Grant $regrant its permissions again in Privacy & Security."
else
  notify "$count updated. Click to open the log."
fi

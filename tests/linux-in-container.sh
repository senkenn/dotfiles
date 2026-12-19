#!/usr/bin/env bash
set -euo pipefail

rm -rf "$HOME/dotfiles"
cp -r /workspace "$HOME/dotfiles"
mkdir -p "$HOME/.config"
ln -sfn "$HOME/dotfiles/config/linux/dotfiles-update" "$HOME/.config/dotfiles-update"
# Install this checkout instead of GitHub main.
sed -i "s|github:senkenn/dotfiles|path:$HOME/dotfiles|" "$HOME/dotfiles/install-scripts/linux/nix.sh"

bash "$HOME/dotfiles/install-scripts/linux/nix.sh"
bash "$HOME/dotfiles/install-scripts/linux/nix.sh"

# shellcheck source=/dev/null
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
for c in claude gcloud gh ghostty node nvim pnpm rg terraform; do
  command -v "$c"
done
systemctl --user is-enabled dotfiles-update.timer

# The container has no notification server: record what would be shown.
mkdir -p "$HOME/stub"
printf '#!/bin/sh\necho "$2" >>"$HOME/notifications"\n' >"$HOME/stub/notify-send"
chmod +x "$HOME/stub/notify-send"
systemctl --user set-environment PATH="$HOME/stub:/usr/local/bin:/usr/bin:/bin"

systemctl --user start dotfiles-update.service
main=$(git ls-remote https://github.com/senkenn/dotfiles.git main | cut -f1)
test "$(cat "$HOME/.local/state/dotfiles-update.rev")" = "$main"
grep -qx "Updated." "$HOME/notifications"
echo "=== Linux install and update: OK ==="

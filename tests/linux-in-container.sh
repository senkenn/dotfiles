#!/usr/bin/env bash
set -euo pipefail

rm -rf "$HOME/dotfiles"
cp -r /workspace "$HOME/dotfiles"
rm -rf "$HOME/dotfiles/.nix-cache"
mkdir -p "$HOME/.config"
ln -sfn "$HOME/dotfiles/config/linux/dotfiles-update" "$HOME/.config/dotfiles-update"
# Install this checkout instead of GitHub main.
sed -i "s|github:senkenn/dotfiles|path:$HOME/dotfiles|" "$HOME/dotfiles/install-scripts/linux/nix.sh"

NIX_EXTRA_CONF="extra-substituters = file:///workspace/.nix-cache?trusted=1" \
  bash "$HOME/dotfiles/install-scripts/linux/nix.sh"
bash "$HOME/dotfiles/install-scripts/linux/nix.sh"

# shellcheck source=/dev/null
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
for c in claude fzf gcloud gh ghostty node nvim pnpm rg terraform uv; do
  command -v "$c"
done
systemctl --user is-enabled dotfiles-update.timer

# The container has no notification server: record what would be shown.
mkdir -p "$HOME/stub"
cat >"$HOME/stub/notify-send" <<'EOF'
#!/bin/sh
echo "$2" >>"$HOME/notifications"
EOF
chmod +x "$HOME/stub/notify-send"
systemctl --user set-environment PATH="$HOME/stub:/usr/local/bin:/usr/bin:/bin"

sed -i 's|\[ pkgs.ghostty \]|[ pkgs.ghostty pkgs.hello ]|' "$HOME/dotfiles/flake.nix"
grep -q pkgs.hello "$HOME/dotfiles/flake.nix"
systemctl --user start dotfiles-update.service
test -x "$HOME/.nix-profile/bin/hello"
grep -qx "Updated." "$HOME/notifications"
sudo /nix/var/nix/profiles/default/bin/nix copy --to "file:///workspace/.nix-cache?compression=zstd" \
  "$(dirname "$(dirname "$(readlink -f "$HOME/.nix-profile/bin/terraform")")")"
echo "=== Linux install and update: OK ==="

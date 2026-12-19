#!/usr/bin/env bash
set -euo pipefail

rm -rf "$HOME/dotfiles"
cp -r /workspace "$HOME/dotfiles"
rm -rf "$HOME/dotfiles/.nix-cache"
# Install this checkout instead of GitHub main.
sed -i "s|github:senkenn/dotfiles|path:$HOME/dotfiles|" "$HOME/dotfiles/nix/install/linux.sh"

NIX_EXTRA_CONF="extra-substituters = file:///workspace/.nix-cache?trusted=1" \
  bash "$HOME/dotfiles/nix/install/linux.sh"
bash "$HOME/dotfiles/nix/install/linux.sh"

# shellcheck source=/dev/null
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
for c in claude fzf gcloud gh ghostty node nvim pnpm rg rustup terraform uv xremap; do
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

sed -i 's|^  ghostty$|  ghostty\n  hello|' "$HOME/dotfiles/nix/linux-packages.nix"
grep -q hello "$HOME/dotfiles/nix/linux-packages.nix"
systemctl --user start dotfiles-update.service
test -x "$HOME/.nix-profile/bin/hello"
grep -qx "Updated." "$HOME/notifications"
sudo /nix/var/nix/profiles/default/bin/nix copy --to "file:///workspace/.nix-cache?compression=zstd" \
  "$(dirname "$(dirname "$(readlink -f "$HOME/.nix-profile/bin/terraform")")")" \
  "$(dirname "$(dirname "$(readlink -f "$HOME/.nix-profile/bin/xremap")")")"
echo "=== Linux install and update: OK ==="

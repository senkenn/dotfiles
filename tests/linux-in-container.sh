#!/usr/bin/env bash
set -euo pipefail

repo="$HOME/dotfiles"
rm -rf "$repo"
cp -r /workspace "$repo"
mkdir -p "$HOME/.local/state/dotfiles"
echo "$repo" >"$HOME/.local/state/dotfiles/path"
rm -rf "$repo/.git" "$repo/.nix-cache"
sed -i "s|github:senkenn/dotfiles/\$rev|path:$repo|" "$repo/nix/dotfiles-update/linux.sh"

NIX_EXTRA_CONF="extra-substituters = file:///workspace/.nix-cache?trusted=1" \
  bash "$repo/nix/install/linux.sh"
bash "$repo/nix/install/linux.sh"

# shellcheck source=/dev/null
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
for c in claude fzf gcloud gh git-lfs ghostty home-manager node nvim pnpm rg rustup terraform uv xremap; do
  command -v "$c"
done
for e in actions-lock markdown-preview poi stack; do
  gh "$e" --help >/dev/null
done
systemctl --user is-enabled dotfiles-update.timer

test "$(readlink -f "$HOME/.config/zsh")" = "$repo/config/common/zsh"
test "$(readlink -f "$HOME/.config/xremap")" = "$repo/config/linux/xremap"
test "$(readlink -f "$HOME/.zshenv")" = "$repo/config/common/zsh/.zshenv"
test ! -e "$HOME/.config/karabiner"
grep -qF /.config/zsh/.zshrc "$HOME/.zshrc"
test "$(git -C "$HOME" config --global --get-all include.path)" = "$repo/config/common/git/dotfiles.gitconfig"

# The container has no notification server: record what would be shown.
mkdir -p "$HOME/stub"
cat >"$HOME/stub/notify-send" <<'EOF'
#!/bin/sh
echo "$2" >>"$HOME/notifications"
EOF
chmod +x "$HOME/stub/notify-send"
systemctl --user set-environment PATH="$HOME/stub:/usr/local/bin:/usr/bin:/bin"

sed -i 's|^  ghostty$|  ghostty\n  hello|' "$repo/nix/linux-packages.nix"
grep -q hello "$repo/nix/linux-packages.nix"
systemctl --user start dotfiles-update.service
test -x "$HOME/.nix-profile/bin/hello"
grep -qx "Updated." "$HOME/notifications"
sudo /nix/var/nix/profiles/default/bin/nix copy --to "file:///workspace/.nix-cache?compression=zstd" \
  "$(dirname "$(dirname "$(readlink -f "$HOME/.nix-profile/bin/terraform")")")" \
  "$(dirname "$(dirname "$(readlink -f "$HOME/.nix-profile/bin/xremap")")")"
echo "=== Linux install and update: OK ==="

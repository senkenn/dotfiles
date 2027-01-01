#!/bin/bash
set -euo pipefail

repo=$1
ssh_key="$HOME/.ssh/id_ed25519"
data="$HOME/.local/share/senkenn-ime"
model_key="$data/model-key.txt"

if [ -f "$ssh_key" ] && [ -e "$data/models/current.gguf" ]; then
  exit 0
fi

mkdir -p "$data" "$HOME/.ssh" "$HOME/.config/gh"
chmod 700 "$HOME/.ssh"
until age-keygen -y "$model_key" >/dev/null 2>&1; do
  read -rsp "Paste the SenkennIME model key (AGE-SECRET-KEY-...): " line
  echo
  (umask 077 && printf '%s\n' "$line" >"$model_key")
done

if ! gh auth status --hostname github.com >/dev/null 2>&1; then
  login=$(mktemp -d)
  GH_CONFIG_DIR=$login gh auth login --hostname github.com --git-protocol ssh --skip-ssh-key --web --scopes admin:public_key
  mv "$login/hosts.yml" "$HOME/.config/gh/hosts.yml"
fi
echo "No more questions. The rest runs by itself."

if [ ! -f "$ssh_key" ]; then
  new=$(mktemp -d)
  ssh-keygen -q -t ed25519 -N "" -f "$new/id_ed25519"
  gh ssh-key add "$new/id_ed25519.pub" --title "$(hostname -s)"
  mv "$new/id_ed25519.pub" "$new/id_ed25519" "$HOME/.ssh/"
fi
if ! ssh-keygen -F github.com >/dev/null 2>&1; then
  gh api meta --jq '.ssh_keys[] | "github.com " + .' >>"$HOME/.ssh/known_hosts"
fi

source=$(nix --extra-experimental-features "nix-command flakes" eval --impure --raw \
  --expr "(builtins.getFlake \"git+file://$repo\").inputs.senkenn-ime.outPath")
bash "$source/scripts/model.sh" pull

#!/usr/bin/env bash
set -e

sudo chsh -s "$(command -v zsh)" "$(whoami)"
echo "$(whoami) ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/"$(whoami)" >/dev/null

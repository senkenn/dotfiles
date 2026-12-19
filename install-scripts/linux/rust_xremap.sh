#!/bin/bash

repo=$(realpath "$(dirname "$(realpath "$0")")/../..")

# install xremap
zsh -c "cargo install xremap --features gnome"

# start xremap automatically on boot
sudo cp "$repo/config/linux/xremap/xremap.service" /etc/systemd/system/
sudo systemctl enable xremap.service

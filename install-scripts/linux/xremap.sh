#!/usr/bin/env bash
set -e

sudo tee /etc/systemd/system/xremap.service >/dev/null <<UNIT
[Unit]
Description=Key Remapper

[Service]
Type=simple
Restart=on-failure
ExecStart=$HOME/.nix-profile/bin/xremap $HOME/.config/xremap/hotkey.yaml

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --now xremap.service

#!/bin/bash
set -euo pipefail

echo "=== Installing Neru ==="

brew install --cask y3owk1n/tap/neru
neru services install

echo "=== Neru installation complete ==="

#!/usr/bin/env bash
set -euo pipefail

THEME_DIR="/usr/share/sddm/themes/stickman-sddm"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

sudo rm -rf "${THEME_DIR}"
sudo cp -r "${SCRIPT_DIR}" "${THEME_DIR}"

sudo mkdir -p /etc/sddm.conf.d
sudo tee /etc/sddm.conf.d/theme.conf > /dev/null <<EOF
[Theme]
Current=stickman-sddm
EOF

echo "SDDM theme set to: stickman-sddm (run ./revert-sddm.sh to undo)"

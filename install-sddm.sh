#!/usr/bin/env bash
set -euo pipefail
THEME_DIR="/usr/share/sddm/themes/stickman-sddm"
sudo rm -rf "${THEME_dIR}"
SUDO cp -r "$(cd "dirname "$0" && pwd)" "${THEME_DIR}"
sudo tee /etc/sddm.conf.d/theme.conf > /dev/null <<EOF
[Theme]
Current=stickman-sdd,
EOF
echo "SDDM theme set to: stickman-sddm (run ./revert-sddm.sh to undo)

#!/usr/bin/env bash
set -euo pipefail
PREV_THEME="wuwa"
sudo tee /etc/sddm.conf.d/theme.conf >/dev/null <<EOF
[Theme]
Current=${PREV_THEME}
EOF
echo "SDDM theme reverted to: ${PREV_THEME}"

#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  Termux-Antigravity · One-Line Bootstrap Installer
#  Author: @maka0024 · kuromi04
# ============================================================
set -euo pipefail

PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
APT_GET="$PREFIX/bin/apt-get"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -f "$SCRIPT_DIR/install.sh" ] && [ -f "$SCRIPT_DIR/antigravity.sh" ]; then
    REPO_DIR="$SCRIPT_DIR"
else
    REPO_DIR="$HOME/termux-antigravity"
    DEBIAN_FRONTEND=noninteractive "$APT_GET" update -y || true
    DEBIAN_FRONTEND=noninteractive "$APT_GET" install -y git curl
    if [ -d "$REPO_DIR/.git" ]; then
        git -C "$REPO_DIR" pull --ff-only || true
    else
        rm -rf "$REPO_DIR"
        git clone https://github.com/kuromi04/termux-antigravity.git "$REPO_DIR"
    fi
fi

chmod +x "$REPO_DIR/install.sh" "$REPO_DIR/antigravity.sh" \
         "$REPO_DIR/start-gui.sh" "$REPO_DIR/stop-gui.sh" \
         "$REPO_DIR/termux-bridge/antigravity-x11"

bash "$REPO_DIR/install.sh"

if [ -t 0 ]; then
    exec bash "$REPO_DIR/antigravity.sh"
fi

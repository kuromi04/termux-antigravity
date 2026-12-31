#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  Termux-Antigravity · Native X11 & XFCE Desktop Launcher
#  Author: @maka0024 · kuromi04
# ============================================================
set -euo pipefail

PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -x "$SCRIPT_DIR/termux-bridge/antigravity-x11" ]; then
    exec "$SCRIPT_DIR/termux-bridge/antigravity-x11" "$@"
elif [ -x "$PREFIX/bin/antigravity-x11" ]; then
    exec "$PREFIX/bin/antigravity-x11" "$@"
else
    echo "Error: antigravity-x11 bridge not found. Run ./install.sh first." >&2
    exit 1
fi

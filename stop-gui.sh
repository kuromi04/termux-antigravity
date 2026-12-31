#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  Termux-Antigravity · Clean Session Shutdown
#  Author: @maka0024 · kuromi04
#  Note: Preserves an active XFCE 'desktop' session if running!
# ============================================================
set -euo pipefail

PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
AGY_REAL="$HOME/.local/share/antigravity/antigravity.real"
CONFIG_FILE="$HOME/.antigravity_config"
TMP_ROOT="${TMPDIR:-$PREFIX/tmp}"

LANG_ES=true
if [ -f "$CONFIG_FILE" ]; then
    # shellcheck disable=SC1090
    source "$CONFIG_FILE"
elif [[ "${LANG:-}" =~ ^es ]]; then
    LANG_ES=true
else
    LANG_ES=false
fi

C_WARN='\033[38;2;251;191;36m'
C_SUCCESS='\033[38;2;52;211;153m'
C_INFO='\033[38;2;56;189;248m'
C_NC='\033[0m'

pkill -f "$AGY_REAL" 2>/dev/null || true
pkill -f "language_server_linux_arm" 2>/dev/null || true

if pgrep -f "xfce4-session" >/dev/null 2>&1; then
    if [ "$LANG_ES" = true ]; then
        echo -e "  ${C_INFO}ℹ️  Antigravity detenido (tu sesión XFCE 'desktop' se mantuvo activa).${C_NC}"
    else
        echo -e "  ${C_INFO}ℹ️  Antigravity stopped (your active XFCE 'desktop' session was preserved).${C_NC}"
    fi
else
    if [ "$LANG_ES" = true ]; then
        echo -e "  ${C_WARN}🧹 Deteniendo Antigravity IDE y servicios gráficos independientes...${C_NC}"
    else
        echo -e "  ${C_WARN}🧹 Stopping Antigravity IDE and standalone graphics services...${C_NC}"
    fi
    pkill -f "virgl_test_server_android" 2>/dev/null || true
    pkill -x "xfwm4" 2>/dev/null || true
    pkill -x "fluxbox" 2>/dev/null || true
    pkill -x "openbox" 2>/dev/null || true
    pkill -x "termux-x11" 2>/dev/null || true
    pkill -x "pulseaudio" 2>/dev/null || true
    rm -f "$TMP_ROOT/.virgl_test" 2>/dev/null || true
    if command -v termux-wake-unlock >/dev/null 2>&1; then
        termux-wake-unlock 2>/dev/null || true
    fi
fi

sleep 1
if [ "$LANG_ES" = true ]; then
    echo -e "  ${C_SUCCESS}✨ Limpieza completada.${C_NC}"
else
    echo -e "  ${C_SUCCESS}✨ Cleanup completed.${C_NC}"
fi

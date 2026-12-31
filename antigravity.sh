#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  Termux-Antigravity · Interactive Control Center
#  Author: @maka0024 · kuromi04
#  Native ARM64 glibc runtime for Termux + Termux:X11
# ============================================================
set -euo pipefail

PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGY_DIR="$HOME/.local/share/antigravity"
AGY_REAL="$AGY_DIR/antigravity.real"
AGY_BIN="$PREFIX/bin/antigravity"
CONFIG_FILE="$HOME/.antigravity_config"
LOG_FILE="$HOME/.antigravity_gui.log"
TMP_ROOT="${TMPDIR:-$PREFIX/tmp}"

# ── Configuration ───────────────────────────────────────────
LANG_ES=true
GPU_ACCEL=false
if [ -f "$CONFIG_FILE" ]; then
    # shellcheck disable=SC1090
    source "$CONFIG_FILE"
else
    if [[ "${LANG:-}" =~ ^es ]]; then
        LANG_ES=true
    else
        LANG_ES=false
    fi
fi

save_config() {
    cat > "$CONFIG_FILE" <<EOF
LANG_ES=$LANG_ES
GPU_ACCEL=$GPU_ACCEL
EOF
}

if [ ! -f "$CONFIG_FILE" ]; then
    save_config
fi

# ── Palette ─────────────────────────────────────────────────
C_ACCENT='\033[38;2;168;85;247m'
C_CYAN='\033[38;2;56;189;248m'
C_GREEN='\033[38;2;52;211;153m'
C_AMBER='\033[38;2;251;191;36m'
C_RED='\033[38;2;239;68;68m'
C_BORDER='\033[38;2;99;102;241m'
C_MUTED='\033[38;2;148;163;184m'
C_WHITE='\033[1;97m'
C_BOLD='\033[1m'
C_NC='\033[0m'

# ── Runtime Inspection Helpers ──────────────────────────────
is_installed() {
    [ -x "$AGY_BIN" ] && [ -x "$AGY_REAL" ]
}

get_ide_version() {
    if [ -f "$AGY_DIR/resources/app/product.json" ]; then
        awk -F'"' '/"ideVersion"/{print $4; exit}' "$AGY_DIR/resources/app/product.json" 2>/dev/null || echo "unknown"
    else
        echo "-"
    fi
}

detect_x11_display() {
    local sock d
    for d in 0 1 2; do
        sock="$TMP_ROOT/.X11-unix/X${d}"
        if [ -S "$sock" ]; then
            if command -v xprop >/dev/null 2>&1; then
                if DISPLAY=":${d}" xprop -root >/dev/null 2>&1; then
                    echo ":${d}"
                    return 0
                fi
            else
                echo ":${d}"
                return 0
            fi
        fi
    done
    return 1
}

is_xfce_desktop_running() {
    pgrep -f "xfce4-session" >/dev/null 2>&1
}

is_ide_running() {
    pgrep -f "$AGY_REAL" >/dev/null 2>&1
}

is_pulse_running() {
    pgrep -x "pulseaudio" >/dev/null 2>&1
}

is_wm_running() {
    pgrep -x "xfwm4" >/dev/null 2>&1 || pgrep -x "fluxbox" >/dev/null 2>&1 || pgrep -x "openbox" >/dev/null 2>&1
}

pause_prompt() {
    echo ""
    if [ "$LANG_ES" = true ]; then
        read -r -p "  ⏎ Presiona Enter para volver al menú..." _ || true
    else
        read -r -p "  ⏎ Press Enter to return to the menu..." _ || true
    fi
}

print_header() {
    clear 2>/dev/null || true
    local ver xdisp
    ver="$(get_ide_version)"
    xdisp="$(detect_x11_display || true)"

    local st_install st_ide st_x11 st_audio st_render
    if is_installed; then
        if [ "$LANG_ES" = true ]; then
            st_install="${C_GREEN}● Instalado (v${ver})${C_NC}"
        else
            st_install="${C_GREEN}● Installed (v${ver})${C_NC}"
        fi
    else
        if [ "$LANG_ES" = true ]; then
            st_install="${C_RED}○ No instalado${C_NC}"
        else
            st_install="${C_RED}○ Not installed${C_NC}"
        fi
    fi

    if is_ide_running; then
        if [ "$LANG_ES" = true ]; then
            st_ide="${C_GREEN}● Activo${C_NC}"
        else
            st_ide="${C_GREEN}● Running${C_NC}"
        fi
    else
        if [ "$LANG_ES" = true ]; then
            st_ide="${C_MUTED}○ Detenido${C_NC}"
        else
            st_ide="${C_MUTED}○ Stopped${C_NC}"
        fi
    fi

    if [ -n "$xdisp" ]; then
        if is_xfce_desktop_running; then
            st_x11="${C_GREEN}● ${xdisp} (XFCE)${C_NC}"
        else
            st_x11="${C_GREEN}● ${xdisp}${C_NC}"
        fi
    else
        st_x11="${C_MUTED}○ Off${C_NC}"
    fi

    if is_pulse_running; then
        st_audio="${C_GREEN}● On${C_NC}"
    else
        st_audio="${C_MUTED}○ Off${C_NC}"
    fi

    if [ "$GPU_ACCEL" = true ]; then
        st_render="${C_AMBER}VirGL GPU${C_NC}"
    else
        st_render="${C_CYAN}SwiftShader${C_NC}"
    fi

    echo -e "${C_ACCENT}${C_BOLD}"
    echo -e "   █████╗ ███╗   ██╗████████╗██╗ ██████╗ ██████╗  █████╗ ██╗   ██╗"
    echo -e "  ██╔══██╗████╗  ██║╚══██╔══╝██║██╔════╝ ██╔══██╗██╔══██╗██║   ██║"
    echo -e "  ███████║██╔██╗ ██║   ██║   ██║██║  ███╗██████╔╝███████║██║   ██║"
    echo -e "  ██╔══██║██║╚██╗██║   ██║   ██║██║   ██║██╔══██╗██╔══██║╚██╗ ██╔╝"
    echo -e "  ██║  ██║██║ ╚████║   ██║   ██║╚██████╔╝██║  ██║██║  ██║ ╚████╔╝ "
    echo -e "  ╚═╝  ╚═╝╚═╝  ╚═══╝   ╚═╝   ╚═╝ ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝  ╚═══╝  ${C_NC}"
    if [ "$LANG_ES" = true ]; then
        echo -e "    ${C_MUTED}Google Antigravity IDE · Ejecución Nativa ARM64 glibc + Termux:X11${C_NC}"
    else
        echo -e "    ${C_MUTED}Google Antigravity IDE · Native ARM64 glibc Runtime + Termux:X11${C_NC}"
    fi
    echo ""
    echo -e "  ${C_BORDER}╭─────────────────────────── Estado / Status ───────────────────────────╮${C_NC}"
    printf "  ${C_BORDER}│${C_NC}  IDE: %b   │  App: %b\n" "$st_install" "$st_ide"
    printf "  ${C_BORDER}│${C_NC}  X11: %b        │  Audio: %b   │  Render: %b\n" "$st_x11" "$st_audio" "$st_render"
    echo -e "  ${C_BORDER}╰───────────────────────────────────────────────────────────────────────╯${C_NC}"
    echo ""
}

show_menu() {
    print_header
    echo -e "  ${C_BORDER}╭───────────────────────────────────────────────────────────────────────╮${C_NC}"
    if [ "$LANG_ES" = true ]; then
        echo -e "  ${C_BORDER}│${C_NC}  ${C_GREEN}1)${C_NC} ${C_WHITE}🚀 Iniciar Antigravity IDE (X11)${C_NC}                                ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_CYAN}2)${C_NC} ${C_WHITE}📂 Abrir carpeta / proyecto en Antigravity${C_NC}                      ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_CYAN}3)${C_NC} ${C_WHITE}🔄 Instalar / Actualizar Antigravity${C_NC}                            ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_CYAN}4)${C_NC} ${C_WHITE}🧹 Detener sesión gráfica y limpiar servicios${C_NC}                   ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_CYAN}5)${C_NC} ${C_WHITE}🩺 Diagnóstico del sistema y reparación rápida${C_NC}                  ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_CYAN}6)${C_NC} ${C_WHITE}📜 Ver registro de ejecución (~/.antigravity_gui.log)${C_NC}           ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_AMBER}7)${C_NC} ${C_WHITE}⚡ Cambiar motor gráfico (SwiftShader / VirGL GPU)${C_NC}              ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_AMBER}8)${C_NC} ${C_WHITE}🌐 Cambiar idioma / Switch to English${C_NC}                           ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_RED}9)${C_NC} ${C_WHITE}🗑️  Desinstalar Antigravity${C_NC}                                     ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_RED}0)${C_NC} ${C_WHITE}❌ Salir${C_NC}                                                        ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}╰───────────────────────────────────────────────────────────────────────╯${C_NC}"
        echo -n -e "  ${C_GREEN}➜  Selecciona una opción [0-9]: ${C_NC}"
    else
        echo -e "  ${C_BORDER}│${C_NC}  ${C_GREEN}1)${C_NC} ${C_WHITE}🚀 Start Antigravity IDE (X11)${C_NC}                                  ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_CYAN}2)${C_NC} ${C_WHITE}📂 Open folder / project in Antigravity${C_NC}                         ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_CYAN}3)${C_NC} ${C_WHITE}🔄 Install / Update Antigravity${C_NC}                                 ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_CYAN}4)${C_NC} ${C_WHITE}🧹 Stop GUI session & clean services${C_NC}                            ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_CYAN}5)${C_NC} ${C_WHITE}🩺 System diagnostics & quick repair${C_NC}                            ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_CYAN}6)${C_NC} ${C_WHITE}📜 View runtime logs (~/.antigravity_gui.log)${C_NC}                   ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_AMBER}7)${C_NC} ${C_WHITE}⚡ Toggle graphics backend (SwiftShader / VirGL GPU)${C_NC}            ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_AMBER}8)${C_NC} ${C_WHITE}🌐 Toggle language / Cambiar a Español${C_NC}                          ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_RED}9)${C_NC} ${C_WHITE}🗑️  Uninstall Antigravity${C_NC}                                       ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}│${C_NC}  ${C_RED}0)${C_NC} ${C_WHITE}❌ Exit${C_NC}                                                         ${C_BORDER}│${C_NC}"
        echo -e "  ${C_BORDER}╰───────────────────────────────────────────────────────────────────────╯${C_NC}"
        echo -n -e "  ${C_GREEN}➜  Select an option [0-9]: ${C_NC}"
    fi
}

# ── Menu Actions ────────────────────────────────────────────
action_start() {
    local target_path="${1:-}"
    echo ""
    if ! is_installed; then
        if [ "$LANG_ES" = true ]; then
            echo -e "  ${C_AMBER}⚠️  Antigravity aún no está instalado. ¿Deseas instalarlo ahora? [s/N]: ${C_NC}"
        else
            echo -e "  ${C_AMBER}⚠️  Antigravity is not installed yet. Install it now? [y/N]: ${C_NC}"
        fi
        local ans=""
        read -r ans || true
        if [[ "$ans" =~ ^[sSyY]$ ]]; then
            action_install
        else
            return 0
        fi
    fi

    local gui_script="$SCRIPT_DIR/start-gui.sh"
    if [ ! -f "$gui_script" ] && [ -f "$AGY_DIR/start-gui.sh" ]; then
        gui_script="$AGY_DIR/start-gui.sh"
    fi

    if [ ! -f "$gui_script" ]; then
        if [ "$LANG_ES" = true ]; then
            echo -e "  ${C_RED}❌ No se encontró start-gui.sh en $SCRIPT_DIR${C_NC}"
        else
            echo -e "  ${C_RED}❌ Could not find start-gui.sh in $SCRIPT_DIR${C_NC}"
        fi
        return 1
    fi

    local extra_args=()
    if [ "$GPU_ACCEL" = true ]; then
        export ANTIGRAVITY_GPU_ACCEL=1
    else
        unset ANTIGRAVITY_GPU_ACCEL 2>/dev/null || true
    fi
    if [ -n "$target_path" ]; then
        extra_args+=("$target_path")
    fi

    bash "$gui_script" "${extra_args[@]}"
}

action_open_project() {
    echo ""
    local default_dir="$HOME"
    if [ "$LANG_ES" = true ]; then
        echo -n -e "  ${C_CYAN}📂 Ruta de la carpeta o proyecto [${default_dir}]: ${C_NC}"
    else
        echo -n -e "  ${C_CYAN}📂 Folder or project path [${default_dir}]: ${C_NC}"
    fi
    local input_dir=""
    read -r input_dir || true
    input_dir="${input_dir:-$default_dir}"
    input_dir="${input_dir/#\~/$HOME}"

    if [ ! -e "$input_dir" ]; then
        if [ "$LANG_ES" = true ]; then
            echo -e "  ${C_RED}❌ La ruta '$input_dir' no existe.${C_NC}"
        else
            echo -e "  ${C_RED}❌ Path '$input_dir' does not exist.${C_NC}"
        fi
        return 1
    fi

    action_start "$input_dir"
}

action_install() {
    echo ""
    local inst_script="$SCRIPT_DIR/install.sh"
    if [ ! -f "$inst_script" ]; then
        if [ "$LANG_ES" = true ]; then
            echo -e "  ${C_RED}❌ No se encontró install.sh en $SCRIPT_DIR${C_NC}"
        else
            echo -e "  ${C_RED}❌ Could not find install.sh in $SCRIPT_DIR${C_NC}"
        fi
        return 1
    fi
    bash "$inst_script"
}

action_stop() {
    echo ""
    local stop_script="$SCRIPT_DIR/stop-gui.sh"
    if [ -f "$stop_script" ]; then
        bash "$stop_script"
    else
        pkill -f "$AGY_REAL" 2>/dev/null || true
        pkill -x "termux-x11" 2>/dev/null || true
        pkill -x "pulseaudio" 2>/dev/null || true
    fi
}

action_diagnostics() {
    echo ""
    if [ "$LANG_ES" = true ]; then
        echo -e "  ${C_ACCENT}${C_BOLD}🩺 Diagnóstico Nativo de Termux-Antigravity${C_NC}"
    else
        echo -e "  ${C_ACCENT}${C_BOLD}🩺 Termux-Antigravity Native Diagnostics${C_NC}"
    fi
    echo -e "  ${C_MUTED}──────────────────────────────────────────────────────────────────${C_NC}"

    local arch loader xdisp
    arch="$(uname -m)"
    loader="$PREFIX/glibc/lib/ld-linux-aarch64.so.1"
    xdisp="$(detect_x11_display || true)"

    printf "  • %-26s : %s\n" "Architecture" "$arch"
    printf "  • %-26s : %b\n" "glibc loader" "$( [ -x "$loader" ] && echo "${C_GREEN}OK${C_NC} ($loader)" || echo "${C_RED}MISSING${C_NC}" )"
    printf "  • %-26s : %b\n" "termux-x11 binary" "$( command -v termux-x11 >/dev/null 2>&1 && echo "${C_GREEN}OK${C_NC}" || echo "${C_RED}MISSING${C_NC}" )"
    printf "  • %-26s : %b\n" "Active X11 Display" "$( [ -n "$xdisp" ] && echo "${C_GREEN}${xdisp}${C_NC}" || echo "${C_AMBER}Not active${C_NC}" )"
    printf "  • %-26s : %b\n" "Window Manager" "$( is_wm_running && echo "${C_GREEN}Running${C_NC}" || echo "${C_MUTED}Not running${C_NC}" )"
    printf "  • %-26s : %b\n" "PulseAudio" "$( is_pulse_running && echo "${C_GREEN}Running${C_NC}" || echo "${C_MUTED}Not running${C_NC}" )"
    printf "  • %-26s : %b\n" "i-HakLab 'desktop' cmd" "$( command -v desktop >/dev/null 2>&1 && echo "${C_GREEN}Detected${C_NC} (optional XFCE integration active)" || echo "${C_MUTED}Not installed (standalone X11 mode active)${C_NC}" )"
    printf "  • %-26s : %b\n" "Antigravity wrapper" "$( [ -x "$AGY_BIN" ] && echo "${C_GREEN}OK${C_NC} ($AGY_BIN)" || echo "${C_RED}MISSING${C_NC}" )"
    printf "  • %-26s : %b\n" "X11 / Desktop Bridge" "$( [ -x "$PREFIX/bin/antigravity-x11" ] && echo "${C_GREEN}OK${C_NC} ($PREFIX/bin/antigravity-x11)" || echo "${C_AMBER}MISSING${C_NC}" )"
    printf "  • %-26s : %b\n" "Desktop App Entry" "$( [ -f "$PREFIX/share/applications/antigravity.desktop" ] && echo "${C_GREEN}OK${C_NC}" || echo "${C_AMBER}MISSING${C_NC}" )"
    printf "  • %-26s : %b\n" "Antigravity ELF" "$( [ -x "$AGY_REAL" ] && echo "${C_GREEN}OK${C_NC} (v$(get_ide_version))" || echo "${C_RED}MISSING${C_NC}" )"

    local ls_bin="$AGY_DIR/resources/app/extensions/antigravity/bin/language_server_linux_arm"
    printf "  • %-26s : %b\n" "Language Server (VA39)" "$( [ -x "$ls_bin" ] && echo "${C_GREEN}OK${C_NC}" || echo "${C_AMBER}Not installed${C_NC}" )"

    if [ -x "$loader" ] && [ -x "$AGY_REAL" ]; then
        echo ""
        if [ "$LANG_ES" = true ]; then
            echo -e "  ${C_CYAN}🔍 Verificando enlace dinámico glibc (ld-linux --list)...${C_NC}"
        else
            echo -e "  ${C_CYAN}🔍 Verifying glibc dynamic linking (ld-linux --list)...${C_NC}"
        fi
        local missing
        missing="$("$loader" --library-path "$AGY_DIR:$AGY_DIR/lib:$PREFIX/glibc/lib" --list "$AGY_REAL" 2>&1 | grep "not found" || true)"
        if [ -z "$missing" ]; then
            if [ "$LANG_ES" = true ]; then
                echo -e "  ${C_GREEN}✅ Todas las bibliotecas compartidas glibc están resueltas (0 faltantes).${C_NC}"
            else
                echo -e "  ${C_GREEN}✅ All glibc shared libraries are resolved (0 missing).${C_NC}"
            fi
        else
            echo -e "  ${C_RED}❌ Bibliotecas faltantes / Missing libraries:${C_NC}"
            echo "$missing" | sed 's/^/     /'
        fi

        local cli_ver
        cli_ver="$("$AGY_BIN" --version 2>/dev/null | head -n 1 || true)"
        if [ -n "$cli_ver" ]; then
            echo -e "  ${C_GREEN}✅ Autotest CLI Electron: OK (${cli_ver})${C_NC}"
        else
            echo -e "  ${C_RED}❌ Autotest CLI Electron falló / failed.${C_NC}"
        fi
    fi
}

action_logs() {
    echo ""
    if [ ! -f "$LOG_FILE" ]; then
        if [ "$LANG_ES" = true ]; then
            echo -e "  ${C_AMBER}ℹ️  Aún no existe archivo de registro en $LOG_FILE${C_NC}"
        else
            echo -e "  ${C_AMBER}ℹ️  No log file found yet at $LOG_FILE${C_NC}"
        fi
        return 0
    fi
    if [ "$LANG_ES" = true ]; then
        echo -e "  ${C_CYAN}📜 Últimas 35 líneas de $LOG_FILE:${C_NC}"
    else
        echo -e "  ${C_CYAN}📜 Last 35 lines of $LOG_FILE:${C_NC}"
    fi
    echo -e "  ${C_MUTED}──────────────────────────────────────────────────────────────────${C_NC}"
    tail -n 35 "$LOG_FILE" | sed 's/^/  /'
}

action_toggle_gpu() {
    if [ "$GPU_ACCEL" = true ]; then
        GPU_ACCEL=false
    else
        GPU_ACCEL=true
    fi
    save_config
}

action_toggle_lang() {
    if [ "$LANG_ES" = true ]; then
        LANG_ES=false
    else
        LANG_ES=true
    fi
    save_config
}

action_uninstall() {
    echo ""
    if [ "$LANG_ES" = true ]; then
        echo -n -e "  ${C_RED}⚠️  ¿Seguro que deseas desinstalar Antigravity IDE? [s/N]: ${C_NC}"
    else
        echo -n -e "  ${C_RED}⚠️  Are you sure you want to uninstall Antigravity IDE? [y/N]: ${C_NC}"
    fi
    local ans=""
    read -r ans || true
    if [[ "$ans" =~ ^[sSyY]$ ]]; then
        pkill -f "$AGY_REAL" 2>/dev/null || true
        rm -rf "$AGY_DIR"
        rm -f "$AGY_BIN" "$PREFIX/bin/antigravity-x11" "$PREFIX/bin/antigravity-menu" \
              "$PREFIX/share/applications/antigravity.desktop" "$HOME/Desktop/antigravity.desktop"
        if [ "$LANG_ES" = true ]; then
            echo -e "  ${C_GREEN}✅ Antigravity fue desinstalado correctamente.${C_NC}"
        else
            echo -e "  ${C_GREEN}✅ Antigravity has been uninstalled cleanly.${C_NC}"
        fi
    else
        if [ "$LANG_ES" = true ]; then
            echo -e "  ${C_MUTED}Operación cancelada.${C_NC}"
        else
            echo -e "  ${C_MUTED}Operation cancelled.${C_NC}"
        fi
    fi
}

# ── Non-interactive CLI subcommands ─────────────────────────
if [ "${1:-}" != "" ]; then
    case "$1" in
        start)
            shift
            action_start "${1:-}"
            exit $?
            ;;
        stop)
            action_stop
            exit $?
            ;;
        install|update)
            action_install
            exit $?
            ;;
        doctor|status|check)
            action_diagnostics
            exit $?
            ;;
        logs)
            action_logs
            exit $?
            ;;
        --help|-h)
            echo "Usage: $(basename "$0") [start [path] | stop | install | doctor | logs]"
            exit 0
            ;;
    esac
fi

# ── Interactive Loop ────────────────────────────────────────
while true; do
    show_menu
    choice=""
    if ! read -r choice; then
        echo ""
        exit 0
    fi
    case "$choice" in
        1)
            action_start
            pause_prompt
            ;;
        2)
            action_open_project
            pause_prompt
            ;;
        3)
            action_install
            pause_prompt
            ;;
        4)
            action_stop
            pause_prompt
            ;;
        5)
            action_diagnostics
            pause_prompt
            ;;
        6)
            action_logs
            pause_prompt
            ;;
        7)
            action_toggle_gpu
            ;;
        8)
            action_toggle_lang
            ;;
        9)
            action_uninstall
            pause_prompt
            ;;
        0|q|Q)
            echo ""
            if [ "$LANG_ES" = true ]; then
                echo -e "  ${C_GREEN}👋 ¡Hasta pronto!${C_NC}"
            else
                echo -e "  ${C_GREEN}👋 Goodbye!${C_NC}"
            fi
            exit 0
            ;;
        *)
            echo ""
            if [ "$LANG_ES" = true ]; then
                echo -e "  ${C_RED}❌ Opción inválida. Elige un número del 0 al 9.${C_NC}"
            else
                echo -e "  ${C_RED}❌ Invalid option. Choose a number from 0 to 9.${C_NC}"
            fi
            sleep 1
            ;;
    esac
done

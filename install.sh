#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

# Language Detection
if [[ "${LANG:-}" =~ "es" ]]; then
    LANG_ES=true
else
    LANG_ES=false
fi

# Curated Colors
C_ACCENT='\e[38;2;168;85;247m' # Purple
C_INFO='\e[38;2;56;189;248m'   # Light Blue
C_SUCCESS='\e[38;2;52;211;153m' # Mint Green
C_WARN='\e[38;2;251;191;36m'    # Amber
C_NC='\e[0m'

msg_step() {
    local step=$1
    local en_msg=$2
    local es_msg=$3
    if [ "$LANG_ES" = true ]; then
        echo -e "${C_ACCENT}🌌 [$step]${C_NC} ${C_INFO}${es_msg}${C_NC}"
    else
        echo -e "${C_ACCENT}🌌 [$step]${C_NC} ${C_INFO}${en_msg}${C_NC}"
    fi
}

msg_success() {
    local en_msg=$1
    local es_msg=$2
    if [ "$LANG_ES" = true ]; then
        echo -e "${C_SUCCESS}✨ $es_msg${C_NC}"
    else
        echo -e "${C_SUCCESS}✨ $en_msg${C_NC}"
    fi
}

if [ "$LANG_ES" = true ]; then
    echo -e "${C_ACCENT}🚀 Iniciando instalación nativa de Termux-Antigravity (sin proot-distro)...${C_NC}"
else
    echo -e "${C_ACCENT}🚀 Starting native Termux-Antigravity Installation (no proot-distro)...${C_NC}"
fi

msg_step "1/6" "Installing Termux & glibc packages..." "Instalando paquetes de Termux y glibc..."
pkg install -y x11-repo glibc-repo
pkg install -y curl dpkg clang pulseaudio glibc \
    libxcomposite-glibc libxfixes-glibc libxext-glibc libxrandr-glibc \
    libxkbcommon-glibc pango-glibc libcairo-glibc alsa-lib-glibc

AGY_DIR="$HOME/.local/share/antigravity"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
mkdir -p "$AGY_DIR"

msg_step "2/6" "Fetching latest antigravity-app .deb..." "Obteniendo último .deb de antigravity-app..."
REPO_URL="https://us-central1-apt.pkg.dev/projects/antigravity-auto-updater-dev"
DEB_PATH=$(curl -fsSL "$REPO_URL/dists/antigravity-app-debian/main/binary-arm64/Packages" | awk '/^Filename: /{f=$2} END{print f}')
if [ -z "$DEB_PATH" ]; then
    echo "Error: Could not resolve antigravity-app .deb from apt repository." >&2
    exit 1
fi
curl -fsSL -o "$TMP_DIR/antigravity-app.deb" "$REPO_URL/$DEB_PATH"

msg_step "3/6" "Extracting .deb package..." "Extrayendo paquete .deb..."
dpkg-deb -x "$TMP_DIR/antigravity-app.deb" "$TMP_DIR/extract"

AGY_SRC=""
for candidate in "$TMP_DIR/extract/usr/share/antigravity" "$TMP_DIR/extract/opt/antigravity" "$TMP_DIR/extract/opt/Antigravity"; do
    if [ -x "$candidate/antigravity" ]; then
        AGY_SRC="$candidate"
        break
    fi
done
if [ -z "$AGY_SRC" ]; then
    echo "Error: Could not find antigravity binary inside .deb." >&2
    exit 1
fi

rm -rf "${AGY_DIR:?}/"*
cp -a "$AGY_SRC/." "$AGY_DIR/"

msg_step "4/6" "Compiling native localtime fix..." "Compilando parche localtime nativo..."
cat << 'EOF' > "$AGY_DIR/localtime_fix.c"
#include <time.h>
struct tm *localtime64(const time_t *timep) {
    return localtime(timep);
}
struct tm *localtime64_r(const time_t *timep, struct tm *result) {
    return localtime_r(timep, result);
}
EOF
clang -shared -fPIC -o "$AGY_DIR/liblocaltime_fix.so" "$AGY_DIR/localtime_fix.c"

msg_step "5/6" "Building native glibc loader helper (.va39)..." "Compilando helper nativo de glibc (.va39)..."
mv "$AGY_DIR/antigravity" "$AGY_DIR/antigravity.va39"
chmod +x "$AGY_DIR/antigravity.va39"

cat << 'EOF' > "$TMP_DIR/helper.c"
#include <stdlib.h>
#include <unistd.h>

int main(int argc, char **argv) {
    char **args = malloc((argc + 5) * sizeof(char *));
    args[0] = "/data/data/com.termux/files/usr/glibc/lib/ld-linux-aarch64.so.1";
    args[1] = "--library-path";
    args[2] = "/data/data/com.termux/files/usr/glibc/lib";
    args[3] = "/data/data/com.termux/files/home/.local/share/antigravity/antigravity.va39";
    args[4] = "--no-sandbox";
    for (int i = 1; i < argc; i++) {
        args[4 + i] = argv[i];
    }
    args[4 + argc] = NULL;
    return execv(args[0], args);
}
EOF

WRAPPER="/data/data/com.termux/files/usr/bin/antigravity"
clang "$TMP_DIR/helper.c" -o "$WRAPPER"
chmod +x "$WRAPPER"

msg_step "6/6" "Configuring Termux:X11 xstartup..." "Configurando xstartup para Termux:X11..."
mkdir -p "$HOME/.termux/x11"
XSTARTUP="$HOME/.termux/x11/xstartup"
cat << 'EOF' > "$XSTARTUP"
#!/data/data/com.termux/files/usr/bin/bash
# Termux-Antigravity Native X11 Startup Script

if ! pgrep -x "pulseaudio" > /dev/null; then
    pulseaudio --start --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1" --exit-idle-time=-1 2>/dev/null || true
fi

if pgrep -x "xfwm4" > /dev/null || pgrep -x "fluxbox" > /dev/null || pgrep -x "openbox" > /dev/null; then
    echo "Window manager is already running."
else
    if command -v xfwm4 &>/dev/null; then
        xfwm4 &
    elif command -v fluxbox &>/dev/null; then
        fluxbox &
    elif command -v openbox &>/dev/null; then
        openbox &
    fi
fi

export LD_PRELOAD="/data/data/com.termux/files/home/.local/share/antigravity/liblocaltime_fix.so"
exec /data/data/com.termux/files/usr/bin/antigravity "$@"
EOF
chmod +x "$XSTARTUP"

msg_success "Native installation completed successfully!" "¡Instalación nativa completada exitosamente!"

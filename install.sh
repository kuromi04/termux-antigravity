#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  Termux-Antigravity · Native ARM64 glibc + XFCE Desktop Bridge
#  Author: @maka0024 · kuromi04
# ============================================================
set -euo pipefail

PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
APT_GET="$PREFIX/bin/apt-get"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGY_DIR="$HOME/.local/share/antigravity"
VENDOR_LIB_DIR="$AGY_DIR/lib"
WRAPPER="$PREFIX/bin/antigravity"
BRIDGE_BIN="$PREFIX/bin/antigravity-x11"
CONFIG_FILE="$HOME/.antigravity_config"

# Language Detection
LANG_ES=false
if [ -f "$CONFIG_FILE" ]; then
    # shellcheck disable=SC1090
    source "$CONFIG_FILE"
elif [[ "${LANG:-}" =~ ^es ]]; then
    LANG_ES=true
fi

# Palette
C_ACCENT='\033[38;2;168;85;247m'
C_INFO='\033[38;2;56;189;248m'
C_SUCCESS='\033[38;2;52;211;153m'
C_WARN='\033[38;2;251;191;36m'
C_ERROR='\033[38;2;239;68;68m'
C_NC='\033[0m'

msg_step() {
    local step="$1" en_msg="$2" es_msg="$3"
    if [ "$LANG_ES" = true ]; then
        echo -e "${C_ACCENT}🌌 [$step]${C_NC} ${C_INFO}${es_msg}${C_NC}"
    else
        echo -e "${C_ACCENT}🌌 [$step]${C_NC} ${C_INFO}${en_msg}${C_NC}"
    fi
}

msg_ok() {
    local en_msg="$1" es_msg="$2"
    if [ "$LANG_ES" = true ]; then
        echo -e "${C_SUCCESS}✨ ${es_msg}${C_NC}"
    else
        echo -e "${C_SUCCESS}✨ ${en_msg}${C_NC}"
    fi
}

msg_warn() {
    local en_msg="$1" es_msg="$2"
    if [ "$LANG_ES" = true ]; then
        echo -e "${C_WARN}⚠️  ${es_msg}${C_NC}"
    else
        echo -e "${C_WARN}⚠️  ${en_msg}${C_NC}"
    fi
}

msg_err() {
    local en_msg="$1" es_msg="$2"
    if [ "$LANG_ES" = true ]; then
        echo -e "${C_ERROR}❌ ${es_msg}${C_NC}" >&2
    else
        echo -e "${C_ERROR}❌ ${en_msg}${C_NC}" >&2
    fi
}

if [ "$(uname -m)" != "aarch64" ]; then
    msg_err "Only ARM64 (aarch64) Android devices are supported." \
            "Solo se admiten dispositivos Android ARM64 (aarch64)."
    exit 1
fi

if [ "$LANG_ES" = true ]; then
    echo -e "${C_ACCENT}🚀 Iniciando instalación nativa ARM64 glibc de Termux-Antigravity...${C_NC}"
else
    echo -e "${C_ACCENT}🚀 Starting native ARM64 glibc Termux-Antigravity installation...${C_NC}"
fi

# 1. Native Termux X11, fonts & glibc runtime packages
msg_step "1/7" "Installing Termux X11, DejaVu fonts & glibc runtime packages..." \
               "Instalando paquetes de Termux X11, fuentes DejaVu y runtime glibc..."
DEBIAN_FRONTEND=noninteractive "$APT_GET" update -y || true
DEBIAN_FRONTEND=noninteractive "$APT_GET" install -y x11-repo glibc-repo
DEBIAN_FRONTEND=noninteractive "$APT_GET" update -y || true
DEBIAN_FRONTEND=noninteractive "$APT_GET" install -y \
    curl dpkg tar clang python pulseaudio termux-x11-nightly xfwm4 \
    xorg-xprop xorg-xrandr gnome-themes-extra virglrenderer-android ttf-dejavu \
    glibc patchelf-glibc fontconfig-glibc freetype-glibc ttf-dejavu-glibc glib-glibc \
    dbus-glibc pango-glibc libcairo-glibc alsa-lib-glibc mesa-glibc libdrm-glibc \
    libx11-glibc libxcb-glibc libxcomposite-glibc libxext-glibc libxfixes-glibc \
    libxrandr-glibc libxkbcommon-glibc libxkbfile-glibc libxss-glibc libxtst-glibc \
    libxi-glibc libxinerama-glibc libxcursor-glibc libepoxy-glibc libsecret-glibc \
    libgnutls-glibc libtiff-glibc

TMP_DIR="$(mktemp -d)"
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

mkdir -p "$AGY_DIR" "$VENDOR_LIB_DIR"

# 2. Fetch or reuse Antigravity IDE ARM64 package
msg_step "2/7" "Fetching latest Google Antigravity IDE (ARM64)..." \
               "Obteniendo la última versión de Google Antigravity IDE (ARM64)..."
REPO_URL="https://us-central1-apt.pkg.dev/projects/antigravity-auto-updater-dev"
DEB_FILE="$TMP_DIR/antigravity-ide.deb"

if [ -n "${ANTIGRAVITY_LOCAL_DEB:-}" ] && [ -f "${ANTIGRAVITY_LOCAL_DEB}" ]; then
    cp -f "$ANTIGRAVITY_LOCAL_DEB" "$DEB_FILE"
elif [ -x "$AGY_DIR/antigravity.real" ] && [ "${ANTIGRAVITY_SKIP_DOWNLOAD:-0}" = "1" ]; then
    DEB_FILE=""
else
    DEB_PATH="$(curl -fsSL "$REPO_URL/dists/antigravity-debian/main/binary-arm64/Packages" | awk '/^Filename: /{f=$2} END{print f}')"
    if [ -z "$DEB_PATH" ]; then
        msg_err "Could not resolve Antigravity IDE package metadata." \
                "No se pudo resolver el paquete de Antigravity IDE en el repositorio oficial."
        exit 1
    fi
    curl -fL --retry 3 -o "$DEB_FILE" "$REPO_URL/$DEB_PATH"
fi

# 3. Extract Antigravity IDE
msg_step "3/7" "Extracting Antigravity IDE & desktop integration..." \
               "Extrayendo Antigravity IDE e integración con escritorio XFCE..."
if [ -n "$DEB_FILE" ]; then
    mkdir -p "$TMP_DIR/extract"
    dpkg-deb -x "$DEB_FILE" "$TMP_DIR/extract"

    AGY_SRC=""
    for candidate in "$TMP_DIR/extract/usr/share/antigravity" "$TMP_DIR/extract/opt/antigravity" "$TMP_DIR/extract/opt/Antigravity"; do
        if [ -x "$candidate/antigravity" ]; then
            AGY_SRC="$candidate"
            break
        fi
    done
    if [ -z "$AGY_SRC" ]; then
        msg_err "Could not locate antigravity executable inside package." \
                "No se encontró el ejecutable de antigravity dentro del paquete."
        exit 1
    fi

    pkill -f "$AGY_DIR/antigravity" 2>/dev/null || true
    find "$AGY_DIR" -mindepth 1 -maxdepth 1 ! -name "lib" ! -name "fonts" -exec rm -rf {} +
    cp -a "$AGY_SRC/." "$AGY_DIR/"
    mv -f "$AGY_DIR/antigravity" "$AGY_DIR/antigravity.real"
    chmod +x "$AGY_DIR/antigravity.real"

    if [ -f "$TMP_DIR/extract/usr/share/pixmaps/antigravity.png" ]; then
        mkdir -p "$PREFIX/share/pixmaps" "$PREFIX/share/icons/hicolor/512x512/apps"
        cp -f "$TMP_DIR/extract/usr/share/pixmaps/antigravity.png" "$PREFIX/share/pixmaps/antigravity.png" 2>/dev/null || true
        cp -f "$TMP_DIR/extract/usr/share/pixmaps/antigravity.png" "$PREFIX/share/icons/hicolor/512x512/apps/antigravity.png" 2>/dev/null || true
    fi
fi

# Install SVG icon fallback if official pixmap wasn't present
if [ -f "$SCRIPT_DIR/docs/assets/antigravity_logo.svg" ]; then
    mkdir -p "$PREFIX/share/icons/hicolor/scalable/apps"
    cp -f "$SCRIPT_DIR/docs/assets/antigravity_logo.svg" "$PREFIX/share/icons/hicolor/scalable/apps/antigravity.svg" 2>/dev/null || true
fi

# 4. Vendor pure-glibc ARM64 GUI shared libraries + isolated Fontconfig (prevents AndroidClock.ttf missing letters)
msg_step "4/7" "Provisioning pure-glibc GUI libraries & DejaVu Fontconfig..." \
               "Aprovisionando bibliotecas gráficas glibc y Fontconfig DejaVu..."
declare -A VENDOR_URLS=(
    ["libnspr4.so"]="https://deb.debian.org/debian/pool/main/n/nspr/libnspr4_4.35-1_arm64.deb"
    ["libnss3.so"]="https://deb.debian.org/debian/pool/main/n/nss/libnss3_3.87.1-1+deb12u2_arm64.deb"
    ["libcups.so.2"]="https://deb.debian.org/debian/pool/main/c/cups/libcups2_2.4.2-3+deb12u9_arm64.deb"
    ["libatspi.so.0"]="https://deb.debian.org/debian/pool/main/a/at-spi2-core/libatspi2.0-0_2.46.0-5_arm64.deb"
    ["libatk-1.0.so.0"]="https://deb.debian.org/debian/pool/main/a/atk1.0/libatk1.0-0_2.36.0-2_arm64.deb"
    ["libatk-bridge-2.0.so.0"]="https://deb.debian.org/debian/pool/main/a/at-spi2-atk/libatk-bridge2.0-0_2.38.0-1_arm64.deb"
    ["libXdamage.so.1"]="https://deb.debian.org/debian/pool/main/libx/libxdamage/libxdamage1_1.1.6-1_arm64.deb"
    ["libgtk-3.so.0"]="https://deb.debian.org/debian/pool/main/g/gtk+3.0/libgtk-3-0_3.24.38-2~deb12u3_arm64.deb"
    ["libavahi-common.so.3"]="https://deb.debian.org/debian/pool/main/a/avahi/libavahi-common3_0.8-10+deb12u1_arm64.deb"
    ["libavahi-client.so.3"]="https://deb.debian.org/debian/pool/main/a/avahi/libavahi-client3_0.8-10+deb12u1_arm64.deb"
    ["libgdk_pixbuf-2.0.so.0"]="https://deb.debian.org/debian/pool/main/g/gdk-pixbuf/libgdk-pixbuf-2.0-0_2.42.10+dfsg-1+deb12u4_arm64.deb"
    ["libjpeg.so.62"]="https://deb.debian.org/debian/pool/main/libj/libjpeg-turbo/libjpeg62-turbo_2.1.5-2_arm64.deb"
    ["libicuuc.so.72"]="https://deb.debian.org/debian/pool/main/i/icu/libicu72_72.1-3+deb12u1_arm64.deb"
    ["libudev.so.1"]="https://deb.debian.org/debian/pool/main/s/systemd/libudev1_252.39-1~deb12u2_arm64.deb"
    ["libsqlite3.so.0"]="https://deb.debian.org/debian/pool/main/s/sqlite3/libsqlite3-0_3.40.1-2+deb12u2_arm64.deb"
    ["libxml2.so.2"]="https://deb.debian.org/debian/pool/main/libx/libxml2/libxml2_2.9.14+dfsg-1.3~deb12u6_arm64.deb"
    ["libnotify.so.4"]="https://deb.debian.org/debian/pool/main/libn/libnotify/libnotify4_0.8.1-1_arm64.deb"
)

for soname in "${!VENDOR_URLS[@]}"; do
    if [ -e "$VENDOR_LIB_DIR/$soname" ]; then
        continue
    fi
    url="${VENDOR_URLS[$soname]}"
    pkg_deb="$TMP_DIR/vendor-$(basename "$url")"
    if [ ! -f "$pkg_deb" ]; then
        curl -fsSL --retry 3 -o "$pkg_deb" "$url"
    fi
    rm -rf "$TMP_DIR/vext"
    mkdir -p "$TMP_DIR/vext"
    dpkg-deb -x "$pkg_deb" "$TMP_DIR/vext"
    find "$TMP_DIR/vext" \( -type f -o -type l \) -name "*.so*" -exec cp -a {} "$VENDOR_LIB_DIR/" \;
done

chmod 755 "$VENDOR_LIB_DIR"/*.so* 2>/dev/null || true
for so in "$VENDOR_LIB_DIR"/*.so.*.* ; do
    [ -f "$so" ] || continue
    base="$(basename "$so")"
    short_so="$(echo "$base" | sed -E 's/(\.so\.[0-9]+).*/\1/')"
    if [ "$short_so" != "$base" ] && [ ! -e "$VENDOR_LIB_DIR/$short_so" ]; then
        ln -sf "$base" "$VENDOR_LIB_DIR/$short_so" 2>/dev/null || true
    fi
done

if [ -d "$PREFIX/share/fonts" ]; then
    mkdir -p "$PREFIX/glibc/share/fonts"
    for font_item in "$PREFIX"/share/fonts/*; do
        [ -e "$font_item" ] || continue
        fbase="$(basename "$font_item")"
        [ -e "$PREFIX/glibc/share/fonts/$fbase" ] || ln -sf "$font_item" "$PREFIX/glibc/share/fonts/$fbase" 2>/dev/null || true
    done
fi

# Dedicated Fontconfig excluding /system/fonts/AndroidClock.ttf so every UI label renders crisply
mkdir -p "$AGY_DIR/fonts/cache"
cat > "$AGY_DIR/fonts/fonts.conf" <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
    <dir>/data/data/com.termux/files/usr/glibc/share/fonts</dir>
    <dir>/data/data/com.termux/files/usr/share/fonts</dir>
    <cachedir>/data/data/com.termux/files/home/.local/share/antigravity/fonts/cache</cachedir>
    <match target="pattern">
        <test qual="any" name="family"><string>sans-serif</string></test>
        <edit name="family" mode="prepend" binding="strong"><string>DejaVu Sans</string></edit>
    </match>
    <match target="pattern">
        <test qual="any" name="family"><string>system-ui</string></test>
        <edit name="family" mode="prepend" binding="strong"><string>DejaVu Sans</string></edit>
    </match>
    <match target="pattern">
        <test qual="any" name="family"><string>serif</string></test>
        <edit name="family" mode="prepend" binding="strong"><string>DejaVu Serif</string></edit>
    </match>
    <match target="pattern">
        <test qual="any" name="family"><string>monospace</string></test>
        <edit name="family" mode="prepend" binding="strong"><string>DejaVu Sans Mono</string></edit>
    </match>
</fontconfig>
EOF

# 5. Patch ELF interpreter, DT_RPATH & VA39 Language Server memory layout
msg_step "5/7" "Applying native glibc ELF & VA39 memory patches..." \
               "Aplicando parches nativos ELF glibc y adaptación de memoria VA39..."
PATCHELF_BIN="$PREFIX/glibc/bin/patchelf"
if [ ! -x "$PATCHELF_BIN" ]; then
    PATCHELF_BIN="$(command -v patchelf)"
fi
GLIBC_LOADER="$PREFIX/glibc/lib/ld-linux-aarch64.so.1"

for elf_bin in \
    "$AGY_DIR/antigravity.real" \
    "$AGY_DIR/chrome_crashpad_handler" \
    "$AGY_DIR/chrome-sandbox" \
    "$AGY_DIR/libEGL.so" \
    "$AGY_DIR/libGLESv2.so" \
    "$AGY_DIR/libffmpeg.so" \
    "$AGY_DIR/libvk_swiftshader.so" \
    "$AGY_DIR/libvulkan.so.1"
do
    [ -f "$elf_bin" ] || continue
    "$PATCHELF_BIN" --set-interpreter "$GLIBC_LOADER" "$elf_bin" 2>/dev/null || true
    "$PATCHELF_BIN" --force-rpath --set-rpath '$ORIGIN:$ORIGIN/lib:/data/data/com.termux/files/usr/glibc/lib' "$elf_bin" 2>/dev/null || true
done

while IFS= read -r node_addon; do
    "$PATCHELF_BIN" --force-rpath --set-rpath "$VENDOR_LIB_DIR:$PREFIX/glibc/lib" "$node_addon" 2>/dev/null || true
done < <(find "$AGY_DIR/resources" -type f -name "*.node" 2>/dev/null)

LS_BIN="$AGY_DIR/resources/app/extensions/antigravity/bin/language_server_linux_arm"
if [ -f "$LS_BIN" ]; then
    python3 - "$LS_BIN" <<'PY'
import pathlib, struct, sys

target = pathlib.Path(sys.argv[1])
data = bytearray(target.read_bytes())
raw = bytes(data)

rewrites = {
    0xF2E00029: 0xD3596129,
    0xD2C20009: 0xD2C00409, 0xD2C2000A: 0xD2C0040A, 0xF2C20008: 0xF2DFF408,
    0xF2C20009: 0xF2DFF409, 0xD2C10009: 0xD2C00209, 0xD2C1000A: 0xD2C0020A,
    0xF2C38008: 0xF2DFF708, 0xF2C38009: 0xF2DFF709, 0x92560A6C: 0x925D0A6C,
    0x92560A6A: 0x925D0A6A, 0xD2C3000D: 0xD2C0060D, 0xD2C3000C: 0xD2C0060C,
    0xD2C08008: 0xD2C00108,
}
for old_w, new_w in rewrites.items():
    pat, rep = struct.pack("<I", old_w), struct.pack("<I", new_w)
    idx = 0
    while True:
        idx = raw.find(pat, idx)
        if idx == -1:
            break
        if idx % 4 == 0:
            data[idx:idx + 4] = rep
        idx += 4

pair_pat = struct.pack("<II", 0x92D3800A, 0xF2E0000A)
pair_rep = struct.pack("<II", 0x9280000A, 0xD35DFD4A)
idx = 0
while True:
    idx = raw.find(pair_pat, idx)
    if idx == -1:
        break
    if idx % 4 == 0:
        data[idx:idx + 8] = pair_rep
    idx += 4

quad_pat = struct.pack("<III", 0xAA1F03E5, 0xAA1F03E6, 0xD28036E0)
idx = 0
while True:
    idx = raw.find(quad_pat, idx)
    if idx == -1:
        break
    if idx % 4 == 0 and idx + 16 <= len(data):
        w3 = struct.unpack_from("<I", data, idx + 12)[0]
        if (w3 & 0xFC000000) == 0x94000000:
            struct.pack_into("<I", data, idx + 8, 0xD2800600)
    idx += 4

for base_op in (0x53000000, 0x53400000, 0xD3000000, 0xD3400000):
    for immr, imms, n_immr, n_imms in ((42, 44, 35, 37), (22, 21, 29, 28)):
        val_hi = ((base_op | (immr << 16) | (imms << 10)) >> 16) & 0xFFFF
        hi_pat = struct.pack("<H", val_hi)
        idx = 2
        while True:
            idx = raw.find(hi_pat, idx)
            if idx == -1:
                break
            if idx % 4 == 2:
                off = idx - 2
                w = struct.unpack_from("<I", data, off)[0]
                if (w & 0x7F800000) == 0x53000000 and ((w >> 16) & 0x3F) == immr and ((w >> 10) & 0x3F) == imms:
                    nw = (w & ~((0x3F << 16) | (0x3F << 10))) | (n_immr << 16) | (n_imms << 10)
                    struct.pack_into("<I", data, off, nw)
            idx += 2

target.write_bytes(data)
PY
    chmod +x "$LS_BIN"
    "$PATCHELF_BIN" --set-interpreter "$GLIBC_LOADER" "$LS_BIN" 2>/dev/null || true
    "$PATCHELF_BIN" --force-rpath --set-rpath "$PREFIX/glibc/lib" "$LS_BIN" 2>/dev/null || true
fi

if [ -f "$AGY_DIR/bin/antigravity" ]; then
    cat > "$AGY_DIR/bin/antigravity" <<EOF
#!$PREFIX/bin/bash
exec "$WRAPPER" "\$@"
EOF
    chmod +x "$AGY_DIR/bin/antigravity"
fi

# 6. Compile native C launcher ($PREFIX/bin/antigravity) & install Termux Bridge ($PREFIX/bin/antigravity-x11)
msg_step "6/7" "Compiling native C launcher & installing XFCE Desktop Bridge..." \
               "Compilando lanzador C nativo e instalando puente para XFCE Desktop..."
cat > "$TMP_DIR/antigravity_helper.c" <<'EOF'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

int main(int argc, char **argv) {
    const char *real_bin = "/data/data/com.termux/files/home/.local/share/antigravity/antigravity.real";
    const char *cli_js   = "/data/data/com.termux/files/home/.local/share/antigravity/resources/app/out/cli.js";

    /* Isolate glibc execution from Android Bionic preloads & conflicting LD_LIBRARY_PATH */
    unsetenv("LD_PRELOAD");
    unsetenv("LD_LIBRARY_PATH");

    setenv("GODEBUG", "netdns=cgo", 1);
    setenv("SSL_CERT_FILE", "/data/data/com.termux/files/usr/etc/tls/cert.pem", 1);
    setenv("FONTCONFIG_FILE", "/data/data/com.termux/files/home/.local/share/antigravity/fonts/fonts.conf", 1);
    setenv("FONTCONFIG_PATH", "/data/data/com.termux/files/home/.local/share/antigravity/fonts", 1);
    setenv("GDK_BACKEND", "x11", 1);
    setenv("ELECTRON_OZONE_PLATFORM_HINT", "x11", 1);
    setenv("ELECTRON_DISABLE_SANDBOX", "1", 1);
    setenv("CHROME_DISABLE_SANDBOX", "1", 1);
    setenv("NO_AT_BRIDGE", "1", 1);
    setenv("DBUS_SESSION_BUS_ADDRESS", "disabled:", 1);
    setenv("DONT_PROMPT_WSL_INSTALL", "1", 1);

    const char *gtk_theme = getenv("GTK_THEME");
    if (!gtk_theme || strlen(gtk_theme) == 0) {
        setenv("GTK_THEME", "Adwaita:dark", 1);
    }

    int cli_mode = 0;
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--version") == 0 || strcmp(argv[i], "-v") == 0 ||
            strcmp(argv[i], "--help") == 0 || strcmp(argv[i], "-h") == 0 ||
            strcmp(argv[i], "--list-extensions") == 0 ||
            strcmp(argv[i], "--install-extension") == 0 ||
            strcmp(argv[i], "--uninstall-extension") == 0 ||
            strcmp(argv[i], "--status") == 0 ||
            strcmp(argv[i], "tunnel") == 0 ||
            strcmp(argv[i], "serve-web") == 0) {
            cli_mode = 1;
            break;
        }
    }

    if (cli_mode || (getenv("ELECTRON_RUN_AS_NODE") != NULL && strcmp(getenv("ELECTRON_RUN_AS_NODE"), "1") == 0)) {
        setenv("ELECTRON_RUN_AS_NODE", "1", 1);
        char **cli_argv = malloc((argc + 2) * sizeof(char *));
        if (!cli_argv) return 1;
        cli_argv[0] = (char *)real_bin;
        cli_argv[1] = (char *)cli_js;
        for (int i = 1; i < argc; i++) {
            cli_argv[i + 1] = argv[i];
        }
        cli_argv[argc + 1] = NULL;
        execv(real_bin, cli_argv);
        perror("execv");
        free(cli_argv);
        return 1;
    }

    /* Auto-detect active X11 socket (:0 from 'desktop' command first, then :1) */
    const char *disp = getenv("DISPLAY");
    if (!disp || strlen(disp) == 0) {
        if (access("/data/data/com.termux/files/usr/tmp/.X11-unix/X0", F_OK) == 0) {
            setenv("DISPLAY", ":0", 1);
        } else if (access("/data/data/com.termux/files/usr/tmp/.X11-unix/X1", F_OK) == 0) {
            setenv("DISPLAY", ":1", 1);
        } else {
            fprintf(stderr, "Antigravity IDE requires an active Termux:X11 display.\n");
            fprintf(stderr, "Run: antigravity-menu  or  antigravity-x11\n");
            return 1;
        }
    }

    int gpu_accel = 0;
    const char *gpu_env = getenv("ANTIGRAVITY_GPU_ACCEL");
    if (gpu_env && strcmp(gpu_env, "1") == 0) {
        gpu_accel = 1;
    } else {
        setenv("LIBGL_ALWAYS_SOFTWARE", "1", 1);
    }

    int has_no_sandbox = 0, has_disable_shm = 0, has_disable_gpu = 0;
    int has_swiftshader = 0, has_no_crash = 0, has_no_user_env = 0;
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--no-sandbox") == 0) has_no_sandbox = 1;
        if (strcmp(argv[i], "--disable-dev-shm-usage") == 0) has_disable_shm = 1;
        if (strcmp(argv[i], "--disable-gpu") == 0) has_disable_gpu = 1;
        if (strcmp(argv[i], "--enable-unsafe-swiftshader") == 0) has_swiftshader = 1;
        if (strcmp(argv[i], "--disable-crash-reporter") == 0) has_no_crash = 1;
        if (strcmp(argv[i], "--force-disable-user-env") == 0) has_no_user_env = 1;
    }

    char **new_argv = malloc((argc + 10) * sizeof(char *));
    if (!new_argv) return 1;

    int j = 0;
    new_argv[j++] = (char *)real_bin;
    if (!has_no_sandbox)  new_argv[j++] = "--no-sandbox";
    if (!has_disable_shm) new_argv[j++] = "--disable-dev-shm-usage";
    if (!has_no_crash)    new_argv[j++] = "--disable-crash-reporter";
    if (!has_no_user_env) new_argv[j++] = "--force-disable-user-env";

    if (!gpu_accel) {
        if (!has_disable_gpu) new_argv[j++] = "--disable-gpu";
        if (!has_swiftshader) new_argv[j++] = "--enable-unsafe-swiftshader";
    } else {
        new_argv[j++] = "--ignore-gpu-blocklist";
        new_argv[j++] = "--enable-gpu-rasterization";
    }

    for (int i = 1; i < argc; i++) {
        new_argv[j++] = argv[i];
    }
    new_argv[j] = NULL;

    execv(real_bin, new_argv);
    perror("execv");
    free(new_argv);
    return 1;
}
EOF

clang -O2 "$TMP_DIR/antigravity_helper.c" -o "$WRAPPER"
chmod +x "$WRAPPER"

# Install Termux Bridge launcher (antigravity-x11) & menu shortcut (antigravity-menu)
if [ -f "$SCRIPT_DIR/termux-bridge/antigravity-x11" ]; then
    cp -f "$SCRIPT_DIR/termux-bridge/antigravity-x11" "$BRIDGE_BIN"
    chmod +x "$BRIDGE_BIN"
fi

if [ -f "$SCRIPT_DIR/antigravity.sh" ]; then
    cat > "$PREFIX/bin/antigravity-menu" <<EOF
#!$PREFIX/bin/bash
exec "$SCRIPT_DIR/antigravity.sh" "\$@"
EOF
    chmod +x "$PREFIX/bin/antigravity-menu"
fi

# 7. Standard XDG / XFCE / i-HakLab desktop launcher integration + verification
msg_step "7/7" "Registering X11 & optional XFCE/i-HakLab launchers & verifying..." \
               "Registrando lanzadores X11 (y soporte opcional XFCE / i-HakLab) y verificando..."
mkdir -p "$PREFIX/share/applications" "$HOME/Desktop"
DESKTOP_ENTRY="$PREFIX/share/applications/antigravity.desktop"
cat > "$DESKTOP_ENTRY" <<'EOF'
[Desktop Entry]
Version=1.0
Name=Antigravity IDE
GenericName=Agentic Code Editor
GenericName[es]=Editor de Código Agéntico
Comment=Google Antigravity IDE (Native ARM64 glibc for Termux:X11)
Comment[es]=Google Antigravity IDE (Ejecución nativa ARM64 glibc en Termux:X11)
Exec=antigravity-x11 %F
Icon=antigravity
Terminal=false
Type=Application
StartupNotify=true
StartupWMClass=Antigravity
Categories=Development;IDE;TextEditor;
EOF
chmod +x "$DESKTOP_ENTRY"
cp -f "$DESKTOP_ENTRY" "$HOME/Desktop/antigravity.desktop" 2>/dev/null || true
chmod +x "$HOME/Desktop/antigravity.desktop" 2>/dev/null || true

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$PREFIX/share/applications" >/dev/null 2>&1 || true
fi

MISSING_LIBS="$("$GLIBC_LOADER" --library-path "$AGY_DIR:$VENDOR_LIB_DIR:$PREFIX/glibc/lib" --list "$AGY_DIR/antigravity.real" 2>&1 | grep "not found" || true)"
if [ -n "$MISSING_LIBS" ]; then
    msg_warn "Some shared libraries reported missing:" \
             "Algunas bibliotecas compartidas reportaron faltar:"
    echo "$MISSING_LIBS"
fi

VER_OUT="$("$WRAPPER" --version 2>/dev/null | head -n 1 || true)"
if [ -n "$VER_OUT" ]; then
    msg_ok "Google Antigravity IDE (Electron $VER_OUT) installed! Run 'antigravity-menu' or 'antigravity-x11'." \
           "¡Google Antigravity IDE (Electron $VER_OUT) instalado! Ejecuta 'antigravity-menu' o 'antigravity-x11'."
else
    msg_err "Antigravity verification failed." \
            "Falló la verificación de Antigravity."
    exit 1
fi

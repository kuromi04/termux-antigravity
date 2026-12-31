<p align="center">
  <img src="docs/assets/repo_banner.svg" alt="Termux-Antigravity Banner by kuromi04" width="100%" />
</p>

<p align="center">
  <img src="docs/assets/antigravity_logo.svg" alt="Termux-Antigravity Logo" width="118" />
</p>

<h1 align="center">Termux-Antigravity · Native ARM64 Edition</h1>

<p align="center">
  <strong>Google Antigravity IDE natively on Android ARM64 · by <a href="https://github.com/kuromi04">@kuromi04</a></strong><br/>
  <code>Native glibc Runtime</code> · <code>Standalone Termux:X11</code> · <code>VA39 Kernel Patch</code> · <code>Optional XFCE / i-HakLab Integration</code>
</p>

<p align="center">
  <strong>🇺🇸 English</strong> &nbsp;|&nbsp; <a href="README.es.md">🇪🇸 Español</a>
</p>

<p align="center">
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-a855f7?style=for-the-badge&logo=opensourceinitiative&logoColor=white" alt="MIT License" />
  </a>
  <img src="https://img.shields.io/badge/Platform-Android%20ARM64-34d399?style=for-the-badge&logo=android&logoColor=090812" alt="Android ARM64" />
  <img src="https://img.shields.io/badge/Runtime-Native%20glibc-38bdf8?style=for-the-badge&logo=linux&logoColor=090812" alt="Native glibc" />
  <img src="https://img.shields.io/badge/Display-Termux:X11-6366f1?style=for-the-badge&logo=gnometerminal&logoColor=white" alt="Termux:X11" />
</p>

**`Termux-Antigravity`** brings **Google Antigravity IDE** directly to Android ARM64 devices using Termux's native **`glibc`** runtime, **`DT_RPATH`** ELF isolation, and **39-bit Virtual Address Space (`VA39`)** adaptation. It works **100% out of the box on any clean Termux + Termux:X11 installation** (no desktop environment or external suite required), while also providing automatic desktop menu integration if you use **XFCE4** or the **i-HakLab (`termux-desktop-xfce` / `desktop`)** ecosystem.

---

## ✨ Key Highlights

- **⚡ 100% Native ARM64 Execution:** Runs directly on the Android Linux kernel via `$PREFIX/glibc/lib/ld-linux-aarch64.so.1` with zero container virtualization overhead.
- **🚀 Works Standalone on Clean Termux:** Includes its own **`termux-bridge` (`antigravity-x11`)** and **Interactive Control Center (`antigravity-menu`)** that automatically manage `Termux:X11`, `PulseAudio`, and a lightweight compositor-free `xfwm4` window manager—nothing else required.
- **🖥️ Optional XFCE4 & i-HakLab (`desktop`) Ecosystem Support:**
  - Automatically installs a standard XDG launcher (`$PREFIX/share/applications/antigravity.desktop`) and `~/Desktop` shortcut.
  - If you use **i-HakLab** (`termux-desktop-xfce`, started via `desktop` or `i-Haklab desktop`) or standard Termux XFCE (`startxfce4`), **Antigravity IDE** appears directly inside **Applications → Development → Antigravity IDE** and attaches automatically to your active `:0` session.
- **🧠 Android VA39 Language Server Adaptation:** Automatically patches the embedded Go/TCMalloc `language_server_linux_arm` binary so it runs cleanly on 39-bit virtual address space Android kernels without memory allocation faults.
- **🔤 Crisp DejaVu Fontconfig Isolation:** Bundles a dedicated `fonts.conf` backed by `ttf-dejavu-glibc` so Android's numeric-only `/system/fonts/AndroidClock.ttf` never hides UI text.

---

## ⚡ Quick Installation

### Option A — One-Line Bootstrap (Clean Termux or i-HakLab)
Paste and run in Termux:

```bash
curl -fsSL -H 'Cache-Control: no-cache' -o installantigravity.sh \
  https://raw.githubusercontent.com/kuromi04/termux-antigravity/main/installantigravity.sh \
  && chmod +x installantigravity.sh \
  && ./installantigravity.sh \
  && rm -f installantigravity.sh
```

### Option B — Clone Repository
```bash
git clone https://github.com/kuromi04/termux-antigravity.git
cd termux-antigravity
chmod +x install.sh antigravity.sh start-gui.sh stop-gui.sh termux-bridge/antigravity-x11
./install.sh
```

---

## 🚀 Usage Modes

### Mode 1 — Interactive Control Center (`antigravity-menu`) *(Default for All Termux Users)*
Works on **any standard Termux installation** without needing XFCE or i-HakLab:

```bash
antigravity-menu                # Or ./antigravity.sh inside the repository
```

| Option | Action |
| :---: | --- |
| **`1`** | 🚀 Launch Antigravity IDE on `Termux:X11` (or attach to an active X11 desktop if running) |
| **`2`** | 📂 Open a specific folder or project workspace in Antigravity |
| **`3`** | 🔄 Install or update Google Antigravity IDE to the latest official ARM64 release |
| **`4`** | 🧹 Stop Antigravity cleanly (preserves an active XFCE session if one is open) |
| **`5`** | 🩺 Run full system diagnostics (`glibc` linking, X11 socket, VA39 Language Server, CLI self-test) |
| **`6`** | 📜 Inspect runtime logs (`~/.antigravity_gui.log`) |
| **`7`** | ⚡ Switch graphics backend between **SwiftShader** and **VirGL GPU** (`virpipe`) |
| **`8`** | 🌐 Toggle interface language (**English** / **Español**) |
| **`9`** | 🗑️ Cleanly uninstall Antigravity binaries and shortcuts |

### Mode 2 — Direct Standalone Launcher (`antigravity-x11`) *(No Desktop Suite Required)*
Launch Antigravity IDE directly into `Termux:X11` from any directory:
```bash
antigravity-x11                 # Auto-starts Termux:X11 + audio + xfwm4 and opens Antigravity
antigravity-x11 ~/my-project    # Opens a specific project folder directly
```

### Mode 3 — Inside an Existing Graphical Desktop *(Optional: i-HakLab `desktop` or Standard XFCE)*
> **Note:** The `desktop` command belongs to **`termux-desktop-xfce`** from the **[i-HakLab (`ivam3/termux-packages`)](https://github.com/ivam3/termux-packages)** ecosystem (it is **not** required to use `Termux-Antigravity`, which works standalone via Modes 1 & 2 above).

- **If you have i-HakLab (`termux-desktop-xfce`) installed:**
  1. Start your graphical desktop with `desktop` (or `i-Haklab desktop`).
  2. In **Termux:X11**, click **Applications → Development → Antigravity IDE** (or the **Antigravity IDE** desktop icon, or run `antigravity-x11`).
- **If you use standard Termux XFCE4 (without i-HakLab):**
  1. Start your XFCE session (e.g. `termux-x11 :0 -xstartup "dbus-launch --exit-with-session xfce4-session"`).
  2. Launch **Antigravity IDE** directly from the XFCE Applications menu (`Development → Antigravity IDE`).

### Direct CLI Subcommands
```bash
antigravity --version           # Print Electron / IDE build metadata (headless)
./antigravity.sh start [path]   # Start GUI session via CLI
./antigravity.sh stop           # Stop GUI session cleanly
./antigravity.sh doctor         # Run full health check
./antigravity.sh logs           # Tail GUI logs
```

---

## 🏗️ Repository Structure & Architecture

```text
termux-antigravity/
├── antigravity.sh                  # Interactive Bilingual Control Center & CLI subcommands
├── install.sh                      # Native ARM64 glibc + VA39 + DejaVu Fontconfig installer
├── installantigravity.sh           # One-line bootstrapper
├── start-gui.sh                    # Wrapper delegating to termux-bridge/antigravity-x11
├── stop-gui.sh                     # Smart session cleanup (preserves XFCE if running)
├── termux-bridge/
│   └── antigravity-x11             # Standalone Termux:X11 & optional XFCE (:0) bridge
└── docs/
    └── assets/
        ├── repo_banner.svg         # Repository header artwork
        └── antigravity_logo.svg    # Scalable application & README emblem
```

```mermaid
flowchart TD
    A["Clean Termux CLI (Standalone)"] --> C["antigravity-menu / antigravity-x11"]
    B["Optional XFCE4 / i-HakLab 'desktop' (:0)"] --> C
    C --> D["Native C Bootstrapper ($PREFIX/bin/antigravity)"]
    D --> E["antigravity.real (glibc ld-linux-aarch64.so.1 + DT_RPATH)"]
    E --> F["Language Server (VA39 39-bit Kernel Adapted)"]
    E --> G["Isolated DejaVu Fontconfig + Adwaita Dark"]
    G --> H["Fluid Termux:X11 Window (SwiftShader / VirGL GPU)"]
```

---

## 📋 System Requirements

| Component | Minimum | Recommended |
| --- | --- | --- |
| **Architecture** | Android **ARM64 (`aarch64`)** | Android **ARM64 (`aarch64`)** |
| **SoC** | Snapdragon 700 / Helio G85 | Snapdragon 8+ Gen 1 / Dimensity 8200+ |
| **RAM** | 6 GB | 8 GB+ |
| **Free Storage** | 3 GB | 6 GB |
| **Android Version** | Android 10+ | Android 12+ |

**Required Android Apps:**
- **[Termux](https://github.com/termux/termux-app/releases)** *(GitHub / F-Droid release — do not mix with Play Store builds)*
- **[Termux:X11](https://github.com/termux/termux-x11/releases)** *(Companion X11 display surface)*

*(Optional)* Compatible out of the box with **[i-HakLab](https://github.com/ivam3/i-Haklab)** / `termux-desktop-xfce` if installed, **not required**.

---

## 🔧 Troubleshooting

- **Termux:X11 shows a black screen before launching:**  
  `Termux:X11` stays black whenever no X11 client is connected. Run `antigravity-menu` (Option **`1`**) or `antigravity-x11`, then switch to the **Termux:X11** Android app.
- **`desktop: command not found`:**  
  `desktop` is an optional command exclusive to `termux-desktop-xfce` (i-HakLab). On standard Termux, launch Antigravity directly with **`antigravity-menu`** or **`antigravity-x11`**.
- **Verify installation health:**  
  Run `./antigravity.sh doctor` to confirm `0 missing` glibc libraries, VA39 Language Server readiness, and X11 display detection.

---

## 💜 Credits

- **[ivam3](https://github.com/ivam3)** — Guidance and optional compatibility with the **ivam3bycinderella / i-HakLab** ecosystem.
- **Termux & `glibc-packages` Maintainers** — Native ARM64 `glibc` toolchain and X11 packages on Android.
- Crafted with 💜 by **[@maka0024 · kuromi04](https://github.com/kuromi04)**

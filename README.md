<p align="center">
  <img src="docs/assets/repo_banner.svg" alt="Termux-Antigravity Banner by kuromi04" width="100%" />
</p>

<p align="center">
  <img src="docs/assets/antigravity_logo.svg" alt="Termux-Antigravity Logo" width="118" />
</p>

<h1 align="center">Termux-Antigravity · Native ARM64 Edition</h1>

<p align="center">
  <strong>Google Antigravity IDE natively on Android ARM64 · by <a href="https://github.com/kuromi04">@kuromi04</a></strong><br/>
  <code>Native glibc Runtime</code> · <code>Termux:X11</code> · <code>XFCE Desktop (:0)</code> · <code>VA39 Kernel Patch</code> · <code>VirGL / SwiftShader</code>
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
  <img src="https://img.shields.io/badge/Display-Termux:X11%20%7C%20XFCE-6366f1?style=for-the-badge&logo=xfce&logoColor=white" alt="Termux:X11 XFCE" />
</p>

**`Termux-Antigravity`** brings **Google Antigravity IDE** directly to Android ARM64 devices using Termux's native **`glibc`** runtime, **`DT_RPATH`** ELF isolation, and **39-bit Virtual Address Space (`VA39`)** adaptation. It integrates seamlessly with both an active **XFCE `desktop` (`DISPLAY=:0`)** session and standalone **`Termux:X11`** windows through a dedicated **`termux-bridge` (`antigravity-x11`)** launcher.

---

## ✨ Key Highlights

- **⚡ 100% Native ARM64 Execution:** Runs directly on the Android Linux kernel via `$PREFIX/glibc/lib/ld-linux-aarch64.so.1` with zero container virtualization overhead.
- **🖥️ Native `desktop` (XFCE4) & Standalone `Termux:X11` Integration:**
  - Automatically registers **Antigravity IDE** in the **XFCE Applications Menu (`Development → Antigravity IDE`)** and places a shortcut on **`~/Desktop`**.
  - Running `desktop` opens XFCE on `:0`, where you can click **Antigravity IDE** or run `antigravity-x11` from any terminal.
  - Running `antigravity-x11` (or `./antigravity.sh`) without `desktop` automatically starts `Termux:X11`, `PulseAudio`, and a compositor-free `xfwm4` window manager.
- **🧠 Android VA39 Language Server Adaptation:** Automatically patches the embedded Go/TCMalloc `language_server_linux_arm` binary so it runs cleanly on 39-bit virtual address space Android kernels without memory allocation faults.
- **🔤 Crisp DejaVu Fontconfig Isolation:** Bundles a dedicated `fonts.conf` backed by `ttf-dejavu-glibc` so Android's numeric-only `/system/fonts/AndroidClock.ttf` never masks UI labels.
- **🎛️ Interactive Bilingual Control Center (`antigravity-menu` / `./antigravity.sh`):** Live status dashboard showing IDE version, process health, active X11 display (`:0 (desktop)` / `:1`), audio server, graphics backend toggle (**SwiftShader** / **VirGL GPU**), diagnostics (`doctor`), and log viewer.

---

## ⚡ Quick Installation

### Option A — One-Line Bootstrap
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

### Mode 1 — Inside XFCE `desktop` *(Recommended Desktop Workflow)*
1. Start your Termux XFCE desktop as usual:
   ```bash
   desktop
   ```
2. Open **Google Antigravity IDE** directly from:
   - **Applications Menu → Development → Antigravity IDE**
   - The **Antigravity IDE** icon on your XFCE Desktop
   - Or any terminal via `antigravity-x11` (automatically attaches to `DISPLAY=:0` and reuses `desktop` audio).

### Mode 2 — Standalone `Termux:X11` Bridge (`antigravity-x11`)
Launch Antigravity directly without starting a full desktop session:
```bash
antigravity-x11                 # Open Antigravity IDE on Termux:X11
antigravity-x11 ~/my-project    # Open a specific project folder
```

### Mode 3 — Interactive Control Center (`antigravity-menu`)
```bash
antigravity-menu                # Or ./antigravity.sh inside the repo
```

| Option | Action |
| :---: | --- |
| **`1`** | 🚀 Launch Antigravity IDE on active `desktop` (`:0`) or standalone `Termux:X11` |
| **`2`** | 📂 Open a specific folder or project workspace in Antigravity |
| **`3`** | 🔄 Install or update Google Antigravity IDE to the latest official ARM64 release |
| **`4`** | 🧹 Stop Antigravity cleanly (preserves XFCE `desktop` if active) |
| **`5`** | 🩺 Run full system diagnostics (`glibc` linking, X11 socket, VA39 Language Server, CLI self-test) |
| **`6`** | 📜 Inspect runtime logs (`~/.antigravity_gui.log`) |
| **`7`** | ⚡ Switch graphics backend between **SwiftShader** and **VirGL GPU** (`virpipe`) |
| **`8`** | 🌐 Toggle interface language (**English** / **Español**) |
| **`9`** | 🗑️ Cleanly uninstall Antigravity binaries and desktop shortcuts |

### Direct CLI Commands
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
├── stop-gui.sh                     # Smart session cleanup (preserves XFCE 'desktop' if running)
├── termux-bridge/
│   └── antigravity-x11             # Termux:X11 & XFCE 'desktop' (:0) bridge with VirGL/SwiftShader
└── docs/
    └── assets/
        ├── repo_banner.svg         # Repository header artwork
        └── antigravity_logo.svg    # Scalable application & README emblem
```

```mermaid
flowchart TD
    A["Termux CLI / XFCE 'desktop' (:0)"] --> B["antigravity-x11 (Termux Bridge)"]
    A --> C["antigravity-menu (Control Center)"]
    C --> B
    B --> D["Native C Bootstrapper ($PREFIX/bin/antigravity)"]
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

---

## 🔧 Troubleshooting

- **Termux:X11 shows a black screen before launching:**  
  `Termux:X11` stays black whenever no X11 client is connected. Run `desktop` (for full XFCE) or `antigravity-x11` (for standalone Antigravity), then switch to the **Termux:X11** Android app.
- **Verify installation health:**  
  Run `./antigravity.sh doctor` to confirm `0 missing` glibc libraries, VA39 Language Server readiness, and X11 display detection.
- **Graphics driver compatibility:**  
  **SwiftShader** is enabled by default for universal stability across Mali, Adreno, and Xclipse GPUs. You can toggle experimental **VirGL GPU** mode anytime with option **`7`** in `antigravity-menu`.

---

## 💜 Credits

- **[ivam3](https://github.com/ivam3)** — Guidance and the **ivam3bycinderella** Termux ecosystem.
- **Termux & `glibc-packages` Maintainers** — Native ARM64 `glibc` toolchain and X11 packages on Android.
- Crafted with 💜 by **[@maka0024 · kuromi04](https://github.com/kuromi04)**

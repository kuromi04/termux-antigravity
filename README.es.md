<p align="center">
  <img src="docs/assets/repo_banner.svg" alt="Termux-Antigravity Banner by kuromi04" width="100%" />
</p>

<p align="center">
  <img src="docs/assets/antigravity_logo.svg" alt="Termux-Antigravity Logo" width="118" />
</p>

<h1 align="center">Termux-Antigravity · Edición Nativa ARM64</h1>

<p align="center">
  <strong>Google Antigravity IDE de forma 100% nativa en Android ARM64 · por <a href="https://github.com/kuromi04">@kuromi04</a></strong><br/>
  <code>Runtime glibc Nativo</code> · <code>Termux:X11</code> · <code>Escritorio XFCE (:0)</code> · <code>Parche VA39</code> · <code>VirGL / SwiftShader</code>
</p>

<p align="center">
  <a href="README.md">🇺🇸 English</a> &nbsp;|&nbsp; <strong>🇪🇸 Español</strong>
</p>

<p align="center">
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/Licencia-MIT-a855f7?style=for-the-badge&logo=opensourceinitiative&logoColor=white" alt="MIT License" />
  </a>
  <img src="https://img.shields.io/badge/Plataforma-Android%20ARM64-34d399?style=for-the-badge&logo=android&logoColor=090812" alt="Android ARM64" />
  <img src="https://img.shields.io/badge/Runtime-glibc%20Nativo-38bdf8?style=for-the-badge&logo=linux&logoColor=090812" alt="Native glibc" />
  <img src="https://img.shields.io/badge/ Entorno-Termux:X11%20%7C%20XFCE-6366f1?style=for-the-badge&logo=xfce&logoColor=white" alt="Termux:X11 XFCE" />
</p>

**`Termux-Antigravity`** ejecuta **Google Antigravity IDE** directamente sobre el kernel Linux de dispositivos Android ARM64 utilizando el runtime **`glibc`** nativo de Termux, aislamiento ELF mediante **`DT_RPATH`** y adaptación de memoria virtual de 39 bits (**`VA39`**). Se integra de forma transparente tanto con el escritorio **XFCE (`desktop` en `DISPLAY=:0`)** como en ventana dedicada sobre **`Termux:X11`** mediante su propio puente **`termux-bridge` (`antigravity-x11`)**.

---

## ✨ Características Principales

- **⚡ Ejecución 100% Nativa ARM64:** Corre directamente con `$PREFIX/glibc/lib/ld-linux-aarch64.so.1` sin contenedores ni capas intermedias pesadas.
- **🖥️ Integración Total con el comando `desktop` (XFCE4) y `Termux:X11`:**
  - Registra automáticamente **Antigravity IDE** en el **Menú de Aplicaciones de XFCE (`Desarrollo → Antigravity IDE`)** y crea acceso directo en **`~/Desktop`**.
  - Si abres tu interfaz con `desktop`, Antigravity detecta `DISPLAY=:0`, reutiliza el audio activo de XFCE y abre al instante con un toque desde el menú o con `antigravity-x11`.
  - Si lo lanzas sin `desktop`, `antigravity-x11` inicia automáticamente `Termux:X11`, `PulseAudio` y `xfwm4` sin compositor para máxima fluidez.
- **🧠 Adaptación Kernel Android VA39:** Parchea automáticamente `language_server_linux_arm` (Go/TCMalloc) para operar sin fallos de memoria en kernels Android de 39 bits.
- **🔤 Tipografía Nítida DejaVu (`Fontconfig` Aislado):** Configura un `fonts.conf` dedicado con `ttf-dejavu-glibc` para evitar que `/system/fonts/AndroidClock.ttf` oculte textos de botones y menús.
- **🎛️ Centro de Control Interactivo Bilingüe (`antigravity-menu` / `./antigravity.sh`):** Barra de estado en vivo con versión instalada, estado de procesos, pantalla X11 activa (`:0 (desktop)` / `:1`), audio, cambio de motor gráfico (**SwiftShader** / **VirGL GPU**), autodiagnóstico (`doctor`) y visor de logs.

---

## ⚡ Instalación Rápida

### Opción A — Comando Único en Termux
```bash
curl -fsSL -H 'Cache-Control: no-cache' -o installantigravity.sh \
  https://raw.githubusercontent.com/kuromi04/termux-antigravity/main/installantigravity.sh \
  && chmod +x installantigravity.sh \
  && ./installantigravity.sh \
  && rm -f installantigravity.sh
```

### Opción B — Clonando el Repositorio
```bash
git clone https://github.com/kuromi04/termux-antigravity.git
cd termux-antigravity
chmod +x install.sh antigravity.sh start-gui.sh stop-gui.sh termux-bridge/antigravity-x11
./install.sh
```

---

## 🚀 Modos de Uso

### Modo 1 — Dentro del Escritorio XFCE (`desktop`) *(Recomendado)*
1. Inicia tu escritorio gráfico habitual en Termux:
   ```bash
   desktop
   ```
2. Abre **Google Antigravity IDE** desde cualquiera de estos puntos:
   - **Menú de Aplicaciones → Desarrollo → Antigravity IDE**
   - El icono **Antigravity IDE** en el Escritorio de XFCE
   - O ejecutando `antigravity-x11` desde cualquier terminal.

### Modo 2 — Ventana Directa `Termux:X11` (`antigravity-x11`)
Abre Antigravity directamente sin levantar el escritorio XFCE completo:
```bash
antigravity-x11                 # Inicia Antigravity IDE en Termux:X11
antigravity-x11 ~/mi-proyecto   # Abre directamente una carpeta o repositorio
```

### Modo 3 — Centro de Control Interactivo (`antigravity-menu`)
```bash
antigravity-menu                # O ./antigravity.sh dentro del repositorio
```

| Opción | Función |
| :---: | --- |
| **`1`** | 🚀 Iniciar Antigravity IDE en `desktop` (`:0`) o `Termux:X11` independiente |
| **`2`** | 📂 Abrir una carpeta o proyecto específico en Antigravity |
| **`3`** | 🔄 Instalar o actualizar Google Antigravity IDE a la última versión ARM64 oficial |
| **`4`** | 🧹 Detener Antigravity limpiamente (conserva tu sesión XFCE `desktop` si está abierta) |
| **`5`** | 🩺 Diagnóstico completo del sistema (enlace `glibc`, socket X11, servidor VA39 y test CLI) |
| **`6`** | 📜 Ver registro de ejecución (`~/.antigravity_gui.log`) |
| **`7`** | ⚡ Alternar motor gráfico entre **SwiftShader** y **VirGL GPU** (`virpipe`) |
| **`8`** | 🌐 Cambiar idioma de la interfaz (**Español** / **English**) |
| **`9`** | 🗑️ Desinstalar Antigravity y limpiar accesos directos |

---

## 🏗️ Estructura del Proyecto

```text
termux-antigravity/
├── antigravity.sh                  # Centro de Control interactivo bilingüe y subcomandos CLI
├── install.sh                      # Instalador nativo ARM64 glibc + VA39 + Fontconfig DejaVu
├── installantigravity.sh           # Instalador rápido de una línea
├── start-gui.sh                    # Lanzador conectado a termux-bridge/antigravity-x11
├── stop-gui.sh                     # Cierre inteligente (protege la sesión XFCE 'desktop')
├── termux-bridge/
│   └── antigravity-x11             # Puente para Termux:X11 y XFCE 'desktop' (:0) estilo obs-virgl
└── docs/
    └── assets/
        ├── repo_banner.svg         # Banner vectorial oficial del repositorio
        └── antigravity_logo.svg    # Emblema vectorial escalable para XFCE y documentación
```

---

## 📋 Requisitos del Sistema

| Componente | Mínimo | Recomendado |
| --- | --- | --- |
| **Arquitectura** | Android **ARM64 (`aarch64`)** | Android **ARM64 (`aarch64`)** |
| **Procesador (SoC)** | Snapdragon 700 / Helio G85 | Snapdragon 8+ Gen 1 / Dimensity 8200+ |
| **Memoria RAM** | 6 GB | 8 GB o superior |
| **Espacio Libre** | 3 GB | 6 GB |
| **Versión de Android** | Android 10+ | Android 12+ |

**Aplicaciones Requeridas en Android:**
- **[Termux](https://github.com/termux/termux-app/releases)** *(Versión de GitHub / F-Droid — no mezclar con Play Store)*
- **[Termux:X11](https://github.com/termux/termux-x11/releases)** *(Superficie gráfica X11 para Android)*

---

## 💜 Créditos

- **[ivam3](https://github.com/ivam3)** — Guía y ecosistema **ivam3bycinderella** para Termux.
- **Comunidad de Termux & `glibc-packages`** — Toolchain `glibc` ARM64 y servidor X11 en Android.
- Desarrollado con 💜 por **[@maka0024 · kuromi04](https://github.com/kuromi04)**

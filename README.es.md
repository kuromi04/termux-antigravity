<p align="center">
  <img src="docs/assets/repo_banner.svg" alt="Termux-Antigravity Banner by kuromi04" width="100%" />
</p>

<p align="center">
  <img src="docs/assets/antigravity_logo.svg" alt="Termux-Antigravity Logo" width="118" />
</p>

<h1 align="center">Termux-Antigravity · Edición Nativa ARM64</h1>

<p align="center">
  <strong>Google Antigravity IDE de forma 100% nativa en Android ARM64 · por <a href="https://github.com/kuromi04">@kuromi04</a></strong><br/>
  <code>Runtime glibc Nativo</code> · <code>Termux:X11 Autónomo</code> · <code>Parche VA39</code> · <code>Integración Opcional XFCE / i-HakLab</code>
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
  <img src="https://img.shields.io/badge/Pantalla-Termux:X11-6366f1?style=for-the-badge&logo=gnometerminal&logoColor=white" alt="Termux:X11" />
</p>

**`Termux-Antigravity`** ejecuta **Google Antigravity IDE** directamente sobre el kernel Linux de dispositivos Android ARM64 utilizando el runtime **`glibc`** nativo de Termux, aislamiento ELF mediante **`DT_RPATH`** y adaptación de memoria virtual de 39 bits (**`VA39`**). Funciona **100% de forma autónoma en cualquier instalación limpia de Termux + Termux:X11** (sin requerir escritorios completos ni suites externas), e incluye integración automática de iconos y menús si utilizas **XFCE4** o el ecosistema **i-HakLab (`termux-desktop-xfce` / comando `desktop`)**.

---

## ✨ Características Principales

- **⚡ Ejecución 100% Nativa ARM64:** Corre directamente con `$PREFIX/glibc/lib/ld-linux-aarch64.so.1` sin contenedores ni capas intermedias pesadas.
- **🚀 Autónomo en Cualquier Termux Limpio:** Incluye su propio puente **`termux-bridge` (`antigravity-x11`)** y el **Centro de Control Interactivo (`antigravity-menu`)** que levantan automáticamente `Termux:X11`, `PulseAudio` y el gestor de ventanas ligero `xfwm4` sin necesitar nada más.
- **🖥️ Integración Opcional con XFCE4 y Ecosistema i-HakLab (`desktop`):**
  - Registra automáticamente el lanzador estándar `$PREFIX/share/applications/antigravity.desktop` y el acceso directo en `~/Desktop`.
  - Si tienes instalado **i-HakLab** (`termux-desktop-xfce`, que se abre con el comando `desktop` o `i-Haklab desktop`) o cualquier escritorio XFCE estándar, **Antigravity IDE** aparece automáticamente en **Menú de Aplicaciones → Desarrollo → Antigravity IDE** y se conecta a tu pantalla `:0` activa.
- **🧠 Adaptación Kernel Android VA39:** Parchea automáticamente `language_server_linux_arm` (Go/TCMalloc) para operar sin fallos de memoria en kernels Android de 39 bits.
- **🔤 Tipografía Nítida DejaVu (`Fontconfig` Aislado):** Configura un `fonts.conf` dedicado con `ttf-dejavu-glibc` para evitar que `/system/fonts/AndroidClock.ttf` oculte textos de botones y menús.

---

## ⚡ Instalación Rápida

### Opción A — Comando Único (Termux Limpio o con i-HakLab)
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

### Modo 1 — Centro de Control Interactivo (`antigravity-menu`) *(Universal para todo usuario de Termux)*
Funciona en **cualquier Termux estándar** sin necesitar XFCE completo ni i-HakLab:

```bash
antigravity-menu                # O ./antigravity.sh dentro del repositorio
```

| Opción | Función |
| :---: | --- |
| **`1`** | 🚀 Iniciar Antigravity IDE en `Termux:X11` (o conectarse al escritorio X11 si ya está abierto) |
| **`2`** | 📂 Abrir una carpeta o proyecto específico en Antigravity |
| **`3`** | 🔄 Instalar o actualizar Google Antigravity IDE a la última versión ARM64 oficial |
| **`4`** | 🧹 Detener Antigravity limpiamente (conserva la sesión XFCE si estuviera activa) |
| **`5`** | 🩺 Diagnóstico completo del sistema (enlace `glibc`, socket X11, servidor VA39 y test CLI) |
| **`6`** | 📜 Ver registro de ejecución (`~/.antigravity_gui.log`) |
| **`7`** | ⚡ Alternar motor gráfico entre **SwiftShader** y **VirGL GPU** (`virpipe`) |
| **`8`** | 🌐 Cambiar idioma de la interfaz (**Español** / **English**) |
| **`9`** | 🗑️ Desinstalar Antigravity y limpiar accesos directos |

### Modo 2 — Lanzamiento Directo Autónomo (`antigravity-x11`) *(Sin requerir escritorio)*
Abre Antigravity IDE directamente en `Termux:X11` desde cualquier directorio:
```bash
antigravity-x11                 # Levanta Termux:X11 + audio + xfwm4 y abre Antigravity
antigravity-x11 ~/mi-proyecto   # Abre directamente una carpeta o repositorio
```

### Modo 3 — Dentro de un Escritorio Gráfico *(Opcional: Ecosistema i-HakLab `desktop` o XFCE4)*
> **Nota importante:** El comando `desktop` pertenece al paquete **`termux-desktop-xfce`** del ecosistema **[i-HakLab (`ivam3/termux-packages`)](https://github.com/ivam3/termux-packages)**. **No es obligatorio** tener i-HakLab para usar `Termux-Antigravity` (los Modos 1 y 2 funcionan en Termux puro), pero si ya usas i-HakLab se integra de forma nativa:

- **Si tienes instalado i-HakLab (`termux-desktop-xfce`):**
  1. Inicia tu entorno gráfico completo con `desktop` (o `i-Haklab desktop`).
  2. En **Termux:X11**, abre **Menú de Aplicaciones → Desarrollo → Antigravity IDE**, toca el icono **Antigravity IDE** en el Escritorio, o ejecuta `antigravity-x11`.
- **Si usas XFCE4 estándar en Termux (sin i-HakLab):**
  1. Inicia tu sesión XFCE habitual (por ejemplo `termux-x11 :0 -xstartup "dbus-launch --exit-with-session xfce4-session"`).
  2. Abre **Antigravity IDE** directamente desde el menú de aplicaciones de XFCE (`Desarrollo → Antigravity IDE`).

---

## 🏗️ Estructura del Proyecto

```text
termux-antigravity/
├── antigravity.sh                  # Centro de Control interactivo bilingüe y subcomandos CLI
├── install.sh                      # Instalador nativo ARM64 glibc + VA39 + Fontconfig DejaVu
├── installantigravity.sh           # Instalador rápido de una línea
├── start-gui.sh                    # Lanzador conectado a termux-bridge/antigravity-x11
├── stop-gui.sh                     # Cierre inteligente (protege sesiones XFCE activas)
├── termux-bridge/
│   └── antigravity-x11             # Puente autónomo para Termux:X11 y escritorios XFCE (:0)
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

*(Opcional)* Compatible automáticamente con **[i-HakLab](https://github.com/ivam3/i-Haklab)** / `termux-desktop-xfce` si está instalado, **sin ser un requisito**.

---

## 🔧 Solución de Problemas

- **Termux:X11 muestra pantalla negra antes de iniciar:**  
  `Termux:X11` permanece en negro mientras ningún cliente X11 se haya conectado. Ejecuta `antigravity-menu` (Opción **`1`**) o `antigravity-x11` y luego cambia a la app **Termux:X11**.
- **`desktop: command not found`:**  
  El comando `desktop` es exclusivo de los usuarios que tienen instalado `termux-desktop-xfce` (ecosistema **i-HakLab**). Si usas Termux estándar sin i-HakLab, inicia siempre con **`antigravity-menu`** o **`antigravity-x11`**.
- **Verificar salud de la instalación:**  
  Ejecuta `./antigravity.sh doctor` para comprobar que las bibliotecas `glibc` reporten `0 faltantes`, el servidor VA39 esté activo y el socket X11 responda.

---

## 💜 Créditos

- **[ivam3](https://github.com/ivam3)** — Guía y compatibilidad opcional con el ecosistema **ivam3bycinderella / i-HakLab**.
- **Comunidad de Termux & `glibc-packages`** — Toolchain `glibc` ARM64 y servidor X11 en Android.
- Desarrollado con 💜 por **[@maka0024 · kuromi04](https://github.com/kuromi04)**

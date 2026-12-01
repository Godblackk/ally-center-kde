<div align="right">
  <a href="README.md">🇪🇸 Leer en Español</a>
</div>

<div align="center">
  <img src="org.ally.nativecontrol/contents/icons/logo-ally.png" alt="Ally Native Control Logo" width="128"/>
  <h1>Ally Native Control</h1>
  <p><b>Native, lightweight, and unified control center for ASUS ROG Ally (Z1 / Z1 Extreme / Ally X) on KDE Plasma 6 and Gaming Mode (SteamOS / Bazzite / CachyOS).</b></p>

  ![Plasma 6](https://img.shields.io/badge/KDE-Plasma%206-1d99f3?style=flat-square&logo=kde)
  ![Hardware](https://img.shields.io/badge/Hardware-ASUS%20ROG%20Ally-ff0033?style=flat-square&logo=asus)
  ![License](https://img.shields.io/badge/License-GPLv3-green?style=flat-square)
  ![Languages](https://img.shields.io/badge/Languages-EN%20%7C%20ES-orange?style=flat-square)
</div>

---

## 📖 Overview

**Ally Native Control** is a native widget built with QML and Python specifically designed to replace heavy tools or fragmented interfaces on Linux. It allows you to manage power limits, thermal fan curves, battery charging thresholds, and automatic per-game profiles both from the system tray in **Desktop Mode** and directly inside the Quick Access Menu (QAM) of **Gaming Mode (Steam Big Picture / Gamepad UI)**, leveraging official Linux kernel interfaces (`asus-armoury` / `asus-nb-wmi`).

---

### 📸 Screenshots

### 🎮 Gaming Mode (Native QAM Integration)

<div align="center">
<table>
  <tr>
    <td align="center"><b>Power & TDP</b></td>
    <td align="center"><b>Thermal Curve (Cascade)</b></td>
    <td align="center"><b>RGB Lighting</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/game-tdp-manual.png" width="230"></td>
    <td><img src="docs/capturas/game-venti-perso-cascada.png" width="230"></td>
    <td><img src="docs/capturas/game-rgb-fijo.png" width="230"></td>
  </tr>
</table>
</div>

<details>
<summary><b>📂 View more Gaming Mode screenshots (8 additional images)</b></summary>
<br>
<div align="center">
<table>
  <tr>
    <td align="center"><b>Power Profiles</b></td>
    <td align="center"><b>Fans (Modes)</b></td>
    <td align="center"><b>BIOS Mode</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/game-tdp-perfiles.png" width="230"></td>
    <td><img src="docs/capturas/game-venti-perfiles.png" width="230"></td>
    <td><img src="docs/capturas/game-venti-perfiles-bios.png" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>Linked Fans</b></td>
    <td align="center"><b>Dual Fans</b></td>
    <td align="center"><b>Curve (All Together)</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/game-venti-perfiles-unico.png" width="230"></td>
    <td><img src="docs/capturas/game-venti-perfiles-dual.png" width="230"></td>
    <td><img src="docs/capturas/game-venti-perso-todo.png" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>RGB Effects</b></td>
    <td align="center"><b>Sensor RGB</b></td>
    <td></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/game-rgb-efecto.png" width="230"></td>
    <td><img src="docs/capturas/game-rgb-sensor.png" width="230"></td>
    <td></td>
  </tr>
</table>
</div>
</details>

### 🖥️ Desktop Mode (KDE Plasma 6 Widget)

<div align="center">
<table>
  <tr>
    <td align="center"><b>Power & TDP</b></td>
    <td align="center"><b>Thermal Curve Graph</b></td>
    <td align="center"><b>RGB Lighting</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/kde-tdp-manual.png" width="230"></td>
    <td><img src="docs/capturas/kde-venti-curva.png" width="230"></td>
    <td><img src="docs/capturas/kde-rgb-fijo.png" width="230"></td>
  </tr>
</table>
</div>

<details>
<summary><b>📂 View more Desktop Mode screenshots (10 additional images)</b></summary>
<br>
<div align="center">
<table>
  <tr>
    <td align="center"><b>TDP Profiles</b></td>
    <td align="center"><b>Fans (BIOS)</b></td>
    <td align="center"><b>Curve (Sliders)</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/kde-tdp-perfiles.png" width="230"></td>
    <td><img src="docs/capturas/kde-venti-bios.png" width="230"></td>
    <td><img src="docs/capturas/kde-venti-desliz.png" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>Linked Fans</b></td>
    <td align="center"><b>Dual Fans</b></td>
    <td align="center"><b>RGB Modes</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/kde-venti-perfil-solo.png" width="230"></td>
    <td><img src="docs/capturas/kde-venti-perfil-dual.png" width="230"></td>
    <td><img src="docs/capturas/kde-rgb-modos.png" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>RGB Breathing</b></td>
    <td align="center"><b>RGB Cycle</b></td>
    <td align="center"><b>RGB Sensor Temp</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/kde-rgb-respi.png" width="230"></td>
    <td><img src="docs/capturas/kde-rgb-ciclo.png" width="230"></td>
    <td><img src="docs/capturas/kde-rgb-temp.png" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>RGB Off</b></td>
    <td></td>
    <td></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/kde-rgb-off.png" width="230"></td>
    <td></td>
    <td></td>
  </tr>
</table>
</div>
</details>

---

## ✨ Key Features

* **⚡ Granular TDP Control (SPL, SPPT, and FPPT):**
  * **Quick Profiles:** Power-saving (13W), balanced (17W), and performance (25W / 30W plugged in).
  * **Custom Mode (Manual):** Independent tuning of sustained power (**SPL**), short boost (**SPPT**), and peak boost (**FPPT**) in 1W increments (7W to 30W).
  * **CPU Boost:** Instant toggle for *CPU Turbo Boost*.
* **🎮 Native Gaming Mode Integration (Steam CEF):**
  * Seamlessly injected into the Steam Big Picture / Gaming Mode Quick Access Menu (QAM).
  * Interface control directly via controllers, whether console-specific or external ones.
* **🌀 Custom Fan Curves:**
  * Independent control of **Fan 1 (CPU)** and **Fan 2 (GPU)** using 8-point temperature/speed curves (`pwm1_auto_point*`), along with presets (Silent, Balanced, Turbo).
* **🎨 GPU Clock & RGB Lighting Control:**
  * Direct joystick RGB LED control (Static, Breathing, Color Cycle, Rainbow and Off) with color picker and brightness levels.
* **🔋 Battery Health & Real-Time Telemetry:**
  * Charge limit toggle at **80%** (Battery Care) or **100%** (Full Charge).
  * Live hardware metrics: CPU/GPU temperatures, dual fan RPMs, APU package power draw, and battery status.
* **🌍 Automatic Multi-language Support:**
  * It automatically detects the system language and adapts the desktop interface and Game Mode into **Spanish, English, Portuguese, French, German, Japanese, and Simplified Chinese** (defaulting to **English** for any other language).

---

## 🛠️ Prerequisites

* **Hardware:** ASUS ROG Ally (RC71L) or ROG Ally X (RC72LA).
* **Desktop Environment:** KDE Plasma 6.0 or higher.
* **Linux Kernel:** `6.10+` recommended (with `asus-armoury` or `asus-nb-wmi` driver support).
* **System Dependencies:** `python3`, `python-websockets` (automatically handled by the installer), and `zenity`.

---

### Supported Consoles (ASUS ROG Ally Family)
* **ASUS ROG Ally (Z1 / Z1 Extreme — 2023) & Ally X (2024):** Full compatibility with TDP adjustment (**up to 25W on battery / 30W on AC power**), custom fan control, native RGB lighting, and 80% battery charge limit.
* **ASUS ROG Xbox Ally / Ally X (2025):** Native support for TDP, power, and fan control via `asus-armoury` and `hwmon`. *(Note: **RGB lighting controls are automatically hidden** on this model).*

### ⚠️ Note on Other Control Managers
* Do not run other hardware managers simultaneously (such as Handheld Daemon / HHD, SimpleDeckyTDP, PowerControl, OpenRGB, or aggressive `power-profiles-daemon` / `tuned` profiles), as they will overwrite hardware values at the same time and cause conflicts or unexpected behavior. Disable TDP, fan, and RGB control in those tools before using **Ally Native Control**.
 
---

## 🚀 Installation & Uninstallation

### Quick Installation (Graphical — Recommended)
1. **[Download Installer](https://github.com/Godblackk/ally-native-control/releases/latest/download/install_ally_native_control.desktop)** *(If your browser adds `.download` at the end of the filename, remove it)*.
2. Move it to your **Desktop** (or keep it in Downloads) and **double-click** it. Click **Continue / Execute** when prompted by KDE Plasma.
   *(The installer will automatically fetch the files, deploy the `root:root` protected backend in `/etc/ally-native-control/`, configure `sudoers` hardware permissions, and enable the Gaming Mode bridge).*
3. **Add to Desktop (Desktop Mode):** Right-click your KDE Plasma panel or desktop → **Add or Manage Widgets** → search for **Ally Native Control** and add it.

<details>
<summary><b>💻 Manual Terminal Installation (Optional)</b></summary>
<br>

1. Clone this repository on your device:
   ```bash
   git clone https://github.com/Godblackk/ally-native-control.git
   cd ally-native-control
   ```
2. Grant execution permissions and run the installer:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```
</details>

### Uninstallation
* **Graphical Method:** Download and double-click **[Download uninstaller](https://github.com/Godblackk/ally-native-control/releases/latest/download/uninstall_ally_native_control.desktop)**.

<details>
<summary><b>💻 Manual Terminal Uninstallation (Optional)</b></summary>
<br>

* From the repository folder, run:
  ```bash
  chmod +x uninstall.sh
  ./uninstall.sh
  ```
/details>

---

## 📚 Technical Documentation

Want to know how `sudoers` privilege isolation, the Steam WebSocket bridge, or kernel `sysfs` paths work under the hood?
👉 Read the **[Technical Architecture Guide (ARQUITECTURA.en.md)](ARQUITECTURA.en.md)**.

---

## 🤝 Contributing & License

Contributions, bug reports, and feature requests are welcome via *Issues* and *Pull Requests*.
This project is licensed under the **GNU General Public License v3.0 (GPLv3)**. See the [LICENSE](LICENSE) file for details.

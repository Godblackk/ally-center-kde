### 2. `README.en.md`
```markdown
<div align="right">

🌐 **Language / Idioma:** [Español](README.md) | **English**

</div>

<div align="center">

<img src="docs/capturas/logo-ally.png" alt="Ally Native Control Logo" width="128">

# ⚡ Ally Native Control

**Native power, thermal management, and RGB lighting control center for ASUS ROG Ally and Ally X on Linux.**

A lightweight, direct alternative to Armoury Crate for **KDE Plasma 6** and **Steam Gaming Mode**, communicating directly with the Linux kernel (`asus-armoury` / `asus_custom_fan_curve`) and HID devices without heavy background daemons.

</div>

---

## ✨ Key Features

* **Live Telemetry & Flexible Sync (`Sync ON / OFF`):** Real-time monitoring of independent fan RPMs (CPU & GPU), APU temperature (°C), chip power draw (W), and battery/AC status. Keep Desktop and Gaming Mode synchronized on the fly, or **disable sync (`Sync OFF`)** to use completely independent profiles in each environment.
* **Complete Power & TDP Control:** Quick profiles (**Silent 13W**, **Balanced 17W**, **Performance 30W**), **Manual TDP Limit** mode with slider and quick presets (`13W`, `17W`, `25W`, `30W`), plus dedicated toggles for **SPPT / FPPT Boost**, **CPU Boost**, and **Battery Care (80%)**.
* **Thermal & Fan Management:** **Automatic (BIOS)** mode, **Manual (Profiles)** with an option to link **CPU + GPU** or tune each fan independently, and an 8-point **Custom Fan Curve** (30 °C to 100 °C) featuring an interactive graph with a live thermal indicator in KDE, plus **Cascade** or **All Together** editing in Gaming Mode.
* **RGB Lighting & Sensor Intelligence:** Direct control via `/dev/hidraw*` with **Static** mode (quick color palette and full 0–255 RGB mixer), animated effects (**Breathing**, **Color Cycle**, **Rainbow** with speed control), and smart sensor-driven modes (**APU Temperature** with a critical hardware breathing alert at **90 °C**, **Battery Level**, and **Time of Day**).
* **Native Controller Navigation in QAM:** Full gamepad navigation (including external controllers) inside Steam's Quick Access Menu, featuring instant one-press exit via the **Steam** and **QAM (`···`)** buttons.
* **No Decky Loader or Heavy Dependencies:** Integrates directly into Steam's side menu via native injection, eliminating the need for Decky Loader, extra plugins, or resident background daemons.
* **Multilanguage Support (7 Languages):** Automatic system language detection with native support for **Spanish (`es`)**, **English (`en`)**, **Portuguese (`pt`)**, **French (`fr`)**, **German (`de`)**, **Japanese (`ja`)**, and **Chinese (`zh`)**.

---

## 📸 Screenshots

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

## 🧩 Compatibility & Requirements

### Supported Consoles (ASUS ROG Ally Family)
* **ASUS ROG Ally (Z1 / Z1 Extreme — 2023) & Ally X (2024):** Full compatibility with TDP adjustment (**up to 25W on battery / 30W on AC power**), custom fan control, native RGB lighting, and 80% battery charge limit.
* **ASUS ROG Xbox Ally / Ally X (2025):** Native support for TDP, power, and fan control via `asus-armoury` and `hwmon`. *(Note: **RGB lighting controls are automatically hidden** on this model).*

### Operating Systems & Desktop Environment
* **Distributions:** CachyOS (Handheld Edition), Bazzite (KDE), Nobara (KDE / Handheld), Arch Linux, and SteamOS 3.7+.
* **Immutable systems:** Installs cleanly in user space (`~/.local`) and `/etc`, so **it does not require disabling read-only mode (`steamos-readonly`)** on SteamOS or Bazzite.
* **Desktop environment:** Exclusive to **KDE Plasma 6** for the desktop widget (**no GNOME support**); native Gamescope / Steam Big Picture integration in Gaming Mode.

### Technical Requirements
* **Linux Kernel:** Version **6.13 or higher** (required for `asus-armoury` and custom fan curve interfaces).
* **Dependencies & Permissions:** `python3`, `python-websockets` (automatically configured by the installer if missing), and `sudo` access to enable the system service and run the isolated `root:root` hardware backend in `/etc/ally-native-control/`.

### ⚠️ Note on Other Control Managers
Do not run other hardware managers simultaneously (such as Handheld Daemon / HHD, SimpleDeckyTDP, PowerControl, OpenRGB, or aggressive `power-profiles-daemon` / `tuned` profiles), as they will overwrite hardware values at the same time and cause conflicts or unexpected behavior. Disable TDP, fan, and RGB control in those tools before using **Ally Native Control**.

---

## 🚀 Installation & Uninstallation

### Quick Installation
1. Clone this repository on your device:
   ```bash
   git clone [https://github.com/Godblackk/ally-center-kde](https://github.com/Godblackk/ally-center-kde)
   cd ally-center-kde
   ```
2. Grant execution permissions and run the installer:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```
   *(The script installs the KDE Plasma widget, deploys the `root:root` protected backend in `/etc/ally-center/`, configures `sudoers` hardware permissions, and enables the Gaming Mode bridge service).*
3. **Add to Desktop (Desktop Mode):** Right-click your KDE Plasma panel or desktop → **Add or Manage Widgets** → search for **Center ROG Ally** and add it.

### Uninstallation
To remove the widget, stop background services, and clean up all system rules and `/etc/ally-center/`, run from the repository folder:
```bash
chmod +x uninstall.sh
./uninstall.sh
```

---

## 🛠️ Technical Architecture

Want to know how the project works under the hood (direct communication with `asus-armoury`, 64-byte HID packets via `/dev/hidraw*`, state persistence, and Steam CEF injection)? Check out the **[Technical Architecture](ARQUITECTURA.en.md)** document.

---

## 📄 License

This project is distributed under the **GNU General Public License v3.0 (GPLv3)**. See the [LICENSE](LICENSE) file for more details.

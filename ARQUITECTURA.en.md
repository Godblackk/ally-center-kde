<div align="right">

🌐 **Language / Idioma:** [Español](ARQUITECTURA.md) | **English**

</div>

# 🛠️ Technical Architecture & Design — Ally Native Control

This document details the internal architecture, hardware interfaces, inter-process communication (IPC), and security model of **Ally Native Control** for Linux.

---

## 1. General Architecture Overview

The project is split into three decoupled layers to keep memory usage minimal, avoid blocking the graphical interface, and enforce strict privilege separation:

- **Presentation layer:**
  - **KDE Plasma 6 Plasmoid (`main.qml` + `i18n.js`):** Desktop widget for telemetry, TDP, fan curves, and RGB lighting (when supported by the model).
  - **Steam Gaming Mode / QAM (`ally_steam_bridge.py`):** HTML/JS injection via CEF into `QuickAccess` with native controller navigation.
- **Bridge & services layer (`ally_steam_bridge.py` — `systemd --user`):**
  - Detects Gamescope / Steam Big Picture or KDE Plasma session state.
  - Injects the control section into `QuickAccess` and handles gamepad navigation (`D-Pad`, `A`, `B`, `LB`, `RB`, `Steam` and `QAM` buttons).
  - Reads real-time telemetry and monitors external profile changes.
- **Privileged hardware layer (`ally_native_control.py` — `/etc/ally-native-control/`, `root:root`):**
  - Reads and writes `sysfs` attributes (`asus-armoury`, `hwmon`, `cpufreq`, `power_supply`).
  - Sends 64-byte HID packets via `/dev/hidraw*` for joystick ring RGB lighting (on supported models).
  - Atomically persists state in `/etc/ally-native-control.json`.
  - Restores saved settings on `boot` and after resume from suspend (`systemd-sleep`).
- **Linux kernel (≥ 6.13) & firmware:** `/sys/class/firmware-attributes/asus-armoury/`, `/sys/class/hwmon/`, `/dev/hidraw*`, and ACPI.

---

## 2. Hardware Control Layer (`ally_native_control.py`)

### 2.1. Model Detection (`detectar_hardware`)
Reads `/sys/devices/virtual/dmi/id/product_name` to automatically identify the console, adjust safe TDP limits, and determine RGB lighting support:
* **`RC72LA` / `Ally X` (ROG Ally X) & `RC71L` / `Ally` (ROG Ally Z1 / Z1 Extreme):** TDP range from `7W` to **`25W` on battery** and up to **`30W` on AC power**, with RGB ring lighting enabled.
* **ASUS ROG Xbox Ally / Ally X (`RC73` / `RC73XA`):** Native support for TDP, power, and fan control via `asus-armoury` and `hwmon`; RGB controls are automatically hidden and disabled on these models.

### 2.2. Power & TDP Management (`asus-armoury` & ACPI)
Interacts directly with the kernel `firmware-attributes` subsystem (`/sys/class/firmware-attributes/asus-armoury/attributes/`):
* **Sustained Power (`ppt_pl1_spl`):** Adjusts base TDP (`7W–25W` battery / `7W–30W` AC).
* **Short-Term Boost (`ppt_pl2_sppt` & `ppt_pl3_fppt`):** Configures turbo power limits when SPPT/FPPT boost is active.
* **ACPI Platform Profile & CPU Boost:** Updates `/sys/firmware/acpi/platform_profile`, `/sys/devices/system/cpu/cpufreq/boost`, and battery charge threshold (`/sys/class/power_supply/BAT0/charge_control_end_threshold` at `80%` or `100%`).

### 2.3. Custom Fan Curves (`asus_custom_fan_curve`)
Dynamically locates the `hwmon` node whose `name` attribute matches `asus_custom_fan_curve`:
* **Independent control:** `pwm1` drives the **CPU** fan and `pwm2` drives the **GPU** fan.
* **Supported modes:**
  * `auto`: Disables manual curve (`pwm1_enable = 2`, `pwm2_enable = 2`), returning fan control to the EC firmware.
  * `manual`: Writes a flat 8-point curve (`[pct] * 8`) with `pwmX_enable = 1`. Supports linked (`vincular_fans: true`) or independent percentages (`cpu_pct` and `gpu_pct`), enabling both channels together after writing points.
  * `curva`: Writes 8 `(temperature °C, speed %)` pairs into `pwmX_auto_point1_temp`..`8` and `pwmX_auto_point1_pwm`..`8`, setting `pwmX_enable = 1` upon completion.

### 2.4. Direct RGB Lighting via HID (`/dev/hidraw*`)
On supported models (`soporta_rgb = True`), `ally_native_control.py` locates the joystick HID controller by inspecting `UEVENT` in `/sys/class/hidraw/hidraw*/device/uevent`:
* **Supported IDs:** `00000B05:00001B4C` (**ROG Ally X**) and `00000B05:00001ABE` (**ROG Ally**).
* **Packet protocol & hardware modes:** Sends raw 64-byte binary frames with the ASUS Aura header (`0x5A, 0xB3, ...`) followed by the apply frame (`0x5A, 0xB5`), supporting color calibration, brightness scaling (`0–100%`), speed (`1–3`), and native MCU effects: `fijo` (`0x00`), `respiracion` (`0x01`), `ciclo` (`0x02`), and `arcoiris` (`0x03`).
* **Sensor-driven dynamic modes:**
  * `temp`: Maps real-time APU temperature (`≤ 48 °C` cyan → `65 °C` yellow → `85 °C` red, with 2 °C hysteresis) and switches to fast hardware breathing (`0x01`) in pure red as a critical thermal alert at **≥ 90 °C**.
  * `bateria`: Maps `BAT0` charge percentage (`≤ 10%` critical red → `25%` yellow → `> 60%` or charging in green).
  * `hora`: Adjusts lighting tone automatically across time-of-day periods (morning pure white, afternoon cyan, night anti-glare red).

---

## 3. Steam Gaming Mode Integration (`ally_steam_bridge.py`)

Instead of relying on Decky Loader or external plugin frameworks, the bridge connects directly to Steam's local Chromium Embedded Framework (CEF) debugging endpoint (`http://127.0.0.1:8080`):
* **DOM & QAM Injection:** Connects to the `QuickAccess` target WebSocket and injects `#ally-center-qam-section` with localized strings across 7 system languages.
* **Native Controller Navigation:** Implements a controller navigation handler (`UP`, `DOWN`, `LEFT`, `RIGHT`, `A`, `B`, `LB`, `RB`) supporting continuous slider hold, tab switching, and quick exit via `B` or the **Steam** and **QAM (`···`)** buttons.
* **Bidirectional IPC:** Uses the `allyBridgeSend` runtime binding to send commands from the QAM UI to Python and push state/telemetry updates back to the page.

---

## 4. Persistence, Telemetry, and `systemd` Services

### 4.1. Centralized Storage & Independent Profiles (`/etc/ally-native-control.json`)
Every change made from the KDE plasmoid or Steam QAM atomically updates `/etc/ally-native-control.json`, storing:
* Sync mode **`sync_modos`** (`Sync ON` global or independent profiles under `perfiles_modo.desktop` and `perfiles_modo.game`).
* Active ACPI profile, `spl`, `sppt`, `fppt` limits, and `boost` / `bateria_80` toggles.
* Fan mode (`auto`, `manual`, `curva`), `vincular_fans` state, percentages (`fan_pct`, `cpu_pct`, `gpu_pct`), and the 8 thermal curve points.
* RGB mode (`fijo`, `respiracion`, `ciclo`, `arcoiris`, plus sensor modes `temp`, `bateria`, `hora`), `[R, G, B]` color, speed, and brightness level.

### 4.2. Active Services & Lightweight Telemetry
* **`estado.sh` (POSIX Shell):** Reads `hwmon`, `asus-armoury`, `power_supply`, and `/etc/ally-native-control.json` to return live hardware telemetry and state as JSON.
* **`ally-native-control.service` (System):** Runs at boot (`multi-user.target`) and upon resume from suspend (`post` in `/etc/systemd/system-sleep/ally-native-control`), calling `ally_native_control.py boot` to restore saved settings.
* **`ally-steam-bridge.service` (User):** User daemon that maintains Steam QAM integration, watches external profile changes, and triggers sensor-driven RGB updates.

---

## 5. Security Model, Installers & Permissions (`sudoers`)

To avoid running graphical interfaces or web services with `root` privileges, the project enforces the **principle of least privilege**:
* Both the KDE plasmoid and `ally_steam_bridge.py` run under the unprivileged user session (enforcing strict local-only `127.0.0.1` / `localhost` WebSocket validation for Steam CEF).
* **Graphical installation & uninstallation (`.desktop` + `zenity`):** The `install_ally_native_control.desktop` and `uninstall_ally_native_control.desktop` launchers fetch and execute the setup scripts with a native progress bar. If the user account has no password set (`NP`), the installer sets a temporary in-memory password solely for the duration of the setup and removes it automatically via `trap limpiar EXIT`; if a password is already configured, it prompts securely via `zenity --password`.
* The installer (`install.sh`) deploys the privileged backend into an isolated `root:root` (`chmod 755`) directory at `/etc/ally-native-control/ally_native_control.py`, preventing unprivileged processes from modifying or replacing the authorized script.
* Creates a strict rule in `/etc/sudoers.d/ally-native-control` (`chmod 440`), pre-validated via `visudo -cf`:
  ```text
  user ALL=(ALL) NOPASSWD: /usr/bin/python3 /etc/ally-native-control/ally_native_control.py *
  ```
* `ally_native_control.py` stores its exclusive file locks (`fcntl.flock`) and runtime caches inside `/run/ally-native-control` (`root:root`, `0755`) rather than `/tmp` to prevent symlink attacks, and strictly validates all numeric inputs (watts, `0–100%` PWM percentages, and `0–255` RGB values) before writing to any kernel node.

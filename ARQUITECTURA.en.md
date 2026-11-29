<div align="right">

🌐 **Language / Idioma:** [Español](ARQUITECTURA.md) | **English**

</div>

# 🛠️ Technical Architecture & Design — Center ROG Ally / Ally X

This document details the internal architecture, hardware interfaces, inter-process communication (IPC), and security model of **Center ROG Ally / Ally X** for Linux.

---

## 1. General Architecture Overview

The project is split into three decoupled layers to keep memory usage minimal (~19.5 MB RAM), avoid blocking the graphical interface, and enforce strict privilege separation:

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                           PRESENTATION LAYER                            │
|                                                                         |
│  ┌───────────────────────────────┐   ┌───────────────────────────────┐  │
│  │  KDE Plasma 6 Plasmoid        │   │  Steam Gaming Mode (QAM)      │  │
│  │  (main.qml + i18n.js)         │   │  (CEF HTML/JS Injection)      │  │
│  └───────────────┬───────────────┘   └───────────────┬───────────────┘  │
└──────────────────┼───────────────────────────────────┼──────────────────┘
                   │                                   │
                   ▼ Plasma DataSource / Executable    ▼ WebSocket (127.0.0.1:8080)
┌─────────────────────────────────────────────────────────────────────────┐
│                        BRIDGE & SERVICES LAYER                          │
│                                                                         │
│  ally_steam_bridge.py (systemd --user)                                  │
│  • Detects Gamescope / Steam Big Picture state                          │
│  • Injects native tab into QuickAccess & captures gamepad (A/B/D-Pad)   │
│  • Reads real-time telemetry (APU, battery, temperatures, RPM)          │
└──────────────────────────────────┬──────────────────────────────────────┘
                                   │
                                   ▼ sudo /usr/bin/python3 (NOPASSWD)
┌─────────────────────────────────────────────────────────────────────────┐
│                       PRIVILEGED HARDWARE LAYER                         │
│                                                                         │
│  ally_center.py (Python 3 — /etc/ally-center/ally_center.py, root:root) │
│  • Reads & writes sysfs attributes (asus-armoury / hwmon)               │
│  • Sends raw 64-byte HID packets via /dev/hidraw* (Joystick Ring RGB)   │
│  • Persists state in /etc/ally-center.json                              │
│  • Restores active profile on boot / resume from suspend                │
└──────────────────────────────────┬──────────────────────────────────────┘
                                   │
                                   ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                     LINUX KERNEL (≥ 6.13) & FIRMWARE                    │
│  /sys/class/firmware-attributes/asus-armoury/  •  /dev/hidraw*  •  ACPI │
└─────────────────────────────────────────────────────────────────────────┘

```

---

## 2. Hardware Control Layer (`ally_center.py`)

### 2.1. Model Detection (`detectar_modelo`)
Reads `/sys/devices/virtual/dmi/id/product_name` to automatically identify the console and adjust safe TDP limits:
* **`RC72LA` (ROG Ally X) & `RC71L` (ROG Ally Z1 / Z1 Extreme):** TDP range from `7W` to **`25W` on battery** and up to **`30W` on AC power**.
* **ASUS ROG Xbox Ally / Ally X:** Native support for TDP, power, and fan control via `asus-armoury` (RGB lighting is limited by HID firmware and requires prior configuration via Armoury Crate).

### 2.2. Power & TDP Management (`asus-armoury` & ACPI)
Interacts directly with the kernel `firmware-attributes` subsystem (`/sys/class/firmware-attributes/asus-armoury/attributes/`):
* **Sustained Power (`ppt_pl1_spl`):** Adjusts base TDP (`7W–25W` battery / `7W–30W` AC).
* **Short-Term Boost (`ppt_pl2_sppt` & `ppt_fppt`):** Configures 2-minute and 10-second turbo power limits when SPPT/FPPT boost is active.
* **ACPI Platform Profile & CPU Boost:** Synchronizes `/sys/firmware/acpi/platform_profile`, `power-profiles-daemon`, `/sys/devices/system/cpu/cpufreq/boost`, and battery charge threshold (`/sys/class/power_supply/BAT0/charge_control_end_threshold` at `80%` or `100%`).

### 2.3. Custom Fan Curves (`asus_custom_fan_curve`)
Dynamically locates the `hwmon` node whose `name` attribute matches `asus_custom_fan_curve`:
* **Independent control:** `pwm1` drives the **CPU** fan and `pwm2` drives the **GPU** fan.
* **Supported modes:**
  * `auto`: Disables manual curve (`pwm1_enable = 2`, `pwm2_enable = 2`), returning fan control to the EC firmware.
  * `manual`: Writes a flat 8-point curve (`[pct] * 8`) and commits `pwmX_enable = 1`. Supports linked (`vincular_fans: true`) or independent percentages (`cpu_pct` and `gpu_pct`), applying both channels sequentially in a single call to allow individual fan stop (`0 RPM` below the EC thermal threshold).
  * `curva`: Writes 8 `(temperature °C, speed %)` pairs into `pwmX_auto_point1_temp`..`8` and `pwmX_auto_point1_pwm`..`8`, setting `pwmX_enable = 1` upon completion.
  
### 2.4. Direct RGB Lighting via HID (`/dev/hidraw*`)
Instead of relying solely on `sysfs` LED nodes, `ally_center.py` locates the joystick HID controller by inspecting `UEVENT` in `/sys/class/hidraw/hidraw*/device/uevent`:
* **Supported IDs:** `00000B05:00001B4C` (**ROG Ally X**) and `00000B05:00001ABE` (**ROG Ally**).
* **Packet protocol & hardware modes:** Sends raw 64-byte binary frames with the ASUS Aura header (`0x5A, 0xB3, ...`) followed by the apply frame (`0x5A, 0xB4` / `0x5A, 0xB5`), supporting brightness scaling (`0–100%`), speed (`1–3`), and native MCU effects: `fijo` / static (`0x00`), `respiracion` / breathing (`0x01`), `ciclo` / color cycle (`0x02`), and `arcoiris` / rainbow (`0x03`).
* **Sensor-driven dynamic modes:**
  * `temp`: Maps real-time APU temperature (`≤ 48 °C` cool cyan → `65 °C` yellow → `85 °C` red, with 2 °C hysteresis) and automatically switches to fast hardware breathing (`0x01`) in pure red as a critical thermal alert at **≥ 90 °C**.
  * `bateria`: Maps `BAT0` charge percentage (`≤ 10%` critical red → `25%` yellow → `> 60%` or charging in green).
  * `hora`: Adjusts lighting tone automatically across time-of-day periods (morning pure white, afternoon cyan, night anti-glare red).

---

## 3. Steam Gaming Mode Integration (`ally_steam_bridge.py`)

Instead of relying on Decky Loader or external plugin frameworks, the bridge connects directly to Steam's local Chromium Embedded Framework (CEF) debugging socket (`http://127.0.0`):
* **DOM & QAM Injection:** Injects a native-styled control tab directly into Steam's Quick Access Menu (`QuickAccess_...` / `SP` window) with automatic detection of 7 system languages.
* **Native Controller Navigation:** Implements a full spatial focus manager (`D-Pad`, analog sticks, `A/B` buttons, triggers) supporting both the built-in Ally gamepad and external controllers, plus instant one-press exit via the **Steam** and **QAM (`···`)** hardware buttons.
* **Bidirectional IPC:** Communicates with the backend via local WebSocket (`ws://127.0.0.1:8765`), forwarding hardware commands and pushing live telemetry updates.

---

## 4. Persistence, Telemetry, and `systemd` Services

### 4.1. Centralized Storage & Independent Profiles (`/etc/ally-center.json`)
Every change made from the KDE plasmoid or Steam QAM updates `/etc/ally-center.json`, storing:
* Sync mode **`sync_modos`** (`Sync ON` global or independent profiles under `perfiles_modo.desktop` and `perfiles_modo.game`).
* Active ACPI profile, `spl`, `sppt`, `fppt` limits, and `boost` / `bateria_80` toggles.
* Fan mode (`auto`, `manual`, `curva`), `vincular_fans` state, percentages (`fan_pct`, `cpu_pct`, `gpu_pct`), and the 8 thermal curve points.
* RGB mode (`fijo`, `respiracion`, `ciclos`, `arcoiris`, plus sensor modes `temp`, `bateria`, `hora`), `[R, G, B]` color, speed, and brightness level.

### 4.2. Active Services & Lightweight Telemetry
* **`estado.sh` (POSIX Shell):** Reads `hwmon`, `asus-armoury`, `power_supply`, and `/etc/ally-center.json` directly in milliseconds without spawning Python interpreters on every refresh.
* **`ally-center.service` (System):** Runs at boot (`multi-user.target`) and upon resume from suspend (`post` in `systemd-sleep`), calling `ally_center.py boot` to restore all saved settings.
* **`ally-steam-bridge.service` (User):** Ultra-lightweight daemon (~19.5 MB RAM) that maintains Steam QAM integration, handles instant exit via **Steam / QAM (`···`)** buttons, and runs the telemetry loop.

---

## 5. Security Model & Permissions (`sudoers`)

To avoid running graphical interfaces or web services with `root` privileges, the project enforces the **principle of least privilege**:
* Both the KDE plasmoid and `ally_steam_bridge.py` run entirely under the unprivileged user session (enforcing strict local-only `127.0.0.1` / `localhost` WebSocket validation for Steam CEF).
* The installer (`install.sh`) deploys the privileged backend into an isolated `root:root` (`chmod 755`) directory at `/etc/ally-center/ally_center.py`, preventing unprivileged processes from modifying or replacing the authorized script.
* Creates a strict rule in `/etc/sudoers.d/ally-center` (`chmod 440`), pre-validated via `visudo -cf`:
  ```text
  user ALL=(ALL) NOPASSWD: /usr/bin/python3 /etc/ally-center/ally_center.py *
  ```
* `ally_center.py` stores its exclusive file locks (`fcntl.flock`) and runtime caches inside `/run/ally-center` (`root:root`, `0755`) rather than `/tmp` to prevent symlink attacks, and strictly validates all numeric inputs (watts, `0–100%` PWM percentages, and `0–255` RGB values) before writing to any kernel node.

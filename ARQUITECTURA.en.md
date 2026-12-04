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
- **Bridge layer (`ally_steam_bridge.py` — `systemd --user`):**
  - Detects Gamescope / Steam Big Picture or KDE Plasma session state.
  - Injects the control section into `QuickAccess` and handles gamepad navigation (`D-Pad`, `A`, `B`, `LB`, `RB`, `Steam` and `QAM` buttons).
  - Reads lightweight telemetry via `estado.sh` and sends commands directly to the `/run/ally-native-control.sock` Unix socket without `sudo`.
- **Privileged hardware daemon (`ally_native_control.py --daemon` — `/etc/ally-native-control/`, `root:root`):**
  - Exposes the `/run/ally-native-control.sock` **Unix Domain Socket** (`root:allycontrol`, `0660` permissions) with strict command allowlisting and concurrency locking (`CMD_LOCK`).
  - Runs a **unified background watcher thread (`vigilar_hardware`)** that updates dynamic sensor-based RGB modes (`temp`, `bateria`, `hora`) and intercepts external AC plug/unplug or `power-profiles-daemon` overrides to restore both **TDP/power profiles** and **fan curves/speeds**.
  - Reads and writes `sysfs` attributes (`asus-armoury`, `hwmon`, `cpufreq`, `power_supply`) and sends 64-byte HID packets via `/dev/hidraw*` for RGB lighting.
  - Atomically persists state in `/etc/ally-native-control.json` and restores settings on `boot` and resume from suspend (`systemd-sleep`).

- **Linux kernel (≥ 6.13) & firmware:** `/sys/class/firmware-attributes/asus-armoury/`, `/sys/class/hwmon/`, `/dev/hidraw*`, and ACPI.

---

## 2. Kernel Interfaces (`ally_native_control.py`)

### 2.1 Model Detection (`detect_hardware`)
Reads `/sys/devices/virtual/dmi/id/product_name` to automatically identify the handheld, set safe TDP limits, and determine RGB lighting support:
* **`RC72LA` / `Ally X` (ROG Ally X) and `RC71L` / `Ally` (ROG Ally Z1 / Z1 Extreme):** TDP range from `7W` to **`25W` on battery** and up to **`30W` on AC power**, with RGB control enabled.
* **`ASUS ROG Xbox Ally / Ally X` (`RC73` / `RC73XA`):** Native support for TDP, power, and fans via `asus-armoury` and `hwmon`; RGB lighting control is automatically hidden and disabled on these models.

### 2.2 Power Profiles, TDP, Boost & Battery (`sysfs`)
* **ACPI Profile:** `/sys/firmware/acpi/platform_profile` (`low-power` / `quiet`, `balanced`, `performance`).
* **PPT Limits (`asus-armoury`):**
  * **SPL (Sustained):** `/sys/class/firmware-attributes/asus-armoury/attributes/ppt_pl1_spl/current_value` (`7W–25W` on battery / `7W–30W` on AC power).
  * **SPPT (2-min Boost):** `/sys/class/firmware-attributes/asus-armoury/attributes/ppt_pl2_sppt/current_value`
  * **FPPT (10-sec Boost):** `/sys/class/firmware-attributes/asus-armoury/attributes/ppt_pl3_fppt/current_value`
* **CPU Turbo Boost:** `/sys/devices/system/cpu/cpufreq/boost` (`1` enabled, `0` disabled).
* **Battery Care (80%):** `/sys/class/power_supply/BAT0/charge_control_end_threshold` (`80` or `100`).
* **CPU Multi-Threading (SMT):** `/sys/devices/system/cpu/smt/control` (`on` / `off`).
* **Max GPU Clock (iGPU):** `/sys/class/drm/card*/device/pp_od_clk_voltage` (writes upper clock cap `s 1 <MHz>` + commit `c` within dynamic range `800–2700 MHz`, or automatic reset `r` + `c`).


### 2.3 Thermal Fan Curves (`asus_custom_fan_curve`)
Dynamically locates the `hwmon` node whose `name` attribute matches `asus_custom_fan_curve`:
* **Independent control:** `pwm1` controls the **CPU** fan and `pwm2` controls the **GPU** fan.
* **Supported modes:**
  * `auto`: Disables the manual curve (`pwm1_enable = 2`, `pwm2_enable = 2`), returning control to the firmware.
  * `manual`: Writes a flat 8-point curve (`[pct] * 8`) with `pwmX_enable = 1`. Supports linked percentages (`vincular_fans: true`) or independent values (`cpu_pct` and `gpu_pct`), enabling both channels when finalized to allow individual control or stopping according to the EC.
  * `curva`: Writes 8 `[temperature °C, speed %]` pairs into `pwmX_auto_point1_temp..8` and `pwmX_auto_point1_pwm..8`, writing `pwmX_enable = 1` upon completion.

### 2.4 Direct HID RGB Lighting (`/dev/hidraw*`)
On supported models (`soporta_rgb = True`), `ally_native_control.py` locates the joystick HID device by inspecting `UEVENT` in `/sys/class/hidraw/hidraw*/device/uevent`:
* **Supported IDs:** `00000B05:00001B4C` (**ROG Ally X**) and `00000B05:00001ABE` (**ROG Ally**).
* **Protocol & hardware modes:** Sends 64-byte binary frames with ASUS Aura headers (`0x5A, 0xB3, ...`) followed by the application frame (`0x5A, 0xB5`), supporting color calibration, brightness (`0–100%`), speed (`1–3`), and native MCU modes: `static` (`0x00`), `breathing` (`0x01`), `cycle` (`0x02`), and `rainbow` (`0x03`).
* **Dynamic sensor-based modes:**
  * `temp`: Maps real-time APU temperature (`< 48 °C` cyan → `65 °C` yellow → `85 °C` red, with `2 °C` hysteresis) and switches to fast breathing (`0x01`) in solid red as a critical alert upon reaching **`90 °C+`**.
  * `bateria`: Maps `BAT0` charge percentage (`< 18%` critical red → `25%` yellow → `> 80%` or charging in green).
  * `hora`: Automatically adjusts light tone according to the time of day (morning pure white, afternoon cyan, night anti-glare red).

---

## 3. Steam Gaming Mode Bridge (`ally_steam_bridge.py`)

### 3.1 Injection via CEF (Chromium Embedded Framework)
Steam in *Big Picture / Gamescope* mode exposes a local debugging interface on `http://127.0.0.1:8080`. The user service `ally-steam-bridge.service` performs the following steps:
1. Queries active targets looking for the `QuickAccess` window (the QAM side panel opened with the `...` button).
2. Opens a persistent WebSocket connection against the `webSocketDebuggerUrl` of `QuickAccess`.
3. Injects an isolated container (`#ally-center-qam-section`) with encapsulated styles and a bidirectional binding (`Runtime.addBinding` / `allyBridgeSend`) that forwards commands from the UI to Python.

### 3.2 100% Native Controller Navigation
To prevent conflicts with SteamUI's spatial focus system (`GamepadUI`), the injected script implements its own navigation state machine:
* **Selective event interception:** Captures controller inputs (`UP`, `DOWN`, `LEFT`, `RIGHT`, `A`, `B`, `LB`, `RB`) whenever navigation inside the Ally section is active, allowing the user to exit with `B`, with the **Steam / QAM (`...`)** buttons, or by navigating back from the first item.
* **Level and sub-card navigation:** Allows moving across controls, smoothly adjusting sliders by holding left/right, and switching tabs with `LB` / `RB`.
* **Interactive SVG thermal fan curve graph:** Renders the 8 temperature/speed nodes with a live thermal dot (`estado.temp`), supporting direct touch dragging or per-node gamepad editing, switchable via a persistent native selector (`localStorage`) with the slider view.


---

## 4. Persistence, Telemetry & `systemd` Services

### 4.1 Centralized Storage & Independent Modes (`/etc/ally-native-control.json`)
Every change made from the KDE plasmoid or the Steam QAM atomically updates `/etc/ally-native-control.json`, storing:
* Synchronization mode **`sync_modos`** (`Sync ON` global or independent profiles under `perfiles_modo.desktop` and `perfiles_modo.game`).
* Active ACPI profile, `spl`, `sppt`, `fppt` values, and `boost` / 80% battery status.
* Fan mode (`auto`, `manual`, `curva`), `vincular_fans` state, percentages (`fan_pct`, `cpu_pct`, `gpu_pct`), and the 8 thermal curve points.
* RGB mode (internal JSON keys: `fijo` [static], `respiracion` [breathing], `ciclo` [cycle], `arcoiris` [rainbow], and sensor-based modes `temp`, `bateria`, `hora`), `[R, G, B]` color, speed, and brightness level.
* Additional CPU/GPU controls: `smt` toggle, `gpu_manual` flag, and `gpu_max` frequency (in MHz).


### 4.2 Active Services & Lightweight Telemetry
* **`estado.sh` (POSIX Shell):** Directly reads `hwmon`, `asus-armoury`, `power_supply`, and `/etc/ally-native-control.json` nodes to return live telemetry and status in JSON format without elevated privileges.
* **`ally-native-control.service` (System — `Type=simple` with `--daemon`):** Resident daemon that restores saved settings at boot (`boot`) and after sleep (`post` in `/usr/lib/systemd/system-sleep/ally-native-control`), serves the `/run/ally-native-control.sock` socket, and runs the unified TDP, fan curve, and dynamic RGB watcher.
* **`ally-steam-bridge.service` (User):** User service dedicated exclusively to Steam CEF QAM integration and notifying mode transitions (`desktop` / `game`) to the daemon over the Unix socket.

---

## 5. Installation, Deployment & Automation

Both installation and uninstallation are designed to work via double-clickable `.desktop` files or by running `install.sh` / `uninstall.sh`:

1. **Console Authentication:** When launching the `.desktop` file or script, a terminal window opens prompting for the user password via `sudo` to elevate privileges *(if the user has an empty password / `NP` status on SteamOS, the script automatically sets a temporary password for the session)*.
2. **Graphical Feedback:** Once permissions are validated in the terminal, the installer proceeds to display real-time progress via `zenity --progress` bars and summary dialogs upon completion.
3. **File Deployment:**
   * Installs the QML plasmoid into `~/.local/share/plasma/plasmoids/org.ally.nativecontrol/`.
   * Copies the Python daemon to `/etc/ally-native-control/` with `755` permissions.
     * Creates the dedicated `allycontrol` group, adds the active user, removes any legacy `sudoers` rules, and enables `ally-native-control.service` in `--daemon` mode.
4. **Automatic Steam CEF Enablement:**
   * Checks for `~/.steam/steam/.cef-enable-remote-debugging` (and equivalent Flatpak or `~/.local/share/Steam` paths). If missing, it creates the file automatically to ensure the QAM panel works upon restarting Steam or returning to Game Mode.

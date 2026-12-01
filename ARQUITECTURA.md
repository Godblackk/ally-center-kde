<div align="right">

🌐 **Idioma / Language:** **Español** | [English](ARQUITECTURA.en.md)

</div>

# 🛠️ Arquitectura Técnica — Ally Native Control

Este documento describe el diseño interno, los protocolos de comunicación con el hardware y el flujo de servicios en segundo plano de **Ally Native Control**.

---

## 1. Visión General del Sistema

El proyecto está dividido en tres capas desacopladas para garantizar seguridad, bajo consumo de recursos y compatibilidad tanto en **KDE Plasma 6** (Modo Escritorio) como en **SteamOS / Gamescope** (Modo Juego):

- **Capa de presentación:**
  - **Plasmoid KDE Plasma 6 (`main.qml` + `i18n.js`):** Interfaz nativa para escritorio con telemetría, TDP, curvas de ventiladores y RGB (cuando el modelo lo soporta).
  - **Steam Gaming Mode / QAM (`ally_steam_bridge.py`):** Inyección HTML/JS vía CEF en `QuickAccess` con navegación nativa mediante mando.
- **Capa de puente y servicios (`ally_steam_bridge.py` — `systemd --user`):**
  - Detecta el estado de Gamescope / Steam Big Picture o KDE Plasma.
  - Inyecta la pestaña en `QuickAccess` y gestiona la navegación con mando (`D-Pad`, `A`, `B`, `LB`, `RB`, botones `Steam` y `QAM`).
  - Lee telemetría en tiempo real y vigila cambios externos en los perfiles activos.
- **Capa privilegiada de hardware (`ally_native_control.py` — `/etc/ally-native-control/`, `root:root`):**
  - Lee y escribe atributos en `sysfs` (`asus-armoury`, `hwmon`, `cpufreq`, `power_supply`).
  - Envía tramas HID de 64 bytes por `/dev/hidraw*` para la iluminación RGB de los joysticks (en modelos compatibles).
  - Persiste la configuración de forma atómica en `/etc/ally-native-control.json`.
  - Ejecuta la restauración en arranque (`boot`) y al despertar de suspensión (`systemd-sleep`).
- **Kernel Linux (≥ 6.13) y firmware:** `/sys/class/firmware-attributes/asus-armoury/`, `/sys/class/hwmon/`, `/dev/hidraw*` y ACPI.

---

## 2. Interfaces de Kernel y Hardware (`ally_native_control.py`)

### 2.1. Detección de Modelo (`detectar_hardware`)
Lee `/sys/devices/virtual/dmi/id/product_name` para identificar automáticamente la consola, ajustar sus límites seguros de TDP y determinar si soporta iluminación RGB:
* **`RC72LA` / `Ally X` (ROG Ally X) y `RC71L` / `Ally` (ROG Ally Z1 / Z1 Extreme):** Rango TDP de `7W` a **`25W` en batería** y hasta **`30W` conectado a corriente AC**, con control RGB habilitado.
* **ASUS ROG Xbox Ally / Ally X (`RC73` / `RC73XA`):** Soporte nativo para TDP, energía y ventiladores mediante `asus-armoury` y `hwmon`; el control de iluminación RGB se oculta y desactiva automáticamente en estos modelos.

### 2.2. Perfiles de Energía, TDP, Boost y Batería (`sysfs`)
* **Perfil ACPI:** `/sys/firmware/acpi/platform_profile` (`low-power` / `quiet`, `balanced`, `performance`).
* **Límites PPT (`asus-armoury`):**
  * **SPL (Sostenido):** `/sys/class/firmware-attributes/asus-armoury/attributes/ppt_pl1_spl/current_value`
  * **SPPT (Boost 2 min):** `/sys/class/firmware-attributes/asus-armoury/attributes/ppt_pl2_sppt/current_value`
  * **FPPT (Boost 10 seg):** `/sys/class/firmware-attributes/asus-armoury/attributes/ppt_pl3_fppt/current_value`
* **CPU Turbo Boost:** `/sys/devices/system/cpu/cpufreq/boost` (`1` activo, `0` inactivo).
* **Cuidado de Batería (80%):** `/sys/class/power_supply/BAT0/charge_control_end_threshold` (`80` o `100`).

### 2.3. Curvas Térmicas de Ventiladores (`asus_custom_fan_curve`)
Localiza dinámicamente el nodo `hwmon` cuyo atributo `name` corresponde a `asus_custom_fan_curve`:
* **Control independiente:** `pwm1` controla el ventilador de **CPU** y `pwm2` el de **GPU**.
* **Modos soportados:**
  * `auto`: Deshabilita la curva manual (`pwm1_enable = 2`, `pwm2_enable = 2`) devolviendo el control al firmware.
  * `manual`: Escribe una curva plana de 8 puntos (`[pct] * 8`) con `pwmX_enable = 1`. Soporta porcentajes vinculados (`vincular_fans: true`) o independientes (`cpu_pct` y `gpu_pct`), activando ambos canales al finalizar para permitir el control o detención individual según el EC.
  * `curva`: Escribe 8 pares `(temperatura °C, velocidad %)` en `pwmX_auto_point1_temp`..`8` y `pwmX_auto_point1_pwm`..`8`, escribiendo `pwmX_enable = 1` al finalizar.

### 2.4. Iluminación RGB Directa por HID (`/dev/hidraw*`)
En modelos compatibles (`soporta_rgb = True`), `ally_native_control.py` localiza el dispositivo HID de los joysticks inspeccionando `UEVENT` en `/sys/class/hidraw/hidraw*/device/uevent`:
* **IDs soportados:** `00000B05:00001B4C` (**ROG Ally X**) y `00000B05:00001ABE` (**ROG Ally**).
* **Protocolo y modos hardware:** Envía tramas binarias de 64 bytes con cabecera ASUS Aura (`0x5A, 0xB3, ...`) seguidas de la trama de aplicación (`0x5A, 0xB5`), soportando calibración de color, brillo (`0–100 %`), velocidad (`1–3`) y los modos nativos del MCU: `fijo` (`0x00`), `respiracion` (`0x01`), `ciclo` (`0x02`) y `arcoiris` (`0x03`).
* **Modos dinámicos por sensor:**
  * `temp`: Mapea la temperatura en tiempo real de la APU (`≤ 48 °C` cian → `65 °C` amarillo → `85 °C` rojo, con histéresis de 2 °C) y conmuta a respiración rápida (`0x01`) en rojo puro como alerta crítica al alcanzar los **≥ 90 °C**.
  * `bateria`: Mapea el porcentaje de carga de `BAT0` (`≤ 10 %` rojo crítico → `25 %` amarillo → `> 60 %` o cargando en verde).
  * `hora`: Ajusta el tono de luz automáticamente según la franja horaria (mañana blanco puro, tarde cian, noche rojo anti-deslumbramiento).

---

## 3. Puente con Steam Gaming Mode (`ally_steam_bridge.py`)

### 3.1. Inyección vía CEF (Chromium Embedded Framework)
Steam en modo *Big Picture / Gamescope* expone una interfaz de depuración local en `http://127.0.0.1:8080`. El servicio de usuario `ally-steam-bridge.service` realiza los siguientes pasos:
1. Consulta los targets activos buscando la ventana `QuickAccess` (el menú lateral QAM que se despliega con el botón `···`).
2. Abre una conexión WebSocket persistente contra el `webSocketDebuggerUrl` de `QuickAccess`.
3. Inyecta un contenedor aislado (`#ally-center-qam-section`) con estilos encapsulados y un enlace bidireccional (`Runtime.addBinding` / `allyBridgeSend`) que envía los comandos desde la interfaz hacia Python.

### 3.2. Navegación 100 % Nativa con Mando
Para evitar conflictos con el sistema de foco espacial de SteamUI (`GamepadUI`), el script inyectado implementa su propia máquina de estados de navegación:
* **Interceptación selectiva de eventos:** Captura entradas de mando (`UP`, `DOWN`, `LEFT`, `RIGHT`, `A`, `B`, `LB`, `RB`) cuando la navegación dentro del bloque de Ally está activa, permitiendo salir con `B`, con los botones **Steam / QAM (`···`)** o al volver desde el primer elemento.
* **Navegación por niveles y subtarjetas:** Permite desplazarse entre controles, ajustar sliders de forma continua manteniendo pulsada izquierda/derecha y cambiar de pestaña con `LB` / `RB`.

---

## 4. Persistencia, Telemetría y Servicios `systemd`

### 4.1. Almacenamiento Centralizado y Modos Independientes (`/etc/ally-native-control.json`)
Toda modificación realizada desde el plasmoid de KDE o desde el QAM de Steam actualiza de forma atómica `/etc/ally-native-control.json`, guardando:
* Modo de sincronización **`sync_modos`** (`Sync ON` global o perfiles independientes en `perfiles_modo.desktop` y `perfiles_modo.game`).
* Perfil ACPI activo, valores `spl`, `sppt`, `fppt` y estado de `boost` / `bateria_80`.
* Modo de ventilador (`auto`, `manual`, `curva`), estado `vincular_fans`, porcentajes (`fan_pct`, `cpu_pct`, `gpu_pct`) y los 8 puntos de la curva térmica.
* Modo RGB (`fijo`, `respiracion`, `ciclo`, `arcoiris` y modos por sensor `temp`, `bateria`, `hora`), color `[R, G, B]`, velocidad y nivel de brillo.

### 4.2. Servicios Activos y Telemetría Ligera
* **`estado.sh` (POSIX Shell):** Lee directamente los nodos `hwmon`, `asus-armoury`, `power_supply` y `/etc/ally-native-control.json` para devolver la telemetría y el estado en JSON.
* **`ally-native-control.service` (Sistema):** Se ejecuta al iniciar el sistema (`multi-user.target`) y al despertar de suspensión (`post` en `/etc/systemd/system-sleep/ally-native-control`) llamando a `ally_native_control.py boot` para reaplicar la configuración guardada.
* **`ally-steam-bridge.service` (Usuario):** Servicio de usuario que mantiene la integración con el QAM de Steam, vigila cambios externos del perfil y actualiza los modos RGB dinámicos por sensor.

---

## 5. Modelo de Seguridad, Instaladores y Permisos (`sudoers`)

Para evitar ejecutar interfaces gráficas o servicios web con privilegios de superusuario (`root`), el proyecto aplica el **principio de mínimo privilegio**:
* Tanto el plasmoid de KDE como `ally_steam_bridge.py` corren bajo la sesión de usuario normal sin privilegios (validando además que la conexión CEF apunte exclusivamente a `127.0.0.1` / `localhost`).
* **Instalación y desinstalación gráfica (`.desktop` + `zenity`):** Los lanzadores `install_ally_native_control.desktop` y `uninstall_ally_native_control.desktop` descargan y ejecutan los scripts de instalación con barra de progreso nativa. Si el usuario no posee contraseña configurada en el sistema (`NP`), el instalador genera una clave temporal en memoria exclusivamente durante el proceso y la elimina automáticamente mediante `trap limpiar EXIT`; si ya posee contraseña, la solicita a través de un diálogo seguro `zenity --password`.
* El instalador (`install.sh`) despliega el backend privilegiado en una ruta aislada propiedad de `root:root` (`chmod 755`): `/etc/ally-native-control/ally_native_control.py`, impidiendo que procesos sin privilegios alteren o sustituyan el script autorizado.
* Crea una regla estricta en `/etc/sudoers.d/ally-native-control` (`chmod 440`), validada previamente mediante `visudo -cf`:
  ```text
  usuario ALL=(ALL) NOPASSWD: /usr/bin/python3 /etc/ally-native-control/ally_native_control.py *
  ```
* `ally_native_control.py` almacena sus bloqueos exclusivos (`fcntl.flock`) y cachés volátiles en `/run/ally-native-control` (`root:root`, `0755`) en lugar de `/tmp` para evitar ataques por enlaces simbólicos (*symlinks*), y valida estrictamente todos los argumentos numéricos (vatios, porcentajes PWM `0–100 %` y valores RGB `0–255`) antes de escribir en cualquier nodo del kernel.

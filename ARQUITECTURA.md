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
- **Capa de puente (`ally_steam_bridge.py` — `systemd --user`):**
  - Detecta el estado de Gamescope / Steam Big Picture o KDE Plasma.
  - Inyecta la pestaña en `QuickAccess` y gestiona la navegación con mando (`D-Pad`, `A`, `B`, `LB`, `RB`, botones `Steam` y `QAM`).
  - Lee telemetría ligera mediante `estado.sh` y envía órdenes directamente al socket Unix `/run/ally-native-control.sock` sin `sudo`.
- **Demonio privilegiado de hardware (`ally_native_control.py --daemon` — `/etc/ally-native-control/`, `root:root`):**
  - Expone el **Unix Domain Socket** `/run/ally-native-control.sock` (`root:allycontrol`, permisos `0660`) con validación estricta de comandos mediante lista blanca y bloqueo de concurrencia (`CMD_LOCK`).
  - Incluye un **hilo vigilante unificado (`vigilar_hardware`)** que actualiza los modos RGB dinámicos por sensor (`temp`, `bateria`, `hora`) e intercepta cambios externos de corriente AC o `power-profiles-daemon` para restaurar tanto el **TDP/perfil** como la **curva/velocidad de ventiladores**.
  - Lee y escribe atributos en `sysfs` (`asus-armoury`, `hwmon`, `cpufreq`, `power_supply`) y envía tramas HID de 64 bytes por `/dev/hidraw*` para la iluminación RGB.
  - Persiste la configuración de forma atómica en `/etc/ally-native-control.json` y restaura los ajustes en arranque (`boot`) y al despertar de suspensión (`systemd-sleep`).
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
  * **SPL (Sostenido):** `/sys/class/firmware-attributes/asus-armoury/attributes/ppt_pl1_spl/current_value` (`7W–25W` en batería / `7W–30W` en corriente AC).
  * **SPPT (Boost 2 min):** `/sys/class/firmware-attributes/asus-armoury/attributes/ppt_pl2_sppt/current_value`
  * **FPPT (Boost 10 seg):** `/sys/class/firmware-attributes/asus-armoury/attributes/ppt_pl3_fppt/current_value`
* **CPU Turbo Boost:** `/sys/devices/system/cpu/cpufreq/boost` (`1` activo, `0` inactivo).
* **Cuidado de Batería (80%):** `/sys/class/power_supply/BAT0/charge_control_end_threshold` (`80` o `100`).
* **Multi-Hilo de CPU (SMT):** `/sys/devices/system/cpu/smt/control` (`on` / `off`).
* **Frecuencia Máxima de GPU (iGPU):** `/sys/class/drm/card*/device/pp_od_clk_voltage` (escritura de límite superior `s 1 <MHz>` + confirmación `c` en rango dinámico `800–2700 MHz`, o restauración automática `r` + `c`).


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
* **Gráfica interactiva SVG de curva térmica:** Renderiza en tiempo real los 8 puntos de temperatura/velocidad con indicador térmico activo (`estado.temp`), permitiendo arrastrar nodos por pantalla táctil o editarlos punto por punto con el mando, alternando mediante selector nativo persistente (`localStorage`) con la vista de deslizadores.


---

## 4. Persistencia, Telemetría y Servicios `systemd`

### 4.1. Almacenamiento Centralizado y Modos Independientes (`/etc/ally-native-control.json`)
Toda modificación realizada desde el plasmoid de KDE o desde el QAM de Steam actualiza de forma atómica `/etc/ally-native-control.json`, guardando:
* Modo de sincronización **`sync_modos`** (`Sync ON` global o perfiles independientes en `perfiles_modo.desktop` y `perfiles_modo.game`).
* Perfil ACPI activo, valores `spl`, `sppt`, `fppt` y estado de `boost` / `bateria_80`.
* Modo de ventilador (`auto`, `manual`, `curva`), estado `vincular_fans`, porcentajes (`fan_pct`, `cpu_pct`, `gpu_pct`) y los 8 puntos de la curva térmica.
* Modo RGB (`fijo`, `respiracion`, `ciclo`, `arcoiris` y modos por sensor `temp`, `bateria`, `hora`), color `[R, G, B]`, velocidad y nivel de brillo.
* Control de CPU/GPU adicional: estado de `smt`, `gpu_manual` y frecuencia `gpu_max` (en MHz).


### 4.2. Servicios Activos y Telemetría Ligera
* **`estado.sh` (POSIX Shell):** Lee directamente los nodos `hwmon`, `asus-armoury`, `power_supply` y `/etc/ally-native-control.json` para devolver la telemetría y el estado en JSON sin requerir privilegios elevados.
* **`ally-native-control.service` (Sistema — `Type=simple` con `--daemon`):** Demonio residente que restaura la configuración al iniciar (`boot`) y tras suspensión (`post` en `/etc/systemd/system-sleep/ally-native-control`), mantiene activo el socket `/run/ally-native-control.sock` y ejecuta el vigilante unificado de TDP, ventiladores y RGB dinámico.
* **`ally-steam-bridge.service` (Usuario):** Servicio de usuario dedicado exclusivamente a la integración con el QAM de Steam CEF y a notificar el cambio de modo (`desktop` / `game`) al demonio mediante el socket Unix.

---

## 5. Instalación, Despliegue y Automatización

Tanto la instalación como la desinstalación están diseñadas para funcionar mediante archivos `.desktop` de doble clic o ejecutando `install.sh` / `uninstall.sh`:

1. **Autenticación por Consola:** Al ejecutar el lanzador o script, se abre una terminal que solicita la contraseña de usuario mediante `sudo` para elevar privilegios *(si el usuario tiene contraseña vacía / estado `NP` en SteamOS, el script configura una contraseña temporal automática para la sesión)*.
2. **Retroalimentación Gráfica:** Tras validar los permisos en consola, el instalador continúa mostrando el progreso en tiempo real mediante barras de carga de `zenity --progress` y cuadros de diálogo informativos al finalizar.
3. **Despliegue de Archivos:**
   * Instala el plasmoide QML en `~/.local/share/plasma/plasmoids/org.ally.nativecontrol/`.
   * Copia el daemon de Python en `/etc/ally-native-control/` con permisos `755`.
   * Crea el grupo dedicado `allycontrol`, añade al usuario activo, elimina cualquier regla heredada de `sudoers` y habilita el servicio `ally-native-control.service` en modo `--daemon`.
4. **Habilitación automática de CEF (Steam):**
   * Verifica la existencia del archivo `~/.steam/steam/.cef-enable-remote-debugging` (y sus rutas equivalentes en Flatpak o `~/.local/share/Steam`). Si no existe, lo crea automáticamente para garantizar que el panel QAM funcione tras reiniciar Steam o volver al Modo Juego.


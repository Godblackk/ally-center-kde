<div align="right">

🌐 **Idioma / Language:** **Español** | [English](ARQUITECTURA.en.md)

</div>



# 🏗️ Arquitectura Técnica — Center ROG Ally / Ally X

Este documento describe el diseño interno, los protocolos de comunicación con el hardware y el flujo de servicios en segundo plano de **Center ROG Ally / Ally X**.

---

## 1. Visión General del Sistema

El proyecto está dividido en tres capas desacopladas para garantizar seguridad, bajo consumo de recursos y compatibilidad tanto en **KDE Plasma 6** (Modo Escritorio) como en **SteamOS / Gamescope** (Modo Juego):

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                           CAPA DE PRESENTACIÓN                          │
│                                                                         │
│   ┌───────────────────────────────┐   ┌───────────────────────────────┐ │
│   │   Plasmoid KDE Plasma 6       │   │   Steam Gaming Mode (QAM)     │ │
│   │   (main.qml + i18n.js)        │   │   (Inyección CEF HTML/JS)     │ │
│   └───────────────┬───────────────┘   └───────────────┬───────────────┘ │
└───────────────────┼───────────────────────────────────┼─────────────────┘
                    │                                   │
                    │  Plasma DataSource / Executable   │  WebSocket (127.0.0.1:8080)
                    ▼                                   ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                        CAPA DE PUENTE Y SERVICIOS                       │
│                                                                         │
│   ally_steam_bridge.py (systemd --user)                                 │
│   • Detecta estado de Gamescope / Steam Big Picture                     │
│   • Inyecta pestaña nativa en QuickAccess y captura mando (A/B/D-Pad)   │
│   • Lee telemetría en tiempo real (APU, batería, temperaturas, RPM)     │
└───────────────────────────────────┬─────────────────────────────────────┘
                                    │
                                    │  sudo /usr/bin/python3 (sin contraseña)
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                     CAPA PRIVILEGIADA DE HARDWARE                       │
│                                                                         │
│  ally_center.py (Python 3 — /etc/ally-center/ally_center.py, root:root) │
│   • Lee y escribe atributos sysfs (asus-armoury / hwmon)                │
│   • Envía tramas HID crudas por /dev/hidraw* (RGB Joysticks)            │
│   • Persiste estado en /etc/ally-center.json                            │
│   • Ejecuta vigilante de perfil activo y restauración en boot/resume    │
└───────────────────────────────────┬─────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                       KERNEL LINUX (≥ 6.13) & FIRMWARE                  │
│   /sys/class/firmware-attributes/asus-armoury/ · /dev/hidraw* · ACPI    │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Interfaces de Kernel y Hardware (`ally_center.py`)

### 2.1. Detección de Modelo (`detectar_modelo`)
Lee `/sys/devices/virtual/dmi/id/product_name` para identificar automáticamente la consola y ajustar sus límites seguros de TDP:
* **`RC72LA` (ROG Ally X) y `RC71L` (ROG Ally Z1 / Z1 Extreme):** Rango TDP de `7W` a **`25W` en batería** y hasta **`30W` conectado a corriente AC**.
* **ASUS ROG Xbox Ally / Ally X:** Soporte nativo para TDP, energía y ventiladores mediante `asus-armoury` (iluminación RGB limitada por firmware HID, requiere configuración previa en Armoury Crate).


### 2.2. Perfiles de Energía, TDP, Boost y Batería (`sysfs`)
* **Perfil ACPI:** `/sys/firmware/acpi/platform_profile` (`quiet`, `balanced`, `performance`).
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
  * `manual`: Escribe una curva plana de 8 puntos (`[pct] * 8`) con `pwmX_enable = 1`. Soporta porcentajes vinculados (`vincular_fans: true`) o independientes (`cpu_pct` y `gpu_pct`), aplicando ambos canales en secuencia atómica para permitir el apagado individual (`0 RPM` debajo del umbral térmico del EC).
  * `curva`: Escribe 8 pares `(temperatura °C, velocidad %)` en `pwmX_auto_point1_temp`..`8` y `pwmX_auto_point1_pwm`..`8`, escribiendo `pwmX_enable = 1` al finalizar.


### 2.4. Iluminación RGB Directa por HID (`/dev/hidraw*`)
En lugar de depender exclusivamente de nodos LED de `sysfs`, `ally_center.py` localiza el dispositivo HID de los joysticks inspeccionando `UEVENT` en `/sys/class/hidraw/hidraw*/device/uevent`:
* **IDs soportados:** `00000B05:00001B4C` (**ROG Ally X**) y `00000B05:00001ABE` (**ROG Ally**).
* **Protocolo y modos hardware:** Envía tramas binarias de 64 bytes con cabecera ASUS Aura (`0x5A, 0xB3, ...`) seguidas de la confirmación (`0x5A, 0xB4` / `0x5A, 0xB5`), soportando brillo (0–100 %), velocidad (`1–3`) y los modos nativos del MCU: `fijo` (`0x00`), `respiracion` (`0x01`), `ciclo` (`0x02`) y `arcoiris` (`0x03`).
* **Modos dinámicos por sensor:**
  * `temp`: Mapea la temperatura en tiempo real de la APU (`≤ 48 °C` cian → `65 °C` amarillo → `85 °C` rojo, con histéresis de 2 °C) y conmuta automáticamente a respiración rápida (`0x01`) en rojo puro como alerta crítica al alcanzar los **≥ 90 °C**.
  * `bateria`: Mapea el porcentaje de carga de `BAT0` (`≤ 10 %` rojo crítico → `25 %` amarillo → `> 60 %` o cargando en verde).
  * `hora`: Ajusta el tono de luz automáticamente según la franja horaria (mañana blanco puro, tarde cian, noche rojo anti-deslumbramiento).

---

## 3. Puente con Steam Gaming Mode (`ally_steam_bridge.py`)

### 3.1. Inyección vía CEF (Chromium Embedded Framework)
Steam en modo *Big Picture / Gamescope* expone una interfaz de depuración local en `http://127.0.0`. El servicio de usuario `ally-steam-bridge.service` realiza los siguientes pasos:
1. Consulta los targets activos buscando la ventana `QuickAccess` (el menú lateral QAM que se despliega con el botón `···`).
2. Abre una conexión WebSocket persistente contra el `webSocketDebuggerUrl` de `QuickAccess`.
3. Inyecta un contenedor aislado (`#ally-center-qam-root`) con estilos encapsulados y un puente de mensajería bidireccional (`console.debug("ALLY_CMD:...")`) que comunica los eventos de la interfaz hacia Python sin abrir puertos TCP externos adicionales.

### 3.2. Navegación 100 % Nativa con Mando
Para evitar conflictos con el sistema de foco espacial de SteamUI (`GamepadUI`), el script inyectado implementa su propia máquina de estados de navegación:
* **Interceptación selectiva de eventos:** Captura teclas/botones de mando (`ArrowUp`, `ArrowDown`, `ArrowLeft`, `ArrowRight`, `Enter` / `A`, `Escape` / `Backspace` / `B`) solo cuando la pestaña **Ally Center** está visible y activa.
* **Jerarquía de 2 niveles (Sección → Control):**
  * **Nivel 0 (Lista de secciones):** `Arriba / Abajo` desplaza el foco entre bloques (*Perfiles, TDP, Ventiladores, Curva, RGB, Estadísticas*). Pulsar `A` entra al bloque; pulsar `B` cierra el panel completo.
  * **Nivel 1 (Interior de sección):** `Izquierda / Derecha` navega entre botones internos o ajusta sliders; pulsar `A` aplica el preset/color seleccionado manteniendo el foco en su sitio para confirmación visual; pulsar `B` regresa al Nivel 0.

---

## 4. Persistencia, Telemetría y Servicios `systemd`

### 4.1. Almacenamiento Centralizado y Modos Independientes (`/etc/ally-center.json`)
Toda modificación realizada desde el plasmoid de KDE o desde el QAM de Steam actualiza `/etc/ally-center.json`, guardando:
* Modo de sincronización **`sync_modos`** (`Sync ON` global o perfiles independientes en `perfiles_modo.desktop` y `perfiles_modo.game`).
* Perfil ACPI activo, valores `spl`, `sppt`, `fppt` y estado de `boost` / `bateria_80`.
* Modo de ventilador (`auto`, `manual`, `curva`), estado `vincular_fans`, porcentajes (`fan_pct`, `cpu_pct`, `gpu_pct`) y los 8 puntos de la curva térmica.
* Modo RGB (`fijo`, `respiracion`, `ciclos`, `arcoiris` y modos por sensor `temp`, `bateria`, `hora`), color `[R, G, B]`, velocidad y nivel de brillo.

### 4.2. Servicios Activos y Telemetría Ligera
* **`estado.sh` (POSIX Shell):** Lee directamente los nodos `hwmon`, `asus-armoury`, `power_supply` y `/etc/ally-center.json` en milisegundos sin levantar intérpretes de Python en cada refresco.
* **`ally-center.service` (Sistema):** Se ejecuta al iniciar el sistema (`multi-user.target`) y al despertar de suspensión (`post` en `systemd-sleep`) llamando a `ally_center.py boot` para reaplicar toda la configuración guardada.
* **`ally-steam-bridge.service` (Usuario):** Demon ligero que mantiene viva la integración con el QAM de Steam, gestiona la salida en un toque con botones **Steam / QAM (`···`)** y ejecuta el bucle de telemetría.

---

## 5. Modelo de Seguridad y Permisos (`sudoers`)

Para evitar ejecutar interfaces gráficas o servicios web con privilegios de superusuario (`root`), el proyecto aplica el **principio de mínimo privilegio**:
* Tanto el plasmoid de KDE como `ally_steam_bridge.py` corren completamente bajo la sesión de usuario normal sin privilegios (validando además que la conexión CEF apunte exclusivamente a `127.0.0.1` / `localhost`).
* El instalador (`install.sh`) despliega el backend privilegiado en una ruta aislada propiedad de `root:root` (`chmod 755`): `/etc/ally-center/ally_center.py`, impidiendo que procesos sin privilegios alteren o sustituyan el script autorizado.
* Crea una regla estricta en `/etc/sudoers.d/ally-center` (`chmod 440`), validada previamente mediante `visudo -cf`:
  ```text
  usuario ALL=(ALL) NOPASSWD: /usr/bin/python3 /etc/ally-center/ally_center.py *
  ```
* `ally_center.py` almacena sus bloqueos exclusivos (`fcntl.flock`) y cachés volátiles en `/run/ally-center` (`root:root`, `0755`) en lugar de `/tmp` para evitar ataques por enlaces simbólicos (*symlinks*), y valida estrictamente todos los argumentos numéricos (vatios, porcentajes PWM `0–100 %` y valores RGB `0–255`) antes de escribir en cualquier nodo del kernel.

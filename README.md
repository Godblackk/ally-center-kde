<div align="right">

🌐 **Idioma / Language:** **Español** | [English](README.en.md)

</div>

<div align="center">

<img src="docs/capturas/logo-ally.png" alt="Ally Native Control Logo" width="128">

# ⚡ Ally Native Control

**Centro de control nativo de energía, gestión térmica e iluminación RGB para ASUS ROG Ally y Ally X en Linux.**

Alternativa ligera y directa a Armoury Crate para **KDE Plasma 6** y **Steam Gaming Mode**, comunicándose directamente con el kernel (`asus-armoury` / `asus_custom_fan_curve`) y dispositivos HID sin demonios pesados en segundo plano.

</div>

---

## ✨ Características Principales

* **Telemetría y Sincronización Flexible (`Sync ON / OFF`):** Lectura en tiempo real de RPM independientes (CPU y GPU), temperatura de la APU (°C), consumo del chip (W) y estado de batería/corriente. Permite mantener ambos entornos sincronizados al instante o **desactivar la sincronización (`Sync OFF`)** para usar configuraciones totalmente independientes entre el Modo Escritorio y el Modo Juego.
* **Control Total de Energía (TDP):** Perfiles rápidos (**Ahorro 13W**, **Equilibrado 17W**, **Rendimiento 30W**), modo **Límite TDP Manual** con deslizador y accesos directos (`13W`, `17W`, `25W`, `30W`), interruptores dedicados para **Impulso SPPT / FPPT**, **CPU Boost** y **Cuidado de Batería (80%)**.
* **Gestión Térmica y Ventiladores:** Modo **Automático (BIOS)**, **Manual (Perfiles)** con opción de vincular **CPU + GPU** o regular cada ventilador por separado, y **Curva Personalizada** de 8 puntos (30 °C a 100 °C) con gráfica interactiva e indicador térmico en tiempo real en KDE, además de edición **Cascada** o **Todos juntos** en Modo Juego.
* **Iluminación RGB e Inteligencia por Sensores:** Control directo mediante `/dev/hidraw*` con modo **Fijo** (paleta de colores rápidos y mezclador RGB 0–255), efectos animados (**Respiración**, **Ciclo de Colores**, **Arcoíris** con control de velocidad) y modos dinámicos por sensor (**Temperatura APU** con alerta crítica por pulso respiratorio a **90 °C**, **Nivel de Batería** y **Ciclo Horario**).
* **Navegación Nativa con Mando en QAM:** Control completo con cruceta, gatillos o mandos externos dentro del menú rápido de Steam, con salida instantánea en un solo toque mediante los botones **Steam** y **QAM (`···`)**.
* **Sin Decky Loader ni Dependencias Pesadas:** Se integra directamente en el menú lateral de Steam mediante inyección nativa, eliminando la necesidad de instalar Decky Loader, plugins adicionales o servicios externos residentes.
* **Soporte Multilenguaje (7 idiomas):** Detección automática del idioma del sistema con soporte nativo para **Español (`es`)**, **Inglés (`en`)**, **Portugués (`pt`)**, **Francés (`fr`)**, **Alemán (`de`)**, **Japonés (`ja`)** y **Chino (`zh`)**.

---

## 📸 Capturas de Pantalla

### 🎮 Modo Juego (Integración Nativa en QAM)

<div align="center">
<table>
  <tr>
    <td align="center"><b>Energía y TDP</b></td>
    <td align="center"><b>Curva Térmica (Cascada)</b></td>
    <td align="center"><b>Iluminación RGB</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/game-tdp-manual.png" width="230"></td>
    <td><img src="docs/capturas/game-venti-perso-cascada.png" width="230"></td>
    <td><img src="docs/capturas/game-rgb-fijo.png" width="230"></td>
  </tr>
</table>
</div>

<details>
<summary><b>📂 Ver más capturas de Modo Juego (8 imágenes adicionales)</b></summary>
<br>
<div align="center">
<table>
  <tr>
    <td align="center"><b>Perfiles Energía</b></td>
    <td align="center"><b>Ventiladores (Modos)</b></td>
    <td align="center"><b>Modo BIOS</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/game-tdp-perfiles.png" width="230"></td>
    <td><img src="docs/capturas/game-venti-perfiles.png" width="230"></td>
    <td><img src="docs/capturas/game-venti-perfiles-bios.png" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>Ventilador Vinculado</b></td>
    <td align="center"><b>Ventiladores Dual</b></td>
    <td align="center"><b>Curva (Todos juntos)</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/game-venti-perfiles-unico.png" width="230"></td>
    <td><img src="docs/capturas/game-venti-perfiles-dual.png" width="230"></td>
    <td><img src="docs/capturas/game-venti-perso-todo.png" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>RGB Efectos</b></td>
    <td align="center"><b>RGB Sensores</b></td>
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

### 🖥️ Modo Escritorio (Widget KDE Plasma 6)

<div align="center">
<table>
  <tr>
    <td align="center"><b>Energía y TDP</b></td>
    <td align="center"><b>Gráfica de Curva Térmica</b></td>
    <td align="center"><b>Iluminación RGB</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/kde-tdp-manual.png" width="230"></td>
    <td><img src="docs/capturas/kde-venti-curva.png" width="230"></td>
    <td><img src="docs/capturas/kde-rgb-fijo.png" width="230"></td>
  </tr>
</table>
</div>

<details>
<summary><b>📂 Ver más capturas de Modo Escritorio (10 imágenes adicionales)</b></summary>
<br>
<div align="center">
<table>
  <tr>
    <td align="center"><b>Perfiles TDP</b></td>
    <td align="center"><b>Ventiladores (BIOS)</b></td>
    <td align="center"><b>Curva (Deslizadores)</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/kde-tdp-perfiles.png" width="230"></td>
    <td><img src="docs/capturas/kde-venti-bios.png" width="230"></td>
    <td><img src="docs/capturas/kde-venti-desliz.png" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>Ventilador Vinculado</b></td>
    <td align="center"><b>Ventiladores Dual</b></td>
    <td align="center"><b>Modos RGB</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/kde-venti-perfil-solo.png" width="230"></td>
    <td><img src="docs/capturas/kde-venti-perfil-dual.png" width="230"></td>
    <td><img src="docs/capturas/kde-rgb-modos.png" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>RGB Respiración</b></td>
    <td align="center"><b>RGB Ciclo</b></td>
    <td align="center"><b>RGB Sensor Temp</b></td>
  </tr>
  <tr>
    <td><img src="docs/capturas/kde-rgb-respi.png" width="230"></td>
    <td><img src="docs/capturas/kde-rgb-ciclo.png" width="230"></td>
    <td><img src="docs/capturas/kde-rgb-temp.png" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>RGB Apagado</b></td>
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

## 🧩 Compatibilidad y Requisitos

### Consolas Soportadas (Familia ASUS ROG Ally)
* **ASUS ROG Ally (Z1 / Z1 Extreme — 2023) y Ally X (2024):** Compatibilidad completa con ajuste de TDP (**hasta 25W en batería / 30W en corriente**), control de ventiladores, iluminación RGB nativa y límite de carga al 80%.
* **ASUS ROG Xbox Ally / Ally X (2025):** Soporte nativo para control de TDP, energía y ventiladores mediante `asus-armoury` y `hwmon`. *(Nota: la pestaña y funciones de iluminación **RGB se ocultan automáticamente** en este modelo).*

### Sistemas Operativos y Entorno de Escritorio
* **Distribuciones:** CachyOS (Handheld Edition), Bazzite (KDE), Nobara (KDE / Handheld), Arch Linux y SteamOS 3.7+.
* **Sistemas inmutables:** Se instala limpiamente en espacio de usuario (`~/.local`) y `/etc`, por lo que **no requiere desactivar el modo solo lectura (`steamos-readonly`)** en SteamOS ni Bazzite.
* **Entorno de escritorio:** Exclusivo para **KDE Plasma 6** para el widget de escritorio (**sin soporte para GNOME**); integración nativa con Gamescope / Steam Big Picture en Modo Juego.

### Requisitos Técnicos
* **Kernel Linux:** Versión **6.13 o superior** (necesario para `asus-armoury` y el control de ventiladores).
* **Dependencias y permisos:** `python3`, `python-websockets` (el instalador la configura automáticamente si falta) y acceso `sudo` para habilitar el servicio del sistema y ejecutar el backend de hardware aislado bajo `root:root` en `/etc/ally-native-control/`.


### ⚠️ Nota sobre Otros Gestores de Control
No ejecutes de forma simultánea otros gestores de hardware (como Handheld Daemon / HHD, SimpleDeckyTDP, PowerControl, OpenRGB o perfiles agresivos de `power-profiles-daemon` / `tuned`), ya que intentarán sobrescribir los valores del hardware al mismo tiempo y provocarán conflictos o cambios inesperados. Desactiva el control de TDP, ventiladores y RGB en dichas herramientas antes de usar **Ally Native Control**.

---

## 🚀 Instalación y Desinstalación

### Instalación Rápida
1. Clona este repositorio en tu equipo:
   ```bash
   git clone [https://github.com/Godblackk/ally-center-kde](https://github.com/Godblackk/ally-center-kde)
   cd ally-center-kde
   ```
2. Otorga permisos de ejecución y lanza el instalador:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```
   *(El script instalará el widget en KDE Plasma, configurará las reglas de permisos sin contraseña para el backend de hardware y habilitará el servicio de integración para Modo Juego).*
3. **Añadir al escritorio (Modo Escritorio):** Haz clic derecho sobre tu panel o escritorio de KDE Plasma → **Añadir o gestionar widgets** → busca **Center ROG Ally** y añádelo.

### Desinstalación
Para eliminar el widget, detener los servicios en segundo plano y limpiar las reglas de sistema creadas, ejecuta desde la carpeta del repositorio:
```bash
chmod +x uninstall.sh
./uninstall.sh
```

---

## 🛠️ Arquitectura Técnica

¿Quieres conocer cómo funciona el proyecto por dentro (comunicación con `asus-armoury`, tramas HID por `/dev/hidraw*`, persistencia e inyección CEF en Steam)? Consulta el documento detallado de **[Arquitectura Técnica](ARQUITECTURA.md)**.

---

## 📄 Licencia

Este proyecto se distribuye bajo la licencia **GNU General Public License v3.0 (GPLv3)**. Consulta el archivo [LICENSE](LICENSE) para más detalles.

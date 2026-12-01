<div align="right">
  <a href="README.en.md">🇺🇸 Read in English</a>
</div>

<div align="center">
  <img src="org.ally.nativecontrol/contents/icons/logo-ally.png" alt="Ally Native Control Logo" width="128"/>
  <h1>Ally Native Control</h1>
  <p><b>Centro de control nativo, ligero y unificado para ASUS ROG Ally (Z1 / Z1 Extreme / Ally X) en KDE Plasma 6 y Modo Juego (SteamOS / Bazzite / CachyOS).</b></p>

  ![Plasma 6](https://img.shields.io/badge/KDE-Plasma%206-1d99f3?style=flat-square&logo=kde)
  ![Hardware](https://img.shields.io/badge/Hardware-ASUS%20ROG%20Ally-ff0033?style=flat-square&logo=asus)
  ![License](https://img.shields.io/badge/License-GPLv3-green?style=flat-square)
  ![Languages](https://img.shields.io/badge/Idiomas-ES%20%7C%20EN-orange?style=flat-square)
</div>

---

## 📖 Descripción

**Ally Native Control** es un widget nativo escrito en QML y Python diseñado específicamente para sustituir herramientas pesadas o interfaces fragmentadas en Linux. Permite gestionar el rendimiento energético, curvas térmicas de ventilación, límites de carga de batería y perfiles automáticos por juego tanto desde la bandeja del sistema en **Modo Escritorio** como directamente desde el menú rápido de **Modo Juego (Steam Big Picture / Gamepad UI)**, utilizando las interfaces oficiales del kernel Linux (`asus-armoury` / `asus-nb-wmi`).

---

## 📸 Capturas de Pantalla

<div align="center">
  <table>
    <tr>
      <td align="center"><b>Vista Principal (Energía y TDP)</b></td>
      <td align="center"><b>Curvas de Ventilación y Batería</b></td>
    </tr>
    <tr>
      <td><img src="docs/screenshots/main.png" alt="Vista Principal" width="380"/></td>
      <td><img src="docs/screenshots/fans.png" alt="Ventiladores y Batería" width="380"/></td>
    </tr>
    <tr>
      <td align="center"><b>Perfiles por Juego y Automatización</b></td>
      <td align="center"><b>Integración en Modo Juego (Steam UI)</b></td>
    </tr>
    <tr>
      <td><img src="docs/screenshots/profiles.png" alt="Perfiles por Juego" width="380"/></td>
      <td><img src="docs/screenshots/gamemode.png" alt="Modo Juego" width="380"/></td>
    </tr>
  </table>
</div>

---

## ✨ Características Principales

* **⚡ Control Granular de TDP (SPL, SPPT y FPPT):**
  * **Perfiles Rápidos:** Silencioso (10W), Rendimiento (15W) y Turbo (25W / 30W conectado).
  * **Modo Personalizado (Manual):** Ajuste independiente de potencia sostenida (**SPL**), boost corto (**SPPT**) y boost pico (**FPPT**) con pasos de 1W (de 7W a 30W).
  * **Boost de CPU:** Activación/desactivación instantánea del *CPU Turbo Boost*.
* **🎮 Integración Nativa con Modo Juego (Steam CEF):**
  * Aparece integrado en el panel lateral de acceso rápido (QAM) dentro de Steam Big Picture / Modo Juego.
  * Detección automática del juego en ejecución mediante monitorización de procesos, cambiando el perfil de TDP, GPU y ventiladores al vuelo y restaurando el perfil global al salir.
* **🌀 Curvas de Ventilación Personalizadas:**
  * Control independiente de **Ventilador 1 (CPU)** y **Ventilador 2 (GPU)** mediante curvas de 8 puntos de temperatura/velocidad (`pwm1_auto_point*`), junto con preajustes (Silencioso, Balanceado, Turbo y Máximo).
* **🎨 Control de GPU e Iluminación RGB:**
  * Fijación manual de frecuencia de GPU AMD (800 MHz – 2700 MHz) o modo automático.
  * Control directo de los LEDs de los joysticks (Estático, Respiración, Ciclo de color, Arcoíris, Estroboscópico y Apagado) con selector de color y brillo.
* **🔋 Salud de Batería y Monitorización en Tiempo Real:**
  * Límite de carga al **80%** (Cuidado de batería) o **100%** (Carga completa).
  * Telemetría directa: temperatura de CPU/GPU, RPM de ambos ventiladores, consumo energético del paquete APU, porcentaje y estado de batería.
* **🌍 Internacionalización Completa (ES / EN):**
  * Interfaz bilingüe con detección automática del idioma del sistema o selección manual.

---

## 🛠️ Requisitos Previos

* **Hardware:** ASUS ROG Ally (RC71L) o ROG Ally X (RC72LA).
* **Entorno de Escritorio:** KDE Plasma 6.0 o superior.
* **Kernel Linux:** Versión `6.10+` recomendada (con soporte para `asus-armoury` o `asus-nb-wmi`).
* **Dependencias del sistema:** `python3`, `python-websockets` (instalada automáticamente por el script de instalación) y `zenity`.

---

## 🚀 Instalación y Desinstalación

### Instalación Rápida (Gráfica — Recomendada)
1. **[Descargar Instalador (install_ally_native_control.desktop)](https://github.com/Godblackk/ally-native-control/releases/latest/download/install_ally_native_control.desktop)**
   *(Si tu navegador le añade `.download` al final del nombre, bórralo).*
2. Muévelo al **Escritorio** (o déjalo en Descargas) y haz **doble clic** sobre él. Selecciona **Continuar / Ejecutar** cuando KDE Plasma lo solicite.
   *(El instalador descargará los archivos, configurará automáticamente los permisos de hardware y habilitará la integración con Modo Juego mediante ventanas gráficas).*
3. **Añadir al escritorio (Modo Escritorio):** Haz clic derecho sobre tu panel o escritorio de KDE Plasma → **Añadir o gestionar widgets** → busca **Ally Native Control** y añádelo.

<details>
<summary><b>💻 Instalación Manual mediante Terminal (Opcional)</b></summary>
<br>

1. Clona este repositorio en tu equipo:
   ```bash
   git clone https://github.com/Godblackk/ally-native-control.git
   cd ally-native-control
   ```
2. Otorga permisos de ejecución y lanza el instalador:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```
</details>

### Desinstalación
* **Método Gráfico:** Descarga y ejecuta con doble clic **[uninstall_ally_native_control.desktop](https://github.com/Godblackk/ally-native-control/releases/latest/download/uninstall_ally_native_control.desktop)**.
* **Por Terminal:** Desde la carpeta del repositorio, ejecuta:
  ```bash
  chmod +x uninstall.sh
  ./uninstall.sh
  ```

---

## 📚 Documentación Técnica

¿Quieres saber cómo funciona internamente el aislamiento de privilegios `sudoers`, el puente WebSocket con Steam o las rutas `sysfs` del kernel?
👉 Consulta la **[Guía de Arquitectura Técnica (ARQUITECTURA.md)](ARQUITECTURA.md)**.

---

## 🤝 Contribuciones y Licencia

Las contribuciones, reportes de errores y sugerencias son bienvenidos a través de *Issues* y *Pull Requests*.
Este proyecto se distribuye bajo la licencia **GNU General Public License v3.0 (GPLv3)**. Consulta el archivo [LICENSE](LICENSE) para más detalles.

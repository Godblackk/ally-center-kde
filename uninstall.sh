#!/usr/bin/env bash
set -e

TEMP_PASS="AllyTemp123!"
PASS_CREATED=false

# Detectar idioma del sistema (Español o Inglés por defecto)
if [[ "${LANG,,}" == es* ]]; then
    IS_ES=1
else
    IS_ES=0
fi
msg() { if [ "$IS_ES" -eq 1 ]; then echo -e "$1"; else echo -e "$2"; fi; }

# Función de limpieza garantizada (borra contraseña temporal si se creó)
limpiar() {
    if [ "$PASS_CREATED" = true ]; then
        echo "$TEMP_PASS" | sudo -S passwd -d "$USER" > /dev/null 2>&1 || true
    fi
}
trap limpiar EXIT

# Evitar ejecución directa como root
USUARIO=$(whoami)
if [ "$USUARIO" = "root" ]; then
    zenity --error --title="Error" --text="$(msg 'Ejecuta el desinstalador como tu usuario normal (sin sudo).' 'Run the uninstaller as your normal user (without sudo).')" --width=360 2>/dev/null || true
    exit 1
fi

# Confirmación antes de desinstalar
CONFIRM_TXT=$(msg "¿Estás seguro de que deseas desinstalar Ally Native Control?" "Are you sure you want to uninstall Ally Native Control?")
if ! zenity --question --title="Ally Native Control" --text="$CONFIRM_TXT" --width=350 2>/dev/null; then
    exit 0
fi

# ==============================================================================
# GESTIÓN DE CONTRASEÑA SUDO (ESTILO DECKY LOADER)
# ==============================================================================
if passwd -S "$USUARIO" 2>/dev/null | grep -q "NP"; then
    # El usuario no tiene contraseña -> Crear temporal
    echo -e "$TEMP_PASS\n$TEMP_PASS" | passwd "$USUARIO" > /dev/null 2>&1
    echo "$TEMP_PASS" | sudo -S true > /dev/null 2>&1
    PASS_CREATED=true
else
    # El usuario ya tiene contraseña -> Pedirla con ventana gráfica
    PROMPT_TXT=$(msg "Introduce tu contraseña de administrador para desinstalar Ally Native Control:" "Enter your administrator password to uninstall Ally Native Control:")
    USER_PASS=$(zenity --password --title="Ally Native Control" --text="$PROMPT_TXT" 2>/dev/null)
    
    if [ -z "$USER_PASS" ]; then
        exit 1
    fi

    if ! echo "$USER_PASS" | sudo -S true > /dev/null 2>&1; then
        ERR_TXT=$(msg "Contraseña incorrecta. Desinstalación cancelada." "Incorrect password. Uninstallation cancelled.")
        zenity --error --title="Error" --text="$ERR_TXT" --width=300 2>/dev/null || true
        exit 1
    fi
fi

# ==============================================================================
# PROCESO DE DESINSTALACIÓN CON BARRA DE PROGRESO
# ==============================================================================
(
echo "20" ; echo "# $(msg 'Deteniendo servicio de Modo Juego...' 'Stopping Game Mode service...')"
systemctl --user disable --now ally-steam-bridge.service 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/ally-steam-bridge.service"
systemctl --user daemon-reload

echo "45" ; echo "# $(msg 'Eliminando servicio de sistema y backend...' 'Removing system service and backend...')"
sudo systemctl disable --now ally-native-control.service 2>/dev/null || true
sudo rm -f /etc/systemd/system/ally-native-control.service
sudo rm -f /etc/systemd/system-sleep/ally-native-control
sudo rm -rf /etc/ally-native-control
sudo systemctl daemon-reload

echo "70" ; echo "# $(msg 'Limpiando permisos y configuraciones...' 'Cleaning up permissions and configurations...')"
sudo rm -f /etc/sudoers.d/ally-native-control
sudo rm -f /etc/ally-native-control.json
sudo rm -rf /run/ally-native-control
rm -f "$HOME/.config/environment.d/ally-native-control.conf"
rm -f /tmp/ally_fast_cmd.sh
command -v flatpak >/dev/null 2>&1 && flatpak override --user --unset-env=SDL_JOYSTICK_HIDAPI 2>/dev/null || true

echo "85" ; echo "# $(msg 'Eliminando widget de KDE Plasma 6...' 'Removing KDE Plasma 6 widget...')"
kpackagetool6 -t Plasma/Applet -r org.ally.nativecontrol 2>/dev/null || true
rm -rf "$HOME/.local/share/plasma/plasmoids/org.ally.nativecontrol"
rm -f "$HOME/.local/share/icons/hicolor/scalable/apps/ally-native-control.svg"
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" 2>/dev/null || true

echo "95" ; echo "# $(msg 'Reiniciando Plasma...' 'Restarting Plasma...')"
systemctl --user restart plasma-plasmashell 2>/dev/null || true

echo "100" ; echo "# $(msg '¡Desinstalación completa!' 'Uninstallation complete!')"
sleep 1
) | zenity --progress   --title="Ally Native Control"   --text="$(msg 'Desinstalando Ally Native Control...' 'Uninstalling Ally Native Control...')"   --percentage=0   --auto-close   --width=400

DONE_MSG=$(msg "¡Desinstalación completa! Ally Native Control ha sido eliminado." "Uninstallation complete! Ally Native Control has been removed.")
zenity --info --title="Ally Native Control" --text="$DONE_MSG" --width=360 2>/dev/null || true

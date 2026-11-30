#!/usr/bin/env bash
set -e

if [[ "${LANG,,}" == es* ]]; then
    IS_ES=1
else
    IS_ES=0
fi
msg() { if [ "$IS_ES" -eq 1 ]; then echo -e "$1"; else echo -e "$2"; fi; }

msg "==> Desinstalando Ally Native Control..." \
    "==> Uninstalling Ally Native Control..."

# 1. Detener y eliminar servicio de usuario de Modo Juego
systemctl --user disable --now ally-steam-bridge.service 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/ally-steam-bridge.service"
systemctl --user daemon-reload

# 2. Detener y eliminar servicio de sistema, hook de suspensión y backend protegido
sudo systemctl disable --now ally-native-control.service 2>/dev/null || true
sudo rm -f /etc/systemd/system/ally-native-control.service
sudo rm -f /etc/systemd/system-sleep/ally-native-control
sudo rm -rf /etc/ally-native-control
sudo systemctl daemon-reload

# 3. Eliminar reglas de sudoers, configuraciones y archivos temporales
sudo rm -f /etc/sudoers.d/ally-native-control
sudo rm -f /etc/ally-native-control.json
sudo rm -rf /run/ally-native-control
rm -f "$HOME/.config/environment.d/ally-native-control.conf"
rm -f /tmp/ally_fast_cmd.sh
command -v flatpak >/dev/null 2>&1 && flatpak override --user --unset-env=SDL_JOYSTICK_HIDAPI 2>/dev/null || true

# 4. Eliminar widget de KDE Plasma 6 e icono
kpackagetool6 -t Plasma/Applet -r org.ally.nativecontrol 2>/dev/null || true
rm -rf "$HOME/.local/share/plasma/plasmoids/org.ally.nativecontrol"
rm -f "$HOME/.local/share/icons/hicolor/scalable/apps/ally-native-control.svg"
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" 2>/dev/null || true

msg "==> Reiniciando Plasma..." \
    "==> Restarting Plasma..."

systemctl --user restart plasma-plasmashell 2>/dev/null || true

msg "¡Desinstalación completa!" \
    "Uninstallation complete!"

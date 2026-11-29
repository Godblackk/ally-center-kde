#!/usr/bin/env bash
set -e

if [[ "${LANG,,}" == es* ]]; then
    IS_ES=1
else
    IS_ES=0
fi
msg() { if [ "$IS_ES" -eq 1 ]; then echo -e "$1"; else echo -e "$2"; fi; }

msg "==> Desinstalando Center ROG Ally..." \
    "==> Uninstalling Center ROG Ally..."

# 1. Detener y eliminar servicio de usuario de Modo Juego
systemctl --user disable --now ally-steam-bridge.service 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/ally-steam-bridge.service"
systemctl --user daemon-reload

# 2. Detener y eliminar servicio de sistema, hook de suspensión y backend protegido
sudo systemctl disable --now ally-center.service 2>/dev/null || true
sudo rm -f /etc/systemd/system/ally-center.service
sudo rm -f /etc/systemd/system-sleep/ally-center
sudo rm -rf /etc/ally-center
sudo systemctl daemon-reload

# 3. Eliminar reglas de sudoers, configuraciones y archivos temporales
sudo rm -f /etc/sudoers.d/ally-center
sudo rm -f /etc/ally-center.json
sudo rm -rf /run/ally-center
rm -f "$HOME/.config/environment.d/ally-center.conf"
rm -f /tmp/ally_fast_cmd.sh
command -v flatpak >/dev/null 2>&1 && flatpak override --user --unset-env=SDL_JOYSTICK_HIDAPI 2>/dev/null || true


# 4. Eliminar widget de KDE Plasma 6 e icono
kpackagetool6 -t Plasma/Applet -r org.ally.center 2>/dev/null || true
rm -rf "$HOME/.local/share/plasma/plasmoids/org.ally.center"
rm -f "$HOME/.local/share/icons/hicolor/scalable/apps/ally-center.svg"
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" 2>/dev/null || true

msg "==> Reiniciando Plasma..." \
    "==> Restarting Plasma..."

systemctl --user restart plasma-plasmashell 2>/dev/null || true

msg "¡Desinstalación completa!" \
    "Uninstallation complete!"

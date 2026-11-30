#!/usr/bin/env bash
set -e

# Detectar idioma del sistema (Español o Inglés por defecto)
if [[ "${LANG,,}" == es* ]]; then
    IS_ES=1
else
    IS_ES=0
fi
msg() { if [ "$IS_ES" -eq 1 ]; then echo -e "$1"; else echo -e "$2"; fi; }

# Evitar ejecución directa como root para respetar las rutas de usuario ($HOME)
USUARIO=$(whoami)
if [ "$USUARIO" = "root" ]; then
    msg "Error: Ejecuta ./install.sh como tu usuario normal (sin sudo). El script pedirá sudo cuando lo necesite." \
        "Error: Run ./install.sh as your normal user (without sudo). The script will ask for sudo when needed."
    exit 1
fi

DIR_SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLASMOID_ID="org.ally.nativecontrol"
PLASMOID_DIR="$HOME/.local/share/plasma/plasmoids/$PLASMOID_ID"
ALLY_SECURE_DIR="/etc/ally-native-control"
ALLY_SCRIPT="$ALLY_SECURE_DIR/ally_native_control.py"
ALLY_CONFIG="/etc/ally-native-control.json"

msg "==> Instalando Ally Native Control para el usuario: $USUARIO..." \
    "==> Installing Ally Native Control for user: $USUARIO..."

# 0. Limpiar instalación previa de 'org.ally.center' y migrar configuración si existe
if [ -f /etc/ally-center.json ] && [ ! -f "$ALLY_CONFIG" ]; then
    msg "==> Migrando configuración previa desde /etc/ally-center.json..." \
        "==> Migrating previous configuration from /etc/ally-center.json..."
    sudo cp /etc/ally-center.json "$ALLY_CONFIG"
fi
if systemctl is-enabled --quiet ally-center.service 2>/dev/null || [ -f /etc/systemd/system/ally-center.service ]; then
    sudo systemctl disable --now ally-center.service 2>/dev/null || true
    sudo rm -f /etc/systemd/system/ally-center.service /etc/systemd/system-sleep/ally-center /etc/sudoers.d/ally-center
    sudo rm -rf /etc/ally-center /run/ally-center
    sudo systemctl daemon-reload
fi
if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -q "org.ally.center"; then
    kpackagetool6 -t Plasma/Applet -r org.ally.center 2>/dev/null || true
fi
rm -rf "$HOME/.local/share/plasma/plasmoids/org.ally.center" \
       "$HOME/.local/share/icons/hicolor/scalable/apps/ally-center.svg" \
       "$HOME/.config/environment.d/ally-center.conf"

# 1. Instalar o actualizar el widget (plasmoide) en KDE Plasma 6
if kpackagetool6 -t Plasma/Applet -l | grep -q "$PLASMOID_ID"; then
    kpackagetool6 -t Plasma/Applet -u "$DIR_SCRIPT/$PLASMOID_ID"
else
    kpackagetool6 -t Plasma/Applet -i "$DIR_SCRIPT/$PLASMOID_ID"
fi

# 2. Instalar el icono en el tema del usuario
mkdir -p "$HOME/.local/share/icons/hicolor/scalable/apps"
cp "$DIR_SCRIPT/$PLASMOID_ID/contents/icons/logo.svg" "$HOME/.local/share/icons/hicolor/scalable/apps/ally-native-control.svg"
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" 2>/dev/null || true

# 3. Asegurar permisos de ejecución en los scripts del plasmoide
chmod +x "$PLASMOID_DIR/contents/scripts/"* 2>/dev/null || true

# 4. Blindar el backend privilegiado en /etc/ally-native-control (propiedad de root:root)
msg "==> Configurando backend protegido y permisos de hardware..." \
    "==> Configuring protected backend and hardware permissions..."

sudo mkdir -p "$ALLY_SECURE_DIR"
sudo chown root:root "$ALLY_SECURE_DIR"
sudo chmod 755 "$ALLY_SECURE_DIR"

sudo cp "$PLASMOID_DIR/contents/scripts/ally_native_control.py" "$ALLY_SCRIPT"
sudo chown root:root "$ALLY_SCRIPT"
sudo chmod 755 "$ALLY_SCRIPT"

# Asegurar permisos estrictos en el archivo de configuración
if [ ! -f "$ALLY_CONFIG" ]; then
    echo "{}" | sudo tee "$ALLY_CONFIG" > /dev/null
fi
sudo chown root:root "$ALLY_CONFIG"
sudo chmod 644 "$ALLY_CONFIG"

# Configurar sudoers con validación automática mediante visudo
SUDOERS_FILE="/etc/sudoers.d/ally-native-control"
SUDOERS_TMP="/etc/sudoers.d/ally-native-control.tmp"

echo "$USUARIO ALL=(ALL) NOPASSWD: /usr/bin/python3 $ALLY_SCRIPT *" | sudo tee "$SUDOERS_TMP" > /dev/null
sudo chmod 440 "$SUDOERS_TMP"

if sudo visudo -cf "$SUDOERS_TMP" > /dev/null 2>&1; then
    sudo mv "$SUDOERS_TMP" "$SUDOERS_FILE"
else
    sudo rm -f "$SUDOERS_TMP"
    msg "Error: La sintaxis de sudoers falló la validación de visudo." \
        "Error: sudoers syntax failed visudo validation."
    exit 1
fi

# 5. Servicio de persistencia al arrancar el sistema (restaura TDP, curva y RGB)
printf "[Unit]
Description=Ally Native Control - Restaurar perfil TDP y ventiladores ROG Ally
After=multi-user.target power-profiles-daemon.service

[Service]
Type=oneshot
ExecStartPre=/bin/sleep 8
ExecStart=/usr/bin/python3 $ALLY_SCRIPT boot
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
" | sudo tee /etc/systemd/system/ally-native-control.service > /dev/null
sudo systemctl daemon-reload
sudo systemctl enable ally-native-control.service

# 6. Hook de suspensión/hibernación para reaplicar perfiles al despertar
sudo mkdir -p /etc/systemd/system-sleep
cat << EOF | sudo tee /etc/systemd/system-sleep/ally-native-control > /dev/null
#!/bin/sh
if [ "\$1" = "post" ]; then
    /usr/bin/python3 $ALLY_SCRIPT boot &
fi
EOF
sudo chmod +x /etc/systemd/system-sleep/ally-native-control

# 7. Instalar dependencia python-websockets para el puente de Modo Juego (Steam CEF)
if ! python3 -c "import websockets" 2>/dev/null; then
    msg "==> Instalando dependencia python-websockets..." \
        "==> Installing python-websockets dependency..."
    if command -v pacman &>/dev/null; then
        sudo pacman -S --noconfirm --needed python-websockets 2>/dev/null || true
    elif command -v dnf &>/dev/null; then
        sudo dnf install -y python3-websockets 2>/dev/null || true
    fi
    python3 -m pip install --user --break-system-packages websockets 2>/dev/null || true
fi

# 8. Habilitar depuración remota CEF oficial en Steam (nativo y Flatpak)
mkdir -p "$HOME/.local/share/Steam"
touch "$HOME/.local/share/Steam/.cef-enable-remote-debugging"
[ -d "$HOME/.steam/steam" ] && touch "$HOME/.steam/steam/.cef-enable-remote-debugging"
[ -d "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam" ] && touch "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/.cef-enable-remote-debugging"

# 9. Crear y activar servicio systemd de usuario para el puente de Modo Juego
mkdir -p "$HOME/.config/systemd/user"
cat > "$HOME/.config/systemd/user/ally-steam-bridge.service" << EOF
[Unit]
Description=Ally Native Control - Puente Modo Juego (Steam CEF)
After=plasma-powerdevil.service graphical-session.target
Wants=plasma-powerdevil.service

[Service]
Type=simple
ExecStart=/usr/bin/python3 $PLASMOID_DIR/contents/scripts/ally_steam_bridge.py
Restart=always
RestartSec=3

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now ally-steam-bridge.service
systemctl --user restart ally-steam-bridge.service

# 10. Evitar que SDL capture el mando por HIDAPI raw y duplique entradas en Steam
mkdir -p "$HOME/.config/environment.d"
echo "SDL_JOYSTICK_HIDAPI=0" > "$HOME/.config/environment.d/ally-native-control.conf"
command -v flatpak >/dev/null 2>&1 && flatpak override --user --env=SDL_JOYSTICK_HIDAPI=0 2>/dev/null || true

msg "==> Reiniciando Plasma..." \
    "==> Restarting Plasma..."

systemctl --user restart plasma-plasmashell 2>/dev/null || true

msg "¡Listo! Haz clic derecho en tu barra de tareas -> Añadir o gestionar widgets -> Ally Native Control." \
    "Done! Right-click your taskbar -> Add or Manage Widgets -> Ally Native Control."

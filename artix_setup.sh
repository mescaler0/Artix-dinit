#!/bin/bash
# Using /bin/bash because it's guaranteed to be on the Artix ISO.

# --- 1. INSTALL THE FULL STACK ---
echo "Step 1: Installing Core and UI Daemons..."
# We include zsh here to ensure it's available for your user later
sudo pacman -S --needed \
    zsh turnstile turnstile-dinit \
    elogind elogind-dinit libelogind \
    dbus-dinit seatd seatd-dinit \
    networkmanager networkmanager-dinit \
    bluez bluez-dinit \
    pipewire pipewire-dinit wireplumber wireplumber-dinit \
    acpid acpid-dinit udev-artix \
    hyprpolkitagent dunst waybar

# --- 2. CREATE LOG HIERARCHY ---
echo "Step 2: Setting up independent logging..."
sudo mkdir -p /var/log/dinit
# System Logs
for svc in turnstiled seatd networkmanager bluetoothd elogind; do
    sudo mkdir -p /var/log/dinit/$svc
    # Only append logfile line if it doesn't already exist
    sudo grep -q "logfile =" /etc/dinit.d/$svc || sudo sed -i "/command/a logfile = /var/log/dinit/$svc/current.log" /etc/dinit.d/$svc
done

# User Logs (in Home)
mkdir -p ~/.local/state/dinit/hyprpolkitagent ~/.local/state/dinit/dunst ~/.local/state/dinit/waybar

# --- 3. CONFIGURE TURNSTILE ---
echo "Step 3: Linking Turnstile to Elogind..."
sudo mkdir -p /etc/turnstile
sudo tee /etc/turnstile/turnstiled.conf <<EOF
backend = elogind
manage_rundir = no
service_manager = dinit
export DINIT_USERSERVD=1
EOF

# --- 4. CREATE USER SERVICE FILES ---
echo "Step 4: Creating Dinit User Services (The Orchestration)..."
mkdir -p ~/.config/dinit.d

# Hyprpolkitagent
cat <<EOF > ~/.config/dinit.d/hyprpolkitagent
type            = process
command         = /usr/bin/hyprpolkitagent
logfile         = $HOME/.local/state/dinit/hyprpolkitagent/current.log
smooth-recovery = true
restart         = true
EOF

# Dunst
cat <<EOF > ~/.config/dinit.d/dunst
type            = process
command         = /usr/bin/dunst
logfile         = $HOME/.local/state/dinit/dunst/current.log
smooth-recovery = true
EOF

# Waybar
cat <<EOF > ~/.config/dinit.d/waybar
type            = process
command         = /usr/bin/waybar
logfile         = $HOME/.local/state/dinit/waybar/current.log
smooth-recovery = true
restart         = true
EOF

# --- 5. ENABLE SYSTEM SERVICES ---
echo "Step 5: Enabling System-level Daemons..."
sudo mkdir -p /etc/dinit.d/boot.d
for svc in networkmanager bluetoothd seatd turnstiled elogind; do
    sudo ln -s -f "/etc/dinit.d/$svc" "/etc/dinit.d/boot.d/"
done

# --- 6. ENABLE USER SERVICES ---
echo "Step 6: Enabling User-level Session Daemons..."
dinitctl --user enable dbus
dinitctl --user enable pipewire
dinitctl --user enable wireplumber
dinitctl --user enable hyprpolkitagent
dinitctl --user enable dunst
dinitctl --user enable waybar

echo "Setup complete. Set your shell: chsh -s /bin/zsh"

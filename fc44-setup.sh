#!/bin/bash

# ============================================================
# Fedora 44 Post-Install Setup Script
# Updated from fc44-setup.sh (originally written for Fedora 36)
# ============================================================

# --- DNF / DNF5 Configuration ---
# Fedora 41+ uses DNF5 by default. We write to both config locations
# so the settings apply regardless of which one is active.

echo "Before appending the file"
cat /etc/dnf/dnf.conf

for CONF in /etc/dnf/dnf.conf /etc/dnf5/dnf5.conf; do
    if [ -f "$CONF" ]; then
        echo "Configuring $CONF..."
        # Avoid duplicate entries
        grep -qxF "fastestmirror=True"        "$CONF" || echo "fastestmirror=True"        >> "$CONF"
        grep -qxF "max_parallel_downloads=10" "$CONF" || echo "max_parallel_downloads=10" >> "$CONF"
        grep -qxF "defaultyes=True"           "$CONF" || echo "defaultyes=True"           >> "$CONF"
    fi
done

echo "After appending the file"
cat /etc/dnf/dnf.conf

# --- RPM Fusion (free + nonfree) ---
sudo dnf install -y \
    https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
    https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

# --- Core group update ---
sudo dnf groupupdate core -y

# --- Multimedia & sound (RPM Fusion recommended steps) ---
sudo dnf groupupdate multimedia --setop="install_weak_deps=False" --exclude=PackageKit-gstreamer-plugin -y
sudo dnf groupupdate sound-and-video -y

# --- Full system update ---
sudo dnf update -y

# --- Install fastfetch ---
sudo dnf install -y fastfetch

# --- Private Internet Access ---
# Always pulls and installs the latest Linux client directly from PIA
echo "Installing Private Internet Access..."
curl -L https://install.privateinternetaccess.com/install.sh | sudo bash
echo "PIA install complete. Launch the app to log in."

# --- Flatpak Setup ---
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# --- Flatpak App Installs ---
flatpak install flathub -y \
    com.google.Chrome \
    md.obsidian.Obsidian \
    com.bitwarden.desktop \
    com.visualstudio.code \
    io.github.giantpinkrobots.flatsweep \
    com.github.tchx84.Flatseal \
    org.videolan.VLC

# --- Add fastfetch to current user's .bashrc (login shells) ---
# Uses $HOME instead of a hardcoded username
BASHRC="$HOME/.bashrc"
echo "FILE APPENDING COMPLETE"

if ! grep -qxF "fastfetch" "$BASHRC"; then
    echo "fastfetch" >> "$BASHRC"
    echo "Added fastfetch to $BASHRC"
else
    echo "fastfetch already present in $BASHRC, skipping."
fi

cat "$BASHRC"
echo "SCRIPT COMPLETE"

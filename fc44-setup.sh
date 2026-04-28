#!/bin/bash

# ============================================================
# Fedora 44 Post-Install Setup Script (F44 Only)
# ============================================================

# --- DNF5 Configuration ---
# Fedora 44 uses DNF5 exclusively. Only /etc/dnf5/dnf5.conf is relevant.

DNF5_CONF="/etc/dnf5/dnf5.conf"

echo "Before configuration:"
cat "$DNF5_CONF"

echo "Configuring $DNF5_CONF..."
grep -qxF "fastestmirror=True"        "$DNF5_CONF" || echo "fastestmirror=True"        >> "$DNF5_CONF"
grep -qxF "max_parallel_downloads=10" "$DNF5_CONF" || echo "max_parallel_downloads=10" >> "$DNF5_CONF"
grep -qxF "defaultyes=True"           "$DNF5_CONF" || echo "defaultyes=True"           >> "$DNF5_CONF"

echo "After configuration:"
cat "$DNF5_CONF"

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

# --- Add fastfetch to current user's .bashrc ---
BASHRC="$HOME/.bashrc"
echo "Configuring .bashrc..."

if ! grep -qxF "fastfetch" "$BASHRC"; then
    echo "fastfetch" >> "$BASHRC"
    echo "Added fastfetch to $BASHRC"
else
    echo "fastfetch already present in $BASHRC, skipping."
fi

cat "$BASHRC"
echo "SCRIPT COMPLETE"

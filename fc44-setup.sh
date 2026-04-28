#!/bin/bash

# ============================================================
# Fedora 44 Post-Install Setup Script (F44 Only)
# ============================================================

# --- DNF5 Configuration ---
# Fedora 44 uses DNF5 exclusively. Only /etc/dnf5/dnf5.conf is relevant.

DNF5_CONF="/etc/dnf5/dnf5.conf"

# Create the directory and file if they don't exist
if [ ! -d "/etc/dnf5" ]; then
    echo "Creating /etc/dnf5 directory..."
    sudo mkdir -p /etc/dnf5
fi

if [ ! -f "$DNF5_CONF" ]; then
    echo "Creating $DNF5_CONF..."
    sudo touch "$DNF5_CONF"
fi

echo "Before configuration:"
cat "$DNF5_CONF"

echo "Configuring $DNF5_CONF..."
grep -qxF "fastestmirror=True"        "$DNF5_CONF" || echo "fastestmirror=True"        | sudo tee -a "$DNF5_CONF" > /dev/null
grep -qxF "max_parallel_downloads=10" "$DNF5_CONF" || echo "max_parallel_downloads=10" | sudo tee -a "$DNF5_CONF" > /dev/null
grep -qxF "defaultyes=True"           "$DNF5_CONF" || echo "defaultyes=True"           | sudo tee -a "$DNF5_CONF" > /dev/null

echo "After configuration:"
cat "$DNF5_CONF"

# --- RPM Fusion (free + nonfree) ---
sudo dnf install -y \
    https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
    https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm

# --- Multimedia codecs & GStreamer plugins ---
# @multimedia and sound-and-video groups are DNF4-only and not recognized by DNF5.
# Install the equivalent packages individually instead.
sudo dnf install -y --setopt="install_weak_deps=False" \
    --exclude=PackageKit-gstreamer-plugin \
    gstreamer1-plugins-good \
    gstreamer1-plugins-bad-free \
    gstreamer1-plugins-bad-freeworld \
    gstreamer1-plugins-ugly \
    gstreamer1-plugins-ugly-free \
    gstreamer1-plugin-openh264 \
    gstreamer1-plugin-libav

# --- Swap ffmpeg-free for the fuller RPM Fusion build ---
sudo dnf swap ffmpeg-free ffmpeg --allowerasing -y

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
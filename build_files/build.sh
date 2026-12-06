#!/usr/bin/bash
set -ouex pipefail

# Copy custom system files into the image
cp -avf "/ctx/system_files"/. /

# Install build dependencies and existing utility
dnf5 install -y \
    tmux \
    git \
    gcc-c++ \
    make \
    cmake \
    extra-cmake-modules \
    libplasma-devel \
    kf6-ki18n-devel \
    kf6-kcmutils-devel \
    knighttime-devel \
    qt6-qtdeclarative-devel \
    qt6-qtmultimedia

# Download the official v2.17.0 source
git clone --depth 1 --branch v2.17.0 \
    https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn.git \
    /tmp/plasma-smart-video-wallpaper-reborn

# Configure and compile
cmake -S /tmp/plasma-smart-video-wallpaper-reborn \
      -B /tmp/plasma-smart-video-wallpaper-reborn/build \
      -DCMAKE_BUILD_TYPE=Release

cmake --build /tmp/plasma-smart-video-wallpaper-reborn/build \
      --parallel "$(nproc)"

# Install the wallpaper plugin system-wide
cmake --install /tmp/plasma-smart-video-wallpaper-reborn/build

# Ensure the login-screen helper script is executable
chmod 755 \
    /usr/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn/contents/ui/tools/gdbus_get_signal.sh

# Remove downloaded source files
rm -rf /tmp/plasma-smart-video-wallpaper-reborn

# Enable Podman socket
systemctl enable podman.socket

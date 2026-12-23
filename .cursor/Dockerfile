# Arch Linux base for Grok Build cloud agents and automations.
# makepkg, updpkgsums, and vercmp need Arch; the default cloud image is Ubuntu.
# Do not COPY the repository: Grok Build checks out the requested commit.

FROM archlinux:base-devel

RUN pacman-key --init \
 && pacman-key --populate archlinux \
 && pacman -Syu --noconfirm --needed \
      git github-cli jq curl sudo pacman-contrib \
      nodejs asar \
      kwin dbus python python-pillow \
      gtk3 nss alsa-lib libsecret libxkbfile libxss \
      at-spi2-core libcups mesa ttf-dejavu \
      libxkbcommon wayland qt6-wayland \
      libdrm libglvnd hicolor-icon-theme xdg-utils \
 && pacman -Scc --noconfirm

# Cloud agents run as this user. makepkg refuses to run as root.
RUN useradd -m -s /bin/bash builder \
 && echo 'builder ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/builder \
 && chmod 440 /etc/sudoers.d/builder

USER builder
WORKDIR /home/builder
ENV HOME=/home/builder

# Install hyprland and dependencies
# Ubuntu's own hypr packages are frozen per release, the cppiber PPA tracks
# upstream releases for the whole hypr stack
# https://launchpad.net/~cppiber/+archive/ubuntu/hyprland
log "Adding Hyprland PPA"
sudo add-apt-repository -y ppa:cppiber/hyprland
sudo apt-get update

# Ubuntu's libhyprcursor0 and libudis86-0 ship the same files as the PPA's
# libhyprcursor1/libudis86.1 without the PPA declaring a conflict, so dpkg
# refuses to install over them. Swap out Ubuntu's hyprland stack first.
for pkg in libhyprcursor0 libudis86-0; do
  if dpkg -s $pkg >/dev/null 2>&1; then
    log "Removing Ubuntu's $pkg (conflicts with the PPA)"
    sudo apt-get remove -y $pkg
  fi
done

log "Installing Hyprland and dependencies"
sudo apt-get install -y hyprland \
  hyprpaper \
  hyprlock \
  hyprpicker \
  xdg-desktop-portal-hyprland \
  waybar \
  wofi \
  swayosd \
  dunst \
  wl-clipboard \
  alacritty \
  kitty \
  grim \
  slurp \
  swappy \
  libnotify-bin \
  wlogout \
  network-manager

# The applet depends on a polkit agent (admin password prompts) and apt picks
# gnome-shell for that, unless another one is installed already
log "Installing the polkit agent and network tray icon"
sudo apt-get install -y hyprpolkitagent
sudo apt-get install -y network-manager-applet

# Things a full Ubuntu desktop already has and a server install doesn't
log "Installing desktop services"
# sound and bluetooth (libspa: bluetooth audio)
sudo apt-get install -y pipewire-audio wireplumber bluez libspa-0.2-bluetooth
# saved passwords, file pickers, ~/Documents etc.
sudo apt-get install -y gnome-keyring libpam-gnome-keyring \
  xdg-desktop-portal-gtk xdg-user-dirs
# power profiles and firmware updates
sudo apt-get install -y power-profiles-daemon fwupd
# graphics drivers, the video one is Intel only
sudo apt-get install -y mesa-vulkan-drivers
if [[ $(dpkg --print-architecture) == amd64 ]]; then
  sudo apt-get install -y intel-media-va-driver
fi
# emoji and non-latin text
sudo apt-get install -y fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji

xdg-user-dirs-update

# Add user to video group for brightness control
sudo usermod -aG video $USER

# Disable the swayosd service to avoid caps lock notification
sudo systemctl disable swayosd-libinput-backend.service

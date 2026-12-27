# Login screen: greetd with tuigreet, a text greeter that starts Hyprland

# greetd makes itself the login screen when it's installed, so check first and
# leave machines that already have one (e.g. GDM on Ubuntu Desktop) alone
current=$(readlink -f /etc/systemd/system/display-manager.service)
if [[ -e $current && $(basename "$current") != greetd.service ]]; then
  log "Already using $(basename "$current" .service) as the login screen, skipping greetd"
  exit 0
fi

log "Installing greetd..."
sudo apt-get install -y greetd tuigreet

log "Configuring greetd..."
# greetd has no drop-in directory, so this replaces the package's config
sudo tee /etc/greetd/config.toml > /dev/null <<'TOML'
# written by dotfiles/scripts/greetd.sh
[terminal]
vt = 7

[default_session]
command = "tuigreet --time --remember --asterisks --cmd /usr/bin/start-hyprland"
user = "_greetd"
TOML

sudo systemctl enable greetd.service
sudo systemctl set-default graphical.target
note "Restart to get the login screen"

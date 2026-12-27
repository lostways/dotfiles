log "Installing Inkdrop..."
wget https://api.inkdrop.app/download/linux/deb -O /tmp/inkdrop.deb
# apt rather than dpkg, so its dependencies get installed too
sudo apt-get install -y /tmp/inkdrop.deb
rm /tmp/inkdrop.deb

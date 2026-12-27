log "Installing TableView..."
wget -O /tmp/tableview.deb https://github.com/shshemi/tabiew/releases/download/v0.16.0/tabiew-x86_64-unknown-linux-gnu.deb
sudo apt-get install -y /tmp/tableview.deb
rm /tmp/tableview.deb

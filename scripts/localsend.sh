log "Installing LocalSend..."
sudo apt install gir1.2-appindicator3-0.1 gir1.2-ayatanaappindicator3-0.1 -y

wget -O /tmp/localsend.deb https://github.com/localsend/localsend/releases/download/v1.19.1/LocalSend-1.19.1-linux-x86-64.deb
# apt rather than dpkg, so its dependencies get installed too
sudo apt-get install -y /tmp/localsend.deb
rm /tmp/localsend.deb

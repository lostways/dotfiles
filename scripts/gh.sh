# GitHub CLI from GitHub's own apt repo, Ubuntu and Debian's gh is far behind
# https://github.com/cli/cli/blob/trunk/docs/install_linux.md
log "Adding GitHub CLI's apt repository..."
sudo apt-get install -y ca-certificates curl
sudo install -d -m755 /etc/apt/keyrings
sudo curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /etc/apt/keyrings/githubcli-archive-keyring.gpg
sudo chmod a+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt-get update

log "Installing GitHub CLI..."
sudo apt-get install -y gh

# Check if already authenticated
log "Authenticating GitHub CLI..."
if gh auth status > /dev/null 2>&1; then
  log "GitHub CLI is already authenticated."
elif [ -t 0 ]; then
  gh auth login
else
  # the login flow needs someone at a terminal
  log "Not a terminal, skipping login. Run gh auth login later."
fi

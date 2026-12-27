log "Installing Rust programming language"
# otherwise a failed download only gives sh an empty script
set -o pipefail
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

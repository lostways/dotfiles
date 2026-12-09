#!/usr/bin/env bash
# Usage: ./install.sh [--dry-run] <profile|script>...
#   profiles: cli (servers and desktops), desktop (cli + the Hyprland desktop)
#   scripts:  any scripts/<name>.sh, e.g. ./install.sh docker python
script_dir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
dry_run="0"

if [[ $1 == "--dry-run" ]]; then
    dry_run="1"
    shift
fi

# Profiles run their scripts in order. files has to run before fish (plugin
# list), tmux and nvim (plugin installs need their configs). desktop runs
# files again after hyprland so the desktop package gets linked.
cli=(utils files fish tmux nvim gh)
desktop=("${cli[@]}" fonts hyprland files system yazi wiremix zen-browser)

usage() {
    cat <<USAGE
Usage: ./install.sh [--dry-run] <profile|script>...
       ./install.sh -h | --help

Options:
  --dry-run   print what would run without installing anything
  -h, --help  show this help

Profiles:
  cli         ${cli[*]}
  desktop     cli + ${desktop[*]:${#cli[@]}}

Scripts (scripts/<name>.sh):
  claude       Claude Code (native installer)
  docker       Docker Engine from Docker's apt repo
  files        link dotfiles into \$HOME with GNU stow
  fish         fish shell, handed off from bash
  fonts        install fonts
  gh           GitHub CLI
  gimp         GIMP
  hyprland     Hyprland and its dependencies
  inkdrop      Inkdrop notes
  localsend    LocalSend dependencies
  npm          Node and npm from NodeSource
  nvim         Neovim (official release) and plugins
  python       Python
  rust         Rust via rustup
  sshd         OpenSSH server
  system       system config files from etc/ into /etc
  tableview    Tabiew table viewer
  tmux         tmux and TPM
  utils        ripgrep and other utilities
  wiremix      wiremix, a pipewire audio TUI
  yazi         yazi file manager
  zen-browser  Zen Browser
  zsh          zsh

Examples:
  ./install.sh cli
  ./install.sh --dry-run desktop
  ./install.sh docker python
USAGE
}

log() {
    if [[ $dry_run == "1" ]]; then
        echo -e "[DRY_RUN] \033[1;33m$1\033[0m"
        return
    else
        echo -e "\033[1;32m$1\033[0m"
    fi
}

# Minimal systems (containers, fresh Debian) may not set USER or have sudo.
# As root, sudo just runs the command.
export USER=${USER:-$(id -un)}
if ! command -v sudo >/dev/null; then
    if [[ $EUID == 0 ]]; then
        sudo() { "$@"; }
        export -f sudo
    else
        echo "sudo is not installed; install it as root (apt-get install sudo) or run as root" >&2
        exit 1
    fi
fi

export -f log
export dry_run
export script_dir

if [[ $# == 0 || $1 == "-h" || $1 == "--help" ]]; then
    usage
    exit 0
fi

log "script dir: $script_dir"

scripts=()
for arg in "$@"; do
    case $arg in
        cli) scripts+=("${cli[@]}") ;;
        desktop) scripts+=("${desktop[@]}") ;;
        *) scripts+=("$arg") ;;
    esac
done

for script in "${scripts[@]}"; do
    if [[ ! -f $script_dir/scripts/$script.sh ]]; then
        echo "no such script: scripts/$script.sh" >&2
        exit 1
    fi
done

# Fresh systems (and containers) start with empty package lists
if [[ $dry_run == "0" ]]; then
    log "Updating package lists..."
    sudo apt-get update
fi

for script in "${scripts[@]}"; do
    log "Running $script"
    bash $script_dir/scripts/$script.sh
done

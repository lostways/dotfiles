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
# files again after hyprland so the desktop package gets linked. system has to run
# after hyprland, it only hands the network to NetworkManager once that exists.
cli=(utils files fish tmux nvim gh)
desktop=("${cli[@]}" fonts hyprland files system greetd yazi wiremix zen-browser)

usage() {
    cat <<USAGE
Usage: ./install.sh [--dry-run] <profile|script>...
       ./install.sh -h | --help

Options:
  --dry-run   show what would run and which files would change, without
              installing anything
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
  greetd       login screen (greetd and tuigreet), skipped if there is one already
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
  utils        ripgrep, restic and other utilities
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

# Something to do by hand once everything is installed, shown at the end
note() {
    echo "$1" >> "$notes_file"
}

export -f log
export -f note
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

# lib/report-errors.sh adds every failed command to errors_file, scripts add to
# notes_file with note
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT
export errors_file="$work_dir/errors"
export notes_file="$work_dir/notes"
touch "$errors_file" "$notes_file"

# Print what failed and what's left to do, and exit with 1 if anything failed
finish() {
    if [[ -s $notes_file ]]; then
        echo
        log "Left to do:"
        sort -u "$notes_file" | sed 's/^/  - /'
    fi
    echo
    if [[ -s $errors_file ]]; then
        echo -e "\033[1;31mFinished with errors:\033[0m" >&2
        sed 's/^/  - /' "$errors_file" >&2
        exit 1
    fi
    log "Finished without errors"
    exit 0
}

# Without this Ctrl-C only stops the current script and the next one starts
trap 'echo "install.sh: interrupted" >> "$errors_file"; finish' INT

# Fresh systems (and containers) start with empty package lists
if [[ $dry_run == "0" ]]; then
    log "Updating package lists..."
    sudo apt-get update || echo "install.sh: apt-get update failed" >> "$errors_file"
fi

for script in "${scripts[@]}"; do
    # only these two know how to do a dry run
    if [[ $dry_run == "1" && $script != "files" && $script != "system" ]]; then
        log "Would run $script"
        continue
    fi

    log "Running $script"
    errors_before=$(wc -l < "$errors_file")
    BASH_ENV="$script_dir/lib/report-errors.sh" bash "$script_dir/scripts/$script.sh"
    status=$?
    # scripts that give up with exit 1 don't have a failed command to report
    if [[ $status != 0 && $(wc -l < "$errors_file") == "$errors_before" ]]; then
        echo "$script.sh: stopped early (exit $status)" >> "$errors_file"
    fi
done

finish

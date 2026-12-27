# dotfiles
get them dots

```
./install.sh [--dry-run] <profile|script>...
```

## Profiles

| Profile | For | Runs |
|---|---|---|
| `cli` | servers and desktops (Ubuntu or Debian) | utils, files, fish, tmux, nvim, gh |
| `desktop` | Hyprland desktop (Ubuntu, Server is enough) | everything in `cli`, then fonts, hyprland, files, system, greetd, yazi, wiremix, zen-browser |

Any script in `scripts/` can also be run by name, e.g. `./install.sh docker python`.
Extras that no profile runs: claude, docker, gimp, inkdrop, localsend, npm, python, rust, sshd, tableview, zsh.

A failed command doesn't stop the install. Failures are listed at the end with
their script and line, along with anything left to do by hand, and `install.sh`
exits with 1.

`--dry-run` shows what `files` and `system` would change and only names the other
scripts, nothing gets installed.

## New machine

Start from Ubuntu Server, no desktop needed:

```
sudo apt-get install -y git
git clone https://github.com/lostways/dotfiles.git ~/code/dotfiles
cd ~/code/dotfiles
./install.sh desktop
sudo reboot
```

After the restart greetd shows the login screen and NetworkManager runs the
network. On Ubuntu Desktop GDM stays the login screen, pick Hyprland there.

## Layout

- `cli/`, `desktop/`: GNU Stow packages mirroring `$HOME`. `files` links `cli`
  everywhere and `desktop` where Hyprland is installed. Existing files in the
  way are kept as `<file>.bak`.
- `lib/`: code shared by the scripts.
- `etc/`: drop-ins copied into `/etc` by `system` (not linked, they're root owned).
- The login shell stays bash; `fish` adds one line to the system's `~/.bashrc`
  that hands interactive sessions off to fish. `NO_FISH=1` or running `bash`
  from fish stays in bash.

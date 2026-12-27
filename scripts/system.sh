# ==============
# Install system config files from etc/ into /etc
# ==============
# Files are copied, not linked, since they are root owned and read by system
# services. Only add drop-ins (*.d directories), never replace distro files.

changed=()

log "Installing system config files..."
pushd $script_dir/etc > /dev/null
while IFS= read -r -d '' file; do
    rel=${file#./}
    target="/etc/$rel"

    mode=644
    case $rel in
        netplan/*)
            # would cut off a server that doesn't have NetworkManager
            if ! command -v NetworkManager >/dev/null; then
                log "Skipping $target (NetworkManager is not installed)"
                continue
            fi
            # netplan warns about files others can read, they can hold passwords
            mode=600
            ;;
    esac

    if cmp -s "$file" "$target"; then
        continue
    fi
    # cmp can't read root only files, a dry run shouldn't ask for a password
    if [[ $dry_run == "0" && $mode == 600 ]] && sudo cmp -s "$file" "$target"; then
        continue
    fi

    log "Installing $target"
    if [[ $dry_run == "0" ]]; then
        sudo install -Dm$mode "$file" "$target"
    fi
    changed+=("$rel")
done < <(find . -type f -print0)
popd > /dev/null

if [ ${#changed[@]} -eq 0 ]; then
    log "System config files already up to date"
fi

# Reload whatever the changed files affect
for rel in "${changed[@]}"; do
    case $rel in
        systemd/logind.conf.d/*)
            reload_logind=1
            ;;
        netplan/*)
            # netplan apply would drop the connection the install is using
            if [[ $dry_run == "0" ]]; then
                note "Restart to hand the network over to NetworkManager"
            fi
            ;;
    esac
done

if [[ -n $reload_logind ]]; then
    # SIGHUP re-reads the config, restarting logind would end the session
    log "Reloading systemd-logind..."
    if [[ $dry_run == "0" ]]; then
        sudo systemctl kill -s HUP systemd-logind
    fi
fi

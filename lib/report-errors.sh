# Loaded by bash before every script in scripts/ (install.sh sets BASH_ENV to
# this file). Reports commands that fail, the script itself carries on.

# don't load this in the bash processes a script starts, e.g. curl | bash
unset BASH_ENV

report_error() {
    # only the first line of multi-line commands
    local message="$(basename "$0"): line $2: ${3%%$'\n'*} (exit $1)"
    echo -e "\033[1;31mFAILED\033[0m $message" >&2
    echo "$message" >> "$errors_file"
}
trap 'report_error "$?" "$LINENO" "$BASH_COMMAND"' ERR

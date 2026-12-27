#!/usr/bin/bash

# Install Python
python_version="3.14.11"

# ================
# Install build deps for pyenv
# ================

sudo apt-get install -y make build-essential libssl-dev zlib1g-dev \
libbz2-dev libreadline-dev libsqlite3-dev wget curl llvm \
libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev

# ================
# Run pyenv installer
# ================

# the installer refuses to run if ~/.pyenv is there already
if [[ ! -d $HOME/.pyenv ]]; then
    # otherwise a failed download only gives bash an empty script
    set -o pipefail
    curl -fsSL https://pyenv.run | bash
    set +o pipefail
fi

# config.fish sets this up for new shells, this one needs it too
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PYENV_ROOT/shims:$PATH"

# =================
# Install Python with pyenv
# =================

pyenv update
pyenv install --skip-existing $python_version
pyenv rehash
pyenv global $python_version
pyenv versions

note "Log out and back in to use the new Python"

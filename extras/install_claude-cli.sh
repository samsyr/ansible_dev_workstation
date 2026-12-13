#!/bin/bash

set -euo pipefail

# Claude installs into the user's home. Drop sudo privileges before any checks.
if (( EUID == 0 )); then
    if [[ -z ${SUDO_USER:-} || ! ${SUDO_UID:-} =~ ^[1-9][0-9]*$ ]] ||
       [[ $(id -u -- "$SUDO_USER") != "$SUDO_UID" ]]; then
        echo "Run this script as the intended non-root user." >&2
        exit 1
    fi
    exec sudo -H -u "$SUDO_USER" -- /bin/bash -- "$0"
fi

# Resolve the account from the effective UID even if USER or HOME was inherited.
account=$(getent passwd "$EUID")
IFS=: read -r USER _ _ _ _ HOME _ <<< "$account"
export USER HOME LOGNAME="$USER"

claude_bin="$HOME/.local/bin/claude"
if [[ -x $claude_bin ]]; then
    echo "Claude is already installed for $USER."
elif command -v claude >/dev/null 2>&1; then
    exec claude --version
else
    if [[ ! -d $HOME || ! -w $HOME ]]; then
        echo "Error: $USER cannot write to $HOME." >&2
        exit 1
    fi

    echo "Installing Claude for $USER in $HOME."
    if ! curl -fsSL https://claude.ai/install.sh | bash -s latest; then
        echo "Error: Failed to install Claude for $USER." >&2
        exit 1
    fi
fi

"$claude_bin" --version
if [[ :$PATH: != *":$HOME/.local/bin:"* ]]; then
    echo 'Add this line to your shell profile: export PATH="$HOME/.local/bin:$PATH"'
fi

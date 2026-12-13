#!/bin/bash

set -o pipefail

if command -v codex >/dev/null 2>&1; then
    echo "Codex is already installed."
    exit 0
fi

if ! curl -fsSL https://chatgpt.com/codex/install.sh | sh; then
    echo "Error: Failed to install Codex." >&2
    exit 1
fi

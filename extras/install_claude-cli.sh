#!/bin/bash

set -o pipefail

if command -v claude >/dev/null 2>&1 || [[ -x "$HOME/.local/bin/claude" ]]; then
    echo "Claude is already installed."
    exit 0
fi

if ! curl -fsSL https://claude.ai/install.sh | bash -s latest; then
    echo "Error: Failed to install Claude." >&2
    exit 1
fi

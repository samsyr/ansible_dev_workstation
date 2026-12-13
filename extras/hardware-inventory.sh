#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

interactive=true

case "${1:-}" in
    '') ;;
    --non-interactive) interactive=false ;;
    *) printf 'Usage: %s [--non-interactive]\n' "$0" >&2; exit 2 ;;
esac

if ! command -v inxi >/dev/null 2>&1; then
    echo 'Missing dependency: install with sudo apt install inxi' >&2
    exit 1
fi

printf '=== Hardware inventory v1.1 ===\n'
printf 'Collected (UTC): %s\n\n' "$(date -u +%FT%TZ)"

inxi -S -M -B -C -m -G -D -N -xxx -z --zu -c 0

printf '\n=== Storage devices ===\n'
lsblk -d -e 7,11 -o NAME,MODEL,SIZE,ROTA,TYPE,TRAN

# Read from the terminal even when stdout is piped to tee or a file.
known_defects=''
defects_status='not_provided'

if "$interactive" && { exec 3</dev/tty; } 2>/dev/null; then
    printf '\nKnown defects (any language, one line; Enter to skip): ' >&2

    if IFS= read -r known_defects <&3; then
        defects_status='answered'
    fi

    exec 3<&-
fi

printf '\n=== Known defects (raw user input) ===\n'
printf 'Status: %s\n' "$defects_status"
printf 'Description: %s\n' "$known_defects"

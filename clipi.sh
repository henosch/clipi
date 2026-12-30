#!/usr/bin/env bash
# clipi.sh - Universal clipboard tool via OSC 52
# Works on any system with bash and base64 (or openssl)
# No compilation needed, no architecture dependencies

set -euo pipefail

VERSION="2.0"

usage() {
    echo "clipi.sh $VERSION - Terminal Clipboard via OSC 52"
    echo ""
    echo "Usage:"
    echo "  $0 [text]       Copy text to clipboard"
    echo "  $0 --help       Show this help"
    echo "  echo text | $0  Copy from stdin"
    echo "  cat file | $0   Copy file to clipboard"
    echo ""
    echo "Requires terminal with OSC 52 support:"
    echo "  iTerm2, kitty, WezTerm, GNOME Terminal, Konsole"
}

# Find base64 encoder
b64encode() {
    if command -v base64 >/dev/null 2>&1; then
        base64 | tr -d '\n'
    elif command -v openssl >/dev/null 2>&1; then
        openssl base64 | tr -d '\n'
    else
        echo "Error: base64 or openssl required" >&2
        exit 1
    fi
}

main() {
    local text=""

    if [[ $# -ge 1 && ("$1" == "--help" || "$1" == "-h") ]]; then
        usage
        return 0
    fi

    if [[ $# -ge 1 ]]; then
        # Combine arguments with spaces
        text="$*"
    elif [[ ! -t 0 ]]; then
        # Read from stdin
        text=$(cat)
    else
        usage
        return 1
    fi

    if [[ -z "$text" ]]; then
        usage
        return 1
    fi

    # Encode and emit OSC 52
    local encoded
    encoded=$(printf '%s' "$text" | b64encode)
    printf '\033]52;c;%s\007' "$encoded"
}

main "$@"

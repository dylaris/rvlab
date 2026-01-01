#!/bin/sh

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
RESET='\033[0m'

# Usage
usage() {
    echo "Usage: $0 [options]"
    echo "Options:"
    echo "  -f FILE    check file"
    echo "  -t TOOL    check tool"
    echo "  -h         show this help"
    exit 0
}

# Check tool
check_tool() {
    if command -v "$1" >/dev/null 2>&1; then
        echo -e "${GREEN}y${RESET} $1"
        return 0
    else
        echo -e "${RED}n${RESET} $1 (not found)"
        return 1
    fi
}

# Check file
check_file() {
    if [ -f "$1" ]; then
        local size=$(stat -c%s "$1" 2>/dev/null || stat -f%z "$1" 2>/dev/null)
        echo -e "${GREEN}y${RESET} $1 (${size} bytes)"
        return 0
    else
        echo -e "${RED}n${RESET} $1 (missing)"
        return 1
    fi
}

# Main
main() {
    local files=""
    local tools=""

    # Parse args
    while getopts "f:p:t:h" opt; do
        case $opt in
            f) files="$files $OPTARG" ;;
            t) tools="$tools $OPTARG" ;;
            h) usage ;;
            *) usage ;;
        esac
    done

    echo "=== Check Begin ==="

    # Tools
    if [ -n "$tools" ]; then
        echo -e "\n[Tools]"
        for tool in $tools; do
            check_tool "$tool"
        done
    fi

    # Files
    if [ -n "$files" ]; then
        echo -e "\n[Files]"
        for file in $files; do
            check_file "$file"
        done
    fi

    echo -e "\n=== Check End ==="
}

main "$@"

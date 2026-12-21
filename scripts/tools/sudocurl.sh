#!/usr/bin/env bash

set -Eeuo pipefail

if ((EUID != 0)); then
    echo "Run this script as root (for example: sudo ./sudocurl.sh)." >&2
    exit 1
fi

curl -fsSL https://starship.rs/install.sh | sh -s -- -y

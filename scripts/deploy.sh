#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

HOST="${1:?Usage: $0 <host> [switch|test|boot|dry-activate]}"
ACTION="${2:-switch}"

case "$HOST" in
    secondary) TARGET="eepy@62.83.150.160" ;;
    *) echo "Unknown host: $HOST"; exit 1 ;;
esac

EXTRA_ARGS=()
[[ "$(uname -s)-$(uname -m)" != "Linux-x86_64" ]] && EXTRA_ARGS+=(--build-host "$TARGET")

nix run nixpkgs#nixos-rebuild -- "$ACTION" --flake ".#$HOST" --target-host "$TARGET" "${EXTRA_ARGS[@]}" --sudo --ask-sudo-password

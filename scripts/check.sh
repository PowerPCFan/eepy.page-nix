#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

for HOST in "${@:-secondary}"; do
    echo "Evaluating .#nixosConfigurations.$HOST..."
    nix eval ".#nixosConfigurations.$HOST.config.system.build.toplevel.drvPath"
done

#!/usr/bin/env bash
# Prepare an Ubuntu VPS for theadoc, or update its base setup.
# Safe to run again.
set -euo pipefail

target=${1:?Usage: bash host/host.sh SSH_TARGET}
cd "$(dirname "$0")"
remote=$(ssh "$target" mktemp -d)
scp -q server/* "$target:$remote/"
ssh "$target" "bash $remote/setup.sh && rm -rf $remote"

#!/usr/bin/env bash
# Copy the server's database snapshots to this machine. Keeps local copies the server already pruned.
set -euo pipefail

target=${1:?Usage: bash host/pull-backups.sh SSH_TARGET [DIRECTORY]}
dir=${2:-$HOME/theadoc-backups}
mkdir -p "$dir"
chmod 0700 "$dir"
rsync -a "$target:/var/backups/theadoc/" "$dir/"
echo "Snapshots in $dir"

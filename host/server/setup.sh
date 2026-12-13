#!/usr/bin/env bash
# Run as root on the VPS. host.sh copies this directory over and calls it.
set -euo pipefail
cd "$(dirname "$0")"
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get -y upgrade
apt-get install -y ca-certificates curl gpg rsync sqlite3 unattended-upgrades

# Caddy from its own repository: Ubuntu's package lags years behind.
keyring=/usr/share/keyrings/caddy-stable-archive-keyring.gpg
if [[ ! -f $keyring ]]; then
    curl -fsSL https://dl.cloudsmith.io/public/caddy/stable/gpg.key | gpg --dearmor -o "$keyring"
    curl -fsSL https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt \
        >/etc/apt/sources.list.d/caddy-stable.list
    apt-get update
fi
apt-get install -y caddy

# Security updates daily, rebooting at night when a kernel update needs it.
install -m 0644 20auto-upgrades /etc/apt/apt.conf.d/20auto-upgrades
install -m 0644 52theadoc-upgrades /etc/apt/apt.conf.d/52theadoc-upgrades

# Swap gives Chrome previews headroom on a 4 GB server.
if [[ ! -f /swapfile ]]; then
    fallocate -l 2G /swapfile
    chmod 0600 /swapfile
    mkswap /swapfile
    echo '/swapfile none swap sw 0 0' >>/etc/fstab
fi
swapon --all

# theadoc.de redirects; deploy/install.sh adds the workshop and exercise hosts.
install -d -m 0755 /etc/caddy/sites
install -m 0644 Caddyfile /etc/caddy/Caddyfile
install -m 0644 theadoc.caddy /etc/caddy/sites/theadoc.caddy
caddy validate --adapter caddyfile --config /etc/caddy/Caddyfile
systemctl enable --now caddy
systemctl reload caddy

# Nightly database snapshots in /var/backups/theadoc.
install -m 0755 theadoc-backup /usr/local/sbin/theadoc-backup
install -m 0644 theadoc-backup.service theadoc-backup.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now theadoc-backup.timer

echo "Host ready. Deploy theadoc with mise run deploy."

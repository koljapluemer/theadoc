# Server

theadoc runs alone on one Hetzner Cloud VPS in Germany: x86 (CX or CPX line), 2 vCPU, 4 GB RAM, Ubuntu 26.04, IPv4 `2.31.246.145` and IPv6 `2a01:4f8:c01e:28fd::1`. x86 matters: Chrome Headless Shell, used for previews, has no Linux ARM build.

| Host | Serves |
| --- | --- |
| `theadoc.de` | teacher workshop and MCP |
| `uebung.theadoc.de` | exercises shared with students |
| `www.theadoc.de`, `schule.theadoc.de` | redirect to `theadoc.de` |

Activity addresses of the learning app that was on `theadoc.de` before redirect to www.samlearns.org. `deploy/install.sh` writes all of this to `/etc/caddy/sites/theadoc.caddy`. Exercises need their own host, so published exercise code never runs on the origin of the teachers' session.

The Hetzner Cloud Firewall allows inbound TCP 22, 80 and 443, UDP 443 (HTTP/3) and ICMP. Outbound is open. SSH accepts keys only.

DNS for `theadoc.de` is a Hetzner zone. [theadoc.de.zone](theadoc.de.zone) holds its records; import changes with `hcloud zone import-zonefile --zonefile host/theadoc.de.zone theadoc.de`, which replaces all records.

## Prepare the host

```sh
mise run host        # or: bash host/host.sh root@theadoc.de
```

`server/setup.sh` runs as root and can run again. It upgrades packages, installs current Caddy, turns on daily security updates (with a reboot at 03:00 when a kernel update needs one), adds a 2 GB swap file, installs the main `Caddyfile`, and installs `theadoc-backup` with a timer at 02:30. Then run `mise run deploy`. Caddy gets certificates from Let's Encrypt once DNS points at the server.

## Backups

`theadoc-backup` writes a consistent SQLite snapshot to `/var/backups/theadoc/<time>/` and deletes it after 14 days. Copy them off the server regularly:

```sh
mise run backups     # to ~/theadoc-backups
```

Hetzner's server backups are a paid option in the console.

## Restore or move data

```sh
systemctl stop schule-theadoc
install -o schule-theadoc -g schule-theadoc -m 0600 schule.sqlite3 /var/lib/schule-theadoc/
rm -f /var/lib/schule-theadoc/schule.sqlite3-wal /var/lib/schule-theadoc/schule.sqlite3-shm
systemctl start schule-theadoc
```

## Operations

```sh
systemctl status schule-theadoc caddy
journalctl -u schule-theadoc -f
schule-invite                           # print a sign-up link for a teacher
schule-teacher teacher@example.org      # create a teacher account
```

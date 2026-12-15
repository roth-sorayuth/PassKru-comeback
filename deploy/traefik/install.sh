#!/usr/bin/env bash
# Install Traefik and run it on ports 80/443.  bash deploy/traefik/install.sh
set -euo pipefail
VERSION=v3.8.0
HERE="$(cd "$(dirname "$0")" && pwd)"

if ! /usr/local/bin/traefik version 2>/dev/null | grep -q "${VERSION#v}"; then
  tmp="$(mktemp -d)"
  file="traefik_${VERSION}_linux_amd64.tar.gz"
  base="https://github.com/traefik/traefik/releases/download/$VERSION"
  (cd "$tmp" && curl -fsSLO "$base/$file" && curl -fsSLO "$base/traefik_${VERSION}_checksums.txt" \
    && grep " [*./]*$file\$" "traefik_${VERSION}_checksums.txt" | sha256sum -c - && tar -xzf "$file" traefik)
  sudo install -m 755 "$tmp/traefik" /usr/local/bin/traefik
  rm -rf "$tmp"
fi

id traefik >/dev/null 2>&1 || sudo useradd --system --no-create-home --shell /usr/sbin/nologin traefik
sudo install -d -m 755 /etc/traefik
sudo install -d -m 700 -o traefik -g traefik /var/lib/traefik
sudo install -m 644 "$HERE/traefik.yml" "$HERE/dynamic.yml" /etc/traefik/
sudo install -m 644 "$HERE/traefik.service" /etc/systemd/system/traefik.service
sudo systemctl daemon-reload

# Static frontends (pm2). Traefik takes ports 80/443, so nginx must be off.
if systemctl list-unit-files nginx.service | grep -q nginx; then sudo systemctl disable --now nginx; fi
sudo mkdir -p /var/www/passkru/client /var/www/passkru/admin
sudo chown -R "$USER":"$USER" /var/www/passkru
(cd "$HERE/../.." && pm2 startOrReload deploy/ecosystem.config.cjs --only passkru-app,passkru-admin)
pm2 save
sudo env PATH="$PATH" pm2 startup systemd -u "$USER" --hp "$HOME" >/dev/null
sudo systemctl enable traefik
sudo systemctl restart traefik
sleep 5
systemctl is-active --quiet traefik
echo "Traefik is running."

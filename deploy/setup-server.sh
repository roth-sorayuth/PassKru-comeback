#!/usr/bin/env bash
# One-time VPS setup (Ubuntu). Run as the ubuntu user: bash setup-server.sh
set -euo pipefail

sudo apt-get update
sudo apt-get install -y git curl ufw rsync

# Node 22 + pm2
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt-get install -y nodejs
sudo npm i -g pm2

# Firewall: SSH + web only (API stays on 127.0.0.1:5000 behind Traefik)
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable

sudo mkdir -p /var/www/passkru/{client,admin}
sudo chown -R "$USER":"$USER" /var/www/passkru
echo "Done. Next: clone repo to ~/PassKru, run deploy/traefik/install.sh, create server/.env, run deploy/deploy.sh"

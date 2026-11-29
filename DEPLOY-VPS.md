# Deploying PassKru on DP Cloud VPS (frontend + backend), Supabase for DB

Server: `passkru-server` · `ssh ubuntu@157.10.73.38` · Ubuntu · Traefik + pm2.
The database stays on Supabase; nothing here touches it.

## 0. Before you start
1. **Change the VPS password** (it was shared in chat) and switch to SSH keys:
   `ssh-copy-id ubuntu@157.10.73.38`, then set `PasswordAuthentication no` in `/etc/ssh/sshd_config`.
2. **No domain yet:** use `DOMAIN=157-10-73-38.sslip.io` (free wildcard DNS that resolves to the VPS IP, no DNS setup needed; HTTPS via Traefik and Let's Encrypt works). Hosts become `app.`, `admin.`, `api.157-10-73-38.sslip.io`. When you buy a real domain, add A records and rerun the Traefik install and deploy with the new `DOMAIN`.

## 1. One-time setup (on the VPS)
```bash
git clone https://github.com/roth-sorayuth/<repo>.git ~/PassKru && cd ~/PassKru
bash deploy/setup-server.sh
```

## 2. API env (`~/PassKru/server/.env`, never commit)
Copy `server/.env.example` and set (see DEPLOY.md §2 for details):
`NODE_ENV=production`, `PORT=5000`, `DATABASE_URL`/`DIRECT_URL` (Supabase),
`JWT_SECRET`, `FRONTEND_URL=https://app.157-10-73-38.sslip.io`,
`CORS_ORIGINS=https://app.157-10-73-38.sslip.io,https://admin.157-10-73-38.sslip.io`,
`GOOGLE_CALLBACK_URL=https://api.157-10-73-38.sslip.io/api/auth/google/callback`,
Supabase URL + service role key, `BREVO_API_KEY`/`EMAIL_FROM`, Gemini keys.

## 3. Traefik + HTTPS
```bash
bash deploy/traefik/install.sh
```
Traefik owns ports 80/443 and gets Let's Encrypt certificates automatically (no certbot).
It sends `api.` to the API on :5000, `app.` to :8080 and `admin.` to :8081 (static files served by `pm2 serve`). nginx is not used.
Routes: `deploy/traefik/dynamic.yml`. Logs: `sudo journalctl -u traefik -f`.
For a new domain, replace the name in `dynamic.yml`, then rerun the script.

## 4. Deploy / redeploy
```bash
DOMAIN=157-10-73-38.sslip.io bash deploy/deploy.sh
```
Check: `curl https://api.157-10-73-38.sslip.io/health`, `pm2 logs passkru-api`.

## 5. Google OAuth
Add redirect `https://api.157-10-73-38.sslip.io/api/auth/google/callback` and origins
`https://app.157-10-73-38.sslip.io`, `https://admin.157-10-73-38.sslip.io` in Google Cloud Console.

## Notes
- Outbound SMTP may be blocked on VPS plans; Brevo HTTPS API avoids that.
- Supabase may need to allow the VPS IP if network restrictions are on.
- Update `client/index.html` canonical, `robots.txt`, `sitemap.xml` to the new domain.

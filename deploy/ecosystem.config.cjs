// Static frontends use pm2's built-in file server; Traefik routes to these ports.
const site = (name, dir, port) => ({
  name,
  script: 'serve',
  env: { PM2_SERVE_PATH: dir, PM2_SERVE_PORT: port, PM2_SERVE_HOST: '127.0.0.1', PM2_SERVE_SPA: 'true', PM2_SERVE_HOMEPAGE: '/index.html' },
});

module.exports = {
  apps: [
    {
      name: 'passkru-api',
      cwd: './server',
      script: 'src/server.js',
      env: { NODE_ENV: 'production', PORT: 5000 },
      max_memory_restart: '400M',
    },
    site('passkru-app', '/var/www/passkru/client', 8080),
    site('passkru-admin', '/var/www/passkru/admin', 8081),
  ],
};

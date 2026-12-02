#!/usr/bin/env bash
#
# Stop serving the ecommerce-mall frontend (removes the Nginx site and reloads Nginx).
# This does NOT stop the Nginx service itself.
#
set -euo pipefail

NGINX_SITE="${NGINX_SITE:-/etc/nginx/conf.d/ecommerce-mall.conf}"

SUDO=""
if [ "$(id -u)" -ne 0 ]; then SUDO="sudo"; fi

if [ -f "$NGINX_SITE" ]; then
  $SUDO rm -f "$NGINX_SITE"
  echo "Removed Nginx site config: $NGINX_SITE"
else
  echo "Nginx site config not found: $NGINX_SITE"
fi

if command -v nginx >/dev/null 2>&1; then
  $SUDO nginx -t
  if systemctl is-active --quiet nginx 2>/dev/null; then
    $SUDO systemctl reload nginx
  fi
fi

echo "Frontend site disabled."
#!/usr/bin/env bash
#
# Build the ecommerce-mall frontend and serve it with Nginx on a Linux VM (CentOS/RHEL).
#
# Usage:
#   ./start.sh                                  # build + deploy; auto-detects backend URL
#   BACKEND_URL=http://1.2.3.4:4000 ./start.sh   # explicit backend API base URL
#   WEB_ROOT=/var/www/ecommerce-mall ./start.sh  # custom web root
#
# Prerequisite (as root or via sudo):
#   sudo dnf install -y nginx        # or: sudo yum install -y nginx
#
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$APP_DIR"

WEB_ROOT="${WEB_ROOT:-/var/www/ecommerce-mall}"
NGINX_SITE="${NGINX_SITE:-/etc/nginx/conf.d/ecommerce-mall.conf}"

if ! command -v node >/dev/null 2>&1; then
  echo "ERROR: Node.js is not installed. Install Node.js 20+ first." >&2
  exit 1
fi
if ! command -v npm >/dev/null 2>&1; then
  echo "ERROR: npm is not installed." >&2
  exit 1
fi
if ! command -v nginx >/dev/null 2>&1; then
  echo "ERROR: Nginx is not installed. Install with: sudo dnf install -y nginx" >&2
  exit 1
fi

SUDO=""
if [ "$(id -u)" -ne 0 ]; then SUDO="sudo"; fi

# Determine how the browser will reach the backend API.
if [ -z "${BACKEND_URL:-}" ]; then
  VM_IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
  BACKEND_URL="http://${VM_IP:-localhost}:4000"
  echo "BACKEND_URL not set; defaulting to ${BACKEND_URL}"
fi

echo "Installing frontend dependencies..."
if [ -f package-lock.json ]; then npm ci; else npm install; fi

echo "Building static assets..."
npm run build

echo "Deploying build output to ${WEB_ROOT}..."
$SUDO mkdir -p "$WEB_ROOT"
$SUDO rm -rf "${WEB_ROOT:?}/"*
$SUDO cp -r "$APP_DIR/dist/." "$WEB_ROOT/"

echo "Writing runtime config (API_BASE_URL=${BACKEND_URL})..."
printf 'window.__APP_CONFIG__ = { API_BASE_URL: "%s" };\n' "$BACKEND_URL" | $SUDO tee "$WEB_ROOT/config.js" >/dev/null

echo "Installing Nginx site config at ${NGINX_SITE}..."
$SUDO cp "$APP_DIR/nginx.conf" "$NGINX_SITE"

# SELinux (CentOS/RHEL): ensure Nginx is allowed to read the web root.
if command -v restorecon >/dev/null 2>&1; then
  $SUDO restorecon -Rv "$WEB_ROOT" >/dev/null 2>&1 || true
fi

echo "Validating and (re)loading Nginx..."
$SUDO nginx -t
if systemctl is-active --quiet nginx 2>/dev/null; then
  $SUDO systemctl reload nginx
else
  $SUDO systemctl enable --now nginx
fi

FRONT_PORT="$(awk '/listen[[:space:]]+[0-9]+/ {gsub(/;/,""); print $2; exit}' "$APP_DIR/nginx.conf")"

# Open the frontend port in firewalld if it is running (best effort).
if command -v firewall-cmd >/dev/null 2>&1 && $SUDO firewall-cmd --state >/dev/null 2>&1; then
  if [ -n "${FRONT_PORT:-}" ]; then
    $SUDO firewall-cmd --permanent --add-port="${FRONT_PORT}/tcp" >/dev/null 2>&1 || true
    $SUDO firewall-cmd --reload >/dev/null 2>&1 || true
  fi
fi

echo ""
echo "Frontend deployed successfully."
echo "  Open   : http://<vm-ip>:${FRONT_PORT:-80}/"
echo "  API    : ${BACKEND_URL}"
echo "  Web dir: ${WEB_ROOT}"
echo "  Nginx  : ${NGINX_SITE}"
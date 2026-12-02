#!/usr/bin/env bash
#
# Deploy a prebuilt ecommerce-mall frontend bundle to Nginx on a Linux VM (CentOS/RHEL).
# This step does NOT build; it consumes an existing build artifact produced by ./build.sh.
#
# Usage:
#   ./deploy.sh                              # deploy ./dist
#   ./deploy.sh --dist /path/to/dist         # deploy a built directory
#   ./deploy.sh --dist /path/to/dist.tar.gz  # deploy an archive (.tar.gz/.tgz/.tar/.zip)
#   DIST_DIR=/path/to/dist ./deploy.sh
#   BACKEND_URL=http://1.2.3.4:4000 ./deploy.sh
#   WEB_ROOT=/var/www/ecommerce-mall ./deploy.sh
#
# Prerequisite (as root or via sudo):
#   sudo dnf install -y nginx        # or: sudo yum install -y nginx
#   # archive support: tar is standard; install unzip only for .zip archives
#
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

WEB_ROOT="${WEB_ROOT:-/var/www/ecommerce-mall}"
NGINX_SITE="${NGINX_SITE:-/etc/nginx/conf.d/ecommerce-mall.conf}"

usage() {
  cat <<'EOF'
Usage: ./deploy.sh [--dist <dir|archive>]

Deploy a prebuilt frontend bundle to Nginx.

Options:
  --dist <path>   Build artifact to deploy: a directory or an archive
                  (.tar.gz / .tgz / .tar / .zip). Defaults to ./dist.
  -h, --help      Show this help.

Environment:
  DIST_DIR     Same as --dist (directory)
  DIST_ARCHIVE Same as --dist (archive)
  BACKEND_URL  Public backend base URL baked into config.js
  WEB_ROOT     Nginx document root (default /var/www/ecommerce-mall)
  NGINX_SITE   Nginx site config path (default /etc/nginx/conf.d/ecommerce-mall.conf)
EOF
}

# ---- resolve the build artifact -------------------------------------------
ARTIFACT="${DIST_DIR:-${DIST_ARCHIVE:-}}"
while [ $# -gt 0 ]; do
  case "$1" in
    --dist)
      ARTIFACT="${2:-}"
      shift 2
      ;;
    --dist=*)
      ARTIFACT="${1#*=}"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "ERROR: unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      ARTIFACT="$1"
      shift
      ;;
  esac
done
if [ -z "$ARTIFACT" ]; then ARTIFACT="$APP_DIR/dist"; fi

if [ ! -e "$ARTIFACT" ]; then
  echo "ERROR: build artifact not found: $ARTIFACT" >&2
  echo "Run ./build.sh first, or pass --dist <dir|archive>." >&2
  exit 1
fi
ARTIFACT="$(cd "$(dirname "$ARTIFACT")" && pwd)/$(basename "$ARTIFACT")"

if ! command -v nginx >/dev/null 2>&1; then
  echo "ERROR: Nginx is not installed. Install with: sudo dnf install -y nginx" >&2
  exit 1
fi

SRC_DIR=""
TMP_DIR=""
cleanup() { if [ -n "$TMP_DIR" ]; then rm -rf "$TMP_DIR"; fi; }
trap cleanup EXIT

if [ -d "$ARTIFACT" ]; then
  SRC_DIR="$ARTIFACT"
else
  echo "Extracting archive: $ARTIFACT"
  TMP_DIR="$(mktemp -d)"
  case "$ARTIFACT" in
    *.tar.gz|*.tgz) tar -xzf "$ARTIFACT" -C "$TMP_DIR" ;;
    *.tar)          tar -xf  "$ARTIFACT" -C "$TMP_DIR" ;;
    *.zip)
      if command -v unzip >/dev/null 2>&1; then
        unzip -q "$ARTIFACT" -d "$TMP_DIR"
      else
        echo "ERROR: unzip is required to extract .zip archives." >&2
        exit 1
      fi
      ;;
    *)
      echo "ERROR: unsupported archive type: $ARTIFACT" >&2
      echo "Supported: .tar.gz, .tgz, .tar, .zip — or pass a directory." >&2
      exit 1
      ;;
  esac

  # If the archive wrapped everything in a single top-level directory, descend into it.
  shopt -s nullglob
  entries=("$TMP_DIR"/*)
  shopt -u nullglob
  if [ "${#entries[@]}" -eq 1 ] && [ -d "${entries[0]}" ] && [ -f "${entries[0]}/index.html" ]; then
    SRC_DIR="${entries[0]}"
  else
    SRC_DIR="$TMP_DIR"
  fi
fi

if [ ! -f "$SRC_DIR/index.html" ]; then
  echo "ERROR: '$ARTIFACT' does not look like a built frontend (missing index.html)." >&2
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

echo "Deploying '${SRC_DIR}' to ${WEB_ROOT}..."
$SUDO mkdir -p "$WEB_ROOT"
$SUDO rm -rf "${WEB_ROOT:?}/"*
$SUDO cp -r "$SRC_DIR/." "$WEB_ROOT/"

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
echo "  Source : ${ARTIFACT}"
echo "  Open   : http://<vm-ip>:${FRONT_PORT:-80}/"
echo "  API    : ${BACKEND_URL}"
echo "  Web dir: ${WEB_ROOT}"
echo "  Nginx  : ${NGINX_SITE}"
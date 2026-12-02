#!/usr/bin/env bash
#
# Build the ecommerce-mall frontend into a static bundle (dist/).
# This step ONLY produces the build artifact; it never touches Nginx or the web root.
# Publish it afterwards with deploy.sh (optionally on a different machine).
#
# Usage:
#   ./build.sh
#
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$APP_DIR"

if ! command -v node >/dev/null 2>&1; then
  echo "ERROR: Node.js is not installed. Install Node.js 20+ first." >&2
  exit 1
fi
if ! command -v npm >/dev/null 2>&1; then
  echo "ERROR: npm is not installed." >&2
  exit 1
fi

echo "Installing frontend dependencies..."
if [ -f package-lock.json ]; then npm ci; else npm install; fi

echo "Building static assets..."
rm -rf dist
npm run build

if [ ! -f "$APP_DIR/dist/index.html" ]; then
  echo "ERROR: build failed, dist/index.html not found." >&2
  exit 1
fi

echo ""
echo "Frontend build completed: $APP_DIR/dist"
echo "Deploy it with:"
echo "  ./deploy.sh                              # deploy the local dist/"
echo "  ./deploy.sh --dist /path/to/dist         # deploy a copied directory"
echo "  ./deploy.sh --dist /path/to/dist.tar.gz  # deploy an archive (.tar.gz/.tgz/.tar/.zip)"
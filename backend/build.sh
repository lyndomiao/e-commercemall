#!/usr/bin/env bash
#
# Install the ecommerce-mall backend production dependencies (build step).
# This only prepares the runtime environment; it does not start the server.
# Run start.sh afterwards to launch the backend.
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

echo "Installing backend production dependencies..."
if [ -f package-lock.json ]; then npm ci --omit=dev; else npm install --omit=dev; fi

echo "Backend build completed (production dependencies installed)."
echo "Start it with: ./start.sh"
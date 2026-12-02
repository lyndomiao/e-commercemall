#!/usr/bin/env bash
#
# Start the ecommerce-mall backend (Express) on a Linux VM.
# Dependencies must already be installed — run ./build.sh first.
#
# Usage:
#   ./start.sh                 # start on default port 4000
#   PORT=4100 ./start.sh       # start on a custom port
#
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$APP_DIR"

PORT="${PORT:-4000}"
PID_FILE="$APP_DIR/backend.pid"
LOG_FILE="$APP_DIR/backend.log"

if ! command -v node >/dev/null 2>&1; then
  echo "ERROR: Node.js is not installed. Install Node.js 20+ first." >&2
  exit 1
fi

if [ ! -d "$APP_DIR/node_modules" ]; then
  echo "ERROR: production dependencies are not installed. Run ./build.sh first." >&2
  exit 1
fi

if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
  echo "Backend is already running (PID $(cat "$PID_FILE")). Run ./stop.sh first."
  exit 0
fi

echo "Starting backend on port ${PORT}..."
PORT="$PORT" nohup node src/index.js >"$LOG_FILE" 2>&1 &
echo $! > "$PID_FILE"

sleep 1
if kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
  echo "Backend started (PID $(cat "$PID_FILE"))."
  echo "  Listen : 0.0.0.0:${PORT}"
  echo "  Health : http://<vm-ip>:${PORT}/api/health"
  echo "  Log    : $LOG_FILE"
else
  echo "ERROR: backend failed to start. See $LOG_FILE" >&2
  tail -n 20 "$LOG_FILE" >&2 || true
  exit 1
fi
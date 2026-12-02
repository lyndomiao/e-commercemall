#!/usr/bin/env bash
#
# Stop the ecommerce-mall backend started by start.sh.
#
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PID_FILE="$APP_DIR/backend.pid"

if [ ! -f "$PID_FILE" ]; then
  echo "Backend is not running (no PID file)."
  exit 0
fi

PID="$(cat "$PID_FILE")"
if kill -0 "$PID" 2>/dev/null; then
  kill "$PID"
  echo "Sent SIGTERM to backend (PID $PID)."
  for _ in $(seq 1 10); do
    if ! kill -0 "$PID" 2>/dev/null; then break; fi
    sleep 0.5
  done
  if kill -0 "$PID" 2>/dev/null; then
    echo "Backend did not exit in time, sending SIGKILL."
    kill -9 "$PID" || true
  fi
else
  echo "Process $PID is not running."
fi

rm -f "$PID_FILE"
echo "Backend stopped."
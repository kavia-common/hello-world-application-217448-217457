#!/usr/bin/env bash
set -euo pipefail
# Validation script for testing_and_validation
WORKSPACE="/home/kavia/workspace/code-generation/hello-world-application-217448-217457/hello_world_native_app"
cd "$WORKSPACE"
# Build (no-op)
make -s build
# Headless verification: ensure expected text in source
python3 scripts/verify_text.py
# Ensure DISPLAY is set (container provides VNC/X at :99 per environment)
if [ -z "${DISPLAY:-}" ]; then
  export DISPLAY=:99
fi
# Deterministic Tk healthcheck
python3 - <<'PY'
import sys, os
os.environ['DISPLAY'] = os.environ.get('DISPLAY','')
try:
    import tkinter as tk
    root = tk.Tk()
    root.update()
    root.destroy()
    sys.exit(0)
except Exception as e:
    print('DISPLAY/Tk validation failed:', e, file=sys.stderr)
    sys.exit(2)
PY
PY_EXIT=$?
if [ $PY_EXIT -ne 0 ]; then
  echo "DISPLAY or X server not available (DISPLAY=${DISPLAY}). Skipping GUI start and GUI-dependent tests." >&2
  echo 'validation: HEADLESS_OK'
  exit 0
fi
# Run widget-level assertions (will exit non-zero on failure)
python3 scripts/widget_assert.py
# Start GUI and capture sentinel into a log
LOG="$WORKSPACE/validation.log"
PYTHON=$(command -v python3)
export DISPLAY=${DISPLAY}
nohup "$PYTHON" "$WORKSPACE/src/main.py" >"$LOG" 2>&1 &
APP_PID=$!
# Poll for sentinel and process liveness (max 15s)
SECS=0
FOUND=1
while [ $SECS -lt 15 ]; do
  if ! kill -0 "$APP_PID" >/dev/null 2>&1; then
    echo 'App process terminated prematurely' >&2
    echo '--- log ---'
    tail -n +1 "$LOG" || true
    exit 4
  fi
  if grep -q 'SENTINEL: UI_INITIALIZED' "$LOG" 2>/dev/null; then FOUND=0; break; fi
  sleep 1; SECS=$((SECS+1))
done
if [ $FOUND -ne 0 ]; then
  echo 'App did not write startup sentinel within timeout' >&2
  echo '--- log ---'
  tail -n +1 "$LOG" || true
  kill "$APP_PID" || true
  exit 5
fi
# Evidence
echo "App started pid=$APP_PID"
ps -p "$APP_PID" -o pid,cmd || true
echo '--- log tail ---'
tail -n 50 "$LOG" || true
# Stop gracefully
kill "$APP_PID" || true
# Wait up to 5s for exit
SECS=0
while [ $SECS -lt 5 ]; do
  if ! kill -0 "$APP_PID" >/dev/null 2>&1; then break; fi
  sleep 1; SECS=$((SECS+1))
done
if kill -0 "$APP_PID" >/dev/null 2>&1; then
  echo 'App did not exit after SIGTERM, sending SIGKILL' >&2
  kill -9 "$APP_PID" || true
fi
wait "$APP_PID" 2>/dev/null || true
echo 'validation: OK'

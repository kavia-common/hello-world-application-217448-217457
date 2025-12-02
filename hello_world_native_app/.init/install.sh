#!/usr/bin/env bash
set -euo pipefail
# Deterministic healthcheck: attempt to create/destroy a Tk root
python3 - <<'PY'
import sys
try:
    import tkinter as tk
    root = tk.Tk()
    root.update()
    root.destroy()
    sys.exit(0)
except Exception:
    sys.exit(1)
PY
PY_EXIT=$?
if [ $PY_EXIT -eq 0 ]; then
  exit 0
fi
# Install python3-tk only when needed
sudo DEBIAN_FRONTEND=noninteractive apt-get update -q && sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -q python3-tk >/dev/null
# Re-validate Tk root creation and surface errors if any
python3 - <<'PY'
import sys
try:
    import tkinter as tk
    root = tk.Tk()
    root.update()
    root.destroy()
    sys.exit(0)
except Exception as e:
    print('ERROR: tkinter Tk() validation failed after install:', e, file=sys.stderr)
    sys.exit(2)
PY

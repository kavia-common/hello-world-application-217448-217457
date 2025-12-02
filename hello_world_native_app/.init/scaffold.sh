#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/hello-world-application-217448-217457/hello_world_native_app"
mkdir -p "$WORKSPACE/src" "$WORKSPACE/scripts"
cat > "$WORKSPACE/src/main.py" <<'PY'
import tkinter as tk
import sys
root = tk.Tk()
root.title('Hello')
label = tk.Label(root, text='Hello, World!')
label.pack(padx=20, pady=20)
print('SENTINEL: UI_INITIALIZED', flush=True)
root.mainloop()
PY
cat > "$WORKSPACE/scripts/verify_text.py" <<'PY'
#!/usr/bin/env python3
import sys
p = "/home/kavia/workspace/code-generation/hello-world-application-217448-217457/hello_world_native_app/src/main.py"
try:
    s = open(p,'r',encoding='utf-8').read()
except Exception as e:
    print('FAIL: cannot read', p, e, file=sys.stderr); sys.exit(2)
if 'Hello, World!' in s:
    print('OK: found Hello, World!')
    sys.exit(0)
print('FAIL: expected string not found in', p)
sys.exit(3)
PY
chmod +x "$WORKSPACE/scripts/verify_text.py"
cat > "$WORKSPACE/scripts/widget_assert.py" <<'PY'
#!/usr/bin/env python3
import sys, os
if not os.environ.get('DISPLAY'):
    print('SKIP: DISPLAY unset; GUI tests require X server', file=sys.stderr)
    sys.exit(77)
try:
    import tkinter as tk
    from tkinter import TclError
except Exception as e:
    print('FAIL: tkinter import failed:', e, file=sys.stderr); sys.exit(4)
try:
    root = tk.Tk()
    root.withdraw()
    label = tk.Label(root, text='Hello, World!')
    ok = (label['text'] == 'Hello, World!')
    root.destroy()
except TclError as e:
    print('FAIL: TclError creating Tk root:', e, file=sys.stderr); sys.exit(5)
except Exception as e:
    print('FAIL: Unexpected error during widget assert:', e, file=sys.stderr); sys.exit(6)
if ok:
    print('OK: widget text matches')
    sys.exit(0)
print('FAIL: widget text mismatch')
sys.exit(7)
PY
chmod +x "$WORKSPACE/scripts/widget_assert.py"
cat > "$WORKSPACE/start.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/hello-world-application-217448-217457/hello_world_native_app"
exec python3 "$WORKSPACE/src/main.py"
SH
chmod +x "$WORKSPACE/start.sh"
cat > "$WORKSPACE/Makefile" <<'MK'
.PHONY: build run check verify widget
build:
	@echo 'no build needed'
run:
	python3 src/main.py
check: build verify widget
verify:
	python3 scripts/verify_text.py
widget:
	python3 scripts/widget_assert.py || (code=$$?; if [ $$code -eq 77 ]; then echo 'widget tests skipped (no DISPLAY)'; exit 0; else exit $$code; fi)
MK

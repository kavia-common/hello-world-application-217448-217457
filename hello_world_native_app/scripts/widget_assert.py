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

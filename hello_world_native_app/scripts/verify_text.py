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

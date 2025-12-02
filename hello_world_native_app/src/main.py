import tkinter as tk
import sys
root = tk.Tk()
root.title('Hello')
label = tk.Label(root, text='Hello, World!')
label.pack(padx=20, pady=20)
print('SENTINEL: UI_INITIALIZED', flush=True)
root.mainloop()

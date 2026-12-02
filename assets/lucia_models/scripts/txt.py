"""txt.py file [y0 y1] : index map as text. 1-5 skin ramp, h=6, t/T top, g gray,
a-d denim, #=outline, .=transparent, w=white.  env MAT=1 marks current HAIR as '*'."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from seg import load, segment, HAIR

a = load(sys.argv[1])
y0 = int(sys.argv[2]) if len(sys.argv) > 2 else 0
y1 = int(sys.argv[3]) if len(sys.argv) > 3 else a.shape[0]
CH = {0: ".", 1: "1", 2: "2", 3: "3", 4: "4", 5: "5", 6: "h", 7: "t", 8: "T",
      9: "g", 10: "G", 11: "a", 12: "b", 13: "c", 14: "d", 15: "w", 232: "#"}
import restyle
FIX = restyle.load_fixes(os.path.dirname(os.path.abspath(sys.argv[1])), [sys.argv[1]])
m = segment(a, FIX.get(os.path.basename(sys.argv[1])[:-4])) if os.environ.get("MAT") else None
w = a.shape[1]
print("    " + "".join(str(x // 10) if x % 10 == 0 else " " for x in range(w)))
print("    " + "".join(str(x % 10) for x in range(w)))
for y in range(y0, min(y1, a.shape[0])):
    row = "".join("*" if m is not None and m[y, x] == HAIR else CH.get(int(a[y, x]), "?")
                  for x in range(w))
    print(f"{y:3d} {row}")

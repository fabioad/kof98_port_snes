"""Subconjunto do plano: só as experiências cujos nomes estão em SEL (json {char: [nomes]}).

Uso: python3 plan_sel.py prog.bin moves_dir <char> saida.txt   (env SEL, BASE=plan|plan_extra)
"""
import json
import os
import subprocess
import sys

if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    subprocess.run([sys.executable, f"{here}/{os.environ.get('BASE', 'plan')}.py", *sys.argv[1:5]], check=True)
    want = set(json.load(open(os.environ["SEL"]))[sys.argv[3]])
    L = [l for l in open(sys.argv[4]) if l.split(";")[0] in want]
    open(sys.argv[4], "w").writelines(L)
    print(sys.argv[3], len(L))

"""Load the frozen stage-7 select state, press START for 4 frames while
sampling CGRAM 144..159 on every frame (covers the round intro and the fight)."""
import sys, ctypes as C, re, struct
sys.path.insert(0, '/run/media/fabio/Dados_BKP/Fabio/kof98_port_snes/tools')
from pathlib import Path
from calibration.headless import Core
from test_fighter_scale_headless import CORE
from test_counter_grab_headless import parse_tables, A, START, GS

roster = {v['name']: v for v in parse_tables().values()}
ROM = sys.argv[1]
STATE = Path(sys.argv[2]).read_bytes()
FRAMES = int(sys.argv[3]) if len(sys.argv) > 3 else 700


def cgram(c, first=144, n=16):
    s = c.save().raw
    m = re.search(rb'PPU:(\d{6}):', s)
    p = s[m.end():m.end() + int(m.group(1))]
    return [struct.unpack_from('<H', p, 64 + 2 * i)[0] for i in range(first, first + n)]


def picks(c):
    c.buttons = [set(), set()]; c.step(4)
    for side, char, lock in ((0, 'kyo', 0x108E), (1, 'terry', 0x108F)):
        c.ram[0xF052 + side] = roster[char]['cell']
        for _ in range(10):
            c.step(4); c.buttons[side] = {A}; c.step(4); c.buttons[side] = set(); c.step(8)
            if c.ram[lock] == 1:
                break


c = Core(CORE, ROM)
try:
    c.load(C.create_string_buffer(STATE))
    picks(c)
    prev = cgram(c)
    c.buttons[0] = {START}
    bad = 0
    gss = []
    for f in range(1, FRAMES + 1):
        if f == 5:
            c.buttons[0] = set()
        c.step(1)
        gs = c.word(GS)
        if not gss or gss[-1][1] != gs:
            gss.append((f, gs))
        cur = cgram(c)
        if cur != prev:
            diff = [(144 + i, hex(prev[i]), hex(cur[i]))
                    for i in range(len(prev)) if prev[i] != cur[i]]
            print('frame %4d gs=%d %s' % (f, gs, diff), flush=True)
            prev = cur
            bad += 1
    print('gs trail:', gss[:14])
    print('stage', c.ram[0x1087], 'changes', bad, 'final 155', hex(prev[11]))
finally:
    c.close()

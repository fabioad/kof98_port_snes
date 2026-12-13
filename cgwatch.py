import sys, ctypes as C, re, struct
sys.path.insert(0, '/run/media/fabio/Dados_BKP/Fabio/kof98_port_snes/tools')
from calibration.headless import Core
from test_fighter_scale_headless import CORE, set_scale_snes
from test_counter_grab_headless import parse_tables, A, START, GS, tap, wait

roster = {v['name']: v for v in parse_tables().values()}
ROM = sys.argv[1]
FRAMES = int(sys.argv[2]) if len(sys.argv) > 2 else 600


def cgram(c, first=144, n=16):
    s = c.save().raw
    m = re.search(rb'PPU:(\d{6}):', s)
    p = s[m.end():m.end() + int(m.group(1))]
    return [struct.unpack_from('<H', p, 64 + 2 * i)[0] for i in range(first, first + n)]


def pick(c):
    c.buttons = [set(), set()]; c.step(4)
    for side, char, lock in ((0, 'kyo', 0x108E), (1, 'terry', 0x108F)):
        c.ram[0xF052 + side] = roster[char]['cell']
        for _ in range(10):
            c.step(4); c.buttons[side] = {A}; c.step(4); c.buttons[side] = set(); c.step(8)
            if c.ram[lock] == 1:
                break


state = None
for attempt in range(30):
    c = Core(CORE, ROM)
    try:
        try:
            set_scale_snes(c)
        except AssertionError:
            continue
        c.step(20 + attempt * 13); c.ram[0xF070] = 1; tap(c, START)
        wait(c, lambda: c.word(GS) == 5, 'select')
        c.ram[0x1091] = 0; c.step(10 + attempt * 5)
        raw = c.save().raw
        pick(c)
        tap(c, START)
        wait(c, lambda: c.word(GS) == 1, 'fight')
        if c.ram[0x1087] == 7:
            state = raw
            print('select state from attempt', attempt, flush=True)
            break
    finally:
        c.close()
assert state

c = Core(CORE, ROM)
try:
    c.load(C.create_string_buffer(state))
    pick(c)
    tap(c, START)
    wait(c, lambda: c.word(GS) == 1, 'fight')
    print('stage', c.ram[0x1087], 'gs', c.word(GS), flush=True)
    prev = cgram(c)
    bad = 0
    for f in range(1, FRAMES + 1):
        c.step(1)
        cur = cgram(c)
        if cur != prev:
            diff = [(144 + i, hex(prev[i]), hex(cur[i]))
                    for i in range(len(prev)) if prev[i] != cur[i]]
            print('frame %4d gs=%d %s' % (f, c.word(GS), diff), flush=True)
            prev = cur
            bad += 1
    print('done: %d palette changes in %d frames, gs=%d' % (bad, FRAMES, c.word(GS)))
finally:
    c.close()

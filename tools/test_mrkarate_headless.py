#!/usr/bin/env python3
"""Secret Robert selection, boss qualification, cinematic and ending routing.

Run with --single --smoke to check the new entrance effect on the Single route.
A custom --rom needs its matching MSU files beside it for the secret route.
"""
import argparse
from pathlib import Path

from PIL import Image, ImageChops, ImageStat

from calibration.headless import Core
from capture_pair_headless import ending1, wait, tap, save_frame
from test_boss_intro_headless import start_single, CORE
from test_midfight_join_headless import start_team

ROOT = Path(__file__).resolve().parents[1]
GS, SEL1, SEL2 = 0x1020, 0x1085, 0x1086
MK, ROBERT = 54, 19
LOST, BOSS, SEEN, PHASE = range(0xF1C0, 0xF1C4)
TICK, VOL, MUSIC, END = 0xF1C4, 0xF1C6, 0xF1C7, 0xF1C8
MK_SIDE = 0xF1C9
ROM = ROOT / 'kof98-snes.sfc'
STAGE = 5
F_VX, F_CHAR = 0x4004, 0x402C
VQ_TAIL = 0x5112
OUT = ROOT / 'build/mrkarate_regression'


def new(rom):
    c = Core(CORE, rom)
    c.capture_video = True
    return c

def ready(c):
    wait(c, lambda: c.ram[GS] == 1, 'fight ready', 4000)

def kill(c, side=1):
    c.put(0x4010+side*0x40, 0)

def qualify(c, mode=1, lost=False, code=False):
    c.ram[LOST] = int(lost)
    c.ram[0x10C1] = 5
    if mode == 2:
        c.ram[0x10C9] = 2
        c.ram[0x10CA] = 3
    else:
        c.ram[0x1080] = 1
    if code:
        c.buttons[0] = {10,11,8}         # held L+R+A
    kill(c)
    for _ in range(5000):
        if c.ram[0x10C1] == 6 and c.ram[GS] in (1,4,16):
            break
        if c.ram[GS] == 15 and c.ram[0xF180] == 1:
            tap(c, 3)
        c.step()
    else:
        raise AssertionError('boss setup timed out')
    c.buttons[0] = set()

def visible_cells(c):
    """OBJ cells inside the picture (9-bit x, either size up to 16 px)."""
    oam, high = c.ram[0x1800:0x1A00], c.ram[0x1A00:0x1A20]
    count = 0
    for i in range(128):
        x = oam[i * 4] | (high[i // 4] >> (i % 4 * 2) & 1) << 8
        count += (x < 256 or x > 496) and oam[i * 4 + 1] < 0xE0
    return count


def cinema(c, smoke=False):
    """The empty stage, Rugal thrown across it with his cry, then the boss."""
    wait(c, lambda: c.ram[GS] == 16, "boss scene", 400)
    assert c.ram[BOSS] == 1 and c.ram[SEL2] == MK
    assert c.ram[0x1087] == STAGE, 'secret boss on wrong stage'
    side = c.ram[MK_SIDE]
    char = c.word(F_CHAR + side)
    start = c.word(TICK)
    path, cries, queue, shots = [], 0, c.word(VQ_TAIL), {}
    while c.ram[PHASE] == 1:
        assert c.ram[GS] == 16 and c.ram[MUSIC] == 0
        assert c.word(F_CHAR + side) == char
        x = c.word(F_VX + side)
        x -= (x & 0x8000) << 1
        cells = visible_cells(c)
        if x >= 340 or x <= -104:
            assert not cells, f'{cells} sprites on the empty stage (x={x})'
        elif 64 < x < 192:
            assert cells, f'Rugal is not drawn at x={x}'
        path.append(x)
        cries += c.word(VQ_TAIL) != queue
        queue = c.word(VQ_TAIL)
        shots[c.word(TICK)] = frame_image(c)
        c.step()
        assert len(path) < 400, 'the scene never ends'
    assert 150 <= start <= 180 and len(path) >= start - 2, (start, len(path))
    assert path[0] >= 256 + 64 and path[-1] <= -64, 'he starts or ends in view'
    assert all(p >= q for p, q in zip(path, path[1:])), 'not right to left'
    assert cries == 1, f'{cries} voices in the scene instead of his cry'
    empty, last = shots[140], shots[4]
    middle = shots[min(shots, key=lambda k: abs(k - 88))]
    for name, shot in (('empty', empty), ('rugal', middle), ('gone', last)):
        shot.crop((0, 0, 256, 224)).save(OUT / f'scene_{name}.png')
    level = sum(ImageStat.Stat(empty.convert('RGB')).mean) / 3
    assert level > 10, f'the stage is dark: {level:.1f}'
    c.step(10)
    assert c.ram[PHASE] == 2 and 0 < c.ram[VOL] < 240
    wait(c, lambda: c.ram[PHASE] == 3, 'offscreen entrance', 3000)
    assert c.ram[MUSIC] == 1 and c.word(0x4042) > 0
    assert c.word(F_CHAR + side) != char, 'Rugal stayed in the fight'
    c.step(65)
    save_frame(c.last_frame, OUT / 'mrkarate_entrance.png')
    if smoke:
        smoke_regression(c)
    ready(c)
    save_frame(c.last_frame, OUT / 'mrkarate_ready.png')

def endings(c):
    ending1(c)
    assert c.ram[END] == 1
    wait(c, lambda: c.ram[GS] != 14, 'the whole ending1', 4000)
    wait(c, lambda: c.ram[GS] == 10, 'Survivor ending', 2000)
    assert c.ram[GS] == 10 and c.ram[0xF078] == 0, 'missing Survivor ending'
    c.step(40)
    save_frame(c.last_frame, OUT / 'secret_ending.png')

# Spark slot 1 (spark 0 is combat-only) and layout offsets inside it.
SPK1 = 0x4200 + 20
SPK1_X, SPK1_Y = SPK1, SPK1 + 2
SPK1_ANIM = SPK1 + 4
SPK1_FIDX, SPK1_FTIM, SPK1_TTL = SPK1 + 6, SPK1 + 7, SPK1 + 14
SPK1_ATTR, SPK1_BANK = SPK1 + 15, SPK1 + 16
SPK_ATTR_COSMETIC = 0x20          # reserved cosmetic bit for non-projectile markers
OAMBUF, RT_OAMDROP = 0x1800, 0x5106
INTRO_TAIL = 48                   # landing hand-off TTL, not scene/fade time


def frame_image(core):
    width, height, pitch, raw, fmt = core.last_frame
    if fmt == 1:
        return Image.frombytes('RGB', (width, height), raw, 'raw', 'BGRX', pitch)
    rgb = bytearray(width * height * 3)
    for y in range(height):
        for x in range(width):
            p = y * pitch + x * 2
            word = raw[p] | raw[p + 1] << 8
            r, g, b = word >> 10 & 31, word >> 5 & 31, word & 31
            rgb[(y * width + x) * 3:(y * width + x) * 3 + 3] = bytes(
                (r * 255 // 31, g * 255 // 31, b * 255 // 31))
    return Image.frombytes('RGB', (width, height), bytes(rgb))


def diff_error(a, b):
    a = a.convert('RGB').crop((0, 0, 256, 224))
    b = b.convert('RGB').crop((0, 0, 256, 224))
    return sum(ImageStat.Stat(ImageChops.difference(a, b)).mean) / 3


def smoke_side(c):
    return 0 if c.ram[MK_SIDE] == 0 else 0x40


def fighter_feet(c):
    side = smoke_side(c)
    return c.word(0x4000 + side) >> 8, 184 - (c.word(0x4002 + side) >> 8)


def smoke_cells(c):
    """Visible OBJ cells in shared palette 7, the only page this intro uses."""
    oam = bytes(c.ram[OAMBUF:OAMBUF + 512])
    return sum(1 for i in range(128)
               if (oam[i * 4 + 3] & 0x0E) == 0x0E and oam[i * 4 + 1] < 0xF0)


def show_without_smoke(c):
    """Save-state branch: disable the cosmetic slot and redraw one frame."""
    state = c.save()
    c.put(SPK1_ANIM, 0)
    c.step()
    shot = frame_image(c)
    c.load(state)
    return shot


def active_fidx(c):
    """Drawn cel (ATTR bits 1-3 are the OBJ palette, not playback flags)."""
    return c.ram[SPK1_FIDX]


def smoke_regression(c):
    assert c.capture_video, 'smoke regression needs frame capture'
    assert c.ram[MK_SIDE] in (0, 0x40), f'fighter offset not captured: MK_SIDE={c.ram[MK_SIDE]}'
    wait(c, lambda: c.word(SPK1_ANIM), 'smoke spawn once the feet are on screen', 200)
    save_frame(c.last_frame, OUT / 'smoke_spawn.png')
    print('smoke spawn diagnostic:', {
        'anim': hex(c.word(SPK1_ANIM)), 'attr': hex(c.ram[SPK1_ATTR]),
        'grd': bytes(c.ram[SPK1 + 18:SPK1 + 20]).hex(), 'bank': c.ram[SPK1_BANK],
        'fidx': c.ram[SPK1_FIDX], 'ftim': c.ram[SPK1_FTIM], 'ttl': c.ram[SPK1_TTL],
        'xy': (c.word(SPK1_X), c.word(SPK1_Y)), 'cells': smoke_cells(c),
        'side': c.ram[MK_SIDE]}, flush=True)

    # At this point the entrance has just begun: the first descent tick must
    # have populated slot 1 as a cosmetic, stream-format but non-projectile
    # marker.  ATTR bit5 is reserved for that cosmetic class; bit7 stays
    # clear, so combat projectile/impact rules never claim the page.
    attr = c.ram[SPK1_ATTR]
    assert c.word(SPK1_ANIM), 'smoke slot 1 never initialized at descent'
    assert attr & SPK_ATTR_COSMETIC, f'cosmetic marker missing: attr=${attr:02X}'
    assert not attr & 0x80, f'cosmetic smoke must not use projectile bit7: ${attr:02X}'
    assert c.ram[SPK1_TTL] == 0, 'descent must follow feet with no landing TTL'
    assert c.ram[SPK1_BANK] == 84, f'custom smoke bank missing: {c.ram[SPK1_BANK]}'
    assert smoke_cells(c), 'spawn screenshot has no palette-7 smoke cells'
    assert c.word(RT_OAMDROP) == 0, f'128-cell OAM budget overflow ({c.word(RT_OAMDROP)})'
    if c.ram[SPK1_TTL] == 0:
        x, y = fighter_feet(c)
        assert abs(c.word(SPK1_X) - x) <= 2 and abs(c.word(SPK1_Y) - y) <= 2, (
            f'smoke ({c.word(SPK1_X)},{c.word(SPK1_Y)}) does not follow feet ({x},{y})')

    # Track the descent in real time: every render re-centres the cloud at the
    # falling fighter's feet while the 3-tick animation advances monotonically.
    positions = []
    fidx_seen = set()
    cels_before_landing = set()
    while c.ram[SPK1_TTL] == 0:
        x, y = fighter_feet(c)
        sx, sy = c.word(SPK1_X), c.word(SPK1_Y)
        if c.ram[SPK1_ANIM]:
            assert abs(sx - x) <= 2 and abs(sy - y) <= 2, (
                f'descent cloud detached: smoke=({sx},{sy}) feet=({x},{y})')
            positions.append((sx, sy, x, y))
            fidx_seen.add(c.ram[SPK1_FIDX])
            cels_before_landing.add(c.ram[SPK1_FIDX])
        c.step()
        if c.ram[SPK1_TTL]:
            break
    # The cloud spawns once the feet are 48 px into the picture (its 64 px
    # cels would otherwise wrap through OAM y), ~70 ticks before landing.
    assert len(positions) >= 60, f'descent ended before the smoke could be checked: {len(positions)}'
    assert len({p[:2] for p in positions}) > 8, 'cloud was not re-anchored during descent'
    assert min(fidx_seen) <= 1 and {2, 3} <= fidx_seen and max(fidx_seen) <= 3, (
        f'smoke cels did not grow into the churning full cloud: {sorted(fidx_seen)}')
    assert max(cels_before_landing) > min(cels_before_landing), 'animation never advanced'

    # The landing hand-off starts exactly at the first grounded tick.
    assert c.ram[SPK1_TTL] <= INTRO_TAIL and c.ram[SPK1_TTL] > 0, (
        f'landing TTL outside the 48-tick tail: {c.ram[SPK1_TTL]}')
    x, y = fighter_feet(c)
    assert abs(c.word(SPK1_X) - x) <= 2 and abs(c.word(SPK1_Y) - y) <= 2, 'landing anchor missed feet'
    assert c.ram[SPK1_FTIM] <= 3, f'cel timing broken at landing: {c.ram[SPK1_FTIM]}'
    initial_ttl = c.ram[SPK1_TTL]

    # Compare each fade sample against the same screen with only this slot
    # disabled.  As cels shrink the delta recedes towards the fighter's feet;
    # this catches wrong frames and palette damage without unsupported CGRAM
    # reads.  Sample the fixed 48-tick tail at three quarter-stage points.
    samples = []
    targets = [initial_ttl * 3 // 4, initial_ttl // 2, initial_ttl // 4]
    target_i = 0
    armed = True
    for _ in range(80):
        c.step()
        ttl = c.ram[SPK1_TTL]
        if not c.word(SPK1_ANIM):
            break
        if target_i < len(targets):
            target = targets[target_i]
            if ttl == target:
                armed = True
            elif armed and ttl < target:
                # TTL is ticked before or after the rebuild depending on the
                # exact hand-off order.  Accept the first visible count below
                # each quarter boundary; the error comparison is what proves
                # that this is a later, thinner stage rather than a wrong one.
                armed = False
                actual = frame_image(c)
                clean = show_without_smoke(c)
                samples.append((ttl, diff_error(actual, clean), active_fidx(c),
                                smoke_cells(c), c.word(SPK1_X), c.word(SPK1_Y),
                                c.ram[SPK1_FTIM], ttl))
                save_frame(c.last_frame, OUT / f'smoke_tail_{target}.png')
                target_i += 1
        if ttl == 0:
            break
    assert target_i == 3, f'tail sampling missed stages: {samples}'
    errors = [s[1] for s in samples]
    assert errors[0] > 0.5, 'smoke delta is invisible at the start of the tail'
    assert errors[0] >= errors[1] >= errors[2], (
        f'fade did not progressively thin: errors={errors}, samples={samples}')
    assert errors[-1] < errors[0] * 0.85, f'final fade stage did not thin enough: {errors}'
    assert all(s[2] in range(3, 11) for s in samples), f'bad dissipation cel: {samples}'
    assert [s[2] for s in samples] == sorted(s[2] for s in samples), f'tail did not play forward: {samples}'
    assert samples[-1][3] <= samples[0][3], f'visible cell count grew: {samples}'
    assert all(s[7] <= INTRO_TAIL for s in samples), f'TTL exceeded the fixed tail: {samples}'
    assert all(160 <= s[5] <= 190 for s in samples), f'tail detached from floor: {samples}'

    # At expiry the one-shot tail releases the slot; combat cleanup does it
    # in the same tick or before the first READY frame.  Re-running round one
    # after that point must show neither a slot nor palette-7 leftovers.
    for _ in range(90):
        if not c.word(SPK1_ANIM):
            break
        c.step()
    assert not c.word(SPK1_ANIM), f'smoke slot was not released: anim=${c.word(SPK1_ANIM):04X}'
    assert c.ram[SPK1_TTL] == 0, f'orphaned tail TTL remains: {c.ram[SPK1_TTL]}'
    save_frame(c.last_frame, OUT / 'smoke_release.png')
    print(f'PASS smoke: cosmetic slot, feet-following descent, fade tail {errors}, release', flush=True)


def single(rom=None, smoke=False):
    c = new(rom or ROM)
    try:
        start_single(c)
        qualify(c)
        cinema(c, smoke)
        kill(c)
        wait(c, lambda: c.ram[GS] == 0, 'round two intermission')
        ready(c)
        assert c.ram[SEL2] == MK and c.ram[0x1080] == 1
        assert c.ram[PHASE] == 0
        if smoke:
            check_round_two_smoke(c)
        kill(c)
        endings(c)
        print('PASS Single: flawless route, scene/fade/entrance, two rounds, both endings', flush=True)
    finally:
        c.close()

def team(rom=None):
    c = new(rom or ROM)
    try:
        start_team(c)
        qualify(c, 2)
        cinema(c)
        assert c.ram[0x10CE] == c.ram[0x10CF] == MK
        kill(c)
        wait(c, lambda: c.ram[0x10C9] == 1, 'second boss round')
        ready(c)
        assert c.ram[BOSS] and c.ram[SEL2] == MK
        kill(c)
        endings(c)
        print('PASS Team: two boss rounds and ending1 -> Survivor', flush=True)
    finally:
        c.close()

def round_history(rom=None):
    for draw in (False, True):
        c = new(rom or ROM)
        try:
            start_single(c)
            kill(c, 0)
            if draw:
                kill(c, 1)
            wait(c, lambda: c.ram[GS] == 0, 'round result')
            assert c.ram[LOST] == (0 if draw else 1), (draw, c.ram[LOST])
            print(f'PASS round history: draw={draw}', flush=True)
        finally:
            c.close()

def eligibility(rom=None):
    for lost, code, expected in ((True, False, 3), (True, True, MK)):
        c = new(rom or ROM)
        try:
            start_single(c)
            qualify(c, lost=lost, code=code)
            assert c.ram[SEL2] == expected, (lost, code, c.ram[SEL2])
            print(f'PASS qualification lost={lost}, override={code}', flush=True)
        finally:
            c.close()

def selection(rom=None):
    for port in (0,1):
        c = new(rom or ROM)
        try:
            for _ in range(80):
                if c.ram[GS] == 6: break
                tap(c,3)
            c.ram[0xF070] = 1            # Single VS
            c.step(4)
            tap(c,3)
            wait(c, lambda: c.ram[GS] == 5, 'selection')
            c.ram[0x1090+port] = 0
            c.ram[0xF052+port] = 10     # SCUR1 / SCUR2, verified below
            c.buttons[port] = {10,11}
            c.step(10)
            c.buttons[port] = {10,11,8}
            c.step(12)
            assert c.ram[SEL1+port] == MK, (port,c.ram[SEL1+port])
            c.buttons[port] = set()
            c.ram[0x108E] = c.ram[0x108F] = 1
            c.step()
            ready(c)
            assert c.ram[0x1087] != 5
            print(f'PASS hidden select P{port+1}, regular stage', flush=True)
        finally:
            c.close()

def team_selection(rom=None):
    from test_counter_grab_headless import boot_select
    from test_midfight_join_headless import wait_team_fight
    for mode, port in ((2,0), (3,0), (3,1)):
        c = new(rom or ROM)
        try:
            boot_select(c)
            c.ram[0x10C0] = mode
            c.ram[0x1090] = 0
            c.ram[0x1091] = int(mode == 2)
            for side in (0,1):
                for member in range(3):
                    c.ram[0x10CB+side*3+member] = member
            c.ram[0x10C7] = 2 if port == 0 else 3
            c.ram[0x10D2] = (2 if port == 1 else 3) if mode == 3 else 0
            c.ram[0xF052+port] = 10
            if mode == 3:
                c.ram[0x108E + (1-port)] = 1
            c.buttons[port] = {10,11}
            c.step(10)
            c.buttons[port] = {8,10,11}
            c.step(12)
            c.buttons[port] = set()
            assert c.ram[0x10CB+port*3+2] == MK, (mode,port)
            wait_team_fight(c, 'team hidden selection', 4000)
            assert c.ram[0x1087] != 5, 'benched Karate forced the boss stage'
            print(f'PASS team selection mode={mode}, P{port+1}, regular stage', flush=True)
        finally:
            c.close()

def exclusions(rom=None):
    import shutil
    import tempfile
    from test_counter_grab_headless import boot_select
    base_rom = Path(rom or ROM)
    # Actual boot with no companion .msu, then try the hidden chord.
    with tempfile.TemporaryDirectory(prefix='karate-nomsu-') as tmp:
        temp_rom = Path(tmp) / 'nomsu.sfc'
        shutil.copyfile(base_rom, temp_rom)
        c = Core(CORE, temp_rom)
        try:
            boot_select(c)
            assert c.ram[0x107A] == 0
            c.ram[0xF052] = 10
            c.buttons[0] = {8,10,11}
            c.step(3)
            assert c.ram[SEL1] != MK and c.ram[BOSS] == 0
            c.buttons[0] = set()
            c.ram[0x10C0] = 1
            c.ram[SEL1], c.ram[SEL2] = 0, 1
            c.ram[0x1090], c.ram[0x1091] = 0, 1
            c.ram[0x108E] = c.ram[0x108F] = 1
            c.step()
            ready(c)
            c.ram[0x10C1] = 5
            c.ram[0x1080] = 1
            c.buttons[0] = {8,10,11}
            kill(c)
            wait(c, lambda: c.ram[GS] == 8, 'normal ending without MSU', 5000)
            assert c.ram[BOSS] == c.ram[END] == c.ram[PHASE] == 0
            assert c.ram[SEL1] != MK and c.ram[SEL2] != MK
            print('PASS no MSU: selection, flawless unlock and L+R+A cannot access Karate', flush=True)
        finally:
            c.close()
    c = new(rom or ROM)
    try:
        boot_select(c)
        c.ram[SEL1], c.ram[SEL2] = MK, 0
        c.ram[0x1090] = c.ram[0x1091] = 1
        c.ram[0x108E] = c.ram[0x108F] = 1
        c.step()
        ready(c)
        assert c.ram[SEL1] == ROBERT and c.ram[SEL2] != MK
        assert c.ram[BOSS] == 0
        print('PASS CPU vs CPU: Mr. Karate excluded', flush=True)
    finally:
        c.close()

def parse_args():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--rom', type=Path, default=ROM,
                    help='target ROM; companion MSU media must sit beside it')
    ap.add_argument('--single', action='store_true',
                    help='run only the original Single Play regression')
    ap.add_argument('--smoke', action='store_true',
                    help='also verify the entrance cloud slots, OAM, tail and release')
    return ap.parse_args()


if __name__ == '__main__':
    args = parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    if args.single:
        single(args.rom, args.smoke)
    else:
        single(args.rom, args.smoke)
        team(args.rom)
        round_history(args.rom)
        eligibility(args.rom)
        selection(args.rom)
        team_selection(args.rom)
        exclusions(args.rom)

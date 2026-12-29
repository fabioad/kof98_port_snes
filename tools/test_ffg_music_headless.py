#!/usr/bin/env python3
"""Load all 20 approved songs from the built ROM, using its sound-test UI.
Check each live SPC module header against the reviewed preview and observe
actual audio plus progressing game ticks across every upload handshake.
"""
import json
from pathlib import Path

from calibration.headless import Core
from test_start_transition import tap, wait_for

ROOT = Path(__file__).resolve().parents[1]
CORE = '/usr/lib/x86_64-linux-gnu/libretro/snes9x_libretro.so'
GS, FRAME, ITEM, OPT, SONG = 0x1020, 0x1024, 0xF070, 0xF079, 0xF07A
SOUND_ROW = 4                           # OPT_R_SOUND in src/engine/options.asm
# smconv SPC of each approved module (tools/build_soundtest.py there), in the
# order of the pack's manifest
PREVIEWS = dict(zip(
    (Path(row['file']).stem for row in json.loads(
        (ROOT / 'assets/audio/turtles/manifest.json').read_text())['modules']),
    sorted((ROOT / 'music/kof98_turtles_soundtest/spc').glob('*.spc')), strict=True))
ORDER = ['menu_cipher', 'menu_cipher_beta', 'menu_kof', 'menu_lastdance',
         'menu_sunset', 'menu_winner', 'menu_crystal'] + [f'stg{i}' for i in range(10)] + \
        ['cj_cemiterio', 'cj_roupa', 'jl_gta6op']    # CHUN-LI 1/2 and JL (ending songs)


def apu(core):
    state = core.save().raw
    pos = state.index(b'SND:')
    size = int(state[pos+4:pos+10])
    assert size == 66560
    return state[pos+11:pos+11+65536]


def main():
    core = Core(CORE, ROOT / 'kof98-snes.sfc')
    rows = []
    try:
        wait_for(core, lambda: core.word(GS) in (7, 14), 'opening', 8000)
        tap(core, 3)
        wait_for(core, lambda: core.word(GS) == 0, 'title', 8000)
        core.step(20)                       # title song load (see test_start_transition)
        for _ in range(80):                 # through the ARCADE / SNESFEST choice
            if core.word(GS) == 6:
                break
            tap(core, 3)
        wait_for(core, lambda: core.word(GS) == 6, 'mode menu', 8000)
        core.step(20)                       # menu song load ignores the pad
        core.ram[ITEM] = 6
        tap(core, 3)
        wait_for(core, lambda: core.word(GS) == 11, 'options')
        for _ in range(SOUND_ROW):
            tap(core, 5)
        wait_for(core, lambda: core.ram[OPT] == SOUND_ROW, 'sound test')
        core.capture_audio = True
        for index, name in enumerate(ORDER):
            wait_for(core, lambda: core.ram[SONG] == index, name + ' select')
            preview = PREVIEWS[name].read_bytes()
            expected = preview[256+0x1a00:256+0x1a20]
            wait_for(core, lambda: apu(core)[0x1a00:0x1a20] == expected,
                     name + ' module uploaded', 1200)
            audio_before = core.audio_nonzero_batches
            frames = set()
            for _ in range(240):
                core.step()
                frames.add(core.word(FRAME))
            assert core.word(GS) == 11 and len(frames) > 120, name + ' game froze'
            assert core.audio_nonzero_batches > audio_before, name + ' no sound'
            assert apu(core)[0x1a00:0x1a20] == expected, name + ' ARAM header changed'
            rows.append(dict(song=name, index=index, status='passed',
                             liveHeaderMatchesPreview=True, uniqueGameTicks=len(frames),
                             audibleBatches=core.audio_nonzero_batches-audio_before))
            print('PASS sound-test', index, name, flush=True)
            tap(core, 7)
        assert core.ram[SONG] == 0, 'sound-test wrap failed'
        wait_for(core, lambda: apu(core)[0x1a00:0x1a20] ==
                 PREVIEWS['menu_cipher'].read_bytes()[256+0x1a00:256+0x1a20],
                 'wrap module uploaded')
    finally:
        core.close()
    out = ROOT / 'build/ffg_music_runtime.json'
    out.write_text(json.dumps(rows, indent=2)+'\n')
    print(f'PASS all {len(ORDER)} sound-test modules: real ROM upload, live ARAM, audio and UI wrap')


if __name__ == '__main__':
    main()

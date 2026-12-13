# Character-select logo animation

The 1 s "THE KING OF FIGHTERS" logo animation that now opens the character
select screen, streamed from `kof98-snes.msu` with the same M1VID1 player the
44 s opening uses.

## Source

- Extracted from `intro_select_char.mp4` (88.133 s → 89.033 s, 28 frames at
  30 fps, 640×360 with 80 px pillarbox).
- `source/kof98_title_000_t88.133.png` … `027_t89.033.png`: the HUD-free,
  480×360 crop.  The black bars were cropped and `INSERT COIN`,
  `LEVEL- 4` and `CREDIT 00` were reconstructed from the surrounding
  gradient (see the extraction notes in `work/kof98_title_1m28s_clean`,
  which is not tracked).

## Build

```sh
python3 tools/build_select_m1vid.py --colors 15 --blur 0.0 --ticks 60
```

Produces `kof98_title.m1vid`:

- 256×224, 4 bpp, four 15-colour palette bands (endings pipeline),
- 14 frames (every other source frame → 15 fps),
- 60 display ticks = **1.00 s at 60 Hz**,
- 258 KB.

Each frame's payload is streamed during the previous frame's display, one
4864-byte chunk per tick, so the tick table also encodes the streaming
budget (`need = ceil((chr+2048)/4864)`); the schedule is the minimum that
fits, with the leftover ticks handed to the shortest frames.

`tools/build_fight.py` appends the container to the game's `.msu` at the next
32 KiB boundary (after the opening video), records the offset in header bytes
18-21 and the length in 22-25, and emits `MSU_LOGO_*` in
`build/gen_fight/msu1_bases.inc`.

## Engine

- `src/engine/msu_intro.asm` — the M1VID1 player is now parameterised
  (`MV_TBL*`, `MV_BASE*`, `MV_NFRAMES`, `MV_DEST`), so the same code plays
  the opening (665 frames, → title) and this logo (14 frames, → select).
- The player runs as gamestate 14, the same state the opening uses; `MV_DEST`
  picks the exit.
- `MsuSelIntroEnterFar` is entered from `MenuSelect` *after* the select theme
  is queued.  A short pre-roll on a black screen waits for the SPC to finish
  the four UI effect loads and the "THE KING OF FIGHTERS" callout, so the
  animation's 60-tick timeline is not stretched by those handshakes.
- When the last frame elapses, `MI_Handoff` calls the moved `MenuSelect` tail
  (`PpuInit` + `LoadStaticGfx` + `StagePick` already ran) which does
  `ShowSelect` and enters gamestate 5.
- Without `kof98-snes.msu` (`msuok == 0`) the animation is skipped and the
  select screen loads exactly as before.

Measured on Snes9x: pre-roll ~16 frames (0.27 s) + animation ~65 frames
(1.08 s), then the select screen.

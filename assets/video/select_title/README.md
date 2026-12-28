# THE KING OF FIGHTERS, before the character select

The arcade's animation between the mode menu and the character select,
streamed from `kof98-snes.msu` by the same 60 fps packet player as the opening
and ending1.

## Source

`assets/arcade_hud/the_king_of_fighters`, clip `completa`: tiles, positions and
palettes taken from the arcade ROM, frame by frame.  Nothing comes from video.

## Build

```sh
python3 tools/build_select_logo_stream.py
```

Writes `select_title.opn` (KOFOPN1, 190 KB) and `manifest.json`: 87 packets for
1.45 s, that is one set-up packet, 85 arcade frames and one repeated frame that
keeps the pace of the arcade's 59.19 Hz on a 60.1 Hz console.  The clip's five
opening black frames are left out so that the announcer comes in on the same
picture as in the arcade.

| Layer | Shows |
|---|---|
| BG2 | the blue background; its light only changes the palette |
| BG1 (15 colours) | the letters while they slide and rest; the faces of the last frame |
| BG3 (8 palettes of 3 colours) | the letters while they shrink, then the grid |

The arcade's 320 columns become 256, the same picture on a 4:3 screen, and the
224 lines are kept.  The mean error against the arcade stays under 7/255 in
every frame.

`tools/build_fight.py` appends the file to the `.msu` on a 32 KiB boundary,
after the opening, writes its offset in header bytes 18-21 and its length in
22-25, and emits `MSU_LOGO_CHUNKS` and `MSU_LOGO_BASE_*`.

## Engine

- `MsuSelIntroEnterFar` (`src/engine/msu_intro.asm`) is entered from the mode
  menu, after a VS match, after a lost campaign and from SELECT FIGHTER in
  YOU LOSE.  It runs as gamestate 14 with `MV_DEST = 1`.
- A short black pre-roll waits for the SPC to load the menu effects, queues the
  "THE KING OF FIGHTERS" callout and starts the picture with it.
- START skips it.  Without `kof98-snes.msu` the select opens directly.

## Test

```sh
python3 tools/test_select_logo_headless.py
```

Compares every picture on the screen with the arcade's, in the six modes and
both rosters, and checks START, the ways back to the select and the game
without a `.msu`.

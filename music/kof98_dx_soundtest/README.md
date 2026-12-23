# sountrack_konami.sfc — KOF '98 port music, Dracula X timbres

A standalone SNES sound-test ROM with the music of the **KOF '98 SNES port**
played with the **instrument bank of Castlevania: Dracula X (USA)**.

The songs are the ones the port already ships (ten stage themes plus the
menu/ending themes).  The instruments are not the Capcom/FFG bank used by the
FFG sound test: they are the BRR timbres decoded out of the Dracula X
cartridge's own SPC dumps, as requested ("driver da Konami" = the timbres).

Output: **`sountrack_konami.sfc`** in the repository root (1 MB).
Controls: **UP/DOWN** select, **A / START** play, **B** stop.

## Build and verify

```sh
python3 music/kof98_dx_soundtest/tools/build_jukebox.py
python3 music/kof98_dx_soundtest/tools/test_jukebox_headless.py
```

`build_jukebox.py` rebuilds the instrument bank, converts every MIDI to an
`.it` module, packs them with `smconv` and builds the ROM with PVSnesLib,
then copies it to the repository root.  `PVSNESLIB_HOME` is taken from the
environment (fallback list in the script).  `--only NAME,NAME` reconverts a
subset; `--only __none__` just rebuilds the ROM from the modules already
there.

The first time only, the BRR samples have to be decoded from the SPC dumps:

```sh
python3 music/kof98_dx_soundtest/tools/extract_samples.py   # ~3 min
```

## Nothing else is touched

The port's current audio (`assets/audio/*`, `music/ffg_hq/it`,
`build/gen_audio/it`) is not read or written.  This tree keeps its **own
copies** of the MIDIs (`midi/`) and of the SPC dumps (`spc/`), its own
modules (`soundtest/it/`) and its own ROM; the only shared file is the
converter `music/ffg_hq/tools/mid2it_ffg.py`, used unchanged.

## Pipeline

```
midi/*.mid                      (copies of the port's 20 songs)
   |  mid2it_ffg.py + dx_bank/   (Dracula X timbres, ids match MELODIC/KIT)
   v
soundtest/it/k00_*.it ... k19_*.it
   |  smconv
   v
soundtest/res/soundbank.{asm,bnk,h}
   |  make (jukebox.c, PVSnesLib)
   v
soundtest/sountrack.sfc  ->  ../../sountrack_konami.sfc
```

## Tracks

| # | label | MIDI | where it plays in the port |
| --- | --- | --- | --- |
| 01 | ESAKA | `EsakaVer3.mid` | JpnStreet stage (Hero Team) |
| 02 | SENRITSU NO DORA | `kof98_dora.mid` | China stage (Psycho Soldiers) |
| 03 | ARASHI NO SAX 2 | `KOF98Arashi2.mid` | JpnTemple stage (Yagami) |
| 04 | SOUL TOWN | `kof98_stown.mid` | Korea stage (Kim) |
| 05 | RUMBLING ON CITY | `Rumbling.mid` | Mid.East stage (Ikari) |
| 06 | THE R.D. | `rugalomega98.mid` | Rugal stage |
| 07 | FAIRY | `Fairy98.mid` | Spain stage (Women) |
| 08 | SLUM NO. 5 | `KOF98Slum.mid` | USAWharf-B (American Sports) |
| 09 | ART OF FIGHT | `Ryu-ko_Final.mid` | USAWharf stage |
| 10 | KURIKINTON | `Kurikinton_Gomame_Guitar_Ver_.mid` | USAYard (Fatal Fury) |
| 11 | CIPHER INTRO | `Cipher.mid` | opening intro theme (`SONG_CIPHER`) |
| 12 | CIPHERB TITLE | `Cipher_Beta.mid` | title idle theme (`SONG_CIPHERB`) |
| 13 | CRYSTAL SURVIVOR | `kof00_crystal.mid` | survivor ending (`SONG_CRYSTAL`) |
| 14 | KOF SELECT | `The_King_of_Fighters.mid` | character-select theme (`SONG_KOF`) |
| 15 | LASTDANCE END1 | `kof02_lastdancerugal.mid` | ending 1 (`SONG_LDANCE`) |
| 16 | SUNSET END2 | `KOF94Sunset.mid` | ending 2 (`SONG_SUNSET`) |
| 17 | WINNER FINAL | `W.mid` | final winner screen (`SONG_WIN`) |
| 18 | CHUN-LI CEMITERY | `sf2_chunli_ending_cemiterio_loop.mid` | CJ ending, cemetery (`SONG_CJ1`) |
| 19 | CHUN-LI ROUPA | `sf2_chunli_ending_roupa_loop.mid` | CJ ending, hero outfit (`SONG_CJ2`) |
| 20 | JASON & LUCIA | `gta6op.mid` | Jason & Lucia ending (`SONG_JL`) |

Stage mapping follows `tools/build_stages.py:STAGE_SONGS`.  The roles of
tracks 11-20 are the `SONG_*` constants in `src/engine/fight.asm`, so this is
every song the port plays.  Tracks 18-20 are
the ending themes: the two Chun-Li (SF2) scenes from `assets/cj_ending/` and
the Jason & Lucia song (`music/gta6op.mid`, 3:37).  Module order = track
order (module *i* = track *i*).

## Port integration

Up to 3.7.1 the port installed `assets/audio/dx/` (3.7.2 on: the guitar pack
below, made from it), and
the older Capcom/FFG pack stays in `assets/audio/ffg/` for comparison.

```sh
python3 music/kof98_dx_soundtest/tools/build_game_pack.py   # 17 modules
python3 music/kof98_dx_soundtest/tools/install_pack.py      # pack + hashes
make -f Makefile.pvsnes                                    # game ROM
python3 tools/test_ffg_music_headless.py                    # in-game check
```

`build_game_pack.py` mirrors `music/ffg_hq/tools/build_hq.py`: same 17 songs,
same `fit_snesmod` repack, same smconv/ARAM budgets and the same loudness
normalisation against the previous approved modules, but it reads `dx_bank/`
instead of the Capcom bank. `install_pack.py` writes the pack, its
`manifest.json` (payload + pattern + MIDI hashes) and a README.

Soundbank ceiling: the music bank occupies banks 51-55 plus the low half of
bank 56 (below `RalfData`), 360,448 bytes. With every module on the DX bank
the soundbank closes at 356,158 bytes (4,290 free) and no song is cut;
`stg8` still keeps 280 s like the FFG pack.

The three ending songs are built by their own tools, which now default to the
same bank: `tools/build_cj_music.py` (Chun-Li cemetery/outfit) and
`tools/build_jl_music.py` (Jason & Lucia). Set `MUSIC_BANK=music/ffg_hq/capcom`
to rebuild them with the Capcom bank instead.

The Jason & Lucia ending is mixed **20% louder** than the loudness match with
the other modules (`BOOST` in `tools/build_jl_music.py`, IT global volume
98 -> 118): it is the quietest track by design and the port wants it up. Peak
lands at 28,758 of 32,767, so it still does not clip.

The Jason & Lucia song is now entirely on the DX bank too: pad = strings
(11), lead = organ (9), guitar (0), bass (3), and the bank's own
kick/snare/hat/crash instead of the recording's kit. Only the transcribed
groove and the swell envelopes come from the recording.

Its first 20 s are a quiet intro by design (RMS -29 dBFS), then it sits at
-22 dBFS, in the same range as the other songs; the peak is -1.2 dBFS.

## Instrument bank (`dx_bank/`)

`tools/extract_samples.py` decodes the game's DSP sample directory from the
SPC RAM image (`DIR = $0400`, identical in all 20 dumps) with the S-DSP
predictor rules, producing `samples/brr/`, `samples/wav/` and
`samples/catalog.json` (365 unique samples).  `tools/analyse_cycles.py` then
ranks the looping samples by periodicity and brightness, and
`tools/build_bank.py` packs the chosen ones:

* **melodic** instruments are exactly **one cycle** of a real Dracula X
  instrument loop — 46–72 samples, so the S-DSP reproduces 23–36 harmonics.
  Each cycle is cut at the sample's true period (autocorrelation, corr
  0.88–0.99), averaged over two periods to clean up the BRR decoder noise,
  DC-corrected, resampled to a multiple of 16 and peak-normalised to 26 000
  (the Capcom bank peaks at 28 602);
* **percussion** is the game's own kick, snare, tom, hat, ride and crash as
  one-shots at 32 kHz with a short fade.

The 16-sample pulse/triangle/saw waves the driver keeps in the shared bank
were the first choice, but with only 8 harmonics they sound thin next to the
Capcom bank: that is why the bank now uses the long instrument loops from
the per-song sample slots (22–63).

Brightness is calibrated against `music/esaka.mp3`, the reference the port
asked for: the raw cycles carried 16.1% of their energy above 4 kHz
(centroid 2.6 kHz) against 1.7% in the reference, which sits in the
midrange.  `build_bank.shelf()` applies a two-pole shelf at
`SHELF_HZ = 2200` (configurable with `DX_SHELF_HZ` / `DX_SHELF_POLES`), which
brings the 4–16 kHz share to 3.8% and the centroid to 1.2 kHz.  Drums and the
noise FX loop are not filtered.

Because `mid2it_ffg` sets the S-DSP rate to `c5 = 261.626 × period`, a
one-cycle sample is always in tune at note 60, whatever its length; the
period only decides how many harmonics fit below the loop's Nyquist.

| converter id | role | source sample (slot) | period | cycle |
| --- | --- | --- | --- | --- |
| 0 | guitar | s102 (63) | 72 | 64 |
| 1 | epiano | s155 (45) | 46 | 48 |
| 2 | brass | s147 (55) | 46 | 48 |
| 3 | bass | s153 (26) | 46 | 48 |
| 9 | organ | s142 (31) | 46 | 48 |
| 10 | fx | s008 (8) | 32 | 32 (noise) |
| 11 | strings | s101 (56) | 72 | 64 |
| 12 | piano | s130 (26) | 46 | 48 |
| 13 | chrom | s126 (36) | 56 | 64 |
| 6 | snare | s330 (49) | – | 2688 |
| 7 | kick | s208 (22) | – | 2016 |
| 8 | tom | s042 (48) | – | 4096 |
| 15 | hat / open hat | s347 (34) | – | 5536 (capped 1200 / 3008) |
| 17 | ride | s221 (29) | – | 4096 |
| 19 | crash | s338 (24) | – | 4096 |

The ids are the ones `MELODIC`/`KIT` in `mid2it_ffg.py` index, which is why
the shared converter needs no change.

## Verification

`tools/test_jukebox_headless.py` boots the ROM in the snes9x libretro core,
walks all 20 tracks, asserts each produces audio, prints RMS/peak per track,
checks that **B** stops the music and that the list wraps, and saves
`build/kof98_dx_screen.png`.

Last run: 20/20 tracks audible, peaks below −4 dBFS
(no clipping), stop and wrap OK.  The three tracks whose first seconds are
sparse (SLUM NO. 5, KURIKINTON, LAST DANCE) have quiet intros in the source
MIDI, not truncated modules — verified with a 125 ms loudness envelope.

## Energy A/B against the Capcom (FFG) bank

Same song, same emulator, six seconds from the start, output measured at
32 kHz.  `music/ffg_hq/soundtest/soundtest.sfc` is the Capcom-bank jukebox
with the same 17 stage/menu songs; its track order is different, hence the two numbers.

| song | Capcom RMS | dx RMS | Capcom centroid | dx centroid | Capcom >4 kHz | dx >4 kHz |
| --- | --- | --- | --- | --- | --- | --- |
| ESAKA | −26.5 | −23.4 | 4544 Hz | 5009 Hz | 0.381 | 0.487 |
| ARASHI | −22.1 | −20.1 | 2640 Hz | 3442 Hz | 0.227 | 0.321 |
| KURIKINTON | −23.5 | −22.5 | 3297 Hz | 4701 Hz | 0.346 | 0.443 |

The Dracula X bank is 1–3 dB louder and clearly brighter than the Capcom
bank on all three, which is what the previous 16-sample version lacked.

## Guitar lead A/B (`kof98-guitarra-soundtest.sfc`)

```sh
python3 music/kof98_dx_soundtest/tools/make_guitar_lead_test.py
python3 music/kof98_dx_soundtest/tools/test_guitar_lead_headless.py
```

The 20 songs as shipped up to 3.7.1 (ATUAL) and again with the most varied line
of each one on a sampled distortion guitar (FluidR3_GM, MIT licence, read from
`/usr/share/sounds/sf2`; `GUITAR_SF2` overrides it). How the line is chosen is
in the tool's docstring; the channel picked per song, levels and ARAM sizes are
in `guitar_lead_report.json`. MP3 pairs go to `build/guitarra_previews/`.

The game plays the guitar versions since 3.7.2: `tools/install_guitar_pack.py`
copies them to `assets/audio/guitarra/`, the pack the build installs from.

## Notes

* The ROM header title is `KOF98KONAMI`; the file name is the requested
  `sountrack_konami.sfc`.
* Sample names inside the `.it` files still read `ffgNN`: that string comes
  from the shared converter and is cosmetic only.
* `../konami_soundtrack/` is an earlier experiment (Dracula X *music*, same
  timbre pipeline).  It is independent and can be removed; this tree does
  not use it.

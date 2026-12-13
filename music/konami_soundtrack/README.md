# sountrack_konami.sfc — Castlevania: Dracula X soundtrack ROM

> **Superseded.** This tree was an earlier reading of the request (Dracula X
> *music* with Dracula X timbres).  The requested ROM — KOF '98 port music
> with Dracula X timbres — lives in `../kof98_dx_soundtest/`, which builds
> the same `sountrack_konami.sfc`.  This tree is kept because it is
> self-contained and verified, and because the sample extraction and bank
> tools originated here; it shares no files with the other project.

A standalone SNES ROM that plays twelve Dracula X tracks through SNESMOD.
It is a sound test, not part of the KOF '98 port: nothing here touches the
game's sound banks, and the only ROM it reads is the original cartridge,
used as the source of the instrument timbres.

```
python3 music/konami_soundtrack/tools/build_jukebox.py     # MIDI -> IT -> ROM
python3 music/konami_soundtrack/tools/test_jukebox_headless.py
```

Output: `sountrack_konami.sfc` in the repository root (512 KB).

Controls: **UP/DOWN** select, **A / START** play, **B** stop.

## What "Konami driver" means here

The project started from a request for the soundtrack with the *Konami
driver*.  That was taken to mean the **instrument bank** — the BRR timbres
of Dracula X — not the game's SPC700 sound engine and not the Capcom
(Final Fight Guy) samples the earlier FFG sound test used.  So:

* the music is re-sequenced from MIDI and played by SNESMOD, the same
  engine as every other ROM in this repo;
* every instrument and drum sample comes from the original game.

`aram_probe/` and `tools/probe_aram.py` are an extra: a byte-level look at
the original engine and its ARAM layout.  They are reference material and
are not used by the build.

## Pipeline

```
midi/*.mid
   |  mid2it_ffg.py  (music/ffg_hq/tools, shared, unchanged)
   |  + dx_bank/samples.json + dx_bank/base/*.wav
   v
soundtest/it/k00_*.it ... k11_*.it
   |  smconv (pvsneslib SDK)
   v
soundtest/res/soundbank.{asm,it,spc,...}
   |  make (pvsneslib, jukebox.c)
   v
soundtest/sountrack.sfc  ->  ../../sountrack_konami.sfc
```

`tools/build_jukebox.py` runs every step: it writes the modules, calls
`smconv`, generates `soundtest/songs.h` and `romsize.mk`, builds the ROM and
copies it to the repository root.  `--only NAME,NAME` reconverts a subset;
`--no-build` stops after the modules.

`PVSNESLIB_HOME` is picked up from the environment; otherwise the script
looks in the usual paths (see `SDK_CANDIDATES`).

## Contents

| path | what it is |
| --- | --- |
| `midi/` | 13 MIDIs transcribed from the game; 12 are used |
| `spc/` | 20 SPC dumps of the original music, one per track plus two variants |
| `tools/extract_samples.py` | decodes the BRR samples out of the SPC dumps |
| `samples/` | 365 decoded samples: `brr/`, `wav/`, `catalog.json` |
| `tools/build_bank.py` | turns the picked samples into the instrument bank |
| `dx_bank/` | the bank the converter reads: `base/sNN.wav` + `samples.json` |
| `soundtest/` | the jukebox ROM project (C source, Makefile, modules) |
| `tools/build_jukebox.py` | full build: MIDI -> IT -> soundbank -> ROM |
| `tools/test_jukebox_headless.py` | boots the ROM, checks all 12 tracks, levels, stop, wrap |
| `tools/plot_samples.py` | waveform/spectrogram contact sheets, used to classify timbres |
| `aram_probe/` | reference dump of the original engine (unused by the build) |

## How the instrument bank is made

`tools/extract_samples.py` walks the DSP sample directory (`DIR` at `$0400`,
identical in all twenty dumps), decodes each BRR block using the S-DSP
predictor rules, and writes a WAV per unique sample plus `catalog.json`
(start, loop, length, peak, which slots use it).  Slots 0–21 form a shared
bank that is byte-identical in every dump; slots 22–63 are reloaded per song.

`tools/build_bank.py` then builds `dx_bank/`:

* **melodic instruments** are exactly **one cycle** of a waveform, cut at the
  waveform's true period, DC-corrected, resampled to a multiple of 16
  samples and RMS-normalised.  Because `mid2it_ffg` sets the S-DSP rate to
  `c5 = 261.626 * period`, a one-cycle sample always sounds at its own pitch
  at note 60, whatever the cycle length — no per-instrument tuning and no
  change to the shared converter.  The cycles are the six waves the original
  driver keeps in its sample bank (pulse 50 / 31 / 12.5 %, triangle, soft
  triangle, saw) plus a bright 56-sample wave and a composite 24-sample wave;
* **percussion** uses the game's own kick, snare, tom, closed/open hat, ride
  and crash, played as one-shots at 32 kHz with a short fade so the end does
  not click.

Periods were measured on the SPC bank and cross-checked two ways:
autocorrelation (smallest strong peak) and folding the loop at the candidate
period to see whether the cycles really repeat.  The 16-sample waves are
single cycles by construction, so they are exact.

| converter id | role | source | length |
| --- | --- | --- | --- |
| 0 | guitar | bright wave | 64 (period 56) |
| 1 | epiano | soft triangle | 16 |
| 2 | brass | pulse 31 % | 16 |
| 3 | bass | triangle | 16 |
| 9 | organ | pulse 50 % | 16 |
| 10 | fx | noise loop | 32 |
| 11 | strings | saw | 16 |
| 12 | piano | composite wave | 32 (period 24) |
| 13 | chrom | pulse 12.5 % | 16 |
| 6 | snare | drum sample | 2688 |
| 7 | kick | drum sample | 2016 |
| 8 | tom | drum sample | 4448 |
| 15 | hat / open hat | drum sample | 5536 (capped to 1200 / 3008) |
| 17 | ride | drum sample | 5312 |
| 19 | crash | drum sample | 8192 (capped) |

The ids match `MELODIC`/`KIT` in `music/ffg_hq/tools/mid2it_ffg.py`, which is
why the converter is used as is.

## Tracks

| # | label | MIDI |
| --- | --- | --- |
| 01 | OVERTURE | `Dracx_Intro.mid` |
| 02 | MAP | `Dracx_Password.mid` |
| 03 | BLOODLINES | `Bloodlines_(SNES).mid` |
| 04 | VAMPIRE KILLER | `DX_Vampire_Killer.mid` |
| 05 | CROSS A FEAR | `Cross_a_Fear.mid` |
| 06 | BLOODY TEARS | `DX_Bloody_Tears.mid` |
| 07 | OP. 13 | `Op_13.mid` |
| 08 | GHOST SHIP | `Ghost_ShipCVD.mid` |
| 09 | SLASH | `Slash.mid` |
| 10 | THE DEN | `The_Den.mid` |
| 11 | BOSS BATTLE | `Dracula_X_Boss_Battle.mid` |
| 12 | DANCE OF ILLUSIONS | `Dance_of_Illusions_2.mid` |

`Opposing_Bloodlines_4.mid` is present but unused: it duplicates material
already covered by the twelve above.

## Verification

`tools/test_jukebox_headless.py` boots the ROM in snes9x's libretro core,
selects each of the twelve tracks and asserts that audio is produced, prints
RMS/peak per track, then checks that **B** stops the music and that the list
wraps from the last track back to the first.  It also saves
`build/konami_soundtrack_screen.png`.

Last run: all 12 tracks audible, RMS between −19.6 and −27.3 dBFS, peaks
between −7.0 and −16.0 dBFS (no clipping), stop and wrap OK.

## Notes

* `samples/` holds 365 samples because the same waveform recurs in many
  dumps; `catalog.json` records which slots each one occupies.
* The ROM title in the header is `KONAMISOUNDTRACK`.
* The sample names inside the `.it` modules still read `ffgNN` — that string
  comes from the shared converter and is only cosmetic.

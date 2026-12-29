"""Who plays what: the port's 20 songs with the Turtles in Time instruments.

MIDI channels are 0-based.  Channel 9 is the drum kit unless stated.  The bass
lines that the files call "nylon guitar" (program 24) are written an octave
above the slap bass's range, hence shift=-12.
"""
from turtles_it import DRUMS, Part as P

OFF = P(None)
BASS = P("slap")
BASS_DOWN = P("slap", shift=-12)
POWER = P("power", chord="power")
LEAD = P("lead", chord="top")

# module name (build_jukebox.SONGS) -> parts
PARTS = {
    "ESAKA": {0: P("fm"), 1: P("flute", gain=.8), 2: LEAD, 3: P("power2", chord="power"),
              4: BASS_DOWN, 5: POWER, 6: P("bell"), 7: OFF, 8: OFF},      # 8 = 0 again
    # channel 10 is a second drum kit (C2 = kick), not an organ
    "DORA": {0: OFF, 1: LEAD, 2: P("fm", gain=1.15), 3: OFF, 4: POWER, 5: BASS, 10: DRUMS},
    "ARASHI": {0: P("clav", chord="top"), 1: BASS_DOWN, 2: LEAD,
               3: P("strings", chord="top"), 4: OFF, 5: OFF},
    "SOULTOWN": {0: POWER, 1: BASS, 2: P("brass", chord="top"), 3: LEAD, 4: P("fm")},
    "RUMBLING": {0: POWER, 1: OFF, 2: P("brass"), 3: P("strings"), 4: BASS, 5: OFF, 6: LEAD,
                 7: OFF, 8: OFF, 10: OFF, 11: OFF, 12: OFF},                # copies
    "THERD": {0: OFF, 1: POWER, 2: BASS, 3: P("fm", gain=1.1), 4: LEAD},
    "FAIRY": {0: POWER, 1: BASS_DOWN, 2: P("strings", chord="top"), 4: LEAD,
              6: P("brass", chord="top", extra="strings"),
              3: OFF, 7: P("power2", chord="power"), 8: OFF},
    "SLUM5": {0: LEAD, 1: BASS_DOWN, 2: P("brass", chord="top"), 3: POWER, 5: OFF,
              10: P("orch", chord="low", extra="brass"),
              6: P("power2", chord="power"), 7: OFF, 8: OFF},
    # channel 6 doubles the kick note by note
    "ARTOFFIGHT": {0: POWER, 2: OFF, 3: P("lead", chord="top", extra="strings"),
                   4: BASS_DOWN, 5: P("brass"), 6: OFF,
                   1: P("power2", chord="power"), 7: OFF, 8: OFF},
    "KURIKINTON": {0: LEAD, 1: BASS_DOWN, 2: P("clav", gain=1.15), 3: OFF},
    "CIPHER": {0: POWER, 1: OFF, 6: OFF, 8: OFF, 12: OFF, 2: OFF, 3: P("orch"), 4: OFF, 5: LEAD, 7: BASS_DOWN, 10: P("orch"),
               11: P("orch")},
    "CIPHERB": {0: POWER, 3: P("orch"), 6: OFF, 12: OFF, 4: OFF, 5: LEAD, 7: BASS_DOWN},
    # 1 and 5 are delayed copies of 2 and 4: the ghost voice does that
    "CRYSTAL": {0: P("strings"), (1, 81): OFF, (1, 95): P("strings"), (2, 81): LEAD,
                (2, 95): P("strings"), 4: P("saw"), 5: OFF, 6: P("glass", ghost=False),
                7: BASS, 8: OFF,                       # 8: the bass again
                3: P("clav", gain=.8), 10: OFF, 11: OFF, 12: P("strings", chord="top", extra=None)},
    "KOF": {0: P("slap", chord="low", extra="clav"), 1: P("orch"), 2: POWER,
            3: P("power2", chord="power")},
    "LASTDANCE": {0: POWER, 1: BASS, 2: P("clav"), 3: LEAD, 4: P("saw"),
                  5: P("strings", chord="top"), 6: OFF, 7: OFF,           # 6, 7: copies of 5
                  8: P("strings")},
    "SUNSET": {0: P("brass", chord="top"), 6: OFF, 7: OFF, 8: OFF, 1: P("glass"), 2: BASS, 3: P("fm", gain=1.2), 4: P("lead", gain=.9),
               5: P("strings")},
    "WINNER": {0: LEAD, 1: OFF, 2: POWER, 3: BASS_DOWN},
    "CHUNLI1": {0: BASS, 1: P("fm"), 2: P("strings"), 3: LEAD, 4: P("glass")},
    "CHUNLI2": {0: BASS, 1: P("fm"), 2: P("strings"), 3: LEAD},
    "JASONLUCIA": {0: BASS, 1: P("brass"), 2: P("strings"), 3: P("fm", gain=1.2)},
}

# extra arguments of turtles_it.convert
OPTIONS = {
    # The opening and the title screen are timed to the length these two songs
    # have in the port (IT tempo 130, 2% slower than the MIDI).
    "CIPHER": dict(tempo=130, linear=True),       # the port plays it only once
    "CIPHERB": dict(tempo=130),
}

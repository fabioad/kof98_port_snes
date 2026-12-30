"""Which arcade cels draw each projectile and hit spark.

The art was imported from the KOF'98 ROM extraction by
tools/import_arcade_projectiles.py into assets/projectiles/arcade.

ARCADE_FX[character][clip]:
    clip 1 is the fighter's primary ProjFx, 2 the alternate one (its ``sids``
    select it through ProjTab) and 3+ are extra clips (``ProjFx3Anim``,
    ``ProjFx4Anim``...) picked by ARCADE_CLIP_SIDS or DOOM_PROJ_CLIPS.

    char, anim   clip in assets/projectiles/arcade/clips.json
    char, svc    clip in assets/projectiles/svc/<char>/clips.json (SVC Chaos).
                 Its art is centred on the shot, so it needs a ``height``
    cels         source cels to keep (default: each one, in playing order)
    ticks        hold every cel this long instead of the arcade's timing
    size         {cel: (w, h)} forced size, for art taller than the 128 px a
                 signed cell offset reaches; narrowed further if the page
                 cannot hold it
    height       None: the arcade moves the object along the floor and the art
                 keeps its height above it.  A number: the art is centred on
                 the object, drawn that many pixels above the floor.
    center       centre every cel horizontally (the arcade object itself sits
                 away from the art, or trails it)
    mirror       symmetric art: only its right half is stored and the engine
                 draws it twice, folded at this x from the object.  ``size``
                 is then the size of the half
    vfold        symmetric art stored as its upper half; the other one is drawn
                 upside down below this y (from the floor).  The tip of the
                 art keeps its place when the cel is reduced
    sids         ProjTab rows drawn with clip 2
    release      launch frame of those rows (0-based), when nothing else
                 already defines it
"""

_SCREW = {"cels": (0, 2) * 4 + (4, 5, 6) * 6,
          "ticks": {0: 3, 2: 3, 4: 4, 5: 4, 6: 4},
          "size": {n: (52, 128) for n in (4, 5, 6)}, "center": True}

# SVC Chaos.  Ken's Hadouken is Ryu's, cel for cel and colour for colour, so
# he is a PROJECTILE_FX_ALIAS.  Sakura and Li-Fen are shorter: they get their
# own copy of the clips, at the height of their hands, over the same pages.
# The arcade stores every Hadouken cel twice (1 tick each).  All of them drop
# cels and hold the rest longer: the ROM has no room for the whole cycles.
def _hadouken(height, sids):
    return {
        1: {"char": "ryu", "svc": "hadouken", "height": height,
            "cels": (0, 4, 8, 12), "ticks": {0: 4, 4: 4, 8: 4, 12: 4}},
        2: {"char": "ryu", "svc": "shinkuu_hadouken", "height": height,
            "cels": (0, 4), "ticks": {0: 4, 4: 4}, "sids": sids}}


def _kikouken(height):
    return {
        1: {"char": "chunli", "svc": "kikouken", "height": height,
            "cels": (0, 2, 4, 6), "ticks": dict.fromkeys((0, 2, 4, 6), 6)},
        # Kikoushou: the 106x136 sphere is reduced to what a page holds.
        2: {"char": "chunli", "svc": "kikoushou", "height": height,
            "cels": (4, 8), "ticks": {4: 4, 8: 4}, "sids": (85,)}}


# Each of the five crescents, in both colours.
_CHOU_KASANE = {"center": True, "cels": (1, 2, 3, 5, 8),
                "ticks": {1: 2, 2: 2, 3: 4, 5: 6, 8: 5}}

ARCADE_FX = {
    "ryu": _hadouken(68, (85, 86, 88)),
    "sakura": _hadouken(48, (85, 86, 87)),
    "chunli": _kikouken(63),
    "linfen": _kikouken(57),
    # 108 Shiki Yami Barai: the same flame in each palette.
    "kyo": {1: {"char": "kyo", "anim": "1e2"}},
    "iori": {
        1: {"char": "iori", "anim": "09b", "cels": (1, 2, 3, 4, 5)},
        # Ya Sakazuki.  The 46x235 pillar is squeezed to the 128 px a cell
        # offset can reach; the burst that precedes it is only reduced.
        2: {"char": "iori", "anim": "0c8", "cels": (2, 3, 4, 5),
            "ticks": {2: 3, 3: 4, 4: 14, 5: 8},
            "size": {2: (64, 60), 3: (72, 58), 4: (32, 128), 5: (20, 128)},
            "center": True, "sids": (106, 107, 108), "release": 1}},
    "terry": {
        1: {"char": "terry", "anim": "1e2"},
        # Power Geyser and High Angle Geyser, the same pillar: the rise, two
        # cels of the full column, its break-up.
        2: {"char": "terry", "anim": "0a7", "cels": (2, 3, 5, 8, 10, 12),
            "ticks": {2: 2, 3: 2, 5: 5, 8: 5, 10: 4, 12: 3},
            "size": {2: (72, 42), 3: (48, 84), 5: (44, 112), 8: (44, 112),
                     10: (46, 112), 12: (46, 112)},
            "center": True, "sids": (85, 86, 87, 105, 111), "release": 6}},
    "andy": {1: {"char": "andy", "anim": "1e2"}},
    # Screw Upper: the small cyclone, then the 94x227 tornado reduced to what a
    # page and a cell offset can hold.  Lilac in the DM, orange in the MAX
    # (tools/import_joe_tornado.py).
    "joe": {
        1: {"char": "joe", "anim": "082"},
        2: {"char": "joe", "anim": "0b8", **_SCREW, "sids": (106, 107)},
        3: {"char": "joe", "anim": "0c0", **_SCREW}},
    # Ko'ou Ken and Haoh Shikou Ken, one palette per Kyokugen fighter.
    "ryo": {
        1: {"char": "ryo", "anim": "1e2"},
        2: {"char": "ryo", "anim": "0aa", "sids": (85, 86, 87)}},
    "robert": {
        1: {"char": "robert", "anim": "1e2"},
        2: {"char": "robert", "anim": "0aa", "sids": (109, 110, 111)}},
    "yuri": {
        1: {"char": "yuri", "anim": "1e2"},
        2: {"char": "yuri", "anim": "0e7", "sids": (85, 87, 107)}},
    "takuma": {
        1: {"char": "takuma", "anim": "082"},
        2: {"char": "takuma", "anim": "089", "sids": (68, 103, 111)}},
    "athena": {1: {"char": "athena", "anim": "082"}},
    "kensou": {1: {"char": "kensou", "anim": "082"}},
    "chin": {1: {"char": "chin", "anim": "0a6", "height": 52}},
    "king": {1: {"char": "king", "anim": "084", "height": 56}},
    "mai": {1: {"char": "mai", "anim": "082", "height": 56},
            3: {"char": "mai", "anim": "086", "cels": (1, 2, 4),    # Ryuuen Bu
                "ticks": {1: 8, 2: 10, 4: 12}}},
    "chris": {3: {"char": "chris", "anim": "1e2",           # Taiyou o Iru Honoo
                  "cels": (3, 4, 5, 6, 7, 8), "height": 48}},
    "leona": {
        1: {"char": "leona", "anim": "09c", "height": 52},
        3: {"char": "leona", "anim": "0ff"},            # Moon Slasher
        4: {"char": "leona", "anim": "089"},            # Ground Saber
        5: {"char": "leona", "anim": "0fe"},            # ...its second blade
        6: {"char": "leona", "anim": "097"},            # X-Calibur
        7: {"char": "leona", "anim": "0dc"},            # I-Slasher
        8: {"char": "leona", "anim": "0fa"},            # V-Slasher
        9: {"char": "leona", "anim": "0f7"}},           # Rebel Spark
    "heidern": {1: {"char": "heidern", "anim": "082"}},
    "rugal": {
        1: {"char": "rugal", "anim": "082"},            # Reppuken
        3: {"char": "rugal", "anim": "089"},            # Kaiser Wave
        4: {"char": "rugal", "anim": "09c"},            # Dark Barrier
        5: {"char": "rugal", "anim": "1f0"},            # Gravity Smash, charging
        6: {"char": "rugal", "anim": "1f2"},            # ...and flying
        7: {"char": "rugal", "anim": "1704"}},          # Eye Beam
    # Geese, Krauser, Mr. Big and Kasumi are not in KOF'98: their art comes
    # from the MUGEN sprites (tools/import_mugen_projectiles.py).
    "geese": {
        1: {"char": "geese", "anim": "1052"},                       # Reppuken
        # Raging Storm: symmetric, so only one half is stored.
        2: {"char": "geese", "anim": "3005", "mirror": -36,
            "cels": (0, 1, 2, 3, 5),
            "size": {0: (42, 32), 1: (42, 54), 2: (42, 87), 3: (42, 112),
                     5: (42, 112)},
            "ticks": {0: 3, 1: 3, 2: 4, 3: 7, 5: 7},
            "sids": (85, 86, 88), "release": 9},
        3: {"char": "geese", "anim": "1063"},               # Double Reppuken
        4: {"char": "geese", "anim": "1101", "height": -71, "center": True}},
    "krauser": {
        1: {"char": "krauser", "anim": "1010", "height": 68},       # Blitz Ball
        2: {"char": "krauser", "anim": "3055", "center": True,      # Kaiser Wave
            "sids": (85, 86)},
        3: {"char": "krauser", "anim": "3057", "center": True},     # ...MAX
        4: {"char": "krauser", "anim": "1010", "height": 36}},      # low one
    "mrbig": {
        1: {"char": "mrbig", "anim": "1002", "center": True,
            "cels": (0, 1, 3, 5, 8),
            "ticks": {0: 2, 1: 3, 3: 4, 5: 5, 8: 4}},
        # -40: the AIR draws these cels 40 px lower, centred on the object.
        2: {"char": "mrbig", "anim": "3001", "center": True, "height": -40,
            "sids": (87, 88)},
        3: {"char": "mrbig", "anim": "3002", "center": True, "height": -40}},
    "kasumi": {
        1: {"char": "kasumi", "anim": "1010", "center": True,       # Kasane Ate
            "cels": (0, 3, 6, 8),
            "ticks": {0: 3, 3: 6, 6: 6, 8: 3}},
        2: {"char": "kasumi", "anim": "3010", **_CHOU_KASANE, "sids": (85, 86)},
        3: {"char": "kasumi", "anim": "3060", **_CHOU_KASANE},      # ...MAX
        4: {"char": "kasumi", "anim": "1510", "center": True,       # Shoulder
            "cels": (0, 3, 6), "ticks": {0: 3, 3: 6, 6: 6}}},
    # The energy around Bison's body; it is led by the script (`bola`, mode 16).
    "vega": {
        1: {"char": "vega", "anim": "1001", "vfold": -55,       # Psycho Crusher
            "cels": (0, 3, 5), "ticks": {0: 6, 3: 6, 5: 6}},
        2: {"char": "vega", "anim": "3001", "vfold": -56,       # Mega
            "cels": (0, 1, 3), "ticks": {0: 4, 1: 4, 3: 4}, "sids": (85,)},
        3: {"char": "vega", "anim": "3052", "vfold": -90,       # Final
            "cels": (0, 1, 3), "ticks": {0: 4, 1: 4, 3: 4}}},
    # The script places these objects (`bola`), so the art is centred on them.
    "yuki": {
        1: {"char": "yuki", "anim": "1010", "height": 40},      # what is in the bag
        2: {"char": "yuki", "anim": "3310", "height": 40,       # Kyo running
            "sids": (89, 109)},
        3: {"char": "yuki", "anim": "1110", "height": 62},      # "NO!"
        4: {"char": "yuki", "anim": "3355", "height": 40},      # Kyo's motorcycle
        5: {"char": "yuki", "anim": "3010", "height": 40},      # the girder
        6: {"char": "yuki", "anim": "3060", "height": 40}},     # Chang
    "john": {
        1: {"char": "john", "anim": "1020", "vfold": 0},       # Mega Smash
        3: {"char": "john", "anim": "3005", "vfold": 0},       # Mega Smasher
        4: {"char": "john", "anim": "3105", "vfold": 0}},      # Atomic Smash
    "eiji": {
        1: {"char": "eiji", "anim": "3002", "vfold": 0},       # Zantetsuha
        3: {"char": "eiji", "anim": "3022"},                   # ...2nd of the MAX
        4: {"char": "eiji", "anim": "1002", "vfold": 0},       # Kikouhou
        5: {"char": "eiji", "anim": "1601"}},                  # Mukuro Nui
    "yamazaki": {1: {"char": "yamazaki", "anim": "091"}},
    "lucky": {1: {"char": "lucky", "anim": "098", "height": 40},
              3: {"char": "lucky", "anim": "0b5",           # Hell Bound
                  "cels": (0, 1, 3), "ticks": {0: 14, 1: 10, 3: 8},
                  "size": {0: (64, 120)}}},
    "heavyd": {1: {"char": "heavyd", "anim": "1e4",
                   "cels": (0, 1, 2, 3, 4, 5, 6), "center": True,
                   "height": 62}},
    "benimaru": {1: {"char": "benimaru", "anim": "089",
                     "cels": (1, 2, 3, 4, 5, 6), "height": 64}},
    "orochichris": {1: {"char": "chris", "anim": "1e2",
                        "cels": (3, 4, 5, 6, 7, 8), "height": 48}},
    "orochishermie": {1: {"char": "shermie", "anim": "1ed"}},
    # Dr. Doom borrows two of these shots and fires them in every direction,
    # so his copies are centred on the shot's own position: the arcade art
    # already stands 76 and 79 px above its floor point, and the negative
    # height takes that back.
    "drdoom": {
        3: {"char": "yuri", "anim": "1e2", "height": -36, "center": True},
        4: {"char": "shermie", "anim": "1ed", "height": -39, "center": True}},
}

# Fighters drawn with somebody else's clips (projfx_alias) that also need the
# alternate one: {fighter: ProjTab rows}.
ARCADE_ALIAS_ALT_SIDS = {"mrkarate": (109, 110, 111)}

# Alternate clips that repeat until the shot ends (a travelling Haoh Shikou
# Ken).  The others play once and take the shot with them (the geysers).
ARCADE_LOOP_CLIPS = {"ryo": (2,), "robert": (2,), "yuri": (2,), "takuma": (2,),
                     "ryu": (2,), "sakura": (2,), "chunli": (2,),
                     "linfen": (2,),
                     # Kaiser Wave and Blitz Ball, Blaster Wave, Reppuken
                     "krauser": (2, 3, 4), "mrbig": (2, 3), "geese": (3, 4),
                     "vega": (2, 3), "yuki": (2, 3, 4, 5, 6), "john": (3, 4),
                     "eiji": (3, 5)}

# Extra clips picked by move: {fighter: {ProjTab row: clip}}.  Dr. Doom's are
# in DOOM_PROJ_CLIPS (tools/build_fight.py), which also carries flags.
# Row + 128: the clip of a shot let go with mode bit 2 (`bola`, arc_script).
ARCADE_CLIP_SIDS = {
    "mai": {58: 3, 59: 3}, "chris": {111: 3}, "lucky": {88: 3, 89: 3, 103: 3},
    "joe": {105: 3}, "rugal": {64: 3, 65: 3, 54: 4, 55: 4, 60: 5, 60 + 128: 6,
                               61: 5, 61 + 128: 6, 82: 7},
    "leona": {48: 3, 49: 3, 58: 4, 68: 4, 68 + 128: 5, 108: 6, 109: 6, 52: 6,
              53: 6, 54: 7, 55: 7, 85: 8, 86: 8, 87: 9, 88: 9},
    "krauser": {56: 4, 57: 4, 88: 3}, "geese": {58: 4, 65: 3},
    "mrbig": {110: 3}, "kasumi": {56: 4, 57: 4, 87: 3}, "vega": {87: 3},
    "yuki": {49: 3, 89 + 128: 4, 85: 5, 87: 6},
    "john": {85: 3, 86: 3, 87: 3, 88: 4, 89: 4, 89 + 128: 3},
    "eiji": {107: 4, 61: 4, 108: 5, 87 + 128: 3}}

# Hit sparks, one 16-cell page each (SPARK_ANIMS order).  ``cels`` lists
# (source cel, ticks); a cel needs two ticks to be drawn at all.  Cel 1 of
# 003/004/005 is a one-colour, almost black silhouette that the arcade shows
# between two bright cels; opening on it made the spark look black.
ARCADE_SPARKS = {
    "SparkHit": {"anim": "003", "cels": ((2, 2), (3, 2), (5, 3), (8, 2))},
    "SparkGuard": {"anim": "00e", "cels": ((2, 2), (4, 2), (5, 2), (6, 2))},
    "SparkSuper": {"anim": "004", "cels": ((4, 4), (8, 3), (9, 2))},
    "SparkMax": {"anim": "005", "cels": ((6, 5), (9, 3))},
}

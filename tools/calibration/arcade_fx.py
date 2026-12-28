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
    sids         ProjTab rows drawn with clip 2
    release      launch frame of those rows (0-based), when nothing else
                 already defines it
"""

# SVC Chaos.  Ken's Hadouken is Ryu's, cel for cel and colour for colour, so
# he is a PROJECTILE_FX_ALIAS.  Sakura and Li-Fen are shorter: they get their
# own copy of the clips, at the height of their hands, over the same pages.
# The Hadouken stores every cel twice (1 tick each).  The others drop cels
# and hold the rest longer, with the arcade's cycle, to save ROM.
def _hadouken(height, sids):
    return {
        1: {"char": "ryu", "svc": "hadouken", "height": height,
            "cels": tuple(range(0, 16, 2)),
            "ticks": dict.fromkeys(range(0, 16, 2), 2)},
        2: {"char": "ryu", "svc": "shinkuu_hadouken", "height": height,
            "cels": (0, 4), "ticks": {0: 4, 4: 4}, "sids": sids}}


def _kikouken(height):
    return {
        1: {"char": "chunli", "svc": "kikouken", "height": height,
            "cels": (0, 2, 4, 6), "ticks": dict.fromkeys((0, 2, 4, 6), 6)},
        # Kikoushou: the 106x136 sphere is reduced to what a page holds.
        2: {"char": "chunli", "svc": "kikoushou", "height": height,
            "cels": (4, 7, 10), "ticks": {4: 6, 7: 6, 10: 6}, "sids": (85,)}}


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
        # Power Geyser: the rise, two cels of the full column, its break-up.
        2: {"char": "terry", "anim": "0a7", "cels": (2, 3, 5, 8, 10, 12),
            "ticks": {2: 2, 3: 2, 5: 5, 8: 5, 10: 4, 12: 3},
            "size": {2: (72, 42), 3: (48, 84), 5: (44, 112), 8: (44, 112),
                     10: (46, 112), 12: (46, 112)},
            "center": True, "sids": (85, 86, 87), "release": 6}},
    "andy": {1: {"char": "andy", "anim": "1e2"}},
    "joe": {1: {"char": "joe", "anim": "082"}},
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
    "mai": {1: {"char": "mai", "anim": "082", "height": 56}},
    "leona": {1: {"char": "leona", "anim": "09c", "height": 52}},
    "heidern": {1: {"char": "heidern", "anim": "082"}},
    "rugal": {
        1: {"char": "rugal", "anim": "082"},            # Reppuken
        3: {"char": "rugal", "anim": "089"}},           # Kaiser Wave
    # Geese is not in KOF'98, but his Reppuken is the one Rugal copied.
    "geese": {1: {"char": "rugal", "anim": "082"}},
    "yamazaki": {1: {"char": "yamazaki", "anim": "091"}},
    "lucky": {1: {"char": "lucky", "anim": "098", "height": 40}},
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
                     "linfen": (2,)}

# Extra clips picked by move: {fighter: {ProjTab row: clip}}.  Dr. Doom's are
# in DOOM_PROJ_CLIPS (tools/build_fight.py), which also carries flags.
ARCADE_CLIP_SIDS = {"rugal": {64: 3, 65: 3}}

# Hit sparks, one 16-cell page each (SPARK_ANIMS order).  ``cels`` lists
# (source cel, ticks); a cel needs two ticks to be drawn at all.
ARCADE_SPARKS = {
    "SparkHit": {"anim": "003", "cels": ((1, 2), (3, 2), (5, 3), (8, 2))},
    "SparkGuard": {"anim": "00e", "cels": ((2, 2), (4, 2), (5, 2), (6, 2))},
    "SparkSuper": {"anim": "004", "cels": ((4, 4), (8, 3), (9, 2))},
    "SparkMax": {"anim": "005", "cels": ((6, 5), (9, 3))},
}

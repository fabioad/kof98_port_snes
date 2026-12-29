"""Arcade combat data used by build_fight.py.

* COMMAND_NORMALS: the arcade's command normals (f+A, f+B, df+C ...), mapped to
  the states the MUGEN packages already carry for them.
* NORMAL_DAMAGE (arcade_normals.json): damage and hit count of every normal,
  measured in MAME (KOF '98, life = 103) with tools/neogeo/lab.lua.
* NO_SPECIAL_CANCEL: normals that chain but do not cancel into specials.
* SUPER_CANCEL: specials that may cancel into a super.
"""
import json
from pathlib import Path

A, C, B, D = 1, 2, 4, 8                      # matcher tokens x y a b
HELD = {"f": 4, "b": 8, "df": 6, "d": 2}

# char: (mugen state, AIR action, direction, button, air?, label)
COMMAND_NORMALS = {
    "kyo": [(305, 305, "f", B, 0, "GOUFU YOU"),
            (310, 310, "df", D, 0, "88 SHIKI"),
            (320, 320, "d", C, 1, "NARAKU OTOSHI")],
    "benimaru": [(310, 310, "d", D, 1, "FLYING DRILL"),
                 (300, 300, "f", B, 0, "JACKKNIFE KICK")],
    "daimon": [(310, 310, "df", C, 0, "ZUJOU BARAI")],
    "terry": [(300, 300, "f", A, 0, "BACK KNUCKLE"),
              (310, 310, "df", C, 0, "RISING UPPER")],
    "andy": [(305, 305, "f", B, 0, "AGE OMOTE"),
             (310, 310, "df", A, 0, "UWA AGITO")],
    "joe": [(300, 300, "f", B, 0, "LOW KICK"),
            (315, 310, "df", B, 0, "SLIDING")],
    "ryo": [(305, 305, "f", A, 0, "HYOUCHUU WARI")],
    "robert": [(300, 300, "f", A, 0, "RYUU HANSHUU"),
               (315, 310, "f", B, 0, "KOURYUU KYAKU")],
    "yuri": [(211, 211, "f", B, 0, "ENYOKU")],
    "leona": [(305, 305, "f", B, 0, "STRIKE ARCH")],
    "clark": [(300, 300, "f", B, 0, "STOMPING")],
    "athena": [(315, 310, "f", B, 0, "RENKAN TAI")],
    "chizuru": [(300, 300, "f", A, 0, "111 KATSU")],
    "king": [(700, 700, "f", B, 0, "TORNADO KICK"),
             (710, 710, "df", D, 0, "SLIDING")],
    "mai": [(250, 250, "f", B, 0, "KOKU GYAKU"),
            (655, 655, "d", B, 1, "YUBATOU")],
    "kim": [(300, 300, "f", A, 0, "TWI-BO"),
            (315, 315, "f", B, 0, "NERI CHAGI")],
    "choi": [(216, 210, "f", A, 0, "NIDAN TSUKI"),
             (236, 700, "f", B, 0, "SPIN KICK")],
    "yashiro": [(315, 315, "f", A, 0, "REGRET BASH"),
                (300, 300, "f", B, 0, "STEP SIDE KICK")],
    "shermie": [(231, 230, "f", B, 0, "SHERMIE STAND")],
    "chris": [(210, 210, "f", A, 0, "SPINNING ARRAY"),
              (230, 230, "f", B, 0, "REVERSE ANCHOR")],
    "yamazaki": [(305, 300, "f", A, 0, "BUSSASHI")],
    "mary": [(237, 215, "f", B, 0, "DOUBLE ROLLING")],
    "billy": [(215, 215, "f", B, 0, "BOUKOU TOBI GERI")],
    "iori": [(320, 320, "b", B, 1, "YURI ORI"),
             (310, 310, "f", A, 0, "YUMEBIKI"),
             (305, 300, "f", B, 0, "GOUFU IN")],
    "rugal": [(305, 300, "f", B, 0, "DOUBLE TOMAHAWK")],
    "vice": [(710, 700, "f", A, 0, "MONSTROSITY")],
    "takuma": [(305, 300, "f", A, 0, "ONI GURUMA"),
               (315, 315, "f", B, 0, "KAWARA WARI")],
    "saisyu": [(305, 305, "f", A, 0, "GE SHIKI")],
    "heavyd": [(206, 250, "f", A, 0, "SOLE CRUSH")],
    "brian": [(655, 655, "d", C, 1, "BUSTER TOMAHAWK")],
    "omegarugal": [(244, 243, "f", B, 0, "DOUBLE TOMAHAWK")],
    "geese": [(300, 300, "f", B, 0, "RAIKOU")],
    "krauser": [(305, 305, "f", B, 0, "AXE KICK")],
    "ryu": [(305, 305, "f", A, 0, "SAKOTSU WARI")],
    "ken": [(305, 300, "f", B, 0, "INAZUMA KICK")],
    "vega": [(305, 300, "f", A, 0, "HELL ATTACK")],
    "kasumi": [(305, 310, "f", A, 0, "HIJI")],
}
for _alt in ("kyonests", "kyoash"):
    COMMAND_NORMALS[_alt] = COMMAND_NORMALS["kyo"]
# Heidern and Mr. Big have none: their metasprites already fill a 64 KiB bank.
# Command normals the configs already wire: char -> sids.
WIRED_COMMAND_NORMALS = {"shingo": (53,),
                         "daimon": (58,)}
# Borrowed HitDef (state without one of its own): (char, state) -> source.
# K11 (docs section 7, D11): supers that must NOT knock the victim down.
# The arcade follows the move, but the imported HitDefs floor on the last
# contact, which is what blocks the 2S death combos (two supers in one combo).
# Shape is the same as build_fight.LATE_HITDEF_OVERRIDES: fighter -> {sid:
# HitDef fields}, merged after apply_profile.  Empty until each state is
# confirmed against the arcade; tools/probe_super_knockdown.py measures the
# port side (a knockdown is the victim entering S_DOWN/S_GETUP).
SUPER_FALL_OVERRIDES = {}

# K2 (docs section 7, D2): states that may pick a victim lying on the floor
# (a true OTG).  The arcade's 2S death combos need this: the first super
# leaves the victim down and the second starts from the floor (see the stills
# of D07/D09).  The gate reads LockTab bit5, which build_fight sets for these
# sids; everything else still requires the victim to be airborne or the fall
# to be open.  Evidence: kof98-death-combos.mp4, the 2S cases.
OTG_STATES = {"geese": (107,)}          # Raimei Gouha Nage

BORROW_HITDEF = {("benimaru", 300): 240}
# Chain into another light, never into a special (rule R6).
NO_SPECIAL_CANCEL = {"ryo": (21,), "yuri": (21,), "chin": (21,), "mai": (21,), "kyo": (21,),
                     "kyonests": (21,), "kyoash": (21,), "billy": (21,), "mature": (21,)}
# The arcade lets few specials cancel into a super: Kim's d,d+K.
SUPER_CANCEL = {"kim": (58, 59)}

_HERE = Path(__file__).resolve().parent
NORMALS = json.loads((_HERE / "arcade_normals.json").read_text())
_SID = {5: "farA", 7: "farB", 6: "farC", 8: "farD",
        19: "crA", 21: "crB", 20: "crC", 22: "crD", 67: "CD"}
_CLOSE = {5: "clA", 7: "clB", 6: "clC", 8: "clD"}
_FWD = {("f", A): "fA", ("f", B): "fB", ("df", C): "dfC", ("df", D): "dfD"}
_ALIAS = {"kyonests": "kyo", "kyoash": "kyo"}


def port_damage(arcade):
    """Arcade points (life 103) -> port HUD points (life 200)."""
    return max(1, int(round(arcade * 200 / 103)))


def _hits(name, key):
    return NORMALS.get(_ALIAS.get(name, name), {}).get(key) or None


def normal_damage(name, sid):
    h = _hits(name, _SID.get(sid))
    return port_damage(sum(h)) if h else None


def close_hits(name, sid):
    """Per-contact port damage of the close normal, or None."""
    h = _hits(name, _CLOSE.get(sid))
    return [port_damage(x) for x in h] if h else None


def command_damage(name, direction, button):
    h = _hits(name, _FWD.get((direction, button)))
    return [port_damage(x) for x in h] if h else None


def command_sids(name, taken, moves=()):
    """Runtime sid of each command normal: the one the config already wires
    (a slot >= 48 on the same source state), else a free one."""
    free = [s for s in (list(range(103, 122)) + [98] + list(range(48, 67)))
            if s not in taken]
    wired = {st: sid for sid, st in dict(moves).items() if sid >= 48}
    out = []
    for row in COMMAND_NORMALS.get(name, ()):
        if row[0] in wired:
            out.append((wired[row[0]],) + row)
        elif free:
            out.append((free.pop(0),) + row)
    return out


# Package rules the arcade does not have: (fighter, sid) -> numpad motions.
# Where the arcade wants a full half circle, the quarter circle is replaced.
DROP_RULES = {
    "kyo": {56: {"214": "63214"}, 57: {"214": "63214"}},
    "king": {56: {"214": "63214"}, 57: {"214": "63214"}},
    "heavyd": {58: {"22": None}, 59: {"22": None}},
    "iori": {52: {"6": None}},
    "clark": {50: {"214": "421"}, 51: {"214": "421"}},
    "chin": {60: {"236": "41236"}},
    "mary": {59: {"236": "41236"}, 60: {"236": "41236"},
             64: {"624": "23624"}, 66: {"624": "23624"},
             65: {"624": "23624"}},
    "kensou": {62: {"236": "41236"}, 63: {"236": "41236"}},
}
DROP_RULES["kyonests"] = DROP_RULES["kyoash"] = DROP_RULES["kyo"]
# Specials that hit low and leave the victim standing (Kim's d,d+K).
STANDING_SPECIALS = {"kim": (58, 59)}
SUPER_HOLD_FILE = _HERE / "super_hold.json"
SUPER_HOLD = (json.loads(SUPER_HOLD_FILE.read_text())
              if SUPER_HOLD_FILE.exists() else {})
# Same timelines as Kyo (arcade_moves.SAME): his measurement serves the three.
for _alt, _own in _ALIAS.items():
    if _own in SUPER_HOLD:
        SUPER_HOLD[_alt] = SUPER_HOLD[_own]

"""Motion tables of the command matcher (src/engine/input_motion.asm).

The matcher follows each motion direction by direction, so a motion is stored
without the diagonals a player may skip and shared by every rule that uses it.
``MotionTables`` packs a fighter's commands; ``read_motions`` gives the tools
the commands back from a generated <name>_spr.inc.
"""
import re

SLOTS = 16                      # IM_SLOTS
MAX_DIRS = 7                    # directions in a motion record
STEP = 16                       # ticks from one direction to the next
STEP_AIR = 28                   # ... for commands that only exist in the air

CHARGE, NOKEEP, KEEPN, LONG = 0x80, 0x40, 0x20, 0x10
KIND_MOTION, KIND_SHORTCUT, KIND_BUTTON = 0x80, 0x20, 0xC0

NUMPAD = {0: "5", 1: "8", 2: "2", 4: "6", 8: "4", 5: "9", 9: "7", 6: "3",
          10: "1"}
DIRS = {v: k for k, v in NUMPAD.items()}

# Longest first: a half circle keeps its three corners, a double quarter
# circle needs the diagonal of the first half only.
_SHORT = (("63214", "624"), ("41236", "426"), ("236236", "23626"),
          ("214214", "21424"), ("214236", "21426"), ("236214", "23624"),
          ("26214", "2624"), ("23634", "23624"), ("64136", "6426"), ("416", "426"),
          ("634", "624"))
_FULL = {"624": 5, "426": 5, "6246": 6, "4264": 6, "6426": 6, "246": 5,
         "23626": 6, "21424": 6, "21426": 7, "23624": 7,
         "624624": 10, "426426": 10, "626": 2, "424": 2}


def dirs_of(elems):
    """Numpad string of a command; a leading 'c' is a charged direction."""
    out = "".join(NUMPAD[d & 0x0F] for d, _b in elems if d & 0x0F)
    return ("c" if elems and elems[0][0] & 0x20 else "") + out


def is_motion(elems):
    """One or more directions and then the button, nothing in between."""
    return bool(elems) and bool(elems[-1][1]) and not any(
        b for _d, b in elems[:-1])


def normal_form(elems):
    """Directions the matcher waits for (numpad, 'c' = charge)."""
    dirs = dirs_of(elems)
    if dirs.startswith("c"):
        return dirs
    if len(dirs) == 2 and dirs[0] == dirs[1]:
        return f"{dirs[0]}5{dirs[1]}"           # let go between the two taps
    for full, short in _SHORT:
        dirs = dirs.replace(full, short)
    return dirs


def full_length(elems):
    """How much of a command its motion is, to rank those ending together."""
    form = normal_form(elems)
    return _FULL.get(form, len(form.lstrip("c")))


def flags_of(form):
    if form.startswith("c"):
        return CHARGE | (LONG if len(form) > 3 else 0)
    if "5" in form or form in ("626", "424"):
        return NOKEEP                           # taps, not a walk or a crouch
    return ((KEEPN if form[0] == "2" else 0) |
            (LONG if len(form) >= 4 else 0))


class MotionTables:
    """Collects the commands of one fighter and emits its tables."""

    def __init__(self, name):
        self.name = name
        self.motions = []                       # (form, step)
        self.records = []

    def add(self, elems, window, air=False, shortcut=False):
        """Record of one command, as the .db lines of <name>MotN."""
        index = len(self.records)
        label = f"{self.name}Mot{index}: .db "
        if not is_motion(elems) or not elems:
            text = label + f"{len(elems)},{window}\n" + "".join(
                f"    .db {d},{b}\n" for d, b in elems)
        else:
            form = normal_form(elems)
            button = elems[-1][1]
            if len(form.lstrip("c")) < 2:
                direction = DIRS[form] if form else 0
                text = label + f"{KIND_BUTTON | direction},{button}\n"
            else:
                key = (form, STEP_AIR if air else STEP)
                if key not in self.motions:
                    self.motions.append(key)
                    if len(self.motions) > SLOTS:
                        raise ValueError(f"{self.name}: more than {SLOTS} "
                                         "different motions")
                    if len(form.lstrip("c")) > MAX_DIRS:
                        raise ValueError(f"{self.name}: {form} is too long")
                kind = KIND_MOTION | self.motions.index(key) | (
                    KIND_SHORTCUT if shortcut else 0)
                text = label + f"{kind},{button},{DIRS[form[-1]]}\n"
        self.records.append(text)
        return index

    def emit(self):
        """The list of motions, the pointer table and the records."""
        name = self.name
        out = [f"{name}MotSeq: .db {len(self.motions)}\n"]
        for form, step in self.motions:
            dirs = [DIRS[c] for c in form.lstrip("c")]
            row = [len(dirs), step, flags_of(form)] + dirs
            row += [0] * (3 + MAX_DIRS - len(row))
            out.append("    .db " + ",".join(map(str, row)) +
                       f"  ; {form}\n")
        out.append(f"    .dw {name}MotSeq\n{name}MotTab:\n")
        out += [f"    .dw {name}Mot{i}\n" for i in range(len(self.records))]
        return out + self.records


def _numbers(line):
    return [int(v) for v in
            line.split(".db", 1)[1].split(";", 1)[0].split(",")]


def read_motions(text, name):
    """{index: [(direction, buttons), ...]} from a generated table file."""
    lines = text.splitlines()
    seqs, out = [], {}
    record = re.compile(re.escape(name) + r"Mot(\d+): \.db ")
    for i, line in enumerate(lines):
        if line.startswith(f"{name}MotSeq: "):
            for row in lines[i + 1:i + 1 + _numbers(line)[0]]:
                v = _numbers(row)
                dirs = v[3:3 + v[0]]
                if v[2] & CHARGE:
                    dirs[0] |= 0x20
                seqs.append([(d, 0) for d in dirs if d])
            continue
        m = record.match(line)
        if not m:
            continue
        v = _numbers(line)
        if v[0] & 0xC0 == KIND_BUTTON:
            out[int(m[1])] = [(v[0] & 0x0F, v[1])]
        elif v[0] & KIND_MOTION:
            out[int(m[1])] = seqs[v[0] & 0x0F] + [(0, v[1])]
        else:
            out[int(m[1])] = [tuple(_numbers(row))
                              for row in lines[i + 1:i + 1 + v[0]]]
    return out

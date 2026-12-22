"""In-between frames for throws, command grabs and grab supers.

Two different losses made the throws look wrong:

* the attacker's bind clip (5 to 21 authored poses) was rendered with three
  key poses, or with the grab stance alone, because the old ROM CHR banks had
  no room for more.  CHR streams from MSU-1 now, so the only remaining limit is
  the 64 KiB metasprite window: `build_char` admits the authored cels one by
  one and keeps the nearest resident pose for whatever does not fit;
* the victim kept one generic held pose for the whole throw.  MUGEN drives him
  with ChangeAnim2 clips that live in the *thrower's* AIR and only use the
  shared get-hit groups 5000-5072.  Every cel of those clips becomes one
  single-frame slot of the victim's PoseTab (`VICTIM_CELS`), and the thrower's
  ActTab switches slots (op21, TargetPose) on the source ticks.

Nothing here changes the engine, the number of elements of a clip, or the
damage/bind/voice rows indexed by them.
"""
import re

# PoseTab slots 0..6 are Clark's authored multi-frame clips
# (build_fight.VICTIM_POSE_ACTIONS); the single-cel slots follow them.
FIRST_SLOT = 7
MAX_SLOT = 0x7F                 # op21 keeps bit7 for "do not launch"
OP_TARGET_STATE, OP_TARGET_POSE, OP_THROW_FREE = 4, 21, 27
# A cel needs up to two vblanks of DMA and both fighters share them.
MIN_POSE_TICKS = 3
# Engine scan limits (AA_ScanCap / ApplyTimeActions), in ActTab rows.
ELEMENT_ROWS, TIME_ROWS, LAST_TIME = 16, 64, 126

# (group, number, flip) of every cel the roster's throw victim clips use.
# `python3 tools/throw_frames.py` lists them with their users.  Three cels used
# by one fighter each (5072,0  5072,20  5032,30) are left to `slot_of`, which
# picks the closest neighbour: op21 has room for 121 single-cel slots.
VICTIM_CELS = (
    (5000, 0, ''), (5000, 0, 'H'), (5000, 10, ''), (5000, 20, ''),
    (5001, 0, ''), (5001, 0, 'HV'), (5001, 10, ''), (5001, 20, ''),
    (5001, 20, 'V'), (5002, 0, ''), (5002, 10, ''), (5002, 10, 'H'),
    (5002, 10, 'HV'), (5002, 10, 'V'), (5002, 20, ''), (5002, 20, 'H'),
    (5010, 0, ''), (5010, 0, 'H'), (5010, 0, 'HV'), (5010, 10, ''),
    (5010, 10, 'H'), (5010, 10, 'HV'), (5010, 20, ''), (5010, 20, 'H'),
    (5011, 0, ''), (5011, 0, 'H'), (5011, 0, 'HV'), (5011, 10, ''),
    (5011, 10, 'H'), (5011, 10, 'HV'), (5011, 20, ''), (5011, 20, 'H'),
    (5011, 20, 'HV'), (5011, 20, 'V'), (5012, 0, ''), (5012, 0, 'HV'),
    (5012, 0, 'V'), (5012, 10, ''), (5012, 10, 'HV'), (5012, 10, 'V'),
    (5012, 20, ''), (5012, 20, 'H'), (5012, 20, 'HV'), (5012, 20, 'V'),
    (5030, 0, ''), (5030, 0, 'HV'), (5030, 10, ''), (5030, 20, ''),
    (5030, 30, ''), (5030, 40, ''), (5030, 50, ''), (5031, 0, ''),
    (5031, 0, 'H'), (5031, 0, 'HV'), (5031, 0, 'V'), (5031, 10, ''),
    (5031, 10, 'H'), (5031, 10, 'HV'), (5031, 10, 'V'), (5031, 20, ''),
    (5031, 20, 'H'), (5031, 20, 'HV'), (5031, 30, ''), (5031, 30, 'H'),
    (5031, 30, 'HV'), (5031, 30, 'V'), (5031, 40, ''), (5031, 40, 'H'),
    (5031, 40, 'HV'), (5031, 40, 'V'), (5031, 50, ''), (5032, 0, ''),
    (5032, 0, 'H'), (5032, 0, 'HV'), (5032, 0, 'V'), (5032, 10, ''),
    (5032, 10, 'H'), (5032, 10, 'HV'), (5032, 20, ''), (5032, 20, 'H'),
    (5032, 20, 'HV'), (5032, 30, 'H'), (5032, 30, 'HV'), (5032, 50, ''),
    (5032, 50, 'H'), (5040, 0, ''), (5040, 0, 'H'), (5040, 0, 'HV'),
    (5040, 10, ''), (5040, 10, 'H'), (5040, 20, ''), (5040, 20, 'H'),
    (5041, 0, ''), (5041, 0, 'H'), (5041, 20, ''), (5041, 20, 'H'),
    (5041, 20, 'HV'), (5041, 20, 'V'), (5042, 0, ''), (5042, 0, 'H'),
    (5042, 0, 'HV'), (5042, 0, 'V'), (5042, 10, ''), (5042, 10, 'H'),
    (5042, 20, ''), (5042, 20, 'H'), (5060, 10, ''), (5061, 0, ''),
    (5061, 10, 'H'), (5062, 0, 'HV'), (5062, 10, ''), (5062, 10, 'H'),
    (5071, 0, ''), (5071, 10, ''), (5071, 10, 'H'), (5071, 20, ''),
    (5071, 20, 'H'), (5071, 20, 'V'), (5072, 10, ''),
)
_SLOTS = {cel: FIRST_SLOT + i for i, cel in enumerate(VICTIM_CELS)}

# Same bitmaps under another axis; used when a package lacks the group.
GROUP_FALLBACK = {5001: 5000, 5002: 5000, 5011: 5010, 5012: 5010,
                  5020: 5010, 5031: 5030, 5032: 5030, 5041: 5040,
                  5042: 5040, 5060: 5030, 5061: 5060, 5062: 5060,
                  5070: 5010, 5071: 5070, 5072: 5070, 5040: 5030}

# The x1/x2 groups are the same drawing with the axis at the chest / head
# instead of the feet: fraction of the sprite height between both (median of
# the packages that carry them).  Only for the ones that do not.
AXIS_RISE = {5001: .60, 5002: .89, 5011: .63, 5012: .88, 5031: .70,
             5032: .90, 5041: .20, 5042: .27, 5061: .60, 5062: .89,
             5071: .70, 5072: .83}


def axis_drop(group, resolved, height):
    """Pixels to lower a stand-in drawn from another axis group."""
    if group == resolved:
        return 0
    return round(height * (AXIS_RISE.get(group, 0)
                           - AXIS_RISE.get(resolved, 0)))


def norm_flip(flip):
    """AIR flip column -> '', 'H', 'V' or 'HV' (packs write 'VH', ',' ...)."""
    flip = (flip or "").upper()
    return ("H" if "H" in flip else "") + ("V" if "V" in flip else "")


def _int(text):
    m = re.match(r"\s*(-?\d+)", text or "")
    return int(m.group(1)) if m else None


def _kind(ctrl):
    return ctrl.get("type", "").strip().lower()


def _exact_time(triggers):
    """N of a lone `Time = N`, -1 for a lone `AnimTime = 0`, else None."""
    if len(triggers) != 1:
        return None
    text = triggers[0].strip().lower()
    if re.fullmatch(r"animtime\s*=\s*0", text):
        return -1
    m = re.fullmatch(r"time\s*=\s*(\d+)", text)
    return int(m.group(1)) if m else None


def is_victim_cel(group):
    return 5000 <= group < 5100


def resolve_cel(sff, group, number):
    """(group, number) of the closest cel this package really carries."""
    tried = set()
    while group is not None and group not in tried:
        tried.add(group)
        numbers = [n for g, n in sff_keys(sff) if g == group]
        if numbers:
            return group, min(numbers, key=lambda n: (abs(n - number), n))
        group = GROUP_FALLBACK.get(group)
    return None


def sff_keys(sff):
    keys = getattr(sff, "_throw_frame_keys", None)
    if keys is None:
        keys = sff._throw_frame_keys = [
            (s.group, s.number) for s in sff.sprites
            if is_victim_cel(s.group)
            and getattr(sff.get(s.group, s.number), "pix", None) is not None]
    return keys


# ---- attacker ------------------------------------------------------------

def _total(frames):
    return sum(max(1, int(f[4])) for f in frames)


def restored_tail(now, orig):
    """`now` with the closing elements trim_air folded into its last one.

    trim_air.py keeps the clip's duration by adding the dropped elements'
    ticks to a neighbour, and in the throws it nearly always cut the end:
    the thrower froze on one cel for the whole recovery.  Appending elements
    after the last surviving one moves no element index, so the CNS rows,
    binds and port overrides still name the same poses.  Returns None when
    the clip was not cut there (or was edited by hand since).
    """
    last = len(now) - 1
    if last < 0 or len(orig) <= len(now):
        return None
    if any(a[:2] != b[:2] or a[4] != b[4] for a, b in zip(now[:last], orig)):
        return None
    if now[last][:2] != orig[last][:2] or _total(now) != _total(orig):
        return None
    if any(f[0] < 0 for f in orig[last:]):
        return None
    head = now[last]
    out = list(now[:last])
    out.append((*head[:4], orig[last][4], *head[5:]))
    out += [(*f[:6], [], list(f[7])) for f in orig[last + 1:]]
    return out


def restored_clip(now, orig):
    """The untrimmed clip, when `now` is an ordered subset of the same length.

    Only for the phases of normal_throws.PLANS: their damage and bind indices
    are the source's own, so putting the missing elements back is what makes
    them right (Rugal's 810 lost four of its seven elements).
    """
    if len(orig) <= len(now) or _total(now) != _total(orig):
        return None
    if any(f[0] < 0 for f in orig):
        return None
    it = iter(orig)
    if not all(any(f[:2] == g[:2] for g in it) for f in now):
        return None
    return [(*f[:6], [], list(f[7])) for f in orig]


def restore_clips(air, orig, art, actions, whole=()):
    """Put trimmed elements back into the clips `actions`.

    The new elements keep the clip's own last cel in `air`; the authored
    frames go to `art`, whose cels are admitted only while they fit.
    """
    done = []
    for action in sorted(actions):
        if action not in air or action not in orig or action in art:
            continue
        frames, loop = air[action]
        source = orig[action][0]
        new = restored_tail(frames, source)
        if new is None and action in whole:
            new = restored_clip(frames, source)
        if new is None or len(new) >= 128:
            continue
        resident = {f[:2] for f in frames}
        stand_in, last = [], frames[0]
        for f in new:
            if f[:2] in resident:
                last = f
            stand_in.append((*last[:4], f[4], last[5], *f[6:]))
        air[action] = (stand_in, loop)
        art[action] = new
        done.append((action, len(frames), len(new)))
    return done


def admit_order(frames):
    """Distinct cels of a clip, the ones shown longest first."""
    ticks = {}
    for f in frames:
        ticks[(f[0], f[1])] = ticks.get((f[0], f[1]), 0) + int(f[4])
    return sorted(ticks, key=lambda k: (-ticks[k], k))


def apply_art(frames, art, admitted):
    """Draw `frames` with the authored `art`, nearest admitted cel if absent.

    Ticks, boxes and the element count of `frames` stay.
    """
    if len(frames) != len(art):
        return frames, 0
    usable = [i for i, f in enumerate(art) if (f[0], f[1]) in admitted]
    if not usable:
        return frames, 0
    out = []
    for i, frame in enumerate(frames):
        a = art[min(usable, key=lambda j: (abs(j - i), j))]
        out.append((a[0], a[1], a[2], a[3], frame[4], a[5], *frame[6:]))
    return out, len({(f[0], f[1]) for f in out})


# ---- victim --------------------------------------------------------------

def victim_clip(state, statedefs, air, orig=None, depth=4):
    """[(tick, cel)] shown by source victim `state`, following its hand-overs.

    The victim's own clock: ChangeAnim2 at Time = N, and ChangeState on
    AnimTime = 0 / Time = N into the next victim state (815 -> 816).
    """
    out, clock, seen = [], 0, set()
    while state is not None and state not in seen and depth:
        depth -= 1
        seen.add(state)
        starts, follow = [], None
        for ctrl in statedefs.get(state, ()):
            kind = _kind(ctrl)
            when = _exact_time(ctrl.get("triggers", ()))
            if kind == "changeanim2" and when is not None and when >= 0:
                action = _int(ctrl.get("value"))
                if action is not None:
                    starts.append((when, action))
            elif kind == "changestate" and when is not None and not follow:
                target = _int(ctrl.get("value"))
                if target:
                    follow = (when, target)
        length = None
        for i, (when, action) in enumerate(sorted(starts)):
            frames = (air.get(action) or ([], 0))[0]
            full = ((orig or {}).get(action) or ([], 0))[0]
            if len(full) > len(frames) and _total(full) == _total(frames):
                frames = full
            end = sorted(starts)[i + 1][0] if i + 1 < len(starts) else None
            tick = when
            for f in frames:
                if end is not None and tick >= end:
                    break
                if is_victim_cel(f[0]):
                    out.append((clock + tick, (f[0], f[1], norm_flip(f[5]))))
                tick += max(1, int(f[4]))
            length = tick
        if follow is None:
            break
        when, target = follow
        if when < 0:
            if length is None:
                break
            when = length
        clock += when
        state = target
    return out


def capture_state(state, statedefs, attempt=()):
    """Victim state of the HitDef whose p1stateno enters `state`.

    `attempt`: controllers of the throw attempt, for the packages that write
    p1stateno as an expression.
    """
    for ctrls in statedefs.values():
        for ctrl in ctrls:
            if _kind(ctrl) == "hitdef" \
                    and _int(ctrl.get("p1stateno")) == state:
                victim = _int(ctrl.get("p2stateno"))
                if victim and victim > 0:
                    return victim
    for ctrl in attempt:
        victim = _int(ctrl.get("p2stateno")) if _kind(ctrl) == "hitdef" else 0
        if victim and victim > 0:
            return victim
    return None


def target_events(state, ticks, statedefs, raw_acts):
    """[(element, offset, victim state)] of a source attacker state."""
    events = []
    for trigger, op, arg, _cond in raw_acts.get(state, ()):
        if op != OP_TARGET_STATE:
            continue
        if not trigger & 0x80:
            events.append((trigger, 0, arg))
            continue
        tick = trigger & 0x7F
        for element, length in enumerate(ticks):
            if tick < length:
                events.append((element, tick, arg))
                break
            tick -= length
    return sorted(events)


def choreography(elements, final, air, statedefs, raw_acts, orig=None,
                 attempt=()):
    """Victim cels of one runtime clip: [(tick, element, offset, cel)].

    `elements` maps each runtime element to (phase, state, action, local):
    flattened throws walk several source states.  `final` are the runtime
    ticks, which may differ from the source's (upload minimum, capped holds).
    """
    out, clip, began, clock, start = [], [], 0, 0, 0
    phase = events = ticks = None
    for index, (number, state, action, local) in enumerate(elements):
        if number != phase:
            phase = number
            ticks = [max(1, int(f[4])) for f in air[action][0]]
            events = target_events(state, ticks, statedefs, raw_acts)
            if index == 0 and not any(e[:2] == (0, 0) for e in events):
                captured = capture_state(state, statedefs, attempt)
                if captured is not None:
                    events.insert(0, (0, 0, captured))
        length = ticks[local] if local < len(ticks) else final[index]
        shown = []
        cuts = [(off, v) for el, off, v in events if el == local]
        spans = [(0, None)] + cuts if not cuts or cuts[0][0] else cuts
        for i, (off, victim) in enumerate(spans):
            if victim is not None:
                new = victim_clip(victim, statedefs, air, orig)
                if new:
                    clip, began = new, clock + off
            stop = spans[i + 1][0] if i + 1 < len(spans) else length
            shown += [(began + t - clock, cel) for t, cel in clip
                      if clock + off <= began + t < clock + stop]
        have = max(1, int(final[index]))
        if shown and shown[-1][0] >= have:
            # A bounded hold: keep every pose, squeezed into what is left.
            span = max(shown[-1][0] + 1, 1)
            shown = [(o * have // span, cel) for o, cel in shown]
        out += [(start + o, index, o, cel) for o, cel in shown]
        clock += length
        start += have
    return spaced(out)


def _launches(ctrl):
    """A VelSet that really throws the body (both axes)."""
    return _kind(ctrl) == "velset" and bool(
        _int(ctrl.get("x")) and _int(ctrl.get("y")))


def _on_clip_end(ctrl):
    """`AnimTime = 0`, alone or with the clip's own `Anim = N`."""
    texts = [re.sub(r"\s+", "", t.lower()) for t in ctrl.get("triggers", ())]
    return "animtime=0" in texts and all(
        t == "animtime=0" or re.fullmatch(r"anim=\d+", t) for t in texts)


def clip_length(state, statedefs, air):
    """Ticks of the clip victim `state` starts at Time = 0 (0: none)."""
    for ctrl in statedefs.get(state, ()):
        if _kind(ctrl) == "changeanim2" \
                and _exact_time(ctrl.get("triggers", ())) == 0:
            return _total((air.get(_int(ctrl.get("value"))) or ([], 0))[0])
    return 0


def velocity_release(rows, state, statedefs, final, op_free, air):
    """`rows` plus a ThrowFree at the victim's own timed launch, if any.

    Only when the thrower has no release yet, and never before a row that
    still needs the bound victim.
    """
    if any(op == op_free or op == OP_TARGET_STATE for _t, op, _a, _c in rows):
        return rows
    victim = capture_state(state, statedefs)
    launch = [_exact_time(ctrl.get("triggers", ()))
              for ctrl in statedefs.get(victim, ()) if _launches(ctrl)]
    launch = [when for when in launch if when and when > 0]
    if not launch and any(
            _kind(ctrl) == "changestate" and _on_clip_end(ctrl)
            and any(_launches(c) and "time = 0" in
                    " ".join(c.get("triggers", ())).lower()
                    for c in statedefs.get(_int(ctrl.get("value")), ()))
            for ctrl in statedefs.get(victim, ())):
        launch = [clip_length(victim, statedefs, air)]
    if not launch or launch[0] <= 0:
        return rows
    starts, tick = [], 0
    for length in final:
        starts.append(tick)
        tick += int(length)
    needs = [t & 0x7F if t & 0x80 else starts[t]
             for t, op, _a, _c in rows
             if op in (2, 3, 19, 21, 22) and (t & 0x80 or t < len(starts))]
    at = max([launch[0]] + [n + 1 for n in needs])
    if at > LAST_TIME or at >= tick - 1:
        return rows
    return list(rows) + [(0x80 | at, op_free, 0, 0)]


def reactions(rows, final):
    """Recoil poses for a held victim without a clip of his own.

    The rush supers bind the victim and hurt him with TargetLifeAdd rows; in
    the source he plays his ordinary get-hit clip on every contact.
    """
    starts, tick = [], 0
    for length in final:
        starts.append(tick)
        tick += int(length)
    contacts = sorted({
        t & 0x7F if t & 0x80 else starts[t]
        for t, op, arg, _cond in rows
        if op in (3, 19) and arg & 0x80 and (t & 0x80 or t < len(starts))})
    if len(contacts) < 2:
        return []
    # On his feet until the first contact, not in the generic tumble.
    out = [(0, 0, 0, (5000, 0, ""))] if contacts[0] >= MIN_POSE_TICKS else []
    for i, at in enumerate(contacts):
        group = 5010 if i & 1 else 5000
        after = contacts[i + 1] if i + 1 < len(contacts) else at + 99
        for tick, number in ((at, 10), (at + 5, 0)):
            if tick + MIN_POSE_TICKS > after:
                continue
            element = max(j for j, s in enumerate(starts) if s <= tick)
            out.append((tick, element, tick - starts[element],
                        (group, number, "")))
    return spaced(out)


def spaced(events):
    """Drop repeats and give every pose time to reach VRAM."""
    out = []
    for tick, element, offset, cel in events:
        if out and out[-1][3] == cel:
            continue
        if out and tick - out[-1][0] < MIN_POSE_TICKS:
            if out[-1][0] == 0 or len(out) == 1:
                continue
            out.pop()
            if out and out[-1][3] == cel:
                continue
        out.append((tick, element, offset, cel))
    return out


def held_until(rows, starts, held_sid):
    """[(from, to)] ticks in which the engine keeps the victim bound."""
    marks = []
    for trigger, op, arg, _cond in rows:
        if op not in (OP_TARGET_STATE, OP_THROW_FREE):
            continue
        tick = trigger & 0x7F if trigger & 0x80 else (
            starts[trigger] if trigger < len(starts) else None)
        if tick is not None:
            marks.append((tick, op == OP_TARGET_STATE and arg == held_sid))
    spans, since = [], 0
    for tick, held in sorted(marks):
        if held and since is None:
            since = tick
        elif not held and since is not None:
            spans.append((since, tick))
            since = None
    if since is not None:
        spans.append((since, 1 << 30))
    return spans


def pose_rows(rows, events, starts, held_sid=76):
    """ActTab `rows` plus the op21 rows of `events`.

    Exact-time rows are used wherever they reach (Time <= 126), because the
    engine reads only the first 16 rows of a state for element triggers and
    several throws already spend them on damage and sound.
    """
    if not events:
        return list(rows)
    flag = 0
    kept = []
    for row in rows:
        if row[1] == OP_TARGET_POSE:
            flag |= row[2] & 0x80
        else:
            kept.append(row)
    element = [r for r in kept if r[0] <= 0x80]
    timed = [r for r in kept if r[0] > 0x80]
    spans = held_until(kept, starts, held_sid)
    rebinds = {r[0] for r in element
               if r[1] == OP_TARGET_STATE and r[2] == held_sid}
    room = ELEMENT_ROWS - len(element)
    late = []
    added = 0
    for tick, index, offset, cel in events:
        slot = slot_of(cel)
        if slot is None or not any(a <= tick < b for a, b in spans):
            continue
        slot |= flag
        if offset == 0 and (index == 0 or index in rebinds):
            # Must run after the TargetState row of the same element.
            if room <= 0:
                continue
            room -= 1
            at = sum(1 for r in element
                     if (r[0] & 0x7F, r[1]) <= (index, OP_TARGET_POSE))
            element.insert(at, (index, OP_TARGET_POSE, slot, 0))
        elif 0 < tick <= LAST_TIME:
            if len(element) + len(timed) + 2 >= TIME_ROWS:
                continue
            timed.append((0x80 | tick, OP_TARGET_POSE, slot, 0))
        else:
            late.append((index + (offset > 0), slot))
            continue
        added += 1
    # Past the time window only element edges are left; the end of the throw
    # reads better than one more turn of a choke loop, so fill from there.
    for index, slot in reversed(late):
        if room <= 0:
            break
        if index >= len(starts) or any(
                r[0] == index and r[1] == OP_TARGET_POSE for r in element) \
                or not any(a <= starts[index] < b for a, b in spans):
            continue
        room -= 1
        added += 1
        at = sum(1 for r in element
                 if (r[0] & 0x7F, r[1]) <= (index, OP_TARGET_POSE))
        element.insert(at, (index, OP_TARGET_POSE, slot, 0))
    if not added:
        return list(rows)
    timed.sort(key=lambda r: r[0])
    out = element + timed
    return out


def slot_of(cel):
    """PoseTab slot of `cel`, or of the closest listed one with its flip."""
    group, number, flip = cel
    while group is not None:
        near = [c for c in _SLOTS if c[0] == group and c[2] == flip]
        if near:
            return _SLOTS[min(near, key=lambda c: (abs(c[1] - number), c[1]))]
        group = GROUP_FALLBACK.get(group)
    return None


def roster_cels():
    """Every cel used by a victim clip a wired throw or grab can reach."""
    import contextlib
    import copy
    import io
    import os
    import build_fight as bf
    import normal_throws
    import remaining_specials
    used = {}
    for name in bf.CHARS:
        cfg = copy.deepcopy(bf.CHARS[name])
        path = bf.asset_path(cfg["air"])
        air = bf.parse_air(path)
        orig = (bf.parse_air(path + ".orig")
                if os.path.exists(path + ".orig") else None)
        with contextlib.redirect_stdout(io.StringIO()):
            parsed = bf.parse_cns(
                bf.asset_path(cfg["cns"]), cfg.get("coord_scale", 1),
                cfg.get("damage_scale", 1), char=name)
        states = set(cfg["moves"].values()) | {
            p.state for p in normal_throws.PLANS.get(name, ())}
        for root, (capture, phases, _damage) in \
                remaining_specials.GRABS.get(name, {}).items():
            states |= {root, capture, *phases}
        for state in list(states):
            states.add(parsed[0].get(state, {}).get("p1mugen", -1))
        victims = set()
        for state in states:
            for ctrl in parsed[4].get(state, ()):
                kind = _kind(ctrl)
                victims.add(_int(ctrl.get(
                    "value" if kind == "targetstate" else "p2stateno"))
                    if kind in ("targetstate", "hitdef") else None)
        for victim in victims - {None}:
            if victim > 0:
                for _tick, cel in victim_clip(victim, parsed[4], air, orig):
                    used.setdefault(cel, set()).add(name)
    return used


if __name__ == "__main__":
    for _cel, _names in sorted(roster_cels().items()):
        print(f"    {_cel!r},  # {len(_names)}: {' '.join(sorted(_names))}")

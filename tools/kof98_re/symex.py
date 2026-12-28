"""Simulação simbólica dos handlers de golpe do KOF'98.

Cada golpe é uma rotina que roda uma vez por quadro; `move.l #X,(a4)` troca a
fase. Aqui cada quadro é percorrido até o fim (jmp $600e, bra para o fim de
quadro do personagem, fim do golpe) com os valores imediatos conhecidos;
quando a condição depende da entrada, da animação ou da física, os dois lados
são seguidos. O resultado é o grafo de fases, com ações, IDs de acerto,
velocidades, sons, objetos criados, agarres e as entradas das continuações.
"""
import re
import time

from dis68k import target

LO, HI = 0x3B000, 0x90000          # código próprio dos personagens
BTN = {0x10: "A", 0x20: "B", 0x40: "C", 0x80: "D"}
NAMES = {
    0x5BA6: "anim_step", 0x7A98: "play_sound", 0x18C1C: "load_damage",
    0x18C6C: "load_damage_received", 0x18C84: "load_damage_child",
    0x37E0: "physics_y", 0x248A8: "special_begin", 0x248AE: "special_begin2",
    0x24926: "super_begin", 0x24932: "command_begin", 0x155F4: "gain_power",
    0x24944: "spawn_child", 0x3434: "spawn_object", 0x25372: "throw_hold_victim",
    0x253E6: "throw_drive_victim", 0x15F2C: "landing_dust", 0x24A2A: "move_x_friction",
    0x24A42: "move_y_accel", 0x1AE22: "check_ko", 0x1ABEC: "add_score",
    0x24B22: "throw_pose_table", 0x24B38: "throw_pose_table_opp",
    0x24D80: "super_check", 0x1B03C: "play_voice", 0x1E61C: "play_throw_sound",
    0x24A02: "follow_parent", 0x39F0: "register_attack_box",
    0x3A08: "register_body_box", 0x24B6C: "check_advanced_counter",
    0x24A7C: "projectile_active_on", 0x24A5E: "projectile_active_off",
    0x24A86: "parent_busy_on", 0x24A9A: "parent_busy_off", 0x24AA0: "parent_busy_on2",
    0x16B26: "face_opponent", 0x16B4C: "face_away", 0x19AB4: "super_flash_front",
    0x19AE0: "super_flash", 0x1ACD8: "apply_throw_damage", 0x33A8: "random",
    0x16F98: "player_frame_update", 0x1718E: "object_frame_update",
    0x1A418: "round_end_check", 0x1ADE0: "victim_ko_state", 0x180B6: "screen_edge",
    0x18092: "stage_edge", 0x1806C: "screen_edge_near", 0x36A0: "add_signed",
    0x3662: "polar_to_xy", 0x1EB20: "grab_setup", 0x3F8A: "grab_test",
    0x24B08: "throw_side", 0x24B02: "throw_begin", 0x24E5E: "throw_reaction",
    0x1DFB0: "spawn_hit_spark", 0x1DEBC: "spawn_guard_spark", 0x24EBA: "mash_count",
    0x24EC8: "mash_struggle", 0x16AC0: "distance_x", 0x176AE: "clear_buttons",
    0x1603A: "voice_attack", 0x16034: "voice_attack_set", 0x1902C: "palette_restore",
    0x1813A: "screen_shake_owner", 0x24FF6: "if_strength_B", 0x24F52: "clear_inputs",
    0x25122: "heal", 0x25144: "self_damage", 0x24BB2: "cancel_check",
    0x24C02: "read_special", 0x1A4E0: "count_hit", 0x25182: "end_to_idle",
    0x251DC: "end_to_crouch", 0x251EA: "end_to_idle_keep", 0x251F8: "end_after_hit",
    0x25310: "super_denied", 0x600E: "draw", 0x34A8: "destroy", 0x1AC30: "wakeup_or_act",
    0x1AC1E: "wakeup", 0x2528A: "victim_slide", 0x2521C: "victim_knockdown",
    0x252F2: "projectile_clash", 0x13AA2: "idle", 0x1DB98: "victim_blowback",
    0x250FC: "mark_last_hit", 0x24E48: "clear_pose_side", 0x24F2C: "set_guard_dir",
    0x1ED00: "read_direction_button", 0x1ECF2: "all_buttons", 0x1EB56: "taunt_input",
    0x1A4C6: "clear_command_state", 0x24738: "end_of_frame"}
HELP = {}                          # preenchido por helper()
ENDS = {0x25182, 0x251DC, 0x251EA, 0x251F8, 0x25310, 0x13AA2, 0x34A8, 0x1AC30,
        0x1AC1E, 0x2528A, 0x2521C, 0x252F2, 0x1DB98, 0x1DB0C, 0x13AC8}
NEG = {"beq": "bne", "bne": "beq", "bmi": "bpl", "bpl": "bmi", "bcs": "bcc",
       "bcc": "bcs", "bhi": "bls", "bls": "bhi", "bge": "blt", "blt": "bge",
       "bgt": "ble", "ble": "bgt", "bvs": "bvc", "bvc": "bvs"}
REL = {"beq": "==", "bne": "!=", "bcs": "<", "bcc": ">=", "bhi": ">",
       "bls": "<=", "blt": "<", "bge": ">=", "bgt": ">", "ble": "<="}


def helper(p, t):
    """Lê uma rotina de entrada direta 1EB56-1EEBE: (direção, botão)."""
    if t in HELP:
        return HELP[t]
    d = b = None
    a = t
    for _ in range(18):
        mn, op, sz = p.ins(a) or ("?", "", 2)
        m = re.match(r"^#\$([0-9a-f]+), d0$", op)
        if mn == "move.b" and m and d is None:
            d = {4: "6", 8: "4", 6: "3", 10: "1"}[int(m.group(1), 16)]
        m = re.match(r"^#\$([0-9a-f]+), \(a6\)$", op)
        if mn == "btst.b" and m:
            d = {0: "8", 1: "2"}[int(m.group(1), 16)]
        m = re.match(r"^#\$([4-7]), \$1\(a6\)$", op)
        if mn == "btst.b" and m:
            b = BTN[1 << int(m.group(1), 16)]
        if mn == "andi.b" and op in ("#$50, d1", "#$a0, d1"):
            b = "A/C" if "50" in op else "B/D"
        if mn == "cmpi.b" and op.endswith("$8(a6)"):
            v = int(op[2:4], 16)
            d, b = "", "".join(n for k, n in BTN.items() if v & k)
        if mn == "rts" or (b and mn.startswith("bra")):
            break
        a += sz
    HELP[t] = (d or "", b or "?")
    return HELP[t]


class State:
    __slots__ = ("mem", "sym", "reg", "flag", "ev", "cond", "btn0", "child", "stack", "x")

    def __init__(self):
        self.mem, self.sym, self.reg = {}, {}, {}
        self.flag = None
        self.ev, self.cond = [], []
        self.btn0 = {}
        self.child = None
        self.stack = []
        self.x = {"bits": {}}

    def copy(self):
        n = State.__new__(State)
        n.mem, n.sym, n.reg = dict(self.mem), dict(self.sym), dict(self.reg)
        n.flag, n.x = self.flag, dict(self.x)
        n.ev, n.cond = list(self.ev), list(self.cond)
        n.btn0, n.child, n.stack = dict(self.btn0), self.child, list(self.stack)
        return n

    # memória do objeto (a4), byte a byte
    def get(self, off, n):
        if all(off + i in self.mem for i in range(n)):
            v = 0
            for i in range(n):
                v = v << 8 | self.mem[off + i]
            return v
        return self.sym.get((off, n))

    def put(self, off, n, v):
        if any(off + i in self.x["bits"] for i in range(n)):
            self.x["bits"] = {k: b for k, b in self.x["bits"].items()
                              if not off <= k < off + n}
        for i in range(n):
            self.mem.pop(off + i, None)
        for k in [k for k in self.sym if k[0] < off + n and off < k[0] + k[1]]:
            del self.sym[k]
        if isinstance(v, int):
            v &= (1 << 8 * n) - 1
            for i in range(n):
                self.mem[off + i] = v >> 8 * (n - 1 - i) & 255
        elif v is not None:
            self.sym[(off, n)] = v


SZ = {"b": 1, "w": 2, "l": 4}


def sx(v, n):
    return v - (1 << 8 * n) if v >> (8 * n - 1) & 1 else v


def split(op):
    return [x.strip() for x in re.split(r", (?![^(]*\))", op)] if op else []


class Sim:
    def __init__(self, p, region=(LO, HI), stop=()):
        self.p, self.lo, self.hi = p, region[0], region[1]
        self.stop = set(stop)
        self.trans, self.kids, self.pcs, self.calls = [], [], set(), {}
        self.unknown = {}
        self.over, self.dead = False, 9e99
        self.cut, self.own = set(), False

    # ---------------------------------------------------------------- valores
    def text(self, v):
        if isinstance(v, int):
            return f"0x{v:X}"
        if isinstance(v, tuple):
            k = v[0]
            if k == "f":
                return f"${v[1]:X}"
            if k == "opp":
                return f"oponente.${v[1]:X}"
            if k == "par":
                return f"pai.${v[1]:X}"
            if k == "call":
                return NAMES.get(v[1], f"sub_{v[1]:06X}") + "()"
            if k == "and":
                return f"({self.text(v[1])} & 0x{v[2]:X})"
            if k == "glob":
                return f"global_{v[1]:06X}"
        return "?"

    def read(self, s, x, n, regs_only=False):
        """Valor do operando x com n bytes."""
        m = re.match(r"^#(-?)\$?(-?)([0-9a-f]+)$", x)
        if m:
            v = int(m.group(3), 16)
            return (-v if m.group(1) or m.group(2) else v) & ((1 << 8 * n) - 1)
        if re.match(r"^d\d$", x):
            v = s.reg.get(x)
            return v & ((1 << 8 * n) - 1) if isinstance(v, int) else v
        if re.match(r"^a\d$", x):
            return s.reg.get(x)
        m = re.match(r"^(?:(-?)\$([0-9a-f]+))?\((a\d)\)$", x)
        if m:
            off = int(m.group(2), 16) if m.group(2) else 0
            off = -off if m.group(1) else off
            r = m.group(3)
            if r == "a4":
                if 0x1AC <= off < 0x1B0 and n == 1:   # cópia acumulada dos comandos
                    return ("in", off - 0x1AC + 4)
                v = s.get(off, n)
                return v if v is not None else ("f", off, n)
            if r == "a6":
                return ("in", off)
            if r == "a5":
                if off == 0x2840:       # fim de round: fora do golpe
                    return 0
                return ("glob", 0x108000 + off)
            if r == "a3":
                if off >= 0x6F and (off - 0x6F) % 2 == 0 and n == 1:
                    i = (off - 0x6F) // 2
                    return s.btn0.get(i, ("btn", i, 0xFF))
                return ("param", off)
            b = s.reg.get(r)
            if isinstance(b, tuple) and b[0] == "obj":
                return ({"opp": "opp", "par": "par"}.get(b[1], "x"), off)
            if isinstance(b, int) and 0x200 < b + off < 0x100000 - 4:
                a = b + off
                if n > 1 and a & 1:
                    return None
                return {1: self.p.b, 2: self.p.w, 4: self.p.l}[n](a)
            return None
        m = re.match(r"^\$([0-9a-f]+)\(pc\)$", x)
        if m:
            a = int(m.group(1), 16)
            return {1: self.p.b, 2: self.p.w, 4: self.p.l}[n](a)
        m = re.match(r"^\$([0-9a-f]+)\.[lw]$", x)
        if m:
            a = int(m.group(1), 16)
            if a < 0x100000 - 4 and not (n > 1 and a & 1):
                return {1: self.p.b, 2: self.p.w, 4: self.p.l}[n](a)
            return ("glob", a)
        m = re.match(r"^\((a\d)\)\+$", x)
        if m:
            b = s.reg.get(m.group(1))
            if isinstance(b, int):
                s.reg[m.group(1)] = b + n
                if 0x200 < b < 0x100000 - 4 and not (n > 1 and b & 1):
                    return {1: self.p.b, 2: self.p.w, 4: self.p.l}[n](b)
            return None
        m = re.match(r"^(?:\$([0-9a-f]+))?\(?(pc|a\d), (d\d)\.[wl]\)$", x)
        if m:
            i = s.reg.get(m.group(3))
            if m.group(2) == "pc" and m.group(1):
                b = int(m.group(1), 16)
            else:
                b = s.reg.get(m.group(2))
                if isinstance(b, int) and m.group(1):
                    b += int(m.group(1), 16)
            if isinstance(i, int) and isinstance(b, int):
                a = b + sx(i & 0xFFFF, 2)
                if 0x200 < a < 0x100000 - 4 and not (n > 1 and a & 1):
                    return {1: self.p.b, 2: self.p.w, 4: self.p.l}[n](a)
            return None
        return None

    def ptr(self, s, x):
        m = re.match(r"^\$([0-9a-f]+)(?:\(pc\)|\.l|\.w)$", x)
        if m:
            return int(m.group(1), 16)
        m = re.match(r"^(?:\$([0-9a-f]+))?\((a\d)\)$", x)
        if m:
            b = s.reg.get(m.group(2))
            if m.group(2) == "a4":
                b = ("obj", "self")
            if isinstance(b, int):
                return b + int(m.group(1) or "0", 16)
            return b if not m.group(1) else None
        m = re.match(r"^\$([0-9a-f]+)\(?pc, (d\d)\.[wl]\)$", x)
        if m and isinstance(s.reg.get(m.group(2)), int):
            return int(m.group(1), 16) + s.reg[m.group(2)]
        return None

    def write(self, s, x, n, v, pc, how="="):
        if re.match(r"^d\d$", x):
            o = s.reg.get(x)
            if n < 4 and isinstance(v, int) and isinstance(o, int):
                mask = (1 << 8 * n) - 1
                v = o & ~mask | v & mask
            s.reg[x] = v
            return
        if re.match(r"^a\d$", x):
            s.reg[x] = v
            return
        m = re.match(r"^(?:(-?)\$([0-9a-f]+))?\((a\d)\)$", x)
        if not m:
            return
        off = int(m.group(2), 16) if m.group(2) else 0
        off = -off if m.group(1) else off
        r = m.group(3)
        if r == "a4":
            if 0x1AC <= off < 0x1B0:
                return
            s.put(off, n, v)
            if off == 0x72 or (off == 0x78 and v == 0xFFFF):
                s.x["newact"] = True
            if s.x["memo"]:
                pat = f"('f', {off},"
                s.x["memo"] = {k: b for k, b in s.x["memo"].items() if pat not in k[0]}
            if off == 0 and n == 4:
                s.ev.append(("phase", v, pc))
            elif off in (0x72, 0xEF, 0x108, 0x50, 0x54, 0x58, 0x5C, 0x1DE, 0x1E0,
                         0x109, 0x1E2, 0x1B8, 0x1E4, 0xF6, 0x3A, 0x31, 0x1BA,
                         0x1BC, 0x1BE, 0x1C0, 0x138, 0x13A, 0x13C, 0xF5, 0x18, 0x20,
                         0xEE, 0x134, 0x120, 0x19C, 0x1A0):
                s.ev.append(("set", off, n, v if isinstance(v, int) else self.text(v), pc))
        elif isinstance(s.reg.get(r), tuple) and s.reg[r][0] == "child":
            s.child = dict(s.child or {})
            for i in range(n):
                s.child[off + i] = (v >> 8 * (n - 1 - i) & 255) if isinstance(v, int) else None
            for k, e in enumerate(s.ev):
                if e[0] == "spawn" and e[1] == s.reg[r][1]:
                    s.ev[k] = ("spawn", e[1], e[2], {**e[3], off: (n, v)}, e[4])
        elif isinstance(s.reg.get(r), tuple) and s.reg[r][0] == "obj" and s.reg[r][1] == "opp":
            s.ev.append(("opp", off, n, v if isinstance(v, int) else self.text(v), pc))

    # ------------------------------------------------------------- execução
    def frame(self, pc0, s0, node, limit=1500):
        """Percorre um quadro a partir de pc0; chama self.done em cada saída."""
        work = [(pc0, s0)]
        seen = set()
        n = 0
        while work:
            pc, s = work.pop()
            steps, vis = 0, {}
            while True:
                n += 1
                steps += 1
                if n > 60000 or steps > limit or (n & 255 == 0 and time.time() > self.dead):
                    self.over = True
                    return
                if pc in ENDS or (not self.lo <= pc < self.hi):
                    self.done(node, s, pc, "end" if pc in ENDS else "frame")
                    break
                if pc in self.stop and pc != pc0 and not s.stack:
                    self.done(node, s, pc, "move")
                    break
                i = self.p.ins(pc)
                if not i:
                    self.unknown[pc] = "?"
                    break
                self.pcs.add(pc)
                mn, op, sz = i
                if mn[0] == "b" and mn[:2] not in ("bt", "bc", "bs") or mn == "jmp":
                    vis[pc] = vis.get(pc, 0) + 1
                    if vis[pc] > 24:        # só sai do laço no quadro seguinte
                        self.cut.add(pc)
                        self.done(node, s, None, "frame")
                        break
                base, _, suf = mn.partition(".")
                nb = SZ.get(suf, 2)
                nxt = pc + sz
                if base in ("bra", "jmp"):
                    t = target(mn, op)
                    if t is None:
                        t = self.ptr(s, op)
                        if t == s.get(0, 4) or not isinstance(t, int):
                            ph = s.get(0, 4)
                            self.done(node, s, ph if isinstance(ph, int) else None, "goto")
                            break
                    pc = t
                    continue
                if base == "rts":
                    if s.stack:
                        pc = s.stack.pop()
                        continue
                    self.done(node, s, None, "frame")
                    break
                if base in NEG:
                    t = target(mn, op)
                    g, km = self.bits(s, s.flag)
                    r = self.decide(g, base) if (g and g[0] == "bit") or km in (0, 255) or \
                        base in ("bmi", "bpl") else None
                    mk = None
                    if r is None and s.flag and "call" not in repr(s.flag) and s.flag[0] != "grab":
                        mk = (repr(s.flag), min(base, NEG[base]))
                        if mk in s.x["memo"]:
                            r = (s.x["memo"][mk] == base)
                    if r is None:
                        c = (s.flag, base)
                        key = (pc, tuple(sorted((k, v) for k, v in s.mem.items()
                                                if 0xC2 <= k < 0xE0 or k == 0x72)),
                               tuple(sorted(s.x["bits"].items())),
                               len(s.stack), repr(s.stack[-1:]) if s.stack else "",
                               repr([c for c in s.cond if c[0] and (
                                   "'in'" in repr(c) or "'btn'" in repr(c) or
                                   c[0][0] in ("helper", "grab"))]),
                               repr([e for e in s.ev if e[0] not in ("call", "move")]))
                        if key in seen:
                            break
                        seen.add(key)
                        o = s.copy()
                        if mk:
                            o.x["memo"] = {**o.x["memo"], mk: base}
                            s.x["memo"] = {**s.x["memo"], mk: NEG[base]}
                        self.learn(o, c, base)
                        self.learn(s, c, NEG[base])
                        work.append((t, o))
                        pc = nxt
                    else:
                        pc = t if r else nxt
                    continue
                if base in ("dbra", "dbf"):
                    r = split(op)[0]
                    v = s.reg.get(r)
                    if isinstance(v, int) and v & 0xFFFF and steps < 1200:
                        s.reg[r] = (v - 1) & 0xFFFF
                        pc = target(mn, op)
                    else:
                        s.reg[r] = 0xFFFF
                        pc = nxt
                    continue
                if base in ("jsr", "bsr"):
                    t = target(mn, op)
                    if t is None:
                        t = self.ptr(s, op)
                    if isinstance(t, int) and self.lo <= t < self.hi and len(s.stack) < 6:
                        self.calls[t] = self.calls.get(t, 0) + 1
                        s.stack.append(nxt)
                        pc = t
                        continue
                    self.call(s, t, pc)
                    pc = nxt
                    continue
                self.step(s, base, nb, split(op), pc, mn, op)
                pc = nxt

    def learn(self, s, c, br):
        f, _ = c
        s.cond.append((f, br))
        if f and f[0] == "tst" and isinstance(f[1], tuple) and f[1][0] == "f" and br == "beq":
            s.put(f[1][1], f[1][2], 0)
        if f and f[0] == "grab" and br == "bne":
            s.ev.append(("grabbed", s.x.get("rec")))

    def bits(self, s, f):
        """Troca um campo por um valor quando os bits testados são conhecidos."""
        if f and f[0] in ("tst", "bit") and isinstance(f[1], tuple) and f[1][0] == "f" \
                and f[1][2] == 1 and f[1][1] in s.x["bits"]:
            km, kv = s.x["bits"][f[1][1]]
            m = 1 << (f[2] & 7) if f[0] == "bit" else 0x80
            if km == 0xFF or km & m:
                return (f[0], kv) + tuple(f[2:]), km
        return f, 0

    def decide(self, f, br):
        if f is None:
            return None
        if f[0] == "tst" and isinstance(f[1], int):
            v, n = f[1], f[2]
            return {"beq": v == 0, "bne": v != 0, "bmi": sx(v, n) < 0,
                    "bpl": sx(v, n) >= 0, "bgt": sx(v, n) > 0, "ble": sx(v, n) <= 0,
                    "bge": sx(v, n) >= 0, "blt": sx(v, n) < 0, "bcs": False,
                    "bcc": True, "bhi": v != 0, "bls": v == 0}.get(br)
        if f[0] == "cmp" and isinstance(f[1], int) and isinstance(f[2], int):
            a, b, n = f[1], f[2], f[3]
            sa, sb = sx(a, n), sx(b, n)
            return {"beq": a == b, "bne": a != b, "bcs": a < b, "bcc": a >= b,
                    "bhi": a > b, "bls": a <= b, "blt": sa < sb, "bge": sa >= sb,
                    "bgt": sa > sb, "ble": sa <= sb, "bmi": sa < sb, "bpl": sa >= sb}.get(br)
        if f[0] == "bit" and isinstance(f[1], int):
            return (br == "beq") == (not f[1] >> f[2] & 1)
        return None

    def step(self, s, base, n, a, pc, mn, op):
        if base in ("move", "movea", "moveq"):
            if base == "moveq":
                n = 4
                v = self.read(s, a[0], 1)
                v = sx(v, 1) & 0xFFFFFFFF
            elif base == "movea" and a[0] in ("$b6(a4)", "$b2(a4)"):
                v = ("obj", "opp")
            elif base == "movea" and a[0] == "$84(a4)":
                v = ("obj", "par")
            else:
                v = self.read(s, a[0], n)
                if base == "movea" and n == 2 and isinstance(v, int):
                    v = sx(v, 2) & 0xFFFFFFFF
            self.write(s, a[1], n, v, pc)
            if base != "movea":
                s.flag = ("tst", v, n)
            return
        if base == "clr":
            self.write(s, a[0], n, 0, pc)
            s.flag = ("tst", 0, n)
            return
        if base == "lea":
            s.reg[a[1]] = self.ptr(s, a[0])
            return
        if base == "tst":
            s.flag = ("tst", self.read(s, a[0], n), n)
            return
        if base in ("cmpi", "cmp", "cmpa"):
            s.flag = ("cmp", self.read(s, a[1], n), self.read(s, a[0], n), n)
            return
        if base in ("btst", "bset", "bclr", "bchg"):
            b = self.read(s, a[0], 1)
            v = self.read(s, a[1], n)
            s.flag = ("bit", v, b) if isinstance(b, int) else None
            if base != "btst" and s.flag and isinstance(v, tuple):
                k = (repr(s.flag), "beq")
                g, km = self.bits(s, s.flag)
                if km:
                    s.flag = ("tst", g[1] >> b & 1, 1)
                elif k in s.x["memo"]:
                    s.flag = ("tst", int(s.x["memo"][k] == "bne"), 1)
                else:
                    s.flag = ("bit", v, b, "pre")
                self.know(s, v, 1 << b, base)
            if base != "btst" and isinstance(b, int):
                m = 1 << (b & (31 if n == 4 else 7))
                if isinstance(v, int):
                    v = {"bset": v | m, "bclr": v & ~m, "bchg": v ^ m}[base]
                    self.write(s, a[1], n, v, pc)
                self.flagev(s, base, a[1], m, pc)
            return
        if base in ("andi", "ori", "and", "or", "eori", "eor"):
            x, v = self.read(s, a[0], n), self.read(s, a[1], n)
            if base == "and" and isinstance(v, int) and isinstance(x, tuple):
                x, v = v, x
            if isinstance(x, int) and isinstance(v, int):
                r = {"a": v & x, "o": v | x, "e": v ^ x}[base[0]]
            elif isinstance(x, int) and base[0] == "a":
                r = ("btn", v[1], v[2] & x) if isinstance(v, tuple) and v[0] == "btn" \
                    else ("and", v, x) if v is not None else None
            else:
                r = None
            if re.match(r"^d\d$", a[1]) or isinstance(r, int):
                self.write(s, a[1], n, r, pc)
            if base in ("andi", "ori") and isinstance(x, int) and isinstance(v, tuple) \
                    and a[1].endswith("(a4)") and n == 1:
                self.know(s, v, ~x & 255 if base == "andi" else x,
                          "bclr" if base == "andi" else "bset")
            if base in ("andi", "ori", "eori") and isinstance(x, int):
                self.flagev(s, base, a[1], x, pc)
            s.flag = ("tst", r, n)
            return
        if base in ("add", "addq", "addi", "adda", "sub", "subq", "subi", "suba"):
            x, v = self.read(s, a[0], n), self.read(s, a[1], n)
            r = None
            if a[1].endswith("(a4)") and a[1] not in ("$72(a4)",):
                # contador/posição: vira desconhecido (evita desenrolar laços)
                m = re.match(r"^\$([0-9a-f]+)\(a4\)$", a[1])
                off = int(m.group(1), 16) if m else 0
                if off in (0x18, 0x20):
                    s.ev.append(("move", off, base[:3], n, x if isinstance(x, int)
                                 else self.text(x), pc))
                elif off == 0x13C or off == 0x13A or off == 0x138:
                    s.ev.append(("life", off, base[:3], x if isinstance(x, int)
                                 else self.text(x), pc))
                s.put(off, n, None)
                s.flag = ("tst", ("f", off, n), n)
                return
            if isinstance(x, int) and isinstance(v, int):
                if base[-1] == "a" and n == 2:
                    x = sx(x, 2)
                k = 4 if base[-1] == "a" else n
                r = (v + x if base[0] == "a" else v - x) & ((1 << 8 * k) - 1)
                n = k
            if not a[1].endswith(")"):
                self.write(s, a[1], n, r, pc)
            if base[-1] != "a" or base in ("adda", "suba") and False:
                s.flag = ("tst", r, n)
            return
        if base == "neg":
            v = self.read(s, a[0], n)
            v = -v & ((1 << 8 * n) - 1) if isinstance(v, int) else None
            self.write(s, a[0], n, v, pc)
            s.flag = ("tst", v, n)
            return
        if base in ("lsl", "lsr", "asl", "asr", "mulu", "divu", "ext", "swap",
                    "muls", "rol", "ror", "divs", "not"):
            r = a[-1]
            v = s.reg.get(r)
            x = self.read(s, a[0], 2) if len(a) > 1 else None
            q = None
            if isinstance(v, int):
                m = (1 << 8 * n) - 1
                if base in ("lsl", "asl") and isinstance(x, int):
                    q = (v & m) << x & m
                elif base == "lsr" and isinstance(x, int):
                    q = (v & m) >> x
                elif base == "asr" and isinstance(x, int):
                    q = sx(v & m, n) >> x & m
                elif base == "mulu" and isinstance(x, int):
                    q, n = (v & 0xFFFF) * x, 4
                elif base == "swap":
                    q, n = (v >> 16 | v << 16) & 0xFFFFFFFF, 4
                elif base == "ext":
                    q = sx(v & (0xFF if n == 2 else 0xFFFF), n // 2) & m
                elif base == "not":
                    q = ~v & m
            if re.match(r"^d\d$", r):
                self.write(s, r, n, q, pc)
            s.flag = ("tst", q, n)
            return
        if base == "movem":
            if op.endswith("-(a7)"):
                s.stack.append(("regs", dict(s.reg)))
            elif op.startswith("(a7)+") and s.stack and isinstance(s.stack[-1], tuple):
                s.reg = s.stack.pop()[1]
            return
        if base in ("nop", "abcd", "sbcd"):
            return
        if base == "exg":
            x, y = a
            s.reg[x], s.reg[y] = s.reg.get(y), s.reg.get(x)
            return
        self.unknown[pc] = f"{mn} {op}"

    def know(self, s, v, mask, how):
        """Bits que passam a ter valor conhecido até o fim do quadro."""
        if how not in ("bclr", "bset") or v[0] != "f":
            return
        if 0xC2 <= v[1] < 0xE0:     # vale também nos próximos quadros
            km, kv = s.x["bits"].get(v[1], (0, 0))
            kv = kv | mask if how == "bset" else kv & ~mask
            s.x["bits"] = {**s.x["bits"], v[1]: (km | mask, kv)}
            return
        r = "bne" if how == "bset" else "beq"
        m = dict(s.x["memo"])
        for b in range(8):
            if mask >> b & 1:
                m[repr(("bit", v, b)), "beq"] = r
        if mask & 0x80:
            m[repr(("tst", v, 1)), "bmi"] = "bmi" if how == "bset" else "bpl"
        s.x["memo"] = m

    def flagev(self, s, how, dst, m, pc):
        g = re.match(r"^\$(e[0-6])\(a4\)$", dst)
        if g:
            if how in ("andi", "bclr"):
                bits = ~m & 0xFF if how == "andi" else m
                s.ev.append(("flag", g.group(1), "-", bits, pc))
            else:
                s.ev.append(("flag", g.group(1), "+", m, pc))

    def call(self, s, t, pc):
        """Rotina do motor: registra o evento e o efeito que importa."""
        self.calls[t] = self.calls.get(t, 0) + 1
        s.flag = ("tst", ("call", t or 0), 2)
        d0 = s.reg.get("d0")
        if t == 0x5BA6 and s.x.get("newact"):
            # ação nova: o motor zera $7C/$7D e carrega o 1º quadro
            s.x["newact"] = False
            s.x["memo"] = {k: b for k, b in s.x["memo"].items()
                           if "('f', 124" not in k[0] and "('f', 125" not in k[0]}
            s.put(0x7C, 1, 0)
            s.put(0x7D, 1, 0)
            s.put(0x80, 2, 1)
        if t == 0x7A98:
            s.ev.append(("sound", d0 if isinstance(d0, int) else None, pc))
            return
        if t in (0x24944, 0x3434):
            k = len([e for e in s.ev if e[0] == "spawn"]) + pc * 100
            r = {x: s.reg.get(x) for x in ("a0", "d0", "d1", "d2", "d3", "d5", "d6")}
            s.ev.append(("spawn", k, r, {}, pc))
            s.child = {}
            s.reg["a1"] = ("child", k)
            for x in ("d0", "d7"):
                s.reg[x] = None
            if t == 0x3434:
                s.reg["a0"] = None
            return
        if t == 0x1EB20:
            a = s.reg.get("a0")
            s.x["rec"] = a if isinstance(a, int) else None
            s.ev.append(("grabtest", s.x["rec"], pc))
            return
        if t == 0x3F8A:
            s.flag = ("grab",)
            return
        if t == 0x176AE:
            s.btn0 = {}
        if t == 0x24D80:
            # variante: 'sdm' escolhida em run()
            s.ev.append(("super", s.x.get("sdm"), pc))
            v = s.x.get("sdm")
            if v is not None:
                s.reg["d0"] = v
                s.flag = ("tst", v, 2)
                e4 = s.get(0xE4, 1)
                e4 = e4 if isinstance(e4, int) else 0
                s.put(0xE4, 1, e4 & 0xFE | (v == 3))
            return
        if t == 0x25122:
            s.ev.append(("life", 0x13C, "add", d0 if isinstance(d0, int) else None, pc))
        elif t == 0x25144:
            s.ev.append(("life", 0x138, "sub", d0 if isinstance(d0, int) else None, pc))
        elif t is not None and 0x1EB56 <= t < 0x1EEBE:
            s.flag = ("helper", t)
        elif t not in (0x5BA6, 0x16F98, 0x1718E, 0x39F0, 0x3A08):
            s.ev.append(("call", t, pc))
        # efeitos nos registradores: D0-D1/A0-A1 são perdidos
        if t in (0x24B02, 0x25372, 0x253E6, 0x24B22, 0x24B38):
            s.x["thr"] = True       # $D1 passa a ser escrito pela vítima
        for x in ("d0", "d1", "a0", "a1"):
            s.reg[x] = ("call", t) if x == "d0" and t else None
        if t == 0x155F4:
            pass

    # ------------------------------------------------------------- grafo
    def done(self, node, s, pc, kind):
        ph = s.get(0, 4)
        nxt = ph if isinstance(ph, int) else None
        if kind in ("end", "move") or (kind == "goto" and pc is None):
            nxt = pc
        for e in s.ev:
            if e[0] == "grabbed" and e[1]:
                h = self.p.l(0x1E834 + 4 * self.p.b(e[1]))
                s.x["thr"] = True
                if h not in ENDS:
                    nxt, kind = h, "goto"
                    s.put(0, 4, h)
        self.out.append((nxt, kind, s))

    def run(self, entry, setup=None, maxnodes=260):
        """Grafo de fases a partir do handler. Devolve lista de transições."""
        s = State()
        for (off, n), v in (setup or {}).get("mem", {}).items():
            s.put(off, n, v)
        s.btn0 = dict((setup or {}).get("btn", {}))
        s.x["sdm"] = (setup or {}).get("sdm")
        s.x["thr"] = bool((setup or {}).get("throw"))
        if not s.get(0xD1, 1) and not (setup or {}).get("free"):      # bits de continuação começam desligados
            s.x["bits"] = {0xD1: (0x7F, 0)}
        ids, queue, res = {}, [], []
        self.dead = time.time() + 1.5

        def key(pc, s):
            keep = tuple(sorted((k, v) for k, v in s.mem.items()
                                if 0xC2 <= k < 0xE0 or k in (0x72, 0x73, 0xEF)))
            return pc, keep, tuple(sorted(s.x["bits"].items()))

        ids[key(entry, s)] = 0
        queue.append((0, entry, s))
        while queue and len(ids) < maxnodes and time.time() < self.dead:
            nid, pc, s = queue.pop(0)
            s = s.copy()
            s.ev, s.cond, s.stack, s.reg, s.flag, s.child = [], [], [], {}, None, None
            s.x["newact"], s.x["memo"] = False, {}
            s.put(0x7C, 2, None)
            s.put(0x80, 2, None)
            if s.x.get("thr") and not self.own:
                v = s.get(0xD1, 1)
                km, kv = (255, v) if v is not None and isinstance(v, int) else \
                    s.x["bits"].get(0xD1, (0, 0))
                s.put(0xD1, 1, None)
                s.x["bits"] = {**s.x["bits"], 0xD1: (km & 0x7F, kv & 0x7F)}
            if nid:
                s.btn0 = {}
            self.out = []
            self.frame(pc, s, nid)
            for nxt, kind, o in self.out:
                if kind == "end" or nxt is None or not self.lo <= nxt < self.hi or \
                        kind == "move":
                    res.append(dict(src=nid, pc=pc, dst=None, to=nxt, kind=kind,
                                    ev=o.ev, cond=o.cond, st=o))
                    continue
                k = key(nxt, o)
                if k not in ids:
                    if len(ids) >= maxnodes:
                        self.over = True
                        continue
                    ids[k] = len(ids)
                    queue.append((ids[k], nxt, o))
                res.append(dict(src=nid, pc=pc, dst=ids[k], to=nxt, kind=kind,
                                ev=o.ev, cond=o.cond, st=o))
        return res

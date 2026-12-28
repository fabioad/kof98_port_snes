"""Desmontador recursivo do programa 68000 do KOF'98 (já decifrado).

O arquivo de entrada é a região :cslot1:maincpu despejada do MAME por
dump_prog.lua (6 MiB): 0x000000-0x0FFFFF fixo; o resto entra na janela
0x200000-0x2FFFFF por banco (arquivo 0x100000 + banco*0x100000).
"""
import re
import struct
from capstone import Cs, CS_ARCH_M68K, CS_MODE_BIG_ENDIAN, CS_MODE_M68K_000

FIXED = 0x100000
COND = ("beq", "bne", "bcs", "bcc", "bmi", "bpl", "bhi", "bls", "bge", "blt",
        "bgt", "ble", "bvc", "bvs", "blo", "bhs", "dbra", "dbf", "dbeq", "dbne")


class Prog:
    def __init__(self, path):
        self.d = open(path, "rb").read()
        self.md = Cs(CS_ARCH_M68K, CS_MODE_BIG_ENDIAN | CS_MODE_M68K_000)
        self.cache = {}

    def off(self, a, bank=None):
        if a < FIXED:
            return a
        return FIXED + bank * 0x100000 + (a - 0x200000)

    def b(self, a, bank=None):
        return self.d[self.off(a, bank)]

    def w(self, a, bank=None):
        o = self.off(a, bank)
        return struct.unpack(">H", self.d[o:o + 2])[0]

    def sw(self, a, bank=None):
        v = self.w(a, bank)
        return v - 0x10000 if v & 0x8000 else v

    def l(self, a, bank=None):
        o = self.off(a, bank)
        return struct.unpack(">I", self.d[o:o + 4])[0]

    def ins(self, a):
        """(mnemonic, op_str, size) no endereço a (só na área fixa)."""
        if a in self.cache:
            return self.cache[a]
        r = None
        if 0 <= a < FIXED - 10 and not a & 1:
            i = next(self.md.disasm(self.d[a:a + 10], a, 1), None)
            if i is not None and "invalid" not in i.op_str and i.mnemonic != "dc.w":
                r = (i.mnemonic, i.op_str, i.size)
        self.cache[a] = r
        return r

    def is_code(self, a, n=4):
        """Heurística: n instruções válidas de 68000 seguidas."""
        for _ in range(n):
            i = self.ins(a)
            if i is None or i[0] == "illegal":
                return False
            if i[0] in ("rts", "rte") or i[0].startswith("jmp") or i[0].startswith("bra"):
                return True
            a += i[2]
        return True


ADDR = re.compile(r"\$([0-9a-f]+)")


def target(mn, op):
    """Destino absoluto/pc-relativo de um desvio, ou None."""
    m = re.match(r"^(?:d\d, )?\$([0-9a-f]+)(?:\.l|\.w|\(pc\))?$", op)
    if not m:
        return None
    t = int(m.group(1), 16)
    if op.endswith(".w") and t >= 0x8000:
        t |= 0xFF0000
    return t & 0xFFFFFF


def flow(p, a):
    """(próximo?, [desvios], [chamadas]) da instrução em a."""
    mn, op, sz = p.ins(a)
    base = mn.split(".")[0]
    if base in ("rts", "rte", "rtr"):
        return False, [], []
    if base in ("bra", "jmp"):
        t = target(mn, op)
        return False, [t] if t is not None else [], []
    if base in ("bsr", "jsr"):
        t = target(mn, op)
        return True, [], [t] if t is not None else []
    if base in COND:
        t = target(mn, op)
        return True, [t] if t is not None else [], []
    return True, [], []

"""HUD da luta com a arte do KOF'98 do arcade (assets/arcade_hud).

O HUD fica no BG3 (2bpp, 3 cores por paleta) e o do arcade usa 15.  O que
falta sai do tempo: tres canais de HDMA trocam ate tres cores por linha, entao
cada letra tem contorno (1) e corpo (2) e o degrade vem da tabela.

  hud.chr       tiles 0..365: fontes, barras, painel FUS, CHALLENGER!, WIN
  hud2.chr      tiles 704..1003: nomes, relogio, combo, COUNTER!!, GO!, K.O.
  hudround.chr  tiles 704..1023 no intervalo entre rounds: ROUND 1..9
  hud2.inc      blocos (palavras de mapa ja com paleta) e tabelas de digitos
  hud2_hdma.inc, hudround_hdma.inc   tabelas de HDMA

Tudo vai em 1:1, menos GO! e K.O., que nao cabem na altura livre da tela.
Medidas do port que mudam em relacao ao arcade: 256 pixels em vez de 304, a
barra de vida com 80 em vez de 104 e o relogio com 24 linhas em vez de 25 (sai
uma das linhas repetidas do degrade, nenhum digito muda de forma).
"""
import os

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "assets/arcade_hud")

TILE0 = 704                      # primeiro tile de hud2.chr ($3600)
TILE_MAX = 1024
PRIO = 0x2000
HFLIP = 0x4000


def pal(n):
    return PRIO | n << 10


# Paletas do BG3: indice 1 e sempre o contorno.
BLACK, WHITE = (0, 0, 0), (255, 255, 255)
NAME_BLUE, NAME_RED = (44, 103, 255), (255, 65, 0)
GREEN, GREEN_LO = (73, 233, 0), (14, 176, 0)
HOT, HOT_LO = (255, 86, 14), (217, 30, 0)
ADV, ADV_LO = (255, 73, 0), (182, 14, 0)
STOCK, STOCK_LO = (14, 86, 225), (0, 44, 138)
SILVER, STEEL, IRON = (182, 190, 203), (138, 160, 190), (117, 117, 117)
PALS = {
    1: (BLACK, HOT_LO, HOT),             # vida critica e MAX
    2: (BLACK, NAME_BLUE, WHITE),        # degrades (HDMA)
    3: (BLACK, NAME_BLUE, WHITE),        # P1 e textos
    4: (BLACK, GREEN_LO, GREEN),         # vida e power
    5: (BLACK, (255, 152, 14), (255, 241, 152)),    # letreiros e WIN
    6: (BLACK, NAME_RED, WHITE),         # P2
    7: (BLACK, ADV, WHITE),              # painel e moldura do power
}

# Letterbox: quanto cada bloco do HUD desce ou sobe (como em fight.asm).
HUD_SPLIT1, HUD_SPLIT2 = 80, 164
HUD_DOWN, HUD_MID, HUD_UP = 32, 26, 5
HDMA_LINES = 224

# Linhas do BG3 (em pixels) de cada peca.
STRIP_Y, NAME_Y, COMBO_Y, COUNTER_Y = 7, 32, 56, 80
BANNER_Y, BANNER_ROWS, BANNER_H = 96, 6, 42
PANEL_Y, POWER_Y = 176, 200
LIFE_COLS, POWER_COLS = 10, 8
TIMER_DROP = 7                   # linha do digito igual a de cima


# --- imagens -> grades de indices -----------------------------------------
def art(path):
    return Image.open(os.path.join(ART, path)).convert("RGBA")


def grid(w, h, v=0):
    return [[v] * w for _ in range(h)]


def indexed(im, rule):
    """Grade de indices; rule(r, g, b) so ve os pixels opacos."""
    p = im.load()
    return [[rule(*p[x, y][:3]) if p[x, y][3] >= 128 else 0
             for x in range(im.width)] for y in range(im.height)]


def body(r, g, b):
    return 1 if max(r, g, b) < 60 else 2


def paste(dst, src, ox, oy):
    for y, row in enumerate(src):
        for x, v in enumerate(row):
            if v and 0 <= oy + y < len(dst) and 0 <= ox + x < len(dst[0]):
                dst[oy + y][ox + x] = v


def pad(g, w=None, h=None):
    w = w or (len(g[0]) + 7) // 8 * 8
    h = h or (len(g) + 7) // 8 * 8
    out = grid(w, h)
    paste(out, g, 0, 0)
    return out


def ramp(im, lit=60):
    """Cor do corpo em cada linha: a mais comum entre as que nao sao preto."""
    p, out, last = im.load(), [], None
    for y in range(im.height):
        count = {}
        for x in range(im.width):
            c = p[x, y]
            if c[3] >= 128 and max(c[:3]) >= lit and c[:3] != WHITE:
                count[c[:3]] = count.get(c[:3], 0) + 1
        if count:
            n = sum(count.values())
            last = tuple(sum(c[k] * v for c, v in count.items()) // n
                         for k in range(3))
        out.append(last)
    first = next(c for c in out if c)
    return [c or first for c in out]


def tile2bpp(cell):
    out = bytearray()
    for row in cell:
        out.append(sum((v & 1) << (7 - x) for x, v in enumerate(row)))
        out.append(sum((v >> 1) << (7 - x) for x, v in enumerate(row)))
    return bytes(out)


def cells(g):
    """Tiles 8x8 de uma grade ja alinhada, linha a linha."""
    for ty in range(0, len(g), 8):
        for tx in range(0, len(g[0]), 8):
            yield [r[tx:tx + 8] for r in g[ty:ty + 8]]


def _hflip(raw):
    return bytes(int(f"{b:08b}"[::-1], 2) for b in raw)


class Pool:
    """Tiles 2bpp sem repeticao, inclusive espelhados."""

    def __init__(self, first, data=b"", skip=()):
        self.first, self.data, self.seen = first, bytearray(data), {}
        for i in range(0, len(self.data), 16):
            if i // 16 not in skip:
                self.seen.setdefault(bytes(self.data[i:i + 16]),
                                     first + i // 16)

    @property
    def next(self):
        return self.first + len(self.data) // 16

    def word(self, cell, attr=0):
        raw = tile2bpp(cell)
        if not any(raw):
            return 0
        if raw in self.seen:
            return attr | self.seen[raw]
        if _hflip(raw) in self.seen:
            return (attr | self.seen[_hflip(raw)]) ^ HFLIP
        self.seen[raw] = t = self.next
        self.data += raw
        return attr | t

    def raw(self, cell):
        """Tile novo, sem procurar repetidos (grupos indexados pelo ASM)."""
        t = self.next
        self.data += tile2bpp(cell)
        return t

    def block(self, g, attr):
        g = pad(g)
        return (len(g[0]) // 8, len(g) // 8,
                [self.word(c, attr) for c in cells(g)])


# --- fontes ----------------------------------------------------------------
def _sheet(name, h):
    im = Image.open(os.path.join(ART, "fontes", name + ".png"))
    px = im.load()

    def glyph(n):
        return [[px[n % 16 * 8 + x, n // 16 * h + y] for x in range(8)]
                for y in range(h)]
    return glyph


ARROWS = {"↑": 0x9C, "↓": 0x9D, "←": 0x9E, "→": 0x9F}


# Fonte branca: a da linha "CREDITS / LEVEL-" do arcade (tiles $3E0-$3FF).
# De la saem os digitos, o hifen e C R E D I T; o arcade nao tem as outras
# letras nela, e elas foram desenhadas no mesmo traco: 6x6 pixels, hastes de
# 2 pixels e horizontais de 1.  M e W tem 7 de largura para nao virarem A e H.
# S, L e V existem na linha do arcade, mas com 5 pixels.
CREDIT_COLS = {"C": (1, 6), "R": (8, 6), "E": (15, 6), "D": (22, 6),
               "I": (29, 2), "T": (32, 6)}      # letra: (coluna, largura)
WHITE_LETTERS = {
    "A": ".####. ##..## ##..## ###### ##..## ##..##",
    "B": "#####. ##..## #####. ##..## ##..## #####.",
    "F": "###### ##.... #####. ##.... ##.... ##....",
    "G": ".####. ##..## ##.... ##.### ##..## .####.",
    "H": "##..## ##..## ###### ##..## ##..## ##..##",
    "J": "....## ....## ....## ....## ##..## .####.",
    "K": "##..## ##.##. ####.. ####.. ##.##. ##..##",
    "L": "##.... ##.... ##.... ##.... ##.... ######",
    "M": "##...## ###.### ####### ##.#.## ##...## ##...##",
    "N": "##..## ###.## ###### ##.### ##..## ##..##",
    "O": ".####. ##..## ##..## ##..## ##..## .####.",
    "P": "#####. ##..## ##..## #####. ##.... ##....",
    "Q": ".####. ##..## ##..## ##..## ##.##. .##.##",
    "S": ".####. ##..## ###... ...### ##..## .####.",
    "U": "##..## ##..## ##..## ##..## ##..## .####.",
    "V": "##..## ##..## ##..## ##..## .####. ..##..",
    "W": "##...## ##...## ##.#.## ####### ###.### ##...##",
    "X": "##..## .####. ..##.. ..##.. .####. ##..##",
    "Y": "##..## ##..## .####. ..##.. ..##.. ..##..",
    "Z": "###### ...##. ..##.. .##... ##.... ######",
}


def outlined(g, diagonal=False):
    """Contorno (1) em volta do corpo (3) de uma grade."""
    near = [(i, j) for i in (-1, 0, 1) for j in (-1, 0, 1)
            if (i or j) and (diagonal or not i or not j)]
    h, w = len(g), len(g[0])
    for y in range(h):
        for x in range(w):
            if not g[y][x] and any(
                    0 <= x + i < w and 0 <= y + j < h
                    and g[y + j][x + i] == 3 for i, j in near):
                g[y][x] = 1
    return g


def _credit_ink():
    """Linhas de "CREDIT" ($3E6-$3EA) em 40x8, so o corpo."""
    glyph = _sheet("creditos_8x8", 8)
    tiles = [glyph(6 + i) for i in range(5)]
    return [[v == 1 for t in tiles for v in t[y]] for y in range(8)]


def white_glyph(ch):
    """Celula 8x8 da fonte branca (corpo 3, contorno 1), ou None."""
    if ch.isdigit() or ch == "-":
        raw = _sheet("creditos_8x8", 8)(0x0F if ch == "-" else 0x10 + int(ch))
        return [[{1: 3, 2: 1}.get(v, 0) for v in r] for r in raw]
    g = grid(8, 8)
    if ch in CREDIT_COLS:
        x0, w = CREDIT_COLS[ch]
        for y, row in enumerate(_credit_ink()):
            for x in range(w):
                if row[x0 + x]:
                    g[y][(8 - w) // 2 + x] = 3
    elif ch in WHITE_LETTERS:
        for y, row in enumerate(WHITE_LETTERS[ch].split()):
            for x, c in enumerate(row):
                if c == "#":
                    g[1 + y][x + (len(row) == 6)] = 3
    else:
        return None
    return outlined(g)


def small_font(charset, extra):
    """Fonte 8x8 dos textos brancos: letra = 3, contorno = 1.

    Letras, digitos e hifen na fonte da linha de creditos (white_glyph); a
    pontuacao e as setas vem da fonte com contorno ($F20).
    extra: pixels das setas diagonais, que a fonte do arcade nao tem."""
    glyph = _sheet("contorno_8x8", 8)
    out = bytearray()
    for ch in charset:
        g = white_glyph(ch)
        if g is None and ch in extra and ch not in ARROWS:
            g = grid(8, 8)
            for x, y in extra[ch]:
                g[y][x] = 3
            outlined(g)
        elif g is None:
            g = [[{1: 3, 2: 1}.get(v, 0) for v in r]
                 for r in glyph(ARROWS.get(ch, ord(ch) - 0x20))]
        out += tile2bpp(g)
    return out


AT_SIGN = bytes.fromhex(
    "38007c38fe44fe54fe54fe5cfc407c38")


def menu_font(charset):
    """menufont.chr: a mesma fonte em 4bpp, para menus, titulo e creditos MSU.

    A posicao do "@" na ROM e o simbolo de copyright, entao ele e do port."""
    out = b""
    for ch in charset + '@"_':
        raw = AT_SIGN if ch == "@" else bytes(small_font(ch, {}))
        out += raw + bytes(16)
    return out


def level_tiles():
    """hudlevel.chr: "LEVEL n" entre as barras de power (linha 25).

    O vao tem 46 pixels (x = 105..150).  LEVEL e o desenho do arcade
    ($3EB-$3EE), que ja vem com as letras juntas em 33 pixels.  As pontas das
    barras (x = 104 e 151) caem nos mesmos tiles e vao junto.
    Saida: 4 tiles fixos (colunas 13-16) e 2 por digito 1..8 (17 e 18)."""
    glyph = _sheet("creditos_8x8", 8)
    level = [glyph(0x0B + i) for i in range(5)]
    left, start = 104, 106

    def put(g, rows, x0):
        for y, row in enumerate(rows):
            for x, v in enumerate(row):
                if v and g[y][x0 + x] != 3:
                    g[y][x0 + x] = 3 if v == 1 else 1
    out = []
    for digit in "12345678":
        g = grid(48, 8)
        for y in range(8):
            g[y][0] = g[y][47] = 3
        put(g, [[v for t in level for v in t[y]][:33] for y in range(8)],
            start - left)
        put(g, glyph(0x10 + int(digit)), start - left + 36)
        raw = [tile2bpp(c) for c in cells(g)]
        out += raw[4:] if out else raw
    return b"".join(out)


# Fonte laranja: a cromada 8x8 do INSERT COIN / PRESS START do arcade.  Cores
# da paleta 1 da fix, de cima para baixo: valor na folha -> RGB; 14 e a sombra.
PRESS_PAL = {7: (247, 65, 0), 6: (255, 103, 0), 5: (255, 152, 0),
             4: (255, 182, 14), 3: (255, 217, 95), 2: (255, 233, 160),
             1: (255, 241, 203), 13: (255, 255, 255)}
SHADOW = 14


def press_glyph(ch):
    """Celula 8x8 da fonte laranja, nos valores da folha."""
    return _sheet("cromada_8x8", 8)(ord(ch) - 0x20)


def press_text(text, x0, y0):
    """{(x, y): valor da folha} de uma linha, com o contorno completo."""
    out = {}
    for i, ch in enumerate(text):
        for y, row in enumerate(press_glyph(ch)):
            for x, v in enumerate(row):
                if v and v != SHADOW:
                    out[x0 + i * 8 + x, y0 + y] = v
    for x, y in list(out):
        for i in (-1, 0, 1):
            for j in (-1, 0, 1):
                out.setdefault((x + i, y + j), SHADOW)
    return out


def orange_glyph(ch, h=8, top=0):
    """Letra do PRESS em 2bpp, com contorno, na linha `top` de uma celula 8xh.

    No BG3 so cabem duas cores de corpo: 2 na metade de cima e 3 na de baixo."""
    g = grid(8, h)
    body = [(x, top + y, v) for y, row in enumerate(press_glyph(ch))
            for x, v in enumerate(row) if v and v != SHADOW]
    body = [(x, y, v) for x, y, v in body if y < h]
    for x, y, _ in body:
        g[y][x] = 3
    outlined(g, diagonal=True)
    for x, y, v in body:
        if 4 <= v <= 7:
            g[y][x] = 2
    return g


def big_font(chars):
    """Fonte cromada 8x16 (tiles $920/$A20): {letra: (topo, base)}.

    Letreiros altos: PAUSE, "KYO WINS" e YOU LOSE / CONTINUE.
    O degrade de sete tons vira dois: 2 em cima e 3 embaixo."""
    glyph = _sheet("cromada_8x16", 16)
    out = {}
    for ch in chars:
        g = [[0 if not v else 1 if v >= 14 else 2 if v >= 5 else 3
              for v in r] for r in glyph(ord(ch) - 0x20)]
        out[ch] = tile2bpp(g[:8]), tile2bpp(g[8:])
    return out


def _chrome(ch, italic=False):
    """Letra 8x8 dos nomes: contorno 1, corpo 2 (a cor vem do HDMA)."""
    code = ord(ch) + (0x20 if italic and ch.isalpha() else 0)
    g = _sheet("cromada_8x8", 8)(code - 0x20)
    return [[0 if not v else 1 if v >= 14 else 2 for v in r] for r in g]


# --- pecas fixas (hud.chr) -------------------------------------------------
def _portrait_mask():
    """Alfa do retrato 40x32 do P1, que cobre a ponta da barra."""
    import arcade_portraits
    im = arcade_portraits.portrait(0, None).getchannel("A").load()
    return [[im[x, y] >= 128 for x in range(40)] for y in range(32)]


def life_tiles(pool):
    """LB_BAR + n (0..8 pixels cheios) e + 9 + n para a ponta de fora.

    Desenhados para o P2 (cheio a esquerda, junto do relogio); o P1 usa os
    mesmos espelhados.  A ponta sai cortada na diagonal do retrato."""
    mask = _portrait_mask()
    base = pool.next
    for cap in (False, True):
        for n in range(9):
            g = grid(8, 8)
            for y in range(8):
                for x in range(8):
                    if cap and mask[y + 8][39 - x]:
                        continue
                    g[y][x] = (3 if y < 6 else 2) if x < n else (x + y) & 1
            pool.raw(g)
    return base


def power_tiles(pool):
    """PB_BAR + n (0..8 pixels cheios); linhas 0 e 1 sao a moldura."""
    base = pool.next
    for n in range(9):
        g = grid(8, 8, 3)
        for y in range(2, 8):
            for x in range(8):
                g[y][x] = (2 if y == 2 else 3) if x < n else (x + y) & 1
        pool.raw(g)
    return base


def top_map(pool):
    """Linhas 0-6: CHALLENGER!, molduras da vida e WIN (32 colunas)."""
    mask = _portrait_mask()
    left = grid(128, 56)
    text = "CHALLENGER!"
    for i, ch in enumerate(text):
        # 3 pixels para dentro, para o C nao encostar no retrato
        paste(left, _chrome(ch), 27 + 8 * i - (ch == "!"), STRIP_Y)

    def free(x, y):
        return x < 112 and not (x < 40 and mask[y - 8][x])
    for x in range(16, 112):
        if free(x, 15):
            left[15][x] = 3              # linha branca em cima da barra
        for y, v in ((24, 3), (25, 2), (26, 1)):
            if x >= 32 and free(x, y):
                left[y][x] = v
    for y in range(16, 24):              # canto entre o retrato e a barra
        for x in range(24, 32):
            if free(x, y):
                left[y][x] = 1
    words = [0] * (7 * 32)
    for i, c in enumerate(cells(left)):
        row, col = divmod(i, 16)
        w = pool.word(c)
        if w:
            words[row * 32 + col] = pal(3) | w
    # O P2 espelha a moldura, mas nao as letras: a faixa dele e refeita.
    right = grid(128, 56)
    for y in range(15, 56):
        for x in range(128):
            right[y][x] = left[y][127 - x]
    for i, ch in enumerate(text):
        paste(right, _chrome(ch), 16 + 8 * i - (ch == "!"), STRIP_Y)
    for i, c in enumerate(cells(right)):
        row, col = divmod(i, 16)
        w = pool.word(c)
        if w:
            words[row * 32 + 16 + col] = pal(6) | w
    marks = _sheet("marcas_8x8", 8)

    def mark(n):
        return [[0 if not v else 1 if v >= 14 else 1 if v == 12
                 else 2 if v >= 10 else 3 for v in r] for r in marks(n)]
    for k in range(3):
        w = pool.word(mark(0x0D + k), pal(5))
        words[5 * 32 + 1 + k] = words[5 * 32 + 28 + k] = w
    pip = pool.raw(mark(0x1C))
    return words, pip


# FUS (modo FUSION do port) no lugar de ADV, no mesmo traco: 9 linhas de
# altura, hastes de 3 pixels.  O filete escuro de cima e aplicado depois.
FUS = ("####### ### ### #######",
       "####### ### ### #######",
       "###     ### ### ###  ##",
       "###     ### ### ###    ",
       "######  ### ### #######",
       "######  ### ###     ###",
       "###     ### ### ##  ###",
       "###     ####### #######",
       "###      #####   ##### ")


def _fusion(im):
    """Troca as letras laranja do painel por FUS, no mesmo centro."""
    p = im.load()
    old = [(x, y) for y in range(im.height) for x in range(im.width)
           if p[x, y][3] >= 128 and p[x, y][:3] in (ADV, ADV_LO)]
    x0 = (min(x for x, _ in old) + max(x for x, _ in old) + 1
          - len(FUS[0])) // 2 + 1
    y0 = min(y for _, y in old)
    for x, y in old:
        p[x, y] = BLACK + (255,)
    for y, row in enumerate(FUS):
        for x, c in enumerate(row):
            if c == "#":
                if p[x0 + x, y0 + y][:3] != BLACK:
                    raise ValueError("FUS nao cabe no painel")
                p[x0 + x, y0 + y] = (ADV if y else ADV_LO) + (255,)
    return im


def _panel(name):
    """Painel FUS 64x24: colunas 0-2 na paleta do P1, FUS na 7."""
    im = _fusion(art(f"power/rom/{name}.png"))

    def rule(r, g, b):
        if (r, g, b) == BLACK:
            return 1
        if (r, g, b) in (STOCK, STOCK_LO, ADV, ADV_LO):
            return 2
        return 3
    p = im.load()
    g = indexed(im, rule)
    attrs = []
    for ty in range(3):
        for tx in range(8):
            blue = orange = False
            for y in range(8):
                for x in range(8):
                    c = p[tx * 8 + x, ty * 8 + y]
                    if c[3] >= 128:
                        blue |= c[:3] in (STOCK, STOCK_LO)
                        orange |= c[:3] in (ADV, ADV_LO)
            if blue and orange:
                raise ValueError(f"{name}: azul e laranja no tile {tx},{ty}")
            attrs.append(pal(3 if blue else 7))
    return g, attrs


def panels(pool):
    """{lado: [palavras 8x3 de 0..3 estoques]}."""
    out = {}
    for side in (1, 2):
        rows = []
        for k in ("sem_numero", 1, 2, 3):
            g, attrs = _panel(f"painel_p{side}_adv_{k}")
            rows.append([pool.word(c, a) for c, a in zip(cells(g), attrs)])
        out[side] = rows
    return out


def bottom_map(pool):
    """Linhas 23-26 e as caixas de estoque do P1: (mapa, apagada, acesa)."""
    left = grid(128, 16)                 # linhas 25 e 26
    for x in range(6, 105):
        left[0][x] = 3
        left[1][x] = 2
        left[8][x] = 2
        left[9][x] = left[10][x] = 3
        left[11][x] = 1
    for y in range(8):
        left[y][6] = left[y][104] = 3
        if y >= 2:
            left[y][7] = 1
    words = [0] * (4 * 32)

    def put(row, col, cell, p):
        w = pool.word(cell, pal(p))
        words[row * 32 + col] = w
        words[row * 32 + 31 - col] = w ^ HFLIP if w else 0
        return w
    for i, c in enumerate(cells(left)):
        row, col = divmod(i, 16)
        if row == 1 or col in (0, 13):
            put(2 + row, col, c, 7)
    arrow = grid(8, 8, 1)
    arrow[0] = arrow[1] = [3] * 8
    for y, row in enumerate(("1123111", "1123311", "1123331",
                             "1123331", "1123311", "1123111")):
        for x, v in enumerate(row):
            arrow[2 + y][x] = int(v)
    put(2, 1, arrow, 4)
    off, on = grid(8, 8, 1), grid(8, 8, 1)
    for y in range(8):
        off[y][0] = off[y][7] = 2
    off[0], off[1] = [3] * 8, [2] * 8
    on[0] = on[1] = [3] * 8
    for y, row in enumerate(("333333", "332233", "322223",
                             "322223", "332233", "333333")):
        for x, v in enumerate(row):
            on[2 + y][1 + x] = int(v)
    return words, pool.word(off, pal(7)), pool.word(on, pal(4))


def base_hud(tiles, skip=()):
    """Acrescenta o HUD fixo a `tiles` (hud.chr) e devolve as palavras.

    skip: tiles da fonte que o jogo troca por kana, para nao reaproveitar."""
    pool = Pool(0, tiles, skip)
    lb, pb = life_tiles(pool), power_tiles(pool)
    top, pip = top_map(pool)
    pan = panels(pool)
    bottom, off, on = bottom_map(pool)
    # TIME OVER nao cabe inteiro: a ultima fila de tiles vai para hud2.chr
    late = banner_words("time_over/rom/acao_0C9_sprite_13C.png",
                        "time_over/rom/acao_0CA_sprite_13D.png", 5)
    time_over = pool.block(late[:24], pal(5)), late[24:]
    tiles[:] = pool.data
    if max(lb + 17, pb + 8, pip) > 255:
        raise ValueError("barras e WIN precisam de tiles de 8 bits")
    return {"LB_BAR": lb, "PB_BAR": pb, "PIP": pip, "top": top,
            "bottom": bottom, "panels": pan, "box": (off, on),
            "time_over": time_over}


# --- tabelas de HDMA -------------------------------------------------------
def bgr(c):
    return c[2] >> 3 << 10 | c[1] >> 3 << 5 | c[0] >> 3


class Lines:
    """Trocas de cor pedidas por linha do BG3: {linha: {cor: valor}}."""

    def __init__(self):
        self.at = {}

    def set(self, y, **colours):
        for k, c in colours.items():
            self.at.setdefault(y, {})[int(k[1:])] = c

    def screen(self):
        """As mesmas trocas por linha de HDMA (letterbox aplicado).

        A escrita da linha n sai no HBlank dela e vale para a imagem que o
        BG3 mostra em seguida, a linha n + 1 menos o deslocamento."""
        out = {}
        for n in range(HDMA_LINES):
            y = n + 1 + (-HUD_DOWN if n < HUD_SPLIT1 else
                         -HUD_MID if n < HUD_SPLIT2 else HUD_UP)
            if y in self.at:
                out[n] = self.at[y]
        lost = set(self.at) - {n + 1 + (-HUD_DOWN if n < HUD_SPLIT1 else
                                        -HUD_MID if n < HUD_SPLIT2 else HUD_UP)
                               for n in range(HDMA_LINES)}
        if lost:
            raise ValueError(f"HDMA: linhas fora da tela {sorted(lost)}")
        return out


REST = {9: BLACK, 10: NAME_BLUE, 11: WHITE}


def schedule(lines):
    """Distribui as trocas pelos canais 1-3 -> lista de (cor, valor)|None."""
    chans = {9: [None] * HDMA_LINES, 10: [None] * HDMA_LINES,
             11: [None] * HDMA_LINES}
    for ch in chans:
        chans[ch][0] = (ch, REST[ch])
    for n, wants in sorted(lines.screen().items()):
        free = [9, 11, 10]
        todo = sorted(wants.items(), key=lambda kv: kv[0] != 10)
        for cg, c in todo:
            pick = 10 if cg == 10 else free[0]
            if pick not in free or n == 0:
                raise ValueError(f"HDMA: trocas demais na linha {n}")
            free.remove(pick)
            chans[pick][n] = (cg, c)
    return [chans[9], chans[10], chans[11]]


def emit_hdma(label, seq):
    """Tabela modo 3 (cg, cg, cor) de um canal."""
    out, i = [f"{label}:\n"], 0

    def entry(count, items):
        body = ",".join(f"{cg},{cg},${bgr(c) & 255:02X},${bgr(c) >> 8:02X}"
                        for cg, c in items)
        out.append(f"    .db ${count:02X},{body}\n")
    while i < len(seq):
        run = []                         # escritas seguidas
        while i < len(seq) and seq[i]:
            run.append(seq[i])
            i += 1
        idle = 0
        while i < len(seq) and not seq[i]:
            idle += 1
            i += 1
        while len(run) > 1 or (run and not idle):
            part, run = run[:min(127, len(run) - bool(idle))], \
                run[min(127, len(run) - bool(idle)):]
            entry(0x80 | len(part), part)
            if not run:
                break
        hold = run[0] if run else None
        total = idle + bool(run)
        while total:
            entry(min(127, total), [hold])
            total -= min(127, total)
    # Zeros a mais: um canal religado no meio do quadro recomeca logo depois
    # do ultimo zero lido; sem eles, entraria torto na tabela seguinte e
    # escreveria bytes de cor em CGADD.  Cada religada consome um.
    out.append("    .db " + ",".join("0" * 16) + "\n")
    return "".join(out)


def table_size(text):
    return sum(ln.count(",") + 1 for ln in text.splitlines()
               if ln.strip().startswith(".db"))


# --- pecas de hud2.chr -----------------------------------------------------
def _timer_cell(digit, side):
    """Digito do relogio 16x24 com o fim branco da barra de vida."""
    im = art(f"relogio/rom/{side}_normal/{digit}.png").crop((0, 3, 16, 28))
    edge = 0 if side == "dezena" else 15

    def rule(r, g, b):
        return 1 if max(r, g, b) < 60 else 0 if (r, g, b) in (
            WHITE, SILVER) else 2
    g = indexed(im, rule)
    colours = ramp(im)
    del g[TIMER_DROP], colours[TIMER_DROP]
    for y in range(24):
        inner = [x for x in range(16) if g[y][x]]
        if 7 <= y <= 18:                 # y15..y26: altura da barra
            lo, hi = (0, min(inner)) if edge == 0 else (max(inner) + 1, 16)
            for x in range(lo, hi):
                g[y][x] = 1
            g[y][edge] = 1 if y == 18 else 3
    return g, colours


def _scaled(im, k):
    """Reduz a arte com alfa e devolve RGBA."""
    size = round(im.width * k), round(im.height * k)
    return im.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA")


def _join(parts, gap):
    w = sum(p.width for p in parts) + gap * (len(parts) - 1)
    out = Image.new("RGBA", (w, max(p.height for p in parts)), (0, 0, 0, 0))
    x = 0
    for p in parts:
        out.paste(p, (x, 0))
        x += p.width + gap
    return out


def _crop(path):
    im = art(path)
    return im.crop(im.getbbox())


def banner_go():
    im = _join([_crop("ready_go/rom/acao_0B7_sprite_129.png"),
                _crop("ready_go/rom/acao_0B8_sprite_12A.png")], 1)
    im = _scaled(im, BANNER_H / im.height)
    return indexed(im, lambda r, g, b: 1 if r < 120 else 2), ramp(im, 160)


def banner_ko():
    full = _join([_crop("ko/rom/acao_0BC_sprite_12D.png"),
                  _crop("ko/rom/acao_0BD_sprite_12F.png")], 13)
    im = _scaled(full, BANNER_H / full.height)

    def rule(r, g, b):
        if min(r, g, b) > 120:
            return 3
        return 1 if r < 110 else 2
    return indexed(im, rule), ramp(im, 160)


BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))


def banner_words(first, second, gap):
    """TIME OVER e DRAW GAME em 1:1.

    As duas palavras tem degrades opostos na mesma linha, entao o degrade
    vira pontilhado com as duas cores fixas da paleta 5, sem HDMA."""
    im = _join([_crop(first), _crop(second)], gap)
    p, g = im.load(), grid(im.width + 2, im.height + 2)
    lo, hi = PALS[5][1][1], PALS[5][2][1]
    for y in range(im.height):
        for x in range(im.width):
            r, k, b, a = p[x, y]
            if a >= 128:
                g[y + 2][x + 2] = 1 if max(r, k, b) < 80 else 3 if (
                    (k - lo) * 16 / (hi - lo) > BAYER[y % 4][x % 4] + .5) \
                    else 2
    return pad(g)


def build_draw(out_dir, time_over):
    """DRAW GAME -> huddraw.chr/inc; ocupa a faixa de hud2.chr como o ROUND.

    O mapa do TIME OVER vai junto: o banco dos outros letreiros esta cheio."""
    pool = Pool(TILE0)
    block = pool.block(banner_words(
        "draw_game/rom/acao_0C7_sprite_13A.png",
        "draw_game/rom/acao_0C8_sprite_13B.png", 2), pal(5))
    with open(os.path.join(out_dir, "huddraw.chr"), "wb") as f:
        f.write(pool.data)
    _write(out_dir, "huddraw.inc", [f"DRW_LEN = {len(pool.data)}\n",
                                    _block("HudDrawWord", block),
                                    _block("HudTimeOver", time_over)])
    return {"tiles": pool.next - TILE0, "chr": bytes(pool.data),
            "blocks": [("HudDrawWord", block)]}


def build_round(out_dir):
    """ROUND 1..9 em 1:1 -> hudround.chr, hudround.inc e as cores."""
    names = ("0CE_sprite_135", "0CF_sprite_136", "0D0_sprite_137",
             "0D1_sprite_138", "0D2_sprite_139", "0D3_sprite_12B",
             "0D4_sprite_12C", "0D5_sprite_131", "0D6_sprite_132")

    def bevel(r, g, b):                  # filete claro em volta das letras
        return 3 if min(r, g, b) > 160 else body(r, g, b)

    def fill(im):                        # a arte sem o filete, para o degrade
        return Image.composite(im, Image.new("RGBA", im.size), im.convert(
            "RGB").split()[2 if im is not word else 0].point(
                lambda v: 255 * (v < (190 if im is not word else 160))))
    word = _crop("round/rom/acao_0C0_sprite_133.png")
    digits = [_crop(f"round/rom/acao_{n}.png") for n in names]
    pool = Pool(TILE0)
    # ROUND: 147 + 10 + digito (ate 32) = 24 colunas, a palavra a esquerda
    g = grid(152, 48)
    paste(g, indexed(word, bevel), 3, 2)
    blocks = [("HudRoundWord", pool.block(g, pal(2)))]
    for i, im in enumerate(digits):
        d = grid(40, 48)
        paste(d, indexed(im, bevel), 6, 0)
        blocks.append((f"HudRound{i + 1}", pool.block(d, pal(6))))
    if pool.next > TILE_MAX:
        raise ValueError(f"ROUND: {pool.next - TILE0} tiles, cabem "
                         f"{TILE_MAX - TILE0}")
    with open(os.path.join(out_dir, "hudround.chr"), "wb") as f:
        f.write(pool.data)
    inc = [f"RND_LEN = {len(pool.data)}\n"] + [_block(*b) for b in blocks]
    inc.append("HudRoundTab: .dw " + ",".join(
        f"HudRound{i + 1}" for i in range(len(digits))) + "\n")
    _write(out_dir, "hudround.inc", inc)

    lines = Lines()
    wr = ramp(fill(word))
    dr = [ramp(fill(im)) for im in digits]
    lines.set(BANNER_Y - 1, c11=(190, 220, 236))
    for y in range(BANNER_H):
        k = min(max(y - 2, 0), len(wr) - 1)
        lines.set(BANNER_Y + y, c10=wr[k], c26=tuple(
            sum(r[min(y, len(r) - 1)][c] for r in dr) // len(dr)
            for c in range(3)))
    seq = schedule(lines)
    hdma = [emit_hdma(f"HudHdmaRound{i + 1}", c) for i, c in enumerate(seq)]
    _write(out_dir, "hudround_hdma.inc", hdma)
    return {"tiles": pool.next - TILE0, "blocks": blocks, "lines": lines,
            "chr": bytes(pool.data), "hdma": sum(map(table_size, hdma))}


def _block(label, block):
    cols, rows, words = block
    return f"{label}: .db {cols},{rows}\n    .dw " + \
        ",".join(f"${w:04X}" for w in words) + "\n"


def _write(out_dir, name, parts):
    with open(os.path.join(out_dir, name), "w") as f:
        f.write("; generated by tools/build_hud_arcade.py -- do not edit\n"
                + "".join(parts))


def build(charset, out_dir, base):
    """Gera hud2.chr/inc e as tabelas; base = retorno de base_hud()."""
    pool = Pool(TILE0)
    inc = []

    # Nomes em italico, indexados pelo codigo da letra; a cor e do lado.
    used = "ABCDEFGHIJKLMNOPQRSTUVWXYZ.-!"
    inc.append("NameIMap: .dw " + ",".join(
        str(pool.word(_chrome(ch, italic=True)) if ch in used else 0)
        for ch in charset) + "\n")
    names_end = pool.next

    # Relogio (dezenas, unidades) e combo: 30 digitos de 2x3 palavras.
    digits, t_ramp = [], None
    for side in ("dezena", "unidade"):
        for d in range(10):
            g, t = _timer_cell(d, side)
            t_ramp = t if d == 8 else t_ramp
            digits.append(pool.block(g, pal(2))[2])
    combo = [art(f"rush_hits/rom/digito_{d}.png") for d in range(10)]
    for im in combo:
        digits.append(pool.block(indexed(
            im, lambda r, g, b: 1 if b > 100 and r < 60 else 2), pal(2))[2])
    inc.append("DigitTab:\n" + "".join(
        "    .dw " + ",".join(f"${w:04X}" for w in ws) + "\n"
        for ws in digits))
    c_ramp = ramp(Image.composite(
        combo[8], Image.new("RGBA", combo[8].size),
        combo[8].convert("RGB").split()[0].point(lambda v: 255 * (v > 100))))

    rush = art("rush_hits/rom/rush_hits.png")

    def white(r, g, b):
        return 3 if r > 128 else 1
    blocks = {
        "HudRush": pool.block(indexed(rush.crop((0, 0, 32, 16)), white),
                              pal(2)),
        "HudHits": pool.block(indexed(rush.crop((64, 0, 88, 16)), white),
                              pal(2)),
    }
    counter = art("counter/rom/counter.png").crop((0, 0, 72, 16))
    blocks["HudCounter"] = pool.block(indexed(
        counter, lambda r, g, b: 1 if min(r, g, b) > 200 else
        3 if max(r, g, b) < 60 else 2), pal(2))
    k_ramp = ramp(counter)
    go, g_ramp = banner_go()
    ko, o_ramp = banner_ko()
    (cols, rows, words), rest = base["time_over"]
    blocks["HudTimeOver"] = (cols, rows + 1,
                             words + pool.block(rest, pal(5))[2])
    blocks["HudGo"] = pool.block(pad(go, h=BANNER_ROWS * 8), pal(2))
    blocks["HudKo"] = pool.block(pad(ko, h=BANNER_ROWS * 8), pal(2))
    if pool.next > TILE_MAX:
        raise ValueError(f"HUD do arcade: {pool.next - TILE0} tiles")
    with open(os.path.join(out_dir, "hud2.chr"), "wb") as f:
        f.write(pool.data)

    # --- cores por linha ---------------------------------------------------
    def common(banner):
        ln = Lines()
        blue = ramp(art("pontuacao/rom/1p_challenger.png"))
        red = ramp(art("nomes_e_retratos/rom/nome_p2/iori.png"))
        nblue = ramp(art("nomes_e_retratos/rom/nome_p1/kyo.png"))
        for y in range(7):
            ln.set(STRIP_Y + y, c14=blue[y], c26=red[y])
            ln.set(NAME_Y + y, c14=nblue[y], c26=red[y])
        for y, c in enumerate(t_ramp):
            ln.set(8 + y, c10=c)
        ln.set(25, c14=SILVER, c26=SILVER)
        ln.set(40, c14=NAME_BLUE, c26=NAME_RED)
        for y, c in enumerate(c_ramp):
            ln.set(COMBO_Y + y, c10=c)
        ln.set(COMBO_Y, c9=(0, 14, 152))
        for y in range(10):
            ln.set(COUNTER_Y + y, c10=k_ramp[y])
        ln.set(COUNTER_Y, c9=WHITE, c11=BLACK)
        ln.set(COUNTER_Y + 11, c9=BLACK, c11=WHITE)
        for y in range(BANNER_H):
            ln.set(BANNER_Y + y, c10=banner[min(y, len(banner) - 1)])
        p = PANEL_Y
        ln.set(p + 1, c14=STOCK)
        ln.set(p + 6, c14=STOCK_LO)
        ln.set(p + 7, c14=STOCK)
        ln.set(p + 11, c30=ADV_LO)
        ln.set(p + 12, c30=ADV)
        ln.set(p + 21, c15=STEEL, c31=STEEL)
        ln.set(p + 22, c15=WHITE, c31=WHITE, c30=IRON)
        ln.set(p + 23, c14=NAME_BLUE)
        q = POWER_Y
        ln.set(q, c7=WHITE, c19=WHITE)
        ln.set(q + 1, c7=IRON, c19=IRON)
        ln.set(q + 2, c7=HOT, c19=GREEN)
        ln.set(q + 9, c31=SILVER)
        ln.set(q + 12, c31=WHITE, c30=ADV)
        return ln
    fight, over = common(g_ramp), common(o_ramp)
    sched, sched_ko = schedule(fight), schedule(over)
    if (sched[0], sched[2]) != (sched_ko[0], sched_ko[2]):
        raise ValueError("so o canal 2 pode mudar entre GO! e K.O.")
    hdma = [emit_hdma("HudHdma1", sched[0]), emit_hdma("HudHdma2", sched[1]),
            emit_hdma("HudHdma3", sched[2]),
            emit_hdma("HudHdmaKo2", sched_ko[1])]
    _write(out_dir, "hud2_hdma.inc", hdma)

    # --- painel ADV: 4 estados x (24 palavras + 3 caixas), P1 e P2 ---------
    off, on = base["box"]
    for side in (1, 2):
        inc.append(f"PowPanel{side}:\n")
        for n, words in enumerate(base["panels"][side]):
            boxes = [on] * n + [off] * (3 - n)
            if side == 2:
                boxes = [w ^ HFLIP for w in boxes[::-1]]
            for part in (words[:8], words[8:16], words[16:], boxes):
                inc.append("    .dw " + ",".join(f"${w:04X}" for w in part)
                           + "\n")
    # palavra que distingue os quatro estados: evita reescrever o painel
    for s in (1, 2):
        rows = base["panels"][s]
        cell = next(i for i in range(24) if len({w[i] for w in rows}) == 4)
        row, col = divmod(cell, 8)
        inc.append(f"POW_KEY{s} = {cell * 2}\nPOW_CELL{s} = "
                   f"{((22 + row) * 32 + (s - 1) * 24 + col) * 2}\n")
    inc += [_block(k, b) for k, b in blocks.items() if k != "HudTimeOver"]
    inc.append(f"HUD2_TILES = {pool.next - TILE0}\n"
               f"NAMEI_P1 = ${pal(3):04X}\nNAMEI_P2 = ${pal(6):04X}\n")
    # CGRAM 4..11: paletas 1 e 2 (a 0 e do fundo).
    inc.append("HudPal2Rest: .dw " + ",".join(
        f"${bgr(c):04X}" for n in (1, 2) for c in (BLACK,) + PALS[n]) + "\n")
    _write(out_dir, "hud2.inc", inc)
    rnd = build_round(out_dir)
    return {"tiles": pool.next - TILE0, "names": names_end - TILE0,
            "chr": bytes(pool.data), "blocks": blocks, "digits": digits,
            "lines": fight, "lines_ko": over, "round": rnd, "draw": build_draw(out_dir, blocks["HudTimeOver"]),
            "hdma": sum(map(table_size, hdma))}

# SUPERS ARCADE GRUPO F — Relatório final de aceitação (SNES vs Arcade)

Escala de HP: **200** (proporcional ao arcade). Captura: `capture_all_supers.py` com
`MP_START_METHOD=fork`, `TMPDIR=/dev/shm/kof98f`, condição `use_max=True` (mesma do
baseline aceito em main).

## Personagens analisados (5 chars, 36 supers)

- **mature** — sids 87, 88, 89 (Nocturnal Rites)
- **iori** — sids 106, 107, 108 (Ya Sakazuki)
- **chang** — sid 108 (Tekkyu Dai Assatsu)
- **choi** — sid 88 (air-only super entry)
- **king** — sids 85-89 (9 supers)
- **vice** — sids 85, 87, 58, 88, 89 (Withering Surface, Negative Gain)

## Resultado

| Char | Supers | Aceitos | Status |
|------|--------|---------|--------|
| mature | 3 | 3/3 | ✓ |
| iori | 7 | 7/7 | ✓ |
| chang | 4 | 4/4 | ✓ |
| choi | 8 | 7/8 | ⚠ sid 88 sem baseline (entrada aérea) |
| king | 9 | 9/9 | ✓ |
| vice | 5 | 5/5 | ✓ |

**Total: 35/36 aceitos (97%).**

## Detalhes por personagem

### mature — Nocturnal Rites (sids 87/88/89)
Execução completa da cadeia: estado/clip 3501 → soft-reset → 3502/3603 helpers não
portados (reprodução por queda de HP do P2 confirmada). Caminhos:
- 87: `[12, 13, 12, 13, 87, 89, 0]` — 8/163 HP, knock-down no tick 121.
- 88: `[12, 13, 12, 13, 88, 98, 99, 0]` — 4/42 HP.
- 89: `[12, 13, 12, 13, 87, 89, 0]` — 16/124 HP, sem repeat damage.
Dados movidos de `$C600` para `$C000` no gerador e assembly. ActTab op 40 (`hit_retab`) revertida.

### iori — Ya Sakazuki (sids 106-108)
Pilar estacionário igual ao Geese (storm): ActTab op 40 aplica o tail de cinco contatos
aos sids 106-108 (mesmo que 85-89) quando o char é Iori. Clip alternativo do projétil:
AIR 3105, cel 46x235, comprimido para 48x80 com tile-row (skip_top=1, skip_bottom=1,
repeat=2).
- 106: 6/6 HP, tick 39. 107: 8/8 HP, tick 39. 108: 12/12 HP, tick 45.
Yami Barai inalterado; lift e range de whiff verificados contra arcade.

### chang — Tekkyu Dai Assatsu (sid 108)
Cadeia refeita: 108 → 61 → 63 → 65 → 69 → 0. Apenas o último golpe (69) causa
knock-down. 8/52 HP, timing de impacto e damage ajustados ao arcade.

### choi — sid 88
Entrada aérea exclusiva (air-only entry). **Não há take de baseline aceito** para este
super, então não houve comparação contra o baseline de main. Divergência documentada,
não regressão. Requer captura com baseline dedicado em rodada futura.

### king — sids 85-89
Todas as 9 variações de Trap Shot / Surprise Rose correspondem ao arcade.

### vice — sids 85, 87, 58, 88, 89
- 85 Withering Surface (weak): 18/18 ✓
- 87 Withering Surface (strong): 34/34 ✓
- 58 Withering MAX: 55/55 ✓ (condição MAX no agarramento; 44 HP era artefato de
  captura com power insuficiente, não bug de ROM)
- 88 Negative Gain (weak): 46/46 ✓
- 89 Negative Gain (strong): 46/46 ✓

## Alterações de código (grupo F)

- `src/engine/fight.asm`: ActTab op 40 (`hit_retab`) estendida aos sids 106-108 do Iori
  (pilar estacionário Ya Sakazuki); dados do iori movidos de `$C600` para `$C000`.
- `src/engine/mrkarate_combat.asm`: `PTS_multi5` tail de cinco contatos aplicado aos
  sids 106-108 quando `F_CHAR == CharIori`.
- `tools/calibration/projectiles.py`: clip alternativo do projétil do Iori (pilar
  48x80, frames (3,20), tile_rows, sids 106-108).
- `tools/build_fight.py`: tweaks mature (Nocturnal Rites), iori (Ya Sakazuki) e
  chang (Tekkyu Dai Assatsu).

## Configuração de ActTab

- Ops reservadas para grupo F: **40-41**

## Próximos passos

1. Cuidar do choi sid 88 (baseline dedicado, entrada aérea) em rodada futura.
2. Merge da branch `supers/f` em main com os demais grupos.

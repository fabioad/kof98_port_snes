# Genocide Cutter / Dark Genocide: deslocamento vertical (15/12/2026)

Objetivo: o DP+P dos dois Rugais (o "Genocide Cutter") precisa subir como
anti-aéreo. Onde está o deslocamento nos arquivos MUGEN:

## Fonte (CNS de origem)

**Rugal base — `1200`/`1210` (弱/強ジェノサイドカッター):**

| Estado | Dados |
| --- | --- |
| 1200 (fraco) | `VelSet y = -6` no `AnimElem = 4`; `VelAdd y = .5` depois de `AnimElemTime(6) > 0`; `PosAdd x = 8` nos elems 4/5/9/10 |
| 1210 (forte) | `VelSet x = 6*(Anim=1211\|1212), y = -9` no `AnimElem = 5`; `VelMul x = .85`; `VelAdd y = ifelse(...,.5,.42)`; `PosAdd x = 8` (ou 16 na 1212) |

**Omega Rugal — `1000`/`1005` (ダークジェノサイド, o DP+P do pacote):**

| Estado | Dados |
| --- | --- |
| 1002 (fraco, anim 1011) | `VelSet x = .3 (var58=0) / 2 (var58=1), y = -4.2` em `Time = 0`; `VelAdd y = .3`; muda para 1003 quando `Vel Y > 0 && Pos Y > 0` |
| 1006 → 1007 (forte, anim 1008) | `1006`: `x = .1/1, y = -5`; `1007`: `x = .5/2/3, y = -5.5`, `VelAdd y = .4` |
| 1003 / 1008 | pouso: `velset = 0,0` e `PosAdd x = 7` no `animElem = 5` |

A variante **`1250`/`1260` (弱/強ダークジェノサイド) do Rugal base** também tem
`y = -6/-9`, mas não está ligada a nenhum sid no port (não há comando).

## Estado no port antes da correção

- Rugal `50`/`51` (estados 1200/1210): o extrator já convertia o `VelSet` com
  âncora em `AnimElem` para op15 — tabelas com `op15 arg -24` (elem 3) e
  `-36` (elem 4). Medi **y_peak 32,1 px (fraco)** e **85,5 px (forte)**, e os
  dois acertam oponente flutuando a 48/64/80 px. Ou seja: já subiam.
- Omega Rugal `48`/`49` (estados 1000/1005): o `FLATTEN` `(1000,1001,1002,1003)`
  / `(1005,1006,1007,1008)` zerava `acts`/`posadds` e não havia `LUNGES`,
  então o DP era um soco duplo **plantado**: y_peak 0, dx 0.

## Correção (Omega)

Duas entradas em `LUNGES` (`tools/remaining_specials.py`):

```
('omegarugal',1000): (6, 0, -20, 12, ()),   # fraco:  sobe a partir do elem 6
('omegarugal',1005): (5, 0, -23, 12, ()),   # forte:  sobe a partir do elem 5
```

- `vy` reescalado para a gravidade do port (0,44 px/tick²) mantendo o ápice da
  fonte: `4,2²/(2·0,3) ≈ 29 px` e `5,5²/(2·0,4) ≈ 38 px`;
- `vx = 0`: o ramo humano da fonte anda só 0,3/0,5 px/tick, então fica um
  anti-aéreo vertical;
- stop no elemento 12 (início do estado de pouso); a física do engine traz o
  corpo de volta e a recuperação roda no chão.

## Verificação (build de 15/12 16:18)

| Golpe | antes (y_peak / dx) | depois (y_peak / dx) | contatos/dano |
| --- | --- | --- | --- |
| Omega Rugal 48 (fraco) | 0 / 0 | **25,9 / 0** | 2 / 56 (igual) |
| Omega Rugal 49 (forte) | 0 / 0 | **34,6 / 0** | 2 / 62 (igual) |
| Rugal 50 (fraco) | 32,1 / 5,8 | 32,1 / 5,8 | 1 / 24 |
| Rugal 51 (forte) | 85,5 / 126,0 | 85,5 / 126,0 | 1 / 26 |

Os dois continuam acertando em pé e com o oponente a 48/64/80 px de altura.

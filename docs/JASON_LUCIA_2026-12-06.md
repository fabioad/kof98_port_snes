# Jason e Lucia: grabs com dano da escala 1000 (2026-12-06)

## Problema

As TargetLifeAdd dos grabs usam a escala de 1000 do fonte. O port só
rescalava os HitDefs; os literais `TargetLifeAdd` passavam direto.

- Jason, estado **1310** (Shakedown hit): três linhas `-40, -40, -50`
  = **-130** na barra de 200 (65%).
- Lucia, estado **1310** (Tijera hit): `-110` = **55%**.
- O follow-up 1310 nem estava ligado: os grabs 54/55 (estado 1300/1301)
  faziam só 1 de dano e não executavam o soco/queda.

Com o hit inicial e o arremesso, a impressão era de golpes tirando
70%+ da vida.

## Correção

- `target_life_fix[1310]`:
  - Jason: **-8** (3 x -8 = 24; o fonte é -40/-40/-50).
  - Lucia: **-22** (o fonte é -110 / 5).
- O estado 1310 foi ligado a slots livres para o `p1stateno` do grab
  resolver:
  - Jason: sid **105** → 1310.
  - Lucia: sid **107** → 1310.
- Os grabs 54/55 agora encadeiam `1300/1301 → 1310` e aplicam o dano
  correto.

## Verificação (auditoria headless)

| golpe | antes | agora |
|---|---|---|
| Jason grab 54/55 | 1 (sem follow-up) | **25** |
| Lucia grab 54/55 | 1 (sem follow-up) | **23** |
| Jason MAX Hold-Up (89) | 89 | 89 |
| Lucia MAX Atraco (89) | 81 | 81 |
| Jason/Lucia super 85/87 | 70 | 70 |
| Jason/Lucia super 88 | 69 | 69 |
| Throw normal | 23 | 23 |

Nenhum especial/super passa de **89** (44% da barra); os grabs que
tiravam 65%/55% agora ficam em 12%/11%.

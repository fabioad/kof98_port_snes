# GO!/COUNTER com borda branca no topo — Fighter Scale SNES (15/12/2026)

## Sintoma

Com **OPTIONS > FIGHTER SCALE = SNES**, os banners `GO!` e `COUNTER!!`
apareciam com uma linha branca em cima (e o `COUNTER` sem a borda branca na
própria linha de cima). No modo ARCADE os dois ficavam certos.

## Causa

O gradiente do HUD é escrito por linha de tela pelas tabelas HDMA
(`hud2.inc` / `hud2_snes.inc`, geradas por `tools/build_hud_arcade.py`). A
banda do `COUNTER!!` usa **CGRAM9 = branco** (o contorno itálico do texto),
enquanto a do `GO!` usa CGRAM9 = preto.

A tabela SNES amostrava `lines[bg - 1]`:

* ARCADE: branco do COUNTER nas linhas **80..95** e preto a partir de 96;
* SNES: branco em **81..96** — uma linha atrasada. O branco invadia a
  primeira linha do `GO!` (96) e o topo do COUNTER (80) perdia o contorno.

A linha a mais era invisível nos gradientes suaves do timer/POW, mas o
contorno branco do COUNTER encostava na banda do GO e aparecia como borda.

## Correção

Em `tools/build_hud_arcade.py`, a amostragem da tabela SNES passou de
`idx = bg - 1` para `idx = bg` (a tabela arcade `lines[]` já é indexada por
linha de tela; a linha SNES `S` mostra a linha de BG `bg` e leva
`lines[bg]`). Vale para as três faixas (topo deslocado +10, meio sem
deslocamento, base deslocada −12), então POW e timer também ficam alinhados
ao pixel.

## Verificação

Decodificando CGRAM9 das duas tabelas geradas:

```
arcade: 80..95 branco, 96.. preto
SNES:   80..95 branco, 96.. preto   (antes: 81..96 branco)
```

Regenerar com `make -f Makefile.pvsnes` (a dependência de
`build_hud_arcade.py` já força o `build/gen_fight`).

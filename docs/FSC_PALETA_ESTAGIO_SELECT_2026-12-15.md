# FIGHTER SCALE = SNES: stage esverdeado e pontos no select (15/12/2026)

Dois defeitos gráficos nos savestates do Mesen, no modo FIGHTER SCALE = SNES.

## Evidência (lida dos savestates)

Extraí o estado do SNES dos dois `.mss` (bloco zlib do PPU) e comparei com as
tabelas do ROM:

**Save 1 (luta).** CGRAM 32..79 = paleta do BG do palco. Bateu 46 de 48 cores
com `stg6.pal` — o palco carregado era o 6 — mas **duas entradas estavam
erradas**:

| CGRAM | esperado | no estado |
| --- | --- | --- |
| 49 | `190A` (82,65,49) marrom escuro | `0B05` **(41,197,16) verde vivo** |
| 66 | `5F9D` (238,230,189) creme | `2408` **(65,0,74) roxo** |

São exatamente cores do *gradiente do HUD* (verde/roxo) no lugar de cores do
palco — a assinatura de um upload de CGRAM desviado.

**Save 2 (player select).** CGRAM 0..127 idêntica a `select.pal`, 128..191
idêntica às paletas de OBJ do menu, OAM **vazia** e os dois mapas/CHR de BG
(BG1 e BG2) pixel a pixel iguais aos do ROM. Ou seja: o quadro salvo já estava
reparado — os pontos apareceram por poucos quadros, na entrada da tela.

## Causa

O gradiente do HUD usa três canais de HDMA que reescrevem CGRAM 9..11 a cada
linha e **recarregam a tabela na linha 0**. Se esse reload cair no meio de um
upload de paleta (CgDma, ou o laço de CPU do menu), o byte de `CGADD` é
consumido como dado e o resto da paleta é escrito nas entradas erradas.

- Na luta, a paleta do palco é escrita **uma única vez** (StagePick); o desvio
  ficou para o resto do round → palco esverdeado.
- No select, o upload das paletas acontecia com os canais da luta ainda
  armados (ShowSelect desliga NMI e força blank, mas não desarmava o HDMAEN) →
  alguns quadros com pontos/cores trocadas antes de o próximo NMI desarmar.

## Correção (engine)

1. `CgDma` desarma `HDMAEN` durante **todo** o upload (antes só fazia isso fora
   do vblank; dentro do vblank o reload da linha 0 do gradiente ainda podia
   cair no meio do upload e trocar o `CGADD`). O `HudHdmaNmiGate` reinstala os
   canais no topo do próximo NMI, então nenhum quadro perde as barras.
2. `ShowSelect` desarma `HDMAEN` junto com o NMI/force-blank, antes de repor
   VRAM e paletas: nenhum canal da luta pode reescrever CGRAM 9..11 durante o
   upload do menu (eram os pontos/cores trocadas na entrada do select).

Nada muda em jogabilidade: são só ordens de escrita de paleta/HDMA.

## Observação

O `StageTabPtr`/`ShakeScroll` (banco 46) está sem folga: uma primeira versão
desta correção tentou acrescentar um "reupload" da paleta do palco no gate do
NMI e estourou o banco (`No room for section "ShakeScroll"`). A correção ficou
só com as duas mudanças acima, que atacam a causa (upload com HDMA armado) em
vez do sintoma.


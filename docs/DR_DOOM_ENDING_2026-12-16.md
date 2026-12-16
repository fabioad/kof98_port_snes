# Ending do Dr. Doom (2026-12-16)

Ending exclusivo do Dr. Doom no mesmo esquema dos endings de CJ/Chun-Li &
Li-Fen (`cjending.asm`) e Jason & Lucia (`jlending.asm`): depois que o Dr.
Doom vence o chefe final, o ending toma conta da tela em `gs 18` e, quando a
música termina, devolve o controle ao ending da campanha (créditos ou o
SURVIVOR especial).

## Gatilho

- `CjLatchFar` (cjending.asm) agora também compara `F_CHAR` com
  `CharDrdoom` e grava `CJ_ISCJ = 4`.
- `CjEndRouteFar` / `CjEndTickFar` despacham para `DdEndStartFar` /
  `DdEndTickFar` (src/engine/ddending.asm, banco 85, seção livre).
- `CjEndPresentFar` usa o mapa de texto em `$3800` também para `CJ_ISCJ = 4`.
- START pula direto para o próximo ending (parando a faixa MSU-1).

## Cenas e tempos

Três stills em tela cheia (`assets/dr_doom_ending/01.png` pilha de corpos,
`02.png` Doom no trono sobre a pilha, `03.png` retrato sombrio), 256x224,
convertidas por `build_endings.build_frame` (4 faixas de 15 cores).

O tempo é o da música (`doom_reed_trilha_musica.mp3`, 65,43 s):

| cena | imagem | início | fim | duração |
|---|---|---|---|---|
| 1 | 01.png | 0 s | 29,0 s | 29,0 s |
| 2 | 02.png | 29,0 s | 57,0 s | 28,0 s |
| 3 | 03.png | 57,0 s | 65,43 s | 8,4 s |

As duas cenas narrativas (a pilha e o trono) dividem a música em partes
iguais; o retrato fecha o ending. As trocas usam fade out/in de 60 frames
(~1,0 s), brilho = frames/4 (máximo 15), no mesmo ponto que o `jlending`
escreve `INIDISP`.

## Textos

Bloco `drdoom_ending` nos cinco pacotes `assets/data/quotes/*.json`
(en/pt-BR/es/fr/ja), chaves `"01"`, `"02"`, `"03"`, 4 + 5 + 1 cartões:

- cena 1 (pilha): morreram porque suas vidas eram vidas roubadas — cada um
  viveu tomando a vida de outra versão de si mesmo; o multiverso cobra a
  dívida; só Doom percebeu.
- cena 2 (trono): só Doom viu a verdade — variantes de Fatal Fury, Art of
  Fighting e The King of Fighters; podem descansar, serão revividos no mundo
  bélico que Doom erguerá, com um novo King of Fighters mediado por Doom,
  regente desse mundo.
- cena 3 (retrato): renascerão no mundo bélico de Doom. "Pois eu sou DOOM!"

Os cartões passam pelo `normalize_quote` do resto do port (maiúsculas sem
acento). O `build_doom_ending.py` quebra em 3 linhas de 30 glifos — as linhas
24-26 (y = 192..215), faixa livre abaixo da pilha nos stills 01/02 — e valida
tempo de leitura (16,5 glifos/s no pior idioma latino) contra a janela de
cada cena. A fonte usa `hud.chr` + `hudkana.chr` como os outros endings.

Paleta do texto (BG palette 7, CGRAM 112) muda por cena:

- cenas 1-2 (stills brancos): preenchimento preto, contorno branco;
- cena 3 (retrato escuro): preenchimento branco, contorno preto.

## Música (MSU-1 faixa 4)

`tools/build_doom_msu.py` converte `assets/dr_doom_ending/doom_reed_trilha_musica.mp3`
para PCM 44,1 kHz estéreo com cabeçalho MSU-1 (loop 0) e grava
`<base>-4.pcm` (padrão `kof98-snes-4.pcm`), ao lado do `.sfc`/`.msu`.

No runtime o `ddending.asm` para o módulo SNESMOD de ending1 (`spcStop`,
zerando `MUSON`), programa volume `$FF` e a faixa 4 (`$2004/$2005`), espera
`$2000` bit 6 como o intro do `msu_intro.asm`, e dá play sem repeat
(`$2007 = 1`). O ending dura exatamente o comprimento da música (`DdStarts`
último `.dw`). Sem o `.pcm` a cena roda muda (o play é pulado pelo bit 3),
como acontece com as faixas 2/3 do CJ.

## Build e testes

- `tools/build_doom_ending.py` gera `dd_s1..3.{chr,map,pal}`, `dd_font.chr`,
  `dd_ending.inc` e `dd_art.inc` em `$(GEN_DIR)` (regra no Makefile.pvsnes,
  junto de `JL_END_GEN`).
- `tools/test_doom_ending_headless.py`: seleciona o Dr. Doom (roster 51),
  mata o chefe final, confere o latch 4, as trocas de cena nos frames
  `DdStarts`, o fade (luma acesa no meio, 0 no último frame), os cartões e a
  volta aos créditos (screen 5); START leva ao ending especial. Salva um frame
  por cena em `build/doom_ending_probe/`.
- Os ids do roster usados por `test_cj_ending_headless.py` (CJ) e
  `test_jl_ending_headless.py` (Jason/Lucia) foram atualizados: a entrada do
  Dr. Doom em `ROSTER` deslocou os seguintes em 1 (CJ 58, Jason 55, Lucia 57).

## Arquivos

- `src/engine/ddending.asm` (novo)
- `src/engine/cjending.asm` (latch/route/tick/present)
- `src/snes/fight_bridge.asm`, `Makefile.pvsnes`
- `tools/build_doom_ending.py`, `tools/build_doom_msu.py` (novos)
- `tools/test_doom_ending_headless.py` (novo)
- `assets/data/quotes/*.json` (bloco `drdoom_ending`)

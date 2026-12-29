# KOF'98 com os timbres de Turtles in Time (sound test)

`kof98-turtles-soundtest.sfc` (raiz do repositório): as 20 músicas do port
tocadas com os 16 instrumentos de *TMNT IV: Turtles in Time* (SNES).
É uma ROM separada, só para ouvir.

    python3 tools/extract_bank.py ["ROM do Turtles"]   # ou TURTLES_ROM=...
    python3 tools/build_soundtest.py [--only ESAKA,KOF] [--mp3] [--no-rom]
    python3 tools/test_headless.py

Controles: cima/baixo escolhe, A/START toca, esquerda/direita toca a
anterior/próxima, B para.

## Como funciona

- `tools/extract_bank.py`: lê os BRR da ROM (offsets conferidos por SHA-1) e
  grava `bank/`. Amostras completas: ataque + loop originais.
- `tools/songs.py`: quem toca o quê, canal por canal. É o arquivo a editar para
  trocar um instrumento (`Part`) ou o volume (`gain`).
- `tools/turtles_it.py`: MIDI -> IT imitando o driver da Konami: sem eco do DSP,
  volume constante, corte seco, power chord em uma voz só, "eco" feito por uma
  segunda voz ~200 ms depois a 57% do volume, e o equilíbrio medido no jogo.
- `report.json`: tamanho, nível, pico e notas perdidas de cada música.

## Cuidados com o SNESMOD

- Instrumento sem envelope some em 50 ms com a tecla ainda pressionada (teste
  invertido em `Channel_ProcessEnvelope`). Por isso todos têm envelope (`FLAT`).
- O tick mínimo é 10 ms (250 BPM). Os trechos a 312 BPM de DORA usam menos
  ticks por linha (`timing`).

## No jogo

As 20 músicas estão no port: `tools/install_game_pack.py` copia os módulos, sem
alteração, para `assets/audio/turtles`, de onde o build os instala. Todas cabem
no limite de ARAM (43.622 bytes por módulo; `fitsGameBudget` em `report.json`).

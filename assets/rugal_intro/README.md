# Cena antes do Omega Rugal (arcade)

Cena que o KOF'98 de arcade mostra antes da luta contra o Omega Rugal, depois da tela do VS: o
tanque com bolhas, a luz vermelha, o trono de caveiras, o chiado de TV, o sangue, os circuitos que
acendem, a mão ligada aos cabos, a silhueta e o rosto do Omega Rugal. Termina num clarão, e a luta
começa.

Extraída da ROM com a técnica da abertura (`assets/video/opening_n64`) e do ending1
(`assets/ending_frames/ending_001_arcade`): nada foi filmado. O MAME gravou, quadro a quadro, a
VRAM, a paleta e a RAM. Aqui estão as peças lidas da C-ROM e a lista do que muda em cada quadro.

![linha do tempo](linha_do_tempo.png)

## O que há aqui

| Pasta | Conteúdo |
|---|---|
| `tiles/` | 1.912 tiles de 16×16 em 4 bpp. `tiles.crom`: 128 bytes por tile, na ordem dos chips (64 do ímpar, 64 do par). `tiles.json`: número de cada tile na C-ROM. `tiles.png`: folha em cinza, 32 por linha. `zoom.json`: tabelas de redução do chip, usadas nas bolhas |
| `sprites/` | 92 peças montadas em PNG com transparência. `montagens.json`: tiles de cada peça. `acoes.json`: as 19 animações da ROM (personagem `$28`) |
| `cena/` | A animação: peças, posições e paletas, só quando mudam |
| `quadros/` | Quadros prontos de 160×112, sem repetição (1.269 por versão), e um `.csv` com a ordem e a duração |
| `som/` | `cena.flac` (48 kHz, gravado do MAME) e `comandos.csv` (o que o 68000 mandou ao Z80) |
| `codigo/` | Código da cena em assembly e C, paletas da ROM e a vida dos objetos |
| `previa_*.mp4` | Prévia ampliada 4×, com som |

## Versões

| Nome | Quadros | Diferença |
|---|---|---|
| `padrao` | 3.361 (56,8 s) | 1ª cor do Omega Rugal. A versão japonesa é idêntica, pixel a pixel |
| `cor2` | 3.361 (56,8 s) | 2ª cor: muda a mão, a silhueta, o corpo e o rosto (a partir do quadro 2397) |

O quadro é de 1/59,1856 s. A segunda cor vale quando `$10A862` (ou `$10A851`, conforme o lado) é 1;
foi obtida forçando esses bytes no MAME. As peças `_pal79`, `_pal7B`, `_pal7D`, `_pal7F` e `_pal88`
da mão, cabos, silhueta, corpo e olho são as dela.

**Parte da cena é sorteada** pelo jogo: o atraso e o tamanho das bolhas (quadros 98–200) e a cor de
alguns quadros do chiado. O que está aqui é uma execução; outra partida varia nesses trechos.

## Trechos

| Quadro | O que acontece |
|---|---|
| 0 | tela limpa; clareia no líquido, que sobe |
| 98 | cinco bolhas sobem |
| 276 | escurece |
| 467 | luz vermelha no escuro |
| 745 | as caveiras sobem |
| 980 | chiado branco, e o trono aparece nele em vermelho |
| 1226 | o sangue enche o trono |
| 1328 | chiado e trono outra vez, já em vermelho |
| 1406 | trono com sangue; escurece e desce |
| 1598 | circuitos; as linhas acendem e a câmera sobe por elas |
| 2074 | núcleo vermelho pulsando, até o branco |
| 2388 | a mão se solta dos cabos e caem destroços |
| 2643 | a cortina preta abre e mostra a silhueta |
| 2775 | a câmera sobe pelo corpo até o rosto; os olhos abrem |
| 3072 | tudo clareia até o branco |

## Tamanho

A cena é **160×112** no próprio arcade: uma janela em x 80–239, y 48–159 (no ending1 era y 32–143).
`002_moldura` é a peça de 320×240 que esconde o resto; no começo ela vai do branco ao preto e
clareia a tela inteira. Só as bolhas usam zoom.

## Formato de `cena/*.json`

`trechos` é uma lista em ordem; cada item vale por `dura` quadros a partir de `t`:

- `pecas`: de trás para a frente, em coordenadas da tela 320×224 (subtraia 80 e 48 para a janela).
  Ausente = igual ao trecho anterior.
  - `[montagem, x, y]`: peça em tamanho normal.
  - `[montagem, x, y, zx, zy, linhas]`: peça reduzida. `zx` (0–15) dá `zx+1` pontos por coluna de
    tiles, escolhidos por `horizontal[zx]` de `zoom.json`. Na linha `n` da peça desenha-se a linha
    `vertical[zy][n]` da arte original. `linhas` é a altura da peça em tiles, já reduzida.
- `paletas`: linhas que mudaram. A chave é o número da linha em hexadecimal; o valor, as cores
  1–15 em palavras do Neo Geo (`D R0 G0 B0 RRRR GGGG BBBB`). `fundo` é a cor atrás de tudo.

Em `montagens.json`, `colunas` lista os tiles de cima para baixo como `tile:paleta:espelho`
(1 = horizontal, 2 = vertical), ou `null` onde não há tile.

## Código

O diretor é o objeto fixo `$108500`: cada fase grava a próxima rotina nele mesmo.

| Arquivo | Conteúdo |
|---|---|
| `cena.asm`, `cena.c` | 122 rotinas, `$0868E8`–`$087F17`: diretor e objetos |
| `entrada.asm`, `entrada.c` | quem decide mostrar a cena (`$02B5E4`) e como a luta segue depois |
| `motor.asm`, `motor.c` | 39 rotinas do motor: objetos, animação, paletas, brilho |
| `paletas_rom.json` | listas (id → linha) e as cores de `$2D77F0 + id·32` |
| `objetos.txt` | quando cada objeto entra em cada rotina, medido em `padrao` |

- **Entrada:** `$02B5E4` grava `$0868E8` no diretor quando há exatamente 6 times vencidos (bits de
  `$10A796`, sem o bit 12), `$10A7F2` < 3, `$10A849` < 2 e a cena ainda não passou na partida
  (bit 5 de `$10EBE6`).
- **Saída:** `$087368` devolve o diretor a `$02B616`, que carrega a luta.
- **Sincronia:** os objetos conversam por bits em `$1085CA` e `$1085CE`–`$1085CF`.
- **Pular:** o bit 4 de `$10DA83` corta para o preto e vai à luta (`diretor_testa_pular`).

Os `.c` são a saída do Ghidra, para leitura; não formam um programa compilável. Os tipos estão em
`decomp/kof98/_motor/kof98.h`. Os nomes das rotinas são nossos, dados pelo que cada uma faz.

## Verificação

`rugal_intro_extract.py confere` monta os quadros usando **só os arquivos desta pasta** e compara
com os snapshots do MAME: 10.083 quadros (americana, japonesa e segunda cor), nenhum pixel
diferente. A comparação vale para a janela e para a tela inteira, fora o que é do sistema: as linhas
de INSERT COIN e CREDIT e as colunas pretas das bordas (x 0–7 e 312–319).

O som foi gravado só na versão americana, 1ª cor; a prévia `cor2` usa o mesmo.

## Como refazer

Os scripts ficam em `tools/kof98_re/`. O save state logo antes da cena está em
`work/kof98_re/rugal_intro/st/kof98/intro.sta` (MAME 0.285); `rugal_intro_state.lua` o recria a
partir do state do ending1.

```sh
# 1. captura, uma pasta por versão: us (sem EP_POKE), jp e cor2
#    jp:   EP_POKE="10A848=0"
#    cor2: EP_POKE="10A851=1 10A862=1"
EP_OUT=<cap>/us/out EP_PNG=1 EP_LIM=3420 mame kof98 -rompath . -bios us -video none -sound none \
  -nothrottle -state_directory work/kof98_re/rugal_intro/st -state intro -snapshot_directory <cap>/us/snap \
  -snapname '%g/%i' -autoboot_script tools/kof98_re/ending_probe.lua
# 2. peças, cena e quadros; depois a conferência
python3 tools/kof98_re/rugal_intro_extract.py extrai kof98.zip work/kof98_re/re/prog.bin <cap> <saida>
python3 tools/kof98_re/rugal_intro_extract.py confere <cap> <saida>
# 3. código
python3 tools/kof98_re/rugal_intro_code.py work/kof98_re/re/prog.bin work/neogeo/sp-j2.sp1 \
  <cap>/us/out 18 3361 work/ghidra/ghidra-headless <saida>/codigo
# 4. som, a partir de um -wavwrite com o mesmo save state
python3 tools/kof98_re/ending_sound.py <a.wav> <cap>/us/out 18 3361 <saida>/som
```

## No port de SNES

`tools/build_rugal_intro_stream.py` converte a versão `padrao` em pacotes, um por quadro
(`assets/video/rugal_intro/rugal_intro.opn`), que `build_fight.py` anexa ao `.msu`. A cena toca antes
do primeiro round contra o Rugal da campanha (SINGLE PLAY e TEAM PLAY), com a música do ending1, e
START a pula. Se a campanha for para o Mr. Karate, ela não toca. Sem o `.msu`, também não.

```
python3 tools/test_rugal_intro_headless.py --stream   # só os pacotes, contra os quadros daqui
python3 tools/test_rugal_intro_headless.py            # na ROM
python3 tools/capture_rugal_intro_video.py            # vídeo: K.O. anterior, cena e 1º round
```

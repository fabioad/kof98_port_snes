# HUD e letreiros de batalha do KOF'98 (arcade)

Barras de vida e de power, relógio, retratos, nomes e todos os textos que aparecem na luta,
com os tiles, a animação quadro a quadro e o código comentado de cada um. Inclui também a
animação THE KING OF FIGHTERS, que vem antes da seleção de personagens.

Os tiles, os mapas, as paletas e o código vêm da ROM (`kof98.zip`). O MAME gravou a VRAM, a
paleta e a RAM em cada quadro, e daí saíram as posições e os tempos. Nada foi recortado de
vídeo.

![visão geral](visao_geral.png)

## Pastas

| Pasta | O que é | Clipes (tempo na tela) |
|---|---|---|
| `vida` | barras de vida | `perdendo` (103 a 0), `round_1_entrada` |
| `power` | barra de power, estoque, MAX | `advanced`, `extra` |
| `relogio` | tempo da luta | `60_a_15`, `12_a_00` (com a cor de alerta) |
| `nomes_e_retratos` | retrato, nome e equipe | `entrada`, `saida_no_ko` |
| `pontuacao` | linha de cima e créditos | `luta_1p`, `luta_2p`, `creditos` |
| `round` | ROUND 1 a 5 e FINAL | `round_1` a `round_5`, `final` (1,23 s) |
| `vs` | oval do VS com os nomes | `vs` (2,59 s) |
| `ready_go` | READY e GO! | `ready` (1,00 s), `go` (0,63 s) |
| `ko` | K.O. | `ko` (2,77 s) |
| `perfect` | PERFECT | `perfect` (1,62 s) |
| `winner` | WINNER | `winner_p1`, `winner_p2` (2,08 s) |
| `time_over` | TIME OVER | `time_over` (1,39 s) |
| `draw_game` | DRAW GAME | `draw_game` (1,06 s) |
| `player_lost` | PLAYER 1/2 LOST., YOU LOST., ADVANTAGE GIVEN., GOOD LUCK! | `player_1_lost`, `player_2_lost`, `you_lost` |
| `rush_hits` | RUSH xx HITS | `2_a_99`, `2_a_99_lado_2`, `luta` |
| `counter` | COUNTER!! | `counter` (1,03 s) |
| `guard_crush` | GUARD CRUSH!! | `guard_crush` (1,06 s) |
| `critical_hit` | CRITICAL HIT!! | `critical_hit` (1,06 s) |
| `counter_critical` | COUNTER CRITICAL!! | `counter_critical` (1,06 s) |
| `here_comes_challenger` | HERE COMES CHALLENGER!! | `here_comes_challenger` (2,64 s) |
| `the_king_of_fighters` | THE KING OF FIGHTERS, antes da seleção | `completa` (1,52 s), `logo` (0,64 s), `fundo`, `grade` |
| `good`, `special_rush` | GOOD! e SPECIAL RUSH!! | sem clipe, só imagem, mapa e código |
| `motor` | rotinas comuns do jogo e `000-lo.lo`, a tabela de zoom vertical do Neo Geo | |

## Dentro de cada pasta

| Item | Conteúdo |
|---|---|
| `tiles/tiles.fix` | tiles de 8×8 em 4 bpp da camada de texto (fix), 32 bytes cada, como na S-ROM. `fix.json` traz o número de cada um e `tiles_fix.png` é a folha em cinza |
| `tiles/tiles.crom` | tiles de 16×16 em 4 bpp dos sprites, 128 bytes cada (64 do chip ímpar, 64 do par). `crom.json` e `tiles_crom.png`, idem |
| `animacao/<clipe>.json` | a animação: o que está na tela, onde, e a paleta, só quando mudam |
| `animacao/montagens.json` | tiles de cada peça de sprite |
| `animacao/acoes_rom.json` | as ações originais da ROM (personagem `$28`): sprite e duração |
| `quadros/<clipe>/NNNN.png` | quadros prontos, com transparência, sem repetição |
| `quadros/<clipe>.csv` | ordem dos quadros: `quadro,imagem,dura` |
| `previa_<clipe>.gif` | prévia animada |
| `rom/` | o que a ROM guarda pronto, inclusive o que nenhum clipe mostra |
| `codigo/<pasta>.asm`, `.c` | rotinas em 68000 comentado e em C (Ghidra) |

Uma pasta só tem os itens de que precisa: vida, power e relógio são todos da camada fix, e
K.O. é todo de sprites. O quadro dura 1/59,1856 s.

### Formato de `animacao/<clipe>.json`

`trechos` lista as mudanças: `t` é o quadro e `dura` é quantos quadros fica. Um campo ausente
vale o do trecho anterior.

- `mapa`: índice em `mapas`, ou `null` para nada. Cada mapa tem `x` e `y` em tiles de 8×8 e
  `linhas` de palavras da fix: o primeiro dígito é a paleta e os outros três são o tile.
- `pecas`: `[montagem, x, y, altura em tiles, zoom vertical, zoom horizontal]`. O zoom
  horizontal tem um dígito por coluna (`F` = 16 pixels). Zoom vertical 255 é o tamanho cheio.
- `paletas`: linha da paleta em hexadecimal → 15 cores do Neo Geo (a cor 0 é transparente).
- `cor_de_fundo`: só em `the_king_of_fighters/completa`, que é a tela inteira. É a cor onde
  não há nada desenhado.

Em `montagens.json`, cada peça é uma lista de colunas, e cada tile é `número:paleta:espelho`.

## Em `rom/`

- `nomes_e_retratos/rom/`: retratos nas cores de P1 e P2, nome no HUD e nome na equipe (normal
  e já derrotado). São os 38 lutadores mais quatro retratos extras: Yashiro, Shermie e Chris
  em versão Orochi, e Omega Rugal.
- `vs/rom/`: os nomes grandes do VS, dos dois lados.
- `vida/rom/`: `barra.json` com as tabelas da barra e as imagens dela nos 104 valores, com e
  sem o pedaço laranja do dano recente.
- `power/rom/`: painéis ADV e EX. `tabelas_barra.json` traz os bytes de `$B500A` a `$B6970`,
  sem separar cada tabela.
- `relogio/rom/`: dígitos nas duas cores e o símbolo de tempo infinito.
- `rush_hits/rom/`, `round/rom/`: texto e dígitos. O ROUND tem dígitos de 1 a 9.
- `the_king_of_fighters/rom/`: as quatro partes do letreiro, o letreiro montado (`logo.png`), o
  fundo, os quatro sprites da grade, `mapas.json` (tiles por coluna) e `paletas_da_luz.json`.
- `pontuacao/rom/`: CHALLENGER!, BEAT BY, 1P, 2P, LAST e outros.

## Como funciona

| Assunto | Onde |
|---|---|
| Vida | `vida_barra` (`$034294`). Vida em `+$138` (0 a 103), dano recente em `+$13A` |
| Power | `hud_atualiza_um_lado` (`$033464`). Barra em `+$E8` (0 a `$A000`), tempo do MAX em `+$EA`, estoque em `+$1E3`; `+$1D5` = 1 é EXTRA |
| Relógio | `relogio_conta` (`$030656`), `relogio_desenha` (`$0306F0`). Tempo em `$10A83A`, em BCD |
| Hits | `rush_atualiza` (`$01A504`), `rush_desenha` (`$01A5A4`). Contador em `+$1B0`, em BCD |
| Avisos | `aviso_cria` (`$01A92A`). O tipo está em `$10EBC0`; os mapas, em `$1AA7C`, `$1AAC0`, `$1AB04` e `$1AB48` |
| Round | `round_letreiro_objeto` (`$030AEC`). Número em `$10A7F1` |

Os deslocamentos `+$` são a partir de `$108100` (P1) e `$108300` (P2).

**Barra de vida.** São 14 colunas por 2 linhas. A rotina faz três passos:

1. Copia um mapa pronto, escolhido por `vida + dano recente`. Ele traz o fundo e o laranja.
2. Desenha por cima a parte verde, em tiles inteiros de 8 pontos.
3. Escolhe o tile da ponta pelos 3 bits baixos de `vida + 1` e pelo dano recente.

A linha de baixo usa os mesmos tiles + `$10`. No modo EXTRA, com vida até 16, a paleta passa a
`7` (P1) e `9` (P2). A função `barra_de_vida`, em `tools/kof98_re/hud_rom.py`, refaz isso em
Python.

**THE KING OF FIGHTERS.** Quem conduz é `kof_inicio` (`$027CC8`); a seleção de personagens
espera ela acabar. Os quadros abaixo são os do clipe `completa`.

| Quadros | O que acontece |
|---|---|
| 0–23 | o fundo azul clareia a partir do preto |
| 24–35 | as letras deslizam, 20 pixels por quadro: FIGHTERS vem da direita e, 3 quadros depois, THE KING OF vem da esquerda. No último, passam 20 pixels do ponto |
| 36–43 | letreiro parado |
| 44–61 | encolhe pelo zoom do chip até virar um risco e some |
| 63–78 | a grade de lutadores, em silhueta, cresce no mesmo lugar |
| 79–83 | a grade para |
| 84–85 | fica toda preta |
| 86–87 | fica branca, sobre fundo preto |
| 88–89 | clarão branco; no último quadro a grade já está colorida |

- O letreiro são quatro mapas de tiles (`$E12E2`, `$E13E2`, `$E14E2`, `$E1572`), dois por
  linha. O fundo é outro (`$E1602`).
- As faixas de luz não se movem: são 15 paletas da ROM (`$E30` a `$E3E`), trocadas uma por
  quadro na linha `$80`. Passam duas vezes com o letreiro e duas com a grade.
- O botão A pula a animação (`kof_pular_com_botao_a`, `$028092`).
- INSERT COIN e os créditos aparecem por cima no arcade, mas não estão nos quadros.

## O que foi forçado

Para mostrar tudo, alguns estados foram escritos na RAM. O desenho e a animação continuam
sendo os do jogo.

| Clipe | Forçado |
|---|---|
| `vida/perdendo` | a vida, um ponto a cada 3 quadros |
| `power/advanced`, `power/extra` | carga da barra, estoque, modo EXTRA e vida baixa |
| `relogio`, `time_over`, `draw_game` | o tempo restante; em `time_over`, também a vida do P2 |
| `rush_hits/2_a_99` (os dois lados) | o contador, 12 quadros por valor |
| `counter`, `guard_crush` | o estado do P2 que provoca o aviso |
| `critical_hit`, `counter_critical` | o tipo do aviso |
| `round_3` a `round_5`, `final` | o número do round |

`relogio/60_a_15`, `rush_hits/luta`, `player_lost/you_lost`, `here_comes_challenger` e
`the_king_of_fighters` saíram do jogo sem nada forçado.

## O que não foi visto em jogo

- **SPECIAL RUSH!!**: parece sobra de desenvolvimento. A rotina que os golpes chamam
  (`$01A89E`) só limpa um bit e volta; nada leva à que desenha o texto (`$01A8AA`).
- **GOOD!**: o jogo tem uma chamada para ele (`$01DC30`, se `+$126` não for zero), mas não
  apareceu em nenhuma captura.
- **ROUND 6 a 9**: os dígitos existem na ROM; só ROUND 1 a 5 e FINAL foram capturados.
- **K.O. duplo**: não foi possível provocá-lo.

A cortina de tela cheia entre os rounds ficou de fora; os clipes acabam antes dela.

## Conferência

Cada quadro foi montado só com os arquivos daqui e comparado com a foto do MAME, em todo pixel
não coberto por outro elemento: **14.163 quadros, nenhum diferente**. Em 106 deles o jogo
trocou a imagem no meio da varredura e a foto ainda mostra, em parte, o quadro anterior. Eles
foram conferidos contra os dois quadros.

As tabelas da barra de vida foram comparadas com a VRAM à parte: 16.111 de 16.112 leituras
iguais. A outra é o quadro em que a barra volta à tela na derrota (2697 da captura
`desafio`): só ali, o último tile ainda é o de vida 1.

As imagens de `rom/` e os clipes não incluem a voz do locutor.

## Refazer

    python3 tools/kof98_re/hud_code.py work/kof98_re/re/prog.bin work/neogeo/sp-j2.sp1 work/ghidra/ghidra-headless hud.json
    python3 tools/kof98_re/hud_extract.py extrai kof98.zip work/kof98_re/re/prog.bin work/kof98_re/hud hud.json assets/arcade_hud
    python3 tools/kof98_re/hud_extract.py confere work/kof98_re/hud assets/arcade_hud

As capturas (3,8 GB) e os roteiros delas ficam em `work/kof98_re/hud`, fora do git; `todas.sh`
grava tudo de novo no MAME. O `extrai` apaga e refaz as pastas, mas não mexe neste README.

# Seleção de lutadores e ORDER SELECT do KOF'98 (arcade)

As duas telas entre THE KING OF FIGHTERS e a luta, com os tiles, a animação quadro a quadro e o
código comentado de cada uma. BATTLE IN e STAGE SELECT fazem parte da ORDER SELECT.

Os tiles, os mapas, as paletas e o código vêm da ROM (`kof98.zip`). O MAME gravou a VRAM, a
paleta e a RAM em cada quadro, e daí saíram as posições e os tempos. Nada foi recortado de
vídeo.

![visão geral](visao_geral.png)

## Pastas

| Pasta | O que é |
|---|---|
| `select_players` | a seleção de lutadores |
| `order_select` | ORDER SELECT, BATTLE IN e STAGE SELECT |
| `motor` | rotinas comuns do jogo e `000-lo.lo`, a tabela de zoom vertical do Neo Geo |

Dentro de `select_players` e `order_select`:

| Item | Conteúdo |
|---|---|
| `tiles/tiles.crom` | tiles de 16×16 em 4 bpp dos sprites, 128 bytes cada (64 do chip ímpar, 64 do par). `crom.json` traz o número de cada um e `tiles_crom.png` é a folha em cinza |
| `tiles/tiles.fix` | tiles de 8×8 em 4 bpp da camada de texto (fix), 32 bytes cada, como na S-ROM. `fix.json` e `tiles_fix.png`, idem |
| `animacao/<clipe>.json` | a animação: o que está na tela, onde, e a paleta, só quando mudam |
| `animacao/montagens.json` | tiles de cada peça de sprite |
| `animacao/acoes_rom.json` | as ações originais da ROM (personagem `$28`): sprite e duração |
| `quadros/<clipe>/NNNN.png` | quadros prontos, com transparência, sem repetição |
| `quadros/<clipe>.csv` | ordem dos quadros: `quadro,imagem,dura` |
| `previa_<clipe>.gif`, `.mp4` | prévia animada |
| `rom/` | o que a ROM guarda pronto, inclusive o que nenhum clipe mostra |
| `codigo/<pasta>.asm`, `.c` | rotinas em 68000 comentado e em C (Ghidra) |

O quadro dura 1/59,1856 s. O formato dos arquivos é o mesmo de
[`assets/arcade_hud`](../arcade_hud/README.md#formato-de-animacaoclipejson), com um campo a
mais no clipe: `sprites` lista os sprites reservados às camadas de tiles, ou `todos`.

## Clipes

As telas inteiras marcadas com MP4 têm a animação completa em `animacao/`, mas não têm quadros
em PNG: o fundo rola sem parar e quase nenhum quadro se repete.

### `select_players`

| Clipe | O que mostra |
|---|---|
| `tela_abertura`, `tela_saida` | tela inteira, 2 jogadores: o começo e a saída |
| `tela_1p`, `tela_2p` | tela inteira, do começo ao fim (MP4) |
| `tela_sorteio`, `tela_tempo_esgotado` | tela inteira: o "?" e o tempo em zero (MP4) |
| `fundo` | o degradê azul e vermelho e o escurecimento |
| `letras_kof` | as letras K.O.F. subindo; ciclo de 512 quadros |
| `grade_entrada`, `grade_saida` | a grade cresce em silhueta e fica colorida; depois encolhe |
| `mode_select_player_select` | os dois letreiros |
| `advanced_extra`, `advanced_extra_1p` | a escolha do modo e a etiqueta ADV ou EX |
| `cursor_p1`, `cursor_p2` | os cursores; o do P1 passa por todos os lutadores |
| `retratos_todos`, `retratos_2p`, `retratos_sorteio` | os retratos pequenos |
| `nomes` | o nome sob a grade |
| `tempo` | TIME de 30 a 00 |

### `order_select`

| Clipe | O que mostra |
|---|---|
| `tela_2p` | tela inteira, do começo ao fim, 2 jogadores |
| `tela_1p`, `tela_roleta`, `tela_tempo_esgotado`, `tela_single`, `tela_cenario` | tela inteira nos outros casos (MP4) |
| `fundo`, `paineis` | o degradê do meio e os painéis azul e vermelho |
| `titulo`, `vs` | ORDER SELECT e VS |
| `retratos_2p`, `retratos_1p`, `retratos_roleta` | os retratos grandes: entram, giram, sobem para a ordem e saem |
| `painel_1st_2nd` | 1ST PLAYER SELECT vira 2ND PLAYER SELECT |
| `roulette_start` | o painel da roleta. O jogo escreve mesmo "ROULETTE STRAT!" |
| `numeros` | os números 1, 2 e 3 |
| `afinidade` | as carinhas que aparecem com START segurado |
| `tempo` | TIME de 20 a 00 |
| `battle_in` | a janela do cenário e os textos |
| `stage_select` | a escolha de cenário |

## Em `rom/`

- `select_players/rom/retratos/`: os 38 lutadores mais Yashiro, Shermie e Chris em versão
  Orochi e Omega Rugal.
- `select_players/rom/nomes_p1/` e `nomes_p2/`: os nomes, alinhados de cada lado.
- `select_players/rom/grade.json`: que lutador está em cada casa e onde o cursor fica, além dos
  times da máquina.
- `order_select/rom/retratos/cor_1` a `cor_4`: os retratos grandes nas cores dos botões A, B, C
  e D.
- `order_select/rom/cenarios/`: as nove prévias. A do Rugal é a única que não apareceu nas
  capturas.
- `camadas.json`: os mapas de tiles por coluna. `letreiros.json`: ação, sprite e deslocamento
  de cada letreiro. `paletas.json`: as paletas que cada tela carrega.
- `grade_direita` e `grade_esquerda` são duas camadas intercaladas; juntas formam a grade.

## Como funciona

### Seleção de lutadores

| Assunto | Onde |
|---|---|
| Monta a tela | `sel_prepara` (`$027596`), `sel_monta` (`$027676`) |
| Tempo | `sel_conta_tempo` (`$0277B2`), `tempo_desenha` (`$02D808`). Cada número dura 61 quadros |
| Cursor | `cursor_le_controle` (`$0284C0`). Coluna em `+$164`, linha em `+$168` |
| Grade | `$B4452`: 9 colunas por 5 linhas; a última linha só tem as três do meio, com o "?" no centro |
| Cor | A, B, C e D dão a cor 0 a 3. `cor_evita_repetida` (`$02892A`) troca a cor se os dois lados pegarem o mesmo lutador na mesma |
| Sorteio | `sorteio_escolhe_um` (`$0289B8`) |
| Modo | `modo_espera_escolha` (`$02919C`), `modo_vira_extra` (`$029272`), `modo_vira_advanced` (`$0292C6`) |
| Letras do fundo | `letras_kof_rolam` (`$0280EC`): 1 pixel a cada 2 quadros |

- Com START segurado, Yashiro, Shermie e Chris viram as versões Orochi. Nos outros lutadores
  START só marca a versão EX, sem mudar o retrato.
- Na saída (`grade_saida`), a grade fica branca, fica preta e encolhe em 8 quadros, perdendo 16
  de zoom vertical e 2 de horizontal por quadro. Depois o fundo escurece.

### ORDER SELECT

Tempos do clipe `tela_2p`, com os quadros contados do começo dele:

| Quadros | O que acontece |
|---|---|
| 0–13 | tela só com o fundo |
| 14–26 | os painéis entram, passam do ponto e voltam |
| 27–42 | o VS aparece crescendo, em contorno; no 42 fica no lugar |
| 43–60 | os três retratos de cada lado entram, com 6 quadros entre um e outro |
| 62 | título e painel 1ST PLAYER SELECT, com clarão |
| 62–457 | escolha da ordem |
| 458–474 | título e VS achatam até sumir |
| 466–476 | os painéis e os retratos abrem para os lados |
| 482–553 | BATTLE IN: a janela do cenário abre em 9 quadros, clareia e entram os textos |
| 545–554 | os painéis e o que resta dos retratos saem pelos lados |
| 554–566 | tudo escurece |

| Assunto | Onde |
|---|---|
| Fases da tela | `ordem_monta_fundo` (`$02B07E`) até `ordem_decide_proxima_tela` (`$02B5E4`) |
| Painéis | `paineis_entram` (`$02AA2A`), `paineis_abrem` (`$02AAC4`) |
| Fila de retratos | frente `$02BE06`, meio `$02C2BE`, fundo `$02C6E0`. Quem é escolhido sobe para a ordem; os outros trocam de lugar |
| Controle | `ordem_jogador_le_controle` (`$02CFC0`) |
| Afinidade | `afinidade_monta_carinha` (`$02D22C`): valor 0 sorri, 1 está brava, 2 ou mais é neutra |
| Roleta | `roleta_gira` (`$02CD2A`): troca de lutador a cada 3 quadros |
| BATTLE IN | `battle_in_inicio` (`$02B814`), `cenario_abre` (`$02B8A8`) |
| STAGE SELECT | `cenario_escolha_le_controle` (`$02BB78`): 3 por 3; RANDOM sorteia entre 8 cenários |

A roleta só aparece quando o time veio do "?" numa luta anterior: o jogo sorteia os três de
novo a cada ORDER SELECT.

No código, `A5` = `$108000` e `A4` é o objeto. Os comentários `o.nome` usam os nomes dos campos
da luta; nestas telas os mesmos campos servem para outras coisas.

## O que foi forçado

Para mostrar tudo, alguns estados foram escritos na RAM. O desenho e a animação continuam sendo
os do jogo.

| Clipe | Forçado |
|---|---|
| `tela_roleta`, `retratos_roleta`, `roulette_start` | os bits de `$10EBE6` que dizem que o time veio do "?" numa luta anterior |
| `tela_single` | `$10A849` = 0, o modo SINGLE |
| `tela_cenario`, `stage_select` | `$10FD82` = 0 (console) e `$1000CC` = 1 |

SINGLE e STAGE SELECT são da versão de console: o código está na ROM, mas o arcade não os
oferece. Os outros clipes saíram do jogo sem nada forçado.

## O que ficou de fora

- THE NEXT COMPETITOR (`$029FD0` a `$02AFFB`), a tela entre as duas no modo de 1 jogador.
- THE KING OF FIGHTERS, que está em `assets/arcade_hud/the_king_of_fighters`. Aqui só há o fim
  dela, em `grade_entrada`.
- O som.

`order_select_chars` não faz parte desta extração.

## Conferência

Cada quadro foi montado só com os arquivos daqui e comparado com a VRAM (que peça está onde) e
com a foto do MAME, em todo pixel não coberto por outro elemento. São **16.466 quadros**:

- As peças e os tiles batem com a VRAM em todos.
- Em 185, o jogo trocou a imagem no meio da varredura e a foto mistura dois quadros. Foram
  conferidos contra os dois.
- Em 11, sobram pixels que nem essa mistura explica. São 7 instantes, contados mais de uma vez
  porque os clipes se sobrepõem. Em 4, no fim de um escurecimento, até 705 pixels estão um tom
  acima do preto. Em 3, no STAGE SELECT, são até 16 pixels de uma linha, no quadro em que a
  prévia muda.

As imagens de `rom/` foram procuradas nas capturas, pixel a pixel. Apareceram 41 dos 42 retratos
pequenos (falta Omega Rugal), todos os nomes do P1, 31 dos 39 do P2 e oito das nove prévias (sem
a borda, que a moldura cobre). Dos retratos grandes, 23 das 168 combinações de lutador e cor
apareceram. O resto vem das mesmas tabelas da ROM, mas não foi visto em jogo.

## Refazer

    python3 tools/kof98_re/hud_code.py work/kof98_re/re/prog.bin work/neogeo/sp-j2.sp1 work/ghidra/ghidra-headless sel.json sel_names
    python3 tools/kof98_re/sel_extract.py extrai kof98.zip work/kof98_re/re/prog.bin work/kof98_re/selecao sel.json assets/select_characters
    python3 tools/kof98_re/sel_extract.py confere work/kof98_re/selecao assets/select_characters

As capturas e os roteiros delas ficam em `work/kof98_re/selecao`, fora do git: `gera.py` escreve
os roteiros e `HP_INI=2000 ./run0.sh <nome> <quadro final> 1` grava cada um no MAME, com os
finais de `lista.txt`. O `extrai` apaga e refaz `select_players`, `order_select` e `motor`; não
mexe neste README nem em `order_select_chars`.

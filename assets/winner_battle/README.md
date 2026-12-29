# Telas de vitória do KOF'98 (arcade)

A tela WINNER, que vem depois de cada batalha ganha, com os tiles, a animação quadro a quadro e
o código comentado. Junto está a CONGRATULATIONS!, a outra tela de vitória que existe na ROM:
ela fecha os modos de desafio, que o arcade não oferece.

Os tiles, os mapas, as paletas e o código vêm da ROM (`kof98.zip`). O MAME gravou a VRAM, a
paleta e a RAM em cada quadro, e daí saíram as posições e os tempos. Nada foi recortado de
vídeo.

![visão geral](visao_geral.png)

O letreiro WINNER que aparece ainda na luta não está aqui: ele fica em
[`assets/arcade_hud/winner`](../arcade_hud).

## Pastas

| Pasta | O que é |
|---|---|
| `winner` | a tela WINNER: clarão, fundo, retrato, companheiros, painel, frase e bônus |
| `congratulations` | CONGRATULATIONS!, o fim dos modos de desafio |
| `motor` | rotinas comuns do jogo e `000-lo.lo`, a tabela de zoom vertical do Neo Geo |

Dentro de `winner` e `congratulations`:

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
mais no clipe: `sprites` lista as linhas de paleta, em hexadecimal, que identificam os sprites
do elemento, ou `todos`.

## Clipes

As telas marcadas com MP4 têm a animação completa em `animacao/`, mas não os quadros em PNG.

### `winner`

| Clipe | O que mostra |
|---|---|
| `tela_p1` | tela inteira, do começo ao fim: o P1 vence por nocaute |
| `tela_p2`, `tela_terry` | tela inteira: vence o P2; vence outro time (MP4) |
| `tela_1p`, `tela_1p_pulada` | tela inteira contra a máquina, com os bônus; na segunda, o botão A adianta a soma (MP4) |
| `tela_tempo_esgotado` | a abertura curta, de quando a luta acaba por tempo (MP4) |
| `tela_pulada` | o botão A pula a abertura longa (MP4) |
| `tela_single`, `tela_japones` | modo SINGLE, sem companheiros; frase em japonês (MP4) |
| `clarao` | o risco e o clarão branco |
| `fundo_p1`, `fundo_p2` | WINNER na parede: branco, verde e depois azul (P1) ou vermelho (P2) |
| `retrato_p1`, `retrato_p2`, `retrato_terry` | o retrato grande do vencedor: Kyo, Yuri e Terry |
| `companheiros_p1`, `companheiros_p2` | os dois companheiros entrando |
| `painel`, `frase`, `frase_japones` | o painel azul e a frase |
| `bonus`, `bonus_pulado` | LIFE, TIME, PERFECT e STRAIGHT passando para o SCORE |

### `congratulations`

| Clipe | O que mostra |
|---|---|
| `tela_com_frase` | tela inteira: retrato, frase, tempo, VERY GOOD FIGHT!, pose e GAME OVER (MP4) |
| `tela_sem_frase` | tela inteira: a figura do lutador, tempo, ANOTHOR SURVIVOR, pose e GAME OVER (MP4) |
| `tela_recorde` | tela inteira até IT'S A NEW RECORD! e a entrada do nome (MP4) |
| `letreiro` | CONGRATULATIONS! entra, passa do ponto, volta e some no branco |
| `degrade`, `winners` | o degradê azul e a malha de WINNERs que rola na diagonal |
| `retrato`, `painel`, `frase` | os mesmos da WINNER; aqui o retrato depois vai para a direita |
| `lutador` | a figura do lutador, na versão sem frase |
| `quadro` | o quadro das mensagens desce, passa do ponto e volta |
| `tempo`, `new_record`, `another_survivor`, `very_good` | as mensagens. O jogo escreve mesmo "ANOTHOR" |
| `pose`, `game_over` | a pose de vitória e GAME OVER, letra por letra |

## Em `rom/`

- `winner/rom/retratos/cor_1` a `cor_4`: os 42 retratos (os 38 lutadores mais Yashiro, Shermie e
  Chris em versão Orochi e Omega Rugal) nas cores dos botões A, B, C e D. `retratos.json` traz o
  mapa de tiles, as paletas e `x_parado`, a coluna da tela em que a camada para.
- `winner/rom/companheiros/`: idem para as figuras de corpo inteiro, já escurecidas como na tela.
  Em `companheiros.json`, `cores` é a paleta da ROM e `na_tela` é a escurecida.
- `winner/rom/frases/`: as frases em `ingles`, `espanhol`, `portugues` e `japones`, em PNG e em
  JSON. Nos três primeiros há uma por lutador, e mais uma, a `38`, em que o Shingo se apresenta. Em japonês são 209, e
  `japones_quem_fala.json` diz quem fala cada uma e contra que time.
- `winner/rom/frases/letra_8x16.png`: a fonte das frases ocidentais. As minúsculas do JSON são os
  códigos das letras com acento: `c` é Ã, `f` é Ê, `z` é Ç.
- `camadas.json`: os mapas de tiles por coluna. `textos.json`: os textos, com a posição.
- `congratulations/rom/game_over/`: as letras de GAME OVER.

## Como funciona

### WINNER, abertura longa

Tempos do clipe `tela_p1`, com os quadros contados do começo dele:

| Quadros | O que acontece |
|---|---|
| 0–14 | tela preta |
| 15–31 | um risco cruza a tela |
| 41–89 | o segundo risco abre até a tela ficar branca |
| 92–125 | WINNER sai do branco, em verde |
| 125–171 | parado |
| 172–183 | o retrato entra pela direita, rápido, e freia até parar |
| 172–200 | os companheiros entram pela esquerda, 10 pixels por quadro; o primeiro cruza a tela até a direita |
| 201 | o fundo muda de verde para azul ou vermelho, num quadro só |
| 201–217 | o painel abre do meio para os lados |
| 216–337 | a frase, que aparece inteira de uma vez |
| 338–405 | o painel vazio |
| 406–413 | o painel desce, 3 pixels por quadro, e some |
| 426–437 | tudo escurece |

- Contra a máquina, os bônus aparecem no quadro 218 e começam a contar no 248. A cada quadro,
  cada linha perde 100 pontos e o SCORE ganha. Só depois da soma corre o tempo da frase.
- Quando a luta acaba por tempo, a abertura é a curta: tudo já aparece no lugar.
- O botão A (não o START) pula a abertura longa ou soma os bônus de uma vez.
- Se quem perdeu é o time `$0D`, a tela não é desenhada; só os bônus são somados.
- Não há companheiros no modo SINGLE nem quando vence o time `$0C` ou `$0D`.

| Assunto | Onde |
|---|---|
| Entrada e escolha da abertura | `winner_entrada` (`$08D360`), `winner_escolhe_a_abertura` (`$08D40C`) |
| Abertura longa | `longa_inicio` (`$08D638`) até `longa_espera_frase` (`$08D7CA`) |
| Abertura curta | `curta_inicio` (`$08DBF8`) |
| Clarão | `clarao_inicio` (`$08E510`) |
| Fundo | `fundo_inicio` (`$08E69E`), `fundo_sai_do_branco` (`$08E754`): o brilho vai de -64 a 0, 2 por quadro |
| Retrato | `retrato_inicio` (`$08EEF4`), `retrato_entra` (`$08EFCE`), `retrato_chega_devagar` (`$08EFF6`), `retrato_monta` (`$08F2E8`). Mapas em `$E85A2` |
| Companheiros | `companheiro_inicio` (`$08E32E`): ação `$F8` + lutador, com 6 a menos (de 31) em cada cor |
| Painel | `painel_abre` (`$08E8DA`): zoom horizontal, 16 por quadro |
| Frase | `frase_escolhe` (`$08EA52`), `frase_acha_texto` (`$08EA2E`). Textos em `$29D690` |
| Bônus | `bonus_escolhe` (`$08DD2C`), `bonus_conta` (`$08DDFA`), `bonus_soma_tudo` (`$08F7C0`) |
| Saída | `winner_fim` (`$08D61C`), `winner_fim_proxima_tela` (`$02E14A`) |

Em inglês, espanhol e português, cada lutador diz sempre a mesma frase. Em japonês ele tem uma
frase própria contra um time rival e, contra os outros, sorteia uma de quatro.

### CONGRATULATIONS!

| Quadros | O que acontece (`tela_com_frase`) |
|---|---|
| 0–96 | a tela clareia do preto até o branco |
| 36–64 | o letreiro entra pela direita |
| 67–169 | o letreiro pisca e se apaga no branco |
| 171–236 | o degradê e os WINNERs saem do branco |
| 247–273 | o retrato entra e o painel abre, com a frase |
| 394–422 | o painel fecha e o retrato vai para a direita |
| 423–443 | o quadro desce |
| 503–711 | TIME e o tempo |
| 720–881 | VERY GOOD FIGHT! YOU ARE A MARVELOUS PLAYER! |
| 888 em diante | a pose e, a partir de 975, GAME OVER |

O controle vai de `congra_entrada` (`$08FB20`) a `pose_fim` (`$090372`). Quem escolhe entre as
versões com e sem frase é o bit 0 de `$10EBF2`, em `congra_escolhe_vencedor` (`$08FCF2`).

No código, `A5` = `$108000` e `A4` é o objeto. Os comentários `o.nome` usam os nomes dos campos
da luta; nestas telas os mesmos campos servem para outras coisas. As rotinas `sobra_*` estão na
ROM, mas não achei quem as chame.

## O que foi forçado

Para chegar às telas, um roteiro ganhou as lutas mexendo na vida e no relógio. O desenho e a
animação delas são os do jogo.

| Clipe | Forçado |
|---|---|
| todos de `winner` | a vida dos dois lutadores e o relógio, durante a luta, antes da tela |
| `tela_japones`, `frase_japones` | `$1000CE` = 0, o idioma |
| `tela_single` | `$10A849` = 0, o modo SINGLE |
| todos de `congratulations` | `$10A849` = 7, o modo de desafio, com a tela chamada direto; o tempo (`$10EBFC`) e o recorde (`$100094`) são inventados |

Como a CONGRATULATIONS! foi chamada logo depois de uma luta comum, o que vem do modo de desafio
de verdade pode diferir. Em `tela_com_frase`, por exemplo, a frase continua escrita depois que o
painel fecha.

## O que ficou de fora

- O final do jogo, com o time campeão, que é outra parte do código.
- THE NEXT COMPETITOR, que vem depois da WINNER no modo de 1 jogador.
- A leitura do nome na tela de recorde, além do primeiro quadro dela.
- A ficha de recorde (YOUR TIME, CHARACTER, YOUR NAME): só o código e os textos.
- O som.

## Conferência

Cada quadro foi montado só com os arquivos daqui e comparado com a VRAM (que peça está onde) e
com a foto do MAME, em todo pixel não coberto por outro elemento. São **12.612 quadros**, contando
mais de uma vez os que aparecem em vários clipes, e **nenhum difere**. Em 42, o jogo trocou a
imagem no meio da varredura e a foto mistura dois quadros; esses foram conferidos contra os dois.

As imagens de `rom/` foram comparadas por amostra com os quadros conferidos, e todos os pixels
visíveis bateram:

- os retratos de Kyo, Terry e Yuri e os companheiros Daimon, Benimaru (duas cores) e Kyo;
- os três fundos, o painel, o letreiro, o degradê e o quadro;
- a frase do Kyo em inglês e uma em japonês.

O G de GAME OVER bateu em 1.392 de 1.398 pixels: na tela, a letra ao lado cobre a borda dele. Os
outros lutadores e cores e as frases em espanhol e português vêm das mesmas tabelas da ROM, mas
não foram vistos em jogo.

## Refazer

    python3 tools/kof98_re/hud_code.py work/kof98_re/re/prog.bin work/neogeo/sp-j2.sp1 work/ghidra/ghidra-headless win.json win_names
    python3 tools/kof98_re/win_extract.py extrai kof98.zip work/kof98_re/re/prog.bin work/kof98_re/vitoria win.json assets/winner_battle
    python3 tools/kof98_re/win_extract.py confere work/kof98_re/vitoria assets/winner_battle

As capturas e os roteiros delas ficam em `work/kof98_re/vitoria`, fora do git: `estado.sh` e
`estado1p.sh` jogam até a tela e guardam o estado, e `cap.sh <estado> <nome> <quadros> <roteiro> 1`
grava a tela no MAME. O `extrai` apaga e refaz `winner`, `congratulations` e `motor`; não mexe
neste README.

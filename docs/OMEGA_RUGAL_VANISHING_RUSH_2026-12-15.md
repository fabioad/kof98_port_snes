# Omega Rugal — Vanishing Rush: dash, janela de acerto e captura (15/12/2026)

## Sintoma medido na ROM de 15/12 (Snes9x headless, sem recompilar)

Omega Rugal × Kyo, comando `F,D,B + x` (fraco) e `F,D,B + y` (forte):

| variante | sid | dano | deslocamento | alcance |
|---|---|---|---|---|
| fraco (1020) | 50 | 18 | **0 px** | acerta a 80 px, erra a 100 px |
| forte (1025) | 51 | 20 | **0 px** | idem |

O Rugal ficava plantado e acertava de longe. Nenhuma locomoção, e o contato
era um knockdown único.

## Causa

A origem é um rush:

- `1020` (fraco) / `1025` (forte): só o aquecimento, sem `Clsn1`.
- `1021` / `1026`: **um elemento invisível** (`sprite -1`) de 8 / 15 ticks com
  o único `Clsn1` da cadeia (`-38,-121,30,1`), `velset x = 32` (fraco) / `30`
  (forte) em `time = [0,8]` / `[0,15]`, zerado em `AnimElem 2`.
- `1022` / `1027` (estados da vítima): cinco elementos de dreno (`-32` cada).

O achatamento em `tools/remaining_specials.py` (`STRIKES`) descartava
elementos com `sprite -1` (`if g<0: continue`). Consequências:

1. o `velset` do rush ficou órfão — o `instalar` só grava o `velset 0,0` da
   raiz, então `ActTab` saiu com `(0,5,0,0)` e nada de locomoção;
2. sem nenhum quadro com caixa visível, `offensive` ficava `None` e o
   *fallback* pintava uma caixa de 77 px (`-12..70`) no penúltimo quadro —
   a pose de recuperação. Daí acertar de 80 px parado.
3. o estado `1030` (helper de guarda que a origem cria no bloqueio, AIR 1027,
   todo invisível) estava na lista de fases: não somava quadro algum, mas
   fornecia o `HitDef` para a linha final (por isso `hitflag M` em vez do
   `MAF` do rush de verdade).

## Correção — commit 1 (locomoção + janela autoral)

- `KEEP_INVISIBLE`: cadeias cujo único `Clsn1` mora num elemento invisível.
  O elemento passa a ser emitido com o **sprite anterior** (semântica MUGEN
  de `sprite -1`), com a duração autoral (até 16 ticks) e a caixa autoral.
  Elemento invisível **sem** caixa continua descartado, para o clipe de helper
  não virar rabo estático.
- `LUNGES[('omegarugal',1020)] = (12, 32, 0, 13, ())` e
  `[('omegarugal',1025)] = (15, 30, 0, 16, ())`: `velset` na entrada do
  elemento de contato e zerado no seguinte. O `velset` não-zero liga sozinho
  o `FlagsTab` bit12, então `StSpecial` não pina `F_VX`.
- `STRIKES` de 1020/1025 sem o estado `1030` (helper de guarda).

Resultado gerado (verificado chamando `repair()` fora do build):

- sid 50: 19 elementos; elemento 12 com 8 ticks e caixa `(-38,-121,30,1)`,
  `velset 32` no 12 e `0` no 13;
- sid 51: 22 elementos; elemento 15 com 15 ticks e a mesma caixa,
  `velset 30` no 15 e `0` no 16.

O `BodySep` do motor segura o corpo a 24 px do adversário mesmo a 32 px/tick,
então o dash fecha a distância e para na frente — não atravessa. O elemento
mantém o `Clsn2` vazio da origem, ou seja o rush é invulnerável, como no
fonte.

## Correção — commit 2 (captura + dreno)

Com o rush andando, o contato ainda era um knockdown único. A origem entrega a
vítima a `1022`/`1027` (`p2stateno`), que drenam `-32` em cada um dos cinco
elementos enquanto Rugal termina o clipe do rush.

O port já tinha a máquina para isso: `ARCADE_RUSHES` (usada por Yashiro, Chris
e Joe) monta um estado sintético que **prende** a vítima (`p2state 76`), toca
um clipe do atacante com contatos em tempos fixos e devolve a vítima ao vôo de
arremesso no fim. Entrou uma entrada para cada força:

| sid | captura | estado sintético | slot | clipe | dreno |
|---|---|---|---|---|---|
| 50 | 3 | 23122 | 103 | 65322 (AIR 1021 elems 2..7) | 5 × 3 = 15 |
| 51 | 4 | 23123 | 104 | 65323 (AIR 1026 elems 2..7) | 4 × 3 + 4 = 16 |

Total continua 18 / 20 (captura + dreno), então o balanço do golpe não muda:
o que muda é a entrega — em vez de um knockdown à distância, a vítima é
segurada na frente e a barra desce em cinco passos.

Detalhes que o gerador resolve sozinho:

- `active` da linha de captura continua no elemento de contato autoral (13/16);
- `p1mugen` é o estado sintético e resolve para o slot 103/104, que é
  `S_EXT_GRAB` — é o que mantém `StVictimHeld` segurando a vítima;
- o bind é `(28, 0)` — vítima 28 px à frente, no chão;
- o clipe é feito dos cels de recuperação do próprio Rugal, sem arte nova;
- o último evento é `op4 arg 77` (`S_VTHROW`), então a vítima é solta e cai.

## Verificação

`tools/tests/test_vanishing_rush.py` roda sem build: parseia CNS/AIR, chama
`remaining_specials.repair` e `arcade_rush_captures` e confere

- o `velset` de entrada e de saída do rush e o `FlagsTab` bit12;
- a duração e a caixa (`-38,-121,30,1`) do elemento ativo, sem a caixa larga
  de fallback e sem o helper de guarda na timeline;
- a captura (`p2state 76`, `p1mugen` no slot 103/104, dano, `fall=0`);
- o bind, os cinco drenos e a soltura em 77;
- que captura + dreno somam o total antigo (18/20).

**Nenhuma ROM foi recompilada nesta alteração.** A conferência em jogo fica
para o próximo build — os pontos a olhar são o dash parando na frente do
adversário, o rugal segurando a vítima durante o clipe de recuperação e a
soltura no fim.

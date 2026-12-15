# Iori: Ya Otome e Ya Sakazuki (15/12/2026)

Dois ajustes no Iori: o super de agarramento (八稚女 / Ya Otome, slots 85/86)
e o super de projétil (裏百八式・八酒杯 / Ya Sakazuki, slots 106–108).

## 1. Ya Otome (85/86): não avançava e travava quando errava

### Fonte (CNS `Iori_SNES.cns`)

| Estado | Dados |
| --- | --- |
| 3000 (弱) | `VelSet x = 9` em `AnimElem = 6`; `AfterImage` no elemento 6; `HitDef` com `AnimElemTime(6) >= 0`; `ChangeState` para 3001 quando `AnimTime = 0` |
| 3010 (強) | idêntico (mesma `VelSet`, mesmo `HitDef`) |
| 3011 | `VelMul x = .9` por tick (desacelera) e `ChangeState` para 0 no `AnimTime = 0` |

O avanço do golpe é a `VelSet x = 9` do elemento 6 — é ela que empurra o Iori
para frente durante o corte.

### Causa (duas)

1. **Não avançava:** o `POST_CAL_VEL` tinha `"iori": {85: (5, 6)}`. Essa tabela
   *descarta* as linhas `op5` (VelSet) extraídas do CNS e injeta um passo
   limitado a 5 px/tick por 6 ticks **a partir do elemento 0**. Perto do
   oponente o `BodySep` come esse passo, então o golpe parecia plantado. O
   forte (3010) não estava na tabela e já usava a linha da fonte.
2. **Travava quando errava:** o `TransTab` não tinha linha de fim de animação
   para 85/86. O estado 3000 sai para 3001 no `AnimTime = 0`, mas 3001 não tem
   slot no port, então a linha kind 0 nunca foi emitida. Como as linhas de
   `extra_trans` entram no `TransTab` *depois* do passe que cria o
   "fim de animação → 0" automático, o estado 85 ficou só com a linha de
   MoveHit (`85 → 87`). Sem linha kind 0, o `TransLive` considera o estado
   "vivo" e o `AnimTick` congela no último frame — até o round acabar ou o
   Iori levar um golpe.

### Correção

- Removida a entrada `iori` do `POST_CAL_VEL` (a linha da fonte manda: 9 px/tick
  a partir do elemento 6, igual ao 3010).
- `extra_trans` ganhou `(85, 0, 0, 0)` e `(86, 0, 0, 0)`: fim de animação
  volta para o neutro, como o 3011 da fonte (que só acrescenta um desaceleração).

Os dois botões (fraco e forte) entram no mesmo slot 85 — o CMD do pacote manda
QCFx2+P fraco e forte para 3000/3010, e o port resolve os dois em 85. Por isso
a correção vale para os dois; o slot 86 fica pronto caso a tabela de comandos
seja separada depois.

Antes (build de 16:34, Iori x Kyo a 120 px): estado 85 congelado no frame 8 a
partir do tick 44, com 15 px de deslocamento total e sem retorno ao neutro.

### Tabelas geradas (estático, `tools/build_fight.py`)

`ActTab` do 85 idêntico ao do 86 (o forte já vinha certo):

```
elem 0 op 30 arg 28     ; SuperFreeze
elem 5 op 5  arg 9      ; VelSet x = 9 (a linha da fonte voltou)
elem 5 op 11 arg 0      ; fim da invencibilidade
t0     op 7  arg 64     ; som
t0     op 11 arg -1     ; invencibilidade
```

`TransTab`:

```
85 -> 87 kind 3         ; MoveHit: entra no rush 3020
85 -> 0  kind 0         ; fim de animacao: volta ao neutro (novo)
86 -> 0  kind 0         ; idem (novo)
```

A tabela de velocidade de entrada (`EVelTab`) continua `0,0` para 85/86/87,
então os 9 px/tick não vazam para o rush depois do acerto.

## 2. Ya Sakazuki (106/107/108): projétil preto e sem a segunda animação

### Fonte

| Estado | Dados |
| --- | --- |
| 3100 / 3110 / 3150 | invocação: `anim = 3100` (2 frames), `SuperPause` 28, `ChangeState` para 3101/3105 no `AnimTime = 0` |
| 3105 | liberação: `anim = 3102`, Explods e `Helper` → 3120 |
| 3120 → 3121 | o projétil: corpo com `anim = 3105` — 4 frames: `3101,1` 44x19 (1 tick), `3101,2` 75x71 (2), `3101,3` 121x100 (2), `3101,4` 46x235 (47) |

Ou seja: a coluna de fogo **é** o corpo do projétil e tem 4 poses (a erupção
cresce até a coluna).

### Causa do preto

As peles do efeito usam os índices **65..75** da sheet `3101`.
`PROJECTILE_SOURCE_PALETTES["iori"] = 4` existe para a chama do Yami Barai
(índices 17..25, que na paleta 4 é o degradê magenta→roxo), mas a paleta 4
tem **`0,255,0` (chroma key)** em 65..75. O remapeamento jogava todo o
projétil para o slot mais próximo do verde na paleta compartilhada —
`(65,41,57)`, praticamente preto. Daí a coluna preta.

### Causa da animação faltando

O clip alternativo do projétil (`PROJECTILE_ALT_EFFECTS["iori"]`) compilava
**só** o frame 3 (`3101,4`, a coluna), com 20 ticks. A erupção (frames 1 e 2
do `3105`) nunca era desenhada e o golpe ficava com uma pose única.

### Correção

- `projectile_source_color` agora cai numa paleta de fallback por personagem
  (`PROJECTILE_SOURCE_PALETTE_FALLBACK = {"iori": 14}`) quando o índice lido
  está em chroma key/preto. A paleta 14 é o degradê violeta/branco das chamas
  do grupo 6110 (as explosões do próprio Iori).
- Dois índices dessa paleta (65 e 67) são **marrons** no meio do degradê
  (banco intercalado do SFF convertido); ficam presos no violeta a que
  pertencem em `PROJECTILE_SOURCE_INDEX_OVERRIDE`.
- O clip alternativo passou a compilar os três poses do `3105`
  (`frames: (1,4), (2,6), (3,24)`) com `per_frame_atlas`: cada pose tem sua
  própria página de 2 KiB, então a coluna mantém o tamanho em vez de sofrer o
  downscale de um atlas compartilhado.

### Verificação estática (compilando o clip com a tool, sem build)

```
action 3105 frames 3 chr bytes 6144
  frame 0: ticks 4  cells 24 unique 15 dx -24..8  dy -119..-7
  frame 1: ticks 6  cells 24 unique 15 dx -24..8  dy -128..-16
  frame 2: ticks 24 cells 24 unique 15 dx -23..9  dy -128..-16
```

Cores do pilar depois do fallback (índices 65..75 → slots da paleta de
projéteis): violeta escuro `(74,32,123)`, violeta médio `(148,90,205)`,
violeta claro `(180,131,230)` / `(213,189,246)` e branco no núcleo — antes
tudo caía em `(65,41,57)`.

# Ajustes finais: select SNES, arremesso do Benimaru, IA do Orochi e fogo do Chris (15/12/2026)

## 1. Pontos diagonais no player select (só em FIGHTER SCALE = SNES)

**Reproduzido no core headless:** no select, escrevendo `SNES_HOLD = 200`
(o valor que o `StagePick` deixa no round em modo SNES), depois de ~200
presents apareciam listras diagonais de pontos sobre a tela toda — igual ao
print enviado.

Causa: `SuperFxPresent` decrementa `SNES_HOLD` a cada present e, quando ele
chega a zero, faz `TM = $17` (BG1+BG2+BG3+OBJ) — correto para o começo de um
round. Mas o *select* é apresentado pelo mesmo caminho, e o contador pode
sobrar do round anterior: quando expira na tela do select, o **BG3 (o mapa do
HUD da luta, que continua na VRAM)** passa a aparecer por cima dos retratos.
O deslocamento por linha vem do HDMA do "HUD shift", o que transforma o
padrão em diagonais.

Fix:
- `ShowSelect` zera `SNES_HOLD` ao entrar (junto com NMI/HDMAEN/force-blank).
- `SuperFxPresent` só liga o `TM = $17` quando `gamestate` é 1, 2 ou 4 (round).

Verificado: com `SNES_HOLD = 200` forçado no select, o contador chega a zero e
a tela continua limpa.

## 2. Benimaru: recuperação do arremesso

Medido no ROM: o adversário arremessado voa 12 ticks, cai em `S_DOWN` e ficava
**60 ticks deitado** (`LIEDOWN`) + 26 de levantar = 86 ticks até o neutro.

Fix: o pouso do arremesso (`StVictimThrow`) usa `THROWDOWN = 30` ticks; o
knockdown de golpe normal continua com `LIEDOWN = 60`.

Verificado: **56 ticks** do chão até o neutro (era 86).

## 3. IA do Orochi: mais supers e MAX

O Orochi não tinha linha em `AI_TUNING` (caía no perfil genérico). Nova linha
com `AI_PF_BOSS`:

```python
"orochi": (10, 70, 250, 230, 240, 230, 240,
           AI_PF_PRESSURE | AI_PF_METER | AI_PF_ADAPT | AI_PF_BOSS),
```

`AI_PF_BOSS` fixa `spec`/`super_rate` em 255 e faz **metade** das janelas
neutras tentarem um super; `AI_PF_METER` deixa ele gastar um stock no MAX.

Verificado na tabela gerada (`ai_tables.inc`):

```
orochiAiTab: .db 8,2,250,230,255,255   ; count,style,aggr,def,spec,super
```

## 4. Orochi Chris: fogo das mãos

Fonte: estado 0 mantém um `Explod` (`anim = 2`, `pos = -1,0`,
`bindtime = -1`, `ownpal = 1`); a anim 2 é **um** cel de 56x49 com as duas
chamas, com eixo acima das mãos.

Dois problemas no port:

1. **Posição**: os dois "SparkMax" estavam em `-20,-48` e `26,-48` (na
   cintura, abaixo das mãos). Agora ficam em `-12,-58` e `14,-58`.
2. **Só aparecia no começo do round**: as linhas ficavam no elemento 0 do
   idle e o clipe de idle do port tem `loopstart = 0` com 16 quadros, mas na
   prática só a *entrada* do estado dispara as linhas (é o que se vê no print:
   o fogo aparece no começo e some). Agora as linhas ficam nos elementos 0
   **e** 1, com `ttl = 48` (o clipe tem 48 ticks), para o fogo também ser
   renovado no meio do ciclo.

A arte continua sendo a faísca compartilhada com `attr 0x34` (paleta mágica
= rampa violeta): compilar o cel da fonte como explod próprio estourou a
página compartilhada de explods (`spark: page 1 cell pool exceeds 16 slots`).

## 5. Takuma: MAX Haoh Shikouken (3220) ligado

O estado 3220 estava ligado ao slot 87, mas só pela regra do CMD do pacote,
cuja entrada é de "modo EX" (`var(1) = 1/2`) com o movimento
`F, B, D, F + X+Y` — impossível de fazer no controle. Além disso o custo saía
como 1 stock (o extrator leu só o `poweradd` do cabeçalho).

Agora:

```python
{"name": "HAOH_MAX", "label": "HAOH SHIKOU KEN MAX",
 "state": 3220, "posture": 3, "time": 30,
 "elems": [(2, 0), (6, 0), (4, 0), (2, 0), (6, 0), (4, 0), (0, 3)]},
```

QCFx2 + Y+X, com prioridade na frente dos Haoh fraco/forte, e custo de
**2 stocks** (`pow_override[87] = -2000`, como no `PowerAdd` da fonte).

## 6. Orochi Chris: brilhos das mãos — mais altos e púrpuras

Os dois brilhos do idle estavam em `y = -58` (o usuário via na altura do
joelho). Subiram para `y = -70`, mantendo `x = -12 / +14` e o `ttl = 48`.

E agora usam a **arte da chama da fonte** (`ChrisHand`, o cel 56x49 da anim 2)
em vez da faísca branca/amarela: a página de explods está cheia (16/16), mas a
página de *sparks* tinha 1 célula livre, então o cel entra a 1/4 de escala
(14x12 = 1 célula) e usa `attr 0x34` (paleta mágica compartilhada = a mesma
rampa violeta do projétil):

```
idx 16..18 branco -> slot 1   (núcleo)
idx 19..21        -> slot 11  (213,189,246)
idx 22            -> slot 3   (180,131,230)
idx 23..25        -> slot 14  (148,90,205)
idx 26..28        -> slot 15  (74,32,123)
```

Verificado no build: `spark: hit page 16/16 cells` (coube exatamente) e o
`ChrisHand` compilado.

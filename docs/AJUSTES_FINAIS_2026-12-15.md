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

## 7. Orochi Chris: as chamas só existem na pose parada

As labaredas subiam e desciam durante a luta porque o explod do port não é
"preso" ao lutador (o `Explod` da fonte usa `bindtime = -1`, que o motor não
tem): o brilho nasce na posição dos quadros do momento e fica parado enquanto
o corpo balança, anda ou é empurrado. Com `ttl = 48` ele ainda sobrevivia ao
primeiro golpe e continuava queimando no lugar.

Agora cada brilho dura **12 ticks** e é reemitido nos elementos 0, 4, 8 e 12
do idle (o clipe tem 16 quadros x 3 ticks = 48). Resultado:

- some assim que o Chris sai do idle (o `ttl` expira em 12 ticks);
- volta só quando ele entra de novo na pose parada;
- como é reemitido 4x por volta, ele reencaixa na posição atual do corpo.

## 8. Takuma: os três Haoh Shikouken do MAX Ranbu acertam

O MAX Ryuuko Ranbu (3020 -> 3022 -> 3023) dispara **três** Haoh Shikouken
(a fonte spawna o helper 3055 nos elementos 3, 8 e 14) e o port já disparava
os três — mas só o primeiro acertava: o ProjTab do sid 103 estava marcado com
o *trip knockdown* (`damage | 0x80`), então o primeiro tiro derrubava o
adversário (`S_DOWN`, 60 ticks deitado) e os outros dois passavam por cima do
corpo no chão.

Na fonte o tiro é um acerto **de pé**: `ground.velocity = 0`,
`ground.hittime = 17` e `air.fall = 1` — só quem já está no ar cai.

Correção:

- `PROJECTILE_KNOCKDOWN["takuma"] = (68,)` — o knockdown fica só no
  finalizador do Ranbu DM (que é um tiro só).
- cada um dos três tiros passou de 18 para 8 de dano (x3 contatos) para o
  total do super continuar o mesmo.

Medido no ROM (distância 24, 40, 56 e 88 px): **3 contatos do 103** (antes 1),
9 de dano cada, super inteiro em **106** de dano, e o adversário cai
(`S_DOWN` -> levanta) no fim, como antes. O Ranbu DM (sid 68) continua
derrubando com o tiro único.

## 9. Orochi Chris: chamas assadas no sprite (sem explod nenhum)

> **Substituído em 29/12/2026:** ver a seção "Idle do Orochi Chris e da Orochi Shermie pelos GIFs", no fim deste documento.

As labaredas continuavam aparecendo fora do idle e a movimentação ficava
lenta porque cada explod reemite a página de *sparks* (2 KiB) e o port não
prende o efeito ao corpo (o `bindtime = -1` da fonte não existe no motor).
A solução foi tirar o efeito do runtime:

- o cel da chama (anim 2, 56x49, 16 quadros) é **composto sobre os 16 quadros
  do idle** no build, na mesma posição da fonte (`pos -1,0`, eixo a eixo),
  virando um metasprite por quadro (`bake_effect`);
- **nenhum** explod é emitido para o estado 0 (as quatro linhas de
  `explod_override` e o registro `ChrisHand` da página de sparks foram
  removidos, então a página voltou a ter uma célula livre).

Custo: um metasprite por quadro do idle; zero trabalho por tick e zero
upload de página de efeito ao andar.

Como a paleta de 15 cores do Chris não tem violeta, o slot **11** (que era um
bucket duplicado do slot 9, mesma cor `(115,24,0)`) passa a carregar o violeta
`(196,148,250)`: o figurino não muda de tom e a chama assada fica com o mesmo
roxo do projétil.

Achado no caminho: o cel assado já carrega índices da paleta final, mas o
emissor rodava de novo o remapeamento de paleta sobre ele. Num lutador com
mais de 15 cores o `palidx` é indexado por *cores de origem*, então nenhum
centróide da paleta era encontrado e o cel saía **transparente** — era por
isso que o Chris ficava invisível com os quadros assados. Agora esses cels
(`baked_cels`) mantêm a identidade no emissor. Os *tweens* ficaram como
estavam de propósito: consertá-los também estouraria o banco de 64 KiB do
Vega (`('meta', 'vega'): 66959 bytes do not fit one 64 KiB bank`).

## 10. Orochi Shermie: raios assados no idle

> **Substituído em 29/12/2026:** ver a seção "Idle do Orochi Chris e da Orochi Shermie pelos GIFs", no fim deste documento.

Mesma técnica das chamas do Chris.  Antes eram 13 linhas de explod (um raio
por elemento do idle, trocando de lado/altura a cada 28 ticks), com o mesmo
problema: o efeito não é preso ao corpo, some tarde e cada disparo reemite a
página de sparks.

Agora o raio (sprite 1630,0 do próprio pacote) entra nas **52 cels do idle**:
três raios por quadro, girando por uma lista de 13 posições (passo 5 e 4 mod
13, sempre distintas), com espelhamento alternado para o desenho não repetir
lado a lado.  A cada quadro o conjunto muda, então lê como faísca elétrica
correndo em volta do corpo.

- `bake_effect` ganhou o formato `layers` (sprite + escala + lista de posições
  + raios por quadro), que é o que o Chris usa na forma simples (`anim`/`pos`);
- o raio é desenhado a 1/2 (32x47, 6 células) em vez de 1/6 (11x16), então
  aparece de verdade;
- o registro `ElecArc` saiu da página de sparks (`spark: misc page 15/16`,
  antes 16/16).

Paleta: o raio é ciano/azul e a paleta dela não tem nenhum dos dois.  Os slots
**2** e **4** (quase pretos, com 1 e 2 cores distintas em todo o pacote, contra
centenas/milhares dos vizinhos) viraram ciano claro `(176,240,248)` e azul
`(32,160,232)`; os pouquíssimos pixels que usavam esses tons caem no slot 1,
que é praticamente a mesma cor.

De quebra, o eixo Y do bake foi corrigido: o `pos` do explod é (x direita,
y **para cima**), mas o composto usa linhas crescentes para baixo — sem isso
os raios eram estampados abaixo dos pés.

## Idle do Orochi Chris e da Orochi Shermie pelos GIFs (29/12/2026)

O sid 0 dos dois vem de `assets/Orochichris.gif` (24 quadros, 86 ticks) e
`assets/Orochishermie97.gif` (77 quadros, 67 desenhos, 372 ticks), lidos por
`load_idle_gif` (`idle_gif` na configuração do personagem). O corpo dos GIFs é
o mesmo desenho do pacote, com chama e raio já compostos; `bake_effect` e
`palette_force` saíram do código.

- `idle_gif.body` leva cada cor de roupa do GIF ao slot que os outros quadros
  usam para aquele tom; o que sobra é efeito e só pode cair em `effect_slots`.
- `palette_fixed` fixa os 15 slots do lutador inteiro. O `palette_force` do
  Chris tinha tomado o slot do vermelho `(194,32,64)`: a camisa saía laranja
  em todos os quadros.
- `palette_recolor_donor` da Shermie tinha quatro índices trocados (244, 245,
  246 e 255): corrida e esquiva saíam de cabelo preto e roupa chapada.

Na escala SNES todos os desenhos aparecem. Na ARCADE, os raios da Shermie
duram 2 ticks e nem todo upload de 3 KiB termina a tempo: 7 dos 67 desenhos
não apareceram contra o Chris e 17 no espelho. O motor segura a pose anterior.

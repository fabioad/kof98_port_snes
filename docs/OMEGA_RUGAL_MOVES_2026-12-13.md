# Omega Rugal — varredura dos 17 golpes (13/12/2026)

Varredura estado a estado da CNS/CMD de origem contra o mapa de golpes do
port. A causa da maioria dos golpes "quebrados" é sempre a mesma: são golpes
**multi-estado** e o port só mapeava o estado raiz. A raiz costuma ser a
pose de carga, sem `HitDef` e sem `Clsn1`; o ataque mora no estado seguinte.
Sem o estado seguinte no mapa, a cadeia `ChangeState` era descartada e o
golpe morria na pose de carga.

O port já tinha dois mecanismos para isso, e é neles que as correções entram:

* `tools/remaining_specials.py` → `STRIKES[name][raiz] = (estados..., dano)`:
  achata uma cadeia de golpes em uma única ação nativa (sequência de poses,
  um contato).
* `tools/remaining_specials.py` → `GRABS[name][raiz] = (captura, estados, dano)`:
  para golpes de agarrão — o contato captura (`p2state = 76`), a vítima fica
  presa e a sequência de socos roda na ação sintética.

## Tabela

`sid` = slot do port, `estado` = Statedef da origem, `anim` = AIR usada.
"wired" = como o golpe está montado depois desta rodada.

| sid | golpe | entrada (CMD) | estado | anim | mecanismo | status |
|---|---|---|---|---|---|---|
| 48 | Dark Genocide (fraco) | `F,D,DF + a` (dark_a) | 1000→1001→1002→1003 | 1000/1001/1011/1002 | **STRIKES 1000** (novo) | 3 poses, 1 contato (50) |
| 49 | Dark Genocide (forte) | `F,D,DF + b` (dark_b) | 1005→1006→1007→1008 | 1000/1001/1008/1007 | **STRIKES 1005** (novo) | 3 poses, 1 contato (56) |
| 50 | Vanishing Rush (fraco) | `F,D,B + x` (BR1) | 1020→1021 | 1020/1021/1027 | **STRIKES 1020** (novo) | a raiz não tem caixa; agora bate (18) |
| 51 | Vanishing Rush (forte) | `F,D,B + y` (BR2) | 1025→1026→1030 | 1025/1026/1027 | STRIKES 1025 | ok desde antes |
| 52 | Gravity Smash (chão, fraco) | `D,DF,F + x` | 1040 (helper 7100) | 1030 | POST_CAL_PROJS 52 | projetil a 1 px/tick |
| 53 | Gravity Smash (chão, forte) | `D,DF,F + y` | 1045 (helper 7100) | 1030 | POST_CAL_PROJS 53 | projetil a 1 px/tick |
| 54 | Dark Barrier (fraco) | `D,DF,F + a` | 2000 (helper 2003) | 1060 | helper | barreira/absorção, 1 pose |
| 55 | Dark Barrier (forte) | `D,DF,F + b` | 2002 (helper 2005) | 1060 | helper | idem |
| 57 | Kryzalid Striker | `D,DF,F + select` | 2899 (helpers 2900/3010) | 195 | helper | invocação |
| 59 | Gigantic Press (fraco) | `D,F,D,B + x` (press) | 1070→1071→1072/1073 | 1040/1041/1042/1043 | GRABS 1070 | agarrão + flurry (38) |
| 60 | Gigantic Press (forte) | `D,F,D,B + y` | 1085→1086→1072/1073 | 1040/1041/1042/1043 | GRABS 1085 | agarrão + flurry (42) |
| 61 | Gigantic Press (MAX) | `D,F,D,B + z` | 1090→1091→1072/1073 | 1040/1041/1042/1043 | GRABS 1090 | agarrão + flurry (48) |
| 62 | Destruction Omega | `D,F,D,F + b` (omega) | 2100 (helpers 2101/2110) | 1070 | HitDef próprio | bate; o multi-hit vem dos helpers |
| 63 | Destruction Omega (MAX) | `D,F,D,F + a+b` | 2200 (helpers 2201/2207) | 1070 | HitDef próprio | idem |
| 64 | Rugal Execution (RE) | `QCFx2 + P` (arcade) / `D,F,D,F + x` | 2300→2301→2302→2303 | 1090/1091/1097/1098 | **GRABS 2300** (novo) | agarrão + flurry + pose final (38) |
| 65 | Rugal Execution MAX | `D,F,D,F + x+y` (REMAX) | 2400→2401→2402/2403 | 1090/1100/1097/1098 | GRABS 2400 | agarrão + flurry (38) |
| 82 | Gravity Shot (projétil) | — (nasce do 1040) | 7100 | 1358/1357 | POST_CAL_PROJS 82 | 1 px/tick |
| 83 | RE "fling" | `D,F,D,F + y` (RE2) | 8000 | 8000 | **cmd_extra RE2** (novo) | contato pesado (40) |
| 87 | Jibaku (autodestruição) | `F,B,F,B,D,F + x+y` | 6000 (helpers 6002) | 1346 | STRIKES 6000 | ok desde antes |
| 107/108 | Gravity Smash (ar) | `F,D,B + x/y` (air) | 1050/1055 | 1032 | POST_CAL + caixa pintada | mergulho com caixa em todos os quadros |
| 109 | Rugal Execution L | — | 2310→2311 | 1090/… | sem comando | inalcançável (não há entrada na CMD) |
| 112 | RE finisher | — | 8005 | 8005 | sem comando | inalcançável (o 8000 não tem `ChangeState` para ele) |

## O que mudou nesta rodada

1. **Rugal Execution (RE)** — o golpe é um agarrão, não um strike: o `HitDef`
   de 2301 tem `p1stateno = 2302` e `p2stateno = 2304`. A vítima fica presa,
   2302 (anim 1097) amarra e drena vida enquanto o rush toca, e 2303
   (anim 1098) é a pose final de braços cruzados. Entrou como
   `GRABS["omegarugal"][2300] = (2301, (2302, 2303), 38)`.
   A entrada já existia e funcionava (`ARCADE_COMMANDS`:
   `QCFx2 + P` → sid 64), e a própria CMD de origem também tem
   `~D, F, D, F, x` → 2300. O que faltava era a continuação.
2. **Dark Genocide** — 1000/1005 viraram timelines achatadas
   (1001/1002 e 1006/1007 são os contatos que faltavam).
3. **Vanishing Rush fraco** — 1020 não tem caixa nenhuma na sua ação; o
   contato está em 1021. Agora 1020 é `(1020, 1021, 1030)`.
4. **RE2** — a segunda entrada da origem (`~D, F, D, F, y`) não tinha regra
   nenhuma, então sids 83/112 (clipes 8000/8005, que já estavam no mapa com
   HitDef calibrado) eram peso morto. Agora `D,F,D,F + y` dispara 8000.
5. **Código morto removido** — o `cmd_extra` "RE_RUSH" apontava para 8000 e
   terminava no modificador R (token `z`), então nunca casava com o botão de
   soco; ele também seria varrido antes do REMAX (`x+y`) e roubaria o MAX.
   A entrada foi removida — o RE usa as regras que já existiam.

## Rugal tradicional

| sid | golpe | estado | anim | mecanismo | status |
|---|---|---|---|---|---|
| 62 | Vanishing Rush (fraco) | 1600→1601→1602 | 1600/(1 quadro invisível)/1602 | **STRIKES 1600** (novo) | bate (24) |
| 63 | Vanishing Rush (forte) | 1610→1611→1602 | 1610/(invisível)/1602 | **STRIKES 1610** (novo) | bate (28) |
| 64 | Double Tomahawk (fraco) | 1100→1101→1102 | 1100/1102/1105 | **STRIKES 1100** (novo) | bate (20) |
| 65 | Double Tomahawk (forte) | 1110→1111→1102 | 1100/1102/1105 | **STRIKES 1110** (novo) | bate (24) |
| 50/51 | Genocide Cutter | 1200/1210 | 1200/1210 | 3 HitDefs da origem | ok; caixa alargada em `fdbcafe` |

Os quatro golpes acima eram **mudos**: a raiz só tem a pose de carga (sem
`Clsn1`) e o ataque está no estado seguinte. As ações 1102, 1105 e 1602
tinham sido removidas do `Rugal.air` no import (o `trim_air` só mantém ações
referenciadas pelo mapa); elas voltaram do `Rugal.air.orig` — 15 cels novas,
todas do grupo 1100/1600 que já estava no pacote.

`1200/1210` (Genocide Cutter) **não** foram achatados de propósito: a origem
tem três `HitDef` (três contatos) dentro do próprio estado, e o achatamento
os substituiria por um contato só.

## Pendências conhecidas

* **Barreira (2000/2002) e Destruction Omega (2100/2200)**: o efeito/ataque
  vem de helpers. O port desenha a pose e o `HitDef` próprio, mas o
  multi-hit dos helpers não roda — precisa de captura no emulador para
  decidir se vale sintetizar contatos.
* **2310 (Rugal Execution L) e 8005**: continuam sem entrada. 8005 só faria
  sentido se o 8000 tivesse um `ChangeState` para ele, o que a origem não
  tem (o 8000 sai para 8004/0).
* **Gravity Shot manual**: existe um `cmd_extra` (`QCF + R`) apontando para o
  estado do projétil (7100). É um extra do port, não da origem; ficou como
  estava.

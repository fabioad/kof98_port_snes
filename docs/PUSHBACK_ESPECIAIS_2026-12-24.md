# Empurrão dos especiais e supers (24/12/2026)

Pergunta: ainda há golpes do elenco clássico que empurram o oponente até o
fim da tela? Havia, por dois motivos; os dois foram corrigidos.

## Como foi medido

- Port: `tools/probe_special_push_headless.py` digita cada comando dos 38
  lutadores a três distâncias, no acerto e na defesa, e segue a vítima em
  coordenadas do cenário. `--check` é o teste de regressão.
- Arcade: registros por quadro do MAME (`work/neogeo/umfe/*_sp.log`).

## Causas e correção

1. **Defesa.** `StGHit` desliza a vítima em velocidade constante, e os
   especiais usavam a velocidade crua do CNS, escrita para o atrito do MUGEN:
   10,5 px × 16 quadros = 168 px. No arcade um contato defendido empurra
   63 px, ou 29 px em alguns golpes fracos. `limit_special_pushback`
   (`tools/build_fight.py`) dimensiona a velocidade para 63 / 29 px. A lista
   dos fracos vem de `tools/neogeo/special_push.py`
   (`tools/umfe_special_push.json`). Empurrões lentos, dos golpes de vários
   acertos, ficam como estavam. O giro forte do Billy (59) tem alvo de 25 px
   por contato.
2. **Lançamentos longos.** Brian (50, 51, 52), Chin (58) e Chizuru (52, 56)
   lançavam a vítima por 220 a 450 px. O voo passou para 143 px, mais o
   quique, como nas outras derrubadas. O arcade fica em 160 a 184 px.

No canto, `GuardCornerRecoilFar` calculava o recuo do atacante com 6 quadros
da velocidade antiga. `GuardSlideSized` reconhece os empurrões dimensionados
e devolve o deslize inteiro (63 / 29 px).

Vale para todos os lutadores. Os convidados não existem no arcade: a defesa
deles usa os 63 px de um especial comum, e os lançamentos longos do Krauser
(48, 49) e do Orochi (52, 53) também passaram para 143 px.

## Resultado

Elenco do KOF '98 (508 golpes defendidos, medidos antes e depois):

| | Antes | Depois |
|---|---|---|
| Vítima anda 90 px ou mais | 272 | 89 |
| 90 px ou mais além do avanço do atacante | 205 | 40 |
| Pior caso além do avanço | 188 px | 146 px |
| Lançamento do Brian (50 / 51 / 52) | 288 / 321 / 223 px | 168 / 168 / 164 px |

Convidados (275 golpes defendidos):

| | Antes | Depois |
|---|---|---|
| Vítima anda 90 px ou mais | 151 | 72 |
| 90 px ou mais além do avanço do atacante | 100 | 21 |
| Pior caso além do avanço | 183 px | 129 px |
| Lançamento do Krauser (48 / 49) | 275 / 314 px | 168 / 168 px |

O lançamento do Orochi não foi medido: o teste não consegue digitar os golpes
dele.

O que sobra acima de 90 px são, na maioria, sequências de vários contatos (Clark 48,
quatro contatos, 146 px; no arcade, sequências de 2 ou 3 contatos ficam entre
91 e 157 px).

## Não mudou

- Alguns golpes que no arcade deixam a vítima de pé (28 ou 62 px) derrubam no
  port: Chang 50, Heidern 50 e 51, Kim 50, Saisyu 54 e outros. A distância
  é a de uma derrubada normal; mudar a reação alteraria os combos.
- Magias defendidas empurram 18 px, menos que no arcade.

## Achado no caminho: baixo + botão no mesmo quadro

Na primeira montagem completa com a leitura nova de comandos, apertar baixo e
um ataque no mesmo quadro só agachava. `InputStateFar` descarta o botão
pendente quando um golpe normal começa, mas a faixa testada (5 a 26) incluía
agachar, levantar e o preparo do pulo. Esses três estados saíram da faixa.
Teste: `tools/test_crouch_press_headless.py`.

## Achado no caminho: trio Orochi no Team Play

Na quinta luta, `CampOrochiRoute` sorteava personagens inexistentes (id 87) e
a introdução podia nunca terminar. `CampPickTeam2` volta com X/Y em 8 bits e o
trecho do trio é montado para 16: o `LDY #0` virava `LDY` + `BRK`. A entrada
`CampOrochiRouteFar` agora fixa os 16 bits e zera o byte alto de A; o sorteio
do Survivor recebeu a mesma proteção do byte alto.
Teste: `tools/test_team_order_headless.py`.

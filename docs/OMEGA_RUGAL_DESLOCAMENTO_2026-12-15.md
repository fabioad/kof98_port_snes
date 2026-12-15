# Omega Rugal — golpes que não deslocavam (15/12/2026)

Varredura dos 17 golpes do Omega Rugal: leitura da CNS (quais estados têm
`VelSet`/`PosAdd` de verdade) e medição no Snes9x headless (`attempt` do
`tools/audit_specials_headless.py` + sonda própria por tick).

## Medição (ROM de 15/12, antes destes commits)

| sid | golpe | origem | port | |
|---|---|---|---|---|
| 50/51 | Vanishing Rush | `velset x = 32`/`30`, 8/15 ticks | 0 px | corrigido em `docs/OMEGA_RUGAL_VANISHING_RUSH_2026-12-15.md` |
| 59/60 | Gigantic Press fraco/forte | `velset x = 9.2` (1071/1086) + `7` (1074) | step-in de 6 px/tick × 20 (retune), agarra até 160 px | ok |
| **61** | **Gigantic Press MAX** | mesma cadeia do 59/60 (1090→1091) | **0 px; whiff a partir de 80 px** | corrigido |
| **64** | **Rugal Execution** | `velset x = 9` por 17 ticks (~153 px) em 2301 | **0 px; agarrava até ~140 px parado** | corrigido |
| 65 | RE MAX | `velset x = 9` por 20 ticks (~180 px) em 2401 | idem | corrigido |
| 83 | RE fling (8000) | `posadd` 32+8+13 | 53 px | ok |
| 62/63 | Destruction Omega | `posadd x = 5` | +5 px | ok |
| 59/60/61 | *hold* do Gigantic Press | `velset x = 7` em 1074/1094/1096 | 0 px durante o hold | corrigido |
| 107/108, 109, 110/111 | versões aéreas / RE L | — | sem comando no `CmdTab` | inalcançáveis (fora do escopo) |

Observação: no 62/63 a queima-roupa o par anda ~36 px para trás. É o
`CornerRecoilFar` do motor (vítima no canto → recuo no atacante), não é
específico do Rugal, e o passo autoral de +5 px está presente (medido com a
vítima a 40 px ou mais).

## Correções

### 1. Gigantic Press MAX (`POST_CAL_VEL`)

```python
"omegarugal": {59: (6, 20), 60: (6, 20), 61: (6, 20), ...}
```

O MAX é a mesma cadeia (mesmo clipe `1041`, mesma corrida de 9.2 px/tick) e
era a única força sem o passo de aproximação — com a vítima a 80 px ele
errava enquanto o fraco e o forte conectavam.

### 2. Rugal Execution (`POST_CAL_VEL`)

```python
64: (9, 17), 65: (9, 20)
```

Valores da origem (`time = [0,16]` / `[0,19]` a 9 px/tick). O `op23` que o
`POST_CAL_VEL` emite libera o `BodySep` durante o dash; ao conectar, o estado
muda para o hold e o corpo para. Efeito colateral medido no port antigo e
eliminado: a caixa de captura (55..129 px à frente do corpo, pintada para a
posição *depois* do dash) agarrava de ~140 px e a vítima teleportava para o
bind 11 ticks depois (Kyo em x=220 saltando para x=140).

### 3. Hold do Gigantic Press (`HOLD_RUN`)

A origem continua andando com a vítima (1074/1094/1096 com `velset x = 7`).
Os clipes de hold achatados nunca recebiam velocidade (`LUNGE` só vale para
strike, não para hold). Entram `HOLD_RUN` + um parâmetro novo em `install`:

```python
HOLD_RUN = {('omegarugal', 1070): (5, 20), ('omegarugal', 1085): (5, 20),
            ('omegarugal', 1090): (5, 20)}
```

emitido como linhas de tempo na ação sintética:

```
(0x80|0,  5, 5, 0)   ; começa a andar
(0x80|20, 5, 0, 0)   ; para no fim da janela
```

5 px/tick é o mesmo retune do passo de aproximação (0.65 × 7), limitado a 20
ticks. O `velset` não-zero liga sozinho o `FlagsTab` bit12, então `StSpecial`
não pina `F_VX`; como o `ThrowBind` recoloca a vítima a partir do atacante a
cada tick, os dois corpos andam juntos.

## Nota: realocação de slot dos rushes

O commit do Vanishing Rush escolheu os slots 103/104 para as duas capturas.
No build completo do elenco esses sids já estão ocupados pelo próprio Omega
Rugal: 103 = follow-up aéreo (`_wire_followups`), 104 = linha do CMD (estado
244), 105/106 e 113/114 = timelines de agarrão, 107..112 = golpes aéreos
reativados. O `arcade_rush_captures` abortava com `rush slot 103 already
used` e derrubava a geração.

Agora, se o slot pedido estiver ocupado, o rush é realocado para o primeiro
slot livre da cauda estendida (115..121, depois 103..114), com log. No build
real as duas capturas caem em **115/116**; o teste
`test_no_collision_with_the_other_extended_slots` reproduz o conjunto ocupado
do pipeline (incluindo o 104) e falha se voltarem a colidir.

## Verificação

`tools/tests/test_omega_rugal_grabs.py` (roda sem build, lê as tabelas do
gerador):

- `POST_CAL_VEL` tem 59/60/61 iguais e o dash do RE/RE MAX com a distância
  mínima de 150 px e `vx` dentro do byte assinado;
- o hold sintético do Gigantic Press emite e limpa a velocidade;
- holds sem `HOLD_RUN` (ex.: RE 2302/2303) continuam sem linha de velocidade.

**Nenhuma ROM foi recompilada.** O que olhar no próximo build:

- o MAX do Gigantic Press agora alcança como o fraco/forte;
- o RE dá o dash antes de agarrar (e não agarra mais de 140 px parado);
- no Gigantic Press o Rugal arrasta a vítima para frente durante o hold (a
  vítima é segurada acima da cabeça, então o par desliza junto).

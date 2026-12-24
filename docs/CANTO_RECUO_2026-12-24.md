# Combos no canto: recuo do atacante quadro a quadro (24/12/2026)

## O problema

Com a vítima na parede, o soco forte do Kyo cancelado no Oniyaki falhava. O
port jogava o atacante os 63 px do golpe forte para trás de uma vez, no
quadro do contato, e o Oniyaki começava longe demais (87 a 99 px, contra 24 a
36 px no meio da tela). Com o soco fraco (28 px) ainda alcançava.

## O arcade

Medido no MAME com `tools/neogeo/umfe_probe.lua` e a vítima presa na parede
(x = 736):

- Nada se move durante a pausa do golpe.
- Depois, a cada quadro, o atacante recua exatamente o que a parede impediu a
  vítima de andar: 20, 14, 10, 7 px... a cada dois quadros, 63 px no total.
- Vale no acerto e na defesa, e também se a vítima só chega à parede no meio
  do escorregão (com 29 px de espaço, ela anda 29 e o atacante recua 29).
- Vítima lançada só devolve o primeiro quadro (12 px).
- O dono de uma magia não recua.

A distância entre os dois é sempre a mesma do meio da tela, então o que
combina lá combina no canto.

## No motor

`WallPushFar` (`src/engine/super_lock.asm`), chamada antes de mover um corpo
no chão (`Physics`) e no primeiro quadro de um lançamento (`ArcStepFar`).
`WallPushHitFar` / `WallPushMarkFar` marcam a vítima (`AP_WALL`) no acerto e na
defesa; `EnterState` limpa a marca. Um super que trava a vítima continua sem
recuo no acerto. `CornerRecoilFar`, `GuardCornerRecoilFar` e
`GuardSlideSized` saíram.

## Resultado

Soco fraco, soco forte e soco forte agachado cancelados em cada especial e
super de chão, com a vítima no meio e nos dois cantos:

| | Antes | Depois |
|---|---|---|
| Combinam no meio da tela | 2364 | 2488 |
| Desses, falham em algum canto | 169 | 27 |
| Lutadores afetados | 41 | 15 |

A medição de antes não inclui Kyo e Iori (os 124 casos a menos). Os 27 que
sobram não foram investigados um a um.

Teste: `tools/test_corner_cancel_headless.py`.
Medição do recuo: `tools/probe_corner_push_headless.py`.

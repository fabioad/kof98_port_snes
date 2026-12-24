# Física de movimento e quedas do KOF'98 (arcade)

Medida na ROM do arcade (`kof98.zip`) pelo MAME, lendo na RAM a posição 16.16
de cada lutador a cada quadro. Unidades: pixels por quadro (px/q) e px/q².

- Sonda: `tools/neogeo/physics_probe.lua`; resumo: `tools/neogeo/physics_summary.py --json`
  (gera `assets/arcade_physics.json`).
- Tabela do motor: `tools/gen_arcade_physics.py` (gera `src/engine/arcade_physics_tab.inc`
  e `arcade_physics_defs.inc`); código: `src/engine/arcade_physics.asm`.
- Conferência no port: `tools/measure_physics_headless.py [lutador] [--snes]`.

## Movimento (por lutador)

- Andar para trás = andar para frente nos 38 lutadores.
- O pulo para frente ou para trás usa a velocidade de andar do lutador.
- Superpulo e pulo após corrida: mesma altura do pulo normal, 1,5x a velocidade horizontal.
- Hop: 3/4 da velocidade inicial do pulo, mesma gravidade.
- No quadro em que o corpo passa a cair, o arcade anda dois passos de uma vez.
- Recuo (backdash): 3 quadros parado, salto curto com velocidade horizontal que cai
  cerca de 1/16 por quadro, 3 quadros de pouso.

## Quedas (iguais para todos)

| Reação | subida | gravidade | horizontal |
|---|---|---|---|
| Derrubada de CD ou golpe normal | 7,0 | 0,5 | 11,375, freando (x13/16) até 4,03; 3,27 na descida |
| Rasteira | 12,5, com freio exponencial | 0,625 | 1,75 |
| Golpe normal em vítima no ar | 7,0 | 0,547 | 4,395 (x0,977 por quadro); cai em pé |
| Arremesso (perfil mais comum) | 6,0 | 0,5 | 4,0 |

- **Não existe quique na parede.** No canto o corpo para na horizontal e cai reto.
- Existe um quique baixo no **chão**: 4 quadros parado, sobe 2,5 (rasteira 2,0), cerca
  de 8 px, com a mesma velocidade horizontal da queda. Depois o corpo para, sem deslizar.

## No port

- FIGHTER SCALE ARCADE usa os valores 1:1. Em SNES os lutadores são menores, e velocidade
  e gravidade são multiplicadas por 7/8: a duração em quadros fica igual.
- Convidados fora do KOF'98 usam a física do próprio pacote MUGEN; os chefes alternativos
  usam a do lutador equivalente.
- O tempo total no chão (`LIEDOWN`) não mudou; o quique está incluído nele.

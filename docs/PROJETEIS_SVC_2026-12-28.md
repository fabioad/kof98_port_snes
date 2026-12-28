# Projéteis de SVC Chaos no port (28/12/2026)

Ryu, Ken, Sakura, Sakura clássica, Chun-Li e Li-Fen usam os projéteis extraídos
de SVC Chaos (`assets/projectiles/svc`), pelo mesmo caminho das magias do
arcade (`ARTE_ARCADE_EFEITOS_2026-12-23.md`).

**Ainda não foi montada uma ROM com esta mudança.** O que foi conferido está em
"Validação".

## Quem usa o quê

| Personagem | Especial | Super (clipe 2) |
|---|---|---|
| Ryu | Hadouken: 48, 49, 52, 53 | Shinkuu Hadouken: 85, 86, 88 |
| Ken | Hadouken de Ryu (`PROJECTILE_FX_ALIAS`): 54, 55 | não tem |
| Sakura e clássica | Hadouken de Ryu: 52, 53 | Shinkuu Hadouken: 85, 86, 87 |
| Chun-Li e Li-Fen | Kikouken: 48, 107 | Kikoushou: 85 |

Em SVC o Hadouken de Ken é igual ao de Ryu em todos os quadros e cores.

## Adaptação

- **Altura.** Em SVC a arte é centrada no projétil. `height` põe cada um na
  altura das mãos: Ryu e Ken 68 px, Chun-Li 63, Li-Fen 57, Sakura 48. Sakura e
  Li-Fen têm tabela própria, mas os tiles são os mesmos na ROM.
- **Saída.** O projétil nasce 40 px à frente (`PROJECTILE_X_OFFSET`); antes eram
  14 px, dentro do corpo (Chun-Li já usava 40 no Kikouken). Em SVC são 56, mas
  a partir de 48 px o tiro não acerta um oponente encostado.
- **Lado.** A arte aponta para a esquerda, como a do KOF'98: `compile_clip` a
  espelha e o motor espelha de novo os tiros para a esquerda.
- **Translucidez.** Nenhum deles está em `PROJECTILE_SOLID_CLIPS`: são somados
  ao cenário (`PROJETEIS_TRANSLUCIDOS_2026-12-22.md`), cada um com a sua paleta.
- **Quadros.** Para caber na ROM, o Hadouken fica com 4 dos 8 desenhos do
  arcade, o Shinkuu com 2 dos 4, o Kikouken com 4 dos 8 e o Kikoushou com 2 do
  ciclo de 9. Para mudar, edite `cels` e `ticks` em
  `tools/calibration/arcade_fx.py`.
- **Kikoushou.** A esfera de 106x136 px não cabe nas 16 células de uma página:
  fica com 47% do tamanho. Ela continua andando 4 px por quadro, como o super
  já fazia no port; em SVC fica parada.

O Kikouken de Chun-Li e o de Li-Fen tiram o mesmo que o Hadouken de Ryu de
mesma velocidade: 14 (48, 3 px por quadro) e 18 (107, 4 px). Antes eram 24 e 20
em Chun-Li, 8 e 20 em Li-Fen. O resto do dano, as velocidades e o número de
acertos não mudaram. As explosões de impacto de
SVC não são usadas: o port mostra a faísca de acerto do KOF'98.

## Espaço na ROM

São 16,3 KB de tiles, mais 14,6 KB da cópia para FIGHTER SCALE = SNES, no lugar
dos clipes antigos. A primeira versão, com mais quadros, não coube: a build de
05:45 de 28/12 passou 6351 bytes do limite (`PVS pool: ... slack -6351`; antes
dela a folga era 11869). Esta gasta 12420 bytes a menos, o que deve deixar uns
6 KB. Se faltar espaço, reduza `cels`.

`snes_effect_gfx` passou a reaproveitar a cópia reduzida de um clipe que só
muda de altura; sem isso Sakura e Li-Fen gastariam tiles próprios.

## Validação

- `tools/tests/test_svc_projectiles.py`: direção, altura, tiles compartilhados,
  clipe de cada super, translucidez e distância de saída.
- `tools/tests/test_arcade_fx_facing.py` e `test_projectile_translucency.py`.
- Falta, com a ROM montada: ver cada golpe dos dois lados e conferir o acerto à
  queima-roupa.

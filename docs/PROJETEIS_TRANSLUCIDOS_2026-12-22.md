# Projéteis translúcidos (22/12/2026)

Todos os projéteis passam a ser somados ao cenário (additive blending), como
no arcade: o núcleo claro continua sólido e a aura deixa ver o fundo.

## Como funciona

O SNES só aplica color math em sprites das paletas OBJ 4 a 7. Os projéteis
usavam a paleta 2, a mesma das faíscas.

- **Paleta própria.** `DrawSparks` desenha os projéteis com `PROJ_OBJATTR`
  (`$38`: prioridade 3, paleta OBJ 4). As faíscas continuam na paleta 2,
  opacas. A paleta 4 guardava a cópia escura do P2 para as sombras, removidas
  em 27/10/2026.
- **Cores graduadas.** `additive_pal` (`tools/build_fight.py`) gera
  `proj_pal.bin` a partir de `spark_pal.bin`. Na soma, o brilho da cor é a sua
  opacidade: o branco fica igual e as cores escuras caem até 45%
  (`PROJECTILE_AURA_WEIGHT`; valor menor = aura mais transparente). Com a
  paleta original, o projétil estourava em branco nos cenários claros.
- **Mistura.** Com um projétil vivo, `SFA_proj` (`SuperFxApply`) liga
  `TS = $07` (BG1+BG2+BG3), `CGWSEL = $02` (soma o subscreen),
  `CGADSUB = $10` (só OBJ, sem metade) e `COLDATA = $E0` (preto). Sem projétil,
  a color math fica desligada como antes.

O tornado cosmético do Joe (`MkCosmeticShotFar`) também usa a paleta 4.

**Exceção (3.7.1): a bola de basquete de Lucky é opaca.** É um objeto, não
energia. `DrawSparks` a reconhece pelo clipe (`luckyProjFxAnim`) e a desenha
com `PROJ_SOLIDATTR` (paleta OBJ 2); `SuperFxApply` não liga a soma por causa
dela.

## Limites

- O SNES tem uma única unidade de color math. No flash e no escurecimento dos
  supers e no fundo branco do Orochi/Marokare ela pertence ao cenário, e os
  projéteis ficam opacos até o efeito acabar.
- O subscreen não tem sprites. Sobre um lutador, a aura mostra o cenário, e
  não o corpo dele.
- As paletas 5 a 7 (flash de golpe e chamas dos explods) também são somadas
  enquanto houver um projétil na tela.
- Golpes de energia desenhados no próprio sprite do lutador usam a paleta dele
  e não mudam.

## Validação

- `tools/tests/test_projectile_translucency.py` confere a paleta, os
  registradores e a graduação a partir das fontes.
- Os testes headless que procuravam projéteis na paleta 2 foram ajustados.
- **Pendente:** esta mudança ainda não foi montada nem testada em emulador. A
  ROM do repositório é anterior a ela; falta o build e a execução dos testes
  headless.

# Projéteis translúcidos (22/12/2026)

Todos os projéteis passam a ser somados ao cenário (additive blending), como
no arcade: o núcleo claro continua sólido e a aura deixa ver o fundo.

## Como funciona

O SNES só aplica color math em sprites das paletas OBJ 4 a 7. Os projéteis
usavam a paleta 2, a mesma das faíscas.

- **Paleta própria.** `DrawSparks` desenha a magia do espaço de efeito 0 com
  `PROJ_OBJATTR` (`$38`, paleta OBJ 4) e a do espaço 1 com `PROJ_OBJATTR2`
  (`$3C`, paleta OBJ 6). Assim duas magias na tela têm cores independentes. As
  faíscas continuam na paleta 2, opacas. O flash (PalFX) do P2, que usava a
  paleta 6, passou para a 3.
- **Cores graduadas.** `additive_pal` (`tools/build_fight.py`) prepara as
  cores de cada clipe. Na soma, o brilho da cor é a sua opacidade: o branco
  fica igual e as cores escuras caem até 45% (`PROJECTILE_AURA_WEIGHT`; valor
  menor = aura mais transparente). Com a paleta original, o projétil estourava
  em branco nos cenários claros. A palavra antes de cada quadro aponta para as
  suas 16 cores, e `FxPrepareBoth` (`src/engine/fx_pages.asm`) as envia junto
  com a página de tiles. Ver `ARTE_ARCADE_EFEITOS_2026-12-23.md`.
- **Mistura.** Com um projétil vivo, `SFA_proj` (`SuperFxApply`) liga
  `TS = $07` (BG1+BG2+BG3), `CGWSEL = $02` (soma o subscreen),
  `CGADSUB = $10` (só OBJ, sem metade) e `COLDATA = $E0` (preto). Sem projétil,
  a color math fica desligada como antes.

O tornado cosmético do Joe (`MkCosmeticShotFar`) segue a mesma regra.

## O que fica opaco

Só magias e fireballs são translúcidas. A build põe os clipes sólidos depois
do rótulo `ProjFxSolidStart`, e o motor os reconhece com uma comparação do
ponteiro do clipe: usam `PROJ_SOLIDATTR` (paleta OBJ 2) e não ligam a soma.

- **Objetos, corpos e lâminas** (`PROJECTILE_SOLID_CLIPS`, em
  `tools/calibration/projectiles.py`): bola de Lucky, leque da Mai, garra do
  Choi, tiros de Jason, Lucia e CJ, parceiro do CJ com o taco, Kyo chamado pela
  Yuki e a figura do Eye Beam do Rugal.
- **Golpes sem desenho de projétil** (automático): as rolagens de Duck King e
  os golpes de Chang, Yashiro, Mary, Brian, Vega e o Flame Raid do John levam
  só uma caixa de golpe invisível. Ela ligava a soma e deixava translúcido o
  corpo que piscasse, porque o PalFX do P1 usa a paleta OBJ 5.
- **Corpo dos lutadores**: com uma magia na tela, o lutador que pisca mantém a
  paleta normal (`FlashPalFar`). Perde o brilho do PalFX nesses quadros, mas
  não fica translúcido.

## Limites

- O SNES tem uma única unidade de color math. No flash e no escurecimento dos
  supers e no fundo branco do Orochi/Marokare ela pertence ao cenário, e os
  projéteis ficam opacos até o efeito acabar.
- O subscreen não tem sprites. Sobre um lutador, a aura mostra o cenário, e
  não o corpo dele.
- Os explods nas paletas 5 e 7 (chamas, fumaça) também são somados enquanto
  houver uma magia na tela.
- Golpes de energia desenhados no próprio sprite do lutador usam a paleta dele
  e não mudam.

## Validação

- `tools/tests/test_projectile_translucency.py` confere a paleta, os
  registradores e a graduação a partir das fontes.
- Os testes headless que procuravam projéteis na paleta 2 foram ajustados.
- `tools/test_solid_projectile_headless.py` confere no emulador o registrador
  da soma e as paletas: giro do Duck King, clipes sólidos e magias.

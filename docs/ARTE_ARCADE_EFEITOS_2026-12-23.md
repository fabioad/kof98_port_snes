# Magias e faíscas com a arte do arcade (23/12/2026)

As magias dos lutadores do KOF'98 e as faíscas de impacto usam agora os
sprites extraídos do arcade, com tamanho, tempos e cores de lá. Antes vinham
dos SFFs do MUGEN, reduzidas a uma paleta comum, e vários lutadores dividiam a
mesma bola.

Dano, caixas de golpe, velocidade e momento do disparo não mudaram.

## De onde vem

`tools/import_arcade_projectiles.py EXTRACTED_DIR` lê `projeteis/<char>/` e
`sparks_genericos/` da extração (somente leitura) e grava em
`assets/projectiles/arcade/` uma tira PNG por clipe e o `clips.json` (caixas,
posições e tempos). A build só usa esses arquivos.

`tools/calibration/arcade_fx.py` diz qual clipe cada golpe usa:

- `ARCADE_FX`: clipe 1 = magia principal, 2 = alternativa (Haoh Shikou Ken,
  Power Geyser, Ya Sakazuki), 3 em diante = clipes extras por golpe.
- `ARCADE_CLIP_SIDS`: golpes que usam um clipe extra (Kaiser Wave do Rugal).
- `ARCADE_SPARKS`: acerto, defesa, super e MAX.

`tools/arcade_fx.py` compila os clipes em células de 16x16, no máximo 16 por
página de 2 KiB. Quadros vizinhos que cabem juntos dividem a página.

## Direção

No Neo Geo as magias estão guardadas voando para a **esquerda**, com a cauda à
direita. O motor supõe o contrário e espelha as que vão para a esquerda, então
na primeira versão todas saíam com a cauda na frente, dos dois lados.
`compile_clip` espelha a arte uma vez, em torno da origem do disparo
(24/12/2026). As faíscas não mudam. Teste:
`tools/tests/test_arcade_fx_facing.py`.

## No motor

- **Uma paleta por magia.** Cada quadro tem antes dele uma palavra
  `.dw ProjFxPalN`. `FxPrepareBoth` (`src/engine/fx_pages.asm`, chamada com
  `jsl`) envia as cores e os tiles. Ver `PROJETEIS_TRANSLUCIDOS_2026-12-22.md`.
- **Páginas de faísca.** Cada faísca tem a sua página; os explods, outra. A
  palavra antes do rótulo da animação aponta para ela (seção `SparkPages`).
- **Clipes que repetem.** As alternativas entre `ProjFxLoopStart` e
  `ProjFxSolidStart` (Haoh Shikou Ken) repetem até o disparo acabar. As outras
  tocam uma vez.
- **Clipe por golpe.** `<nome>ProjClipTab`, para quem está em `PS_ClipChars`
  (`mrkarate_combat.asm`): Dr. Doom, Rugal, Joe, Leona, Krauser, Geese, Mr. Big
  e Kasumi. Mai (58/59), Chris (111) e Lucky (88/89/103) têm a tabela e a arte,
  mas não estão nessa lista: o clipe próprio deles ainda não aparece.
- **Arte simétrica.** `mirror` guarda só a metade direita do clipe, e o motor a
  desenha duas vezes (bit 14 da célula, `DrawSparks`). Usado na Raging Storm.

O Dr. Doom dispara em todas as direções, então a arte emprestada (Yuri e
Shermie) é centrada no disparo: por isso o `height` negativo.

A faísca de acerto começa no quadro 2 do arcade. O quadro 1 é uma silhueta
quase preta que lá dura 2 ticks entre dois quadros claros; como primeiro
quadro do port ela congelava na pausa do impacto e a faísca parecia preta.

## Quem não mudou

Personagens sem arte na extração (Jason, Lucia, CJ, John e outros convidados)
mantêm os clipes antigos. Krauser, Geese, Mr. Big e Kasumi usam a arte dos
pacotes MUGEN (`GOLPES_MUGEN_2026-12-28.md`). Ryu, Ken, Sakura, Chun-Li e Li-Fen
usam a arte de SVC Chaos: ver `PROJETEIS_SVC_2026-12-28.md`. O leque da Mai e a bola do Lucky são do arcade, mas ficam
opacos, na paleta das faíscas.

## Espaço na ROM

As cópias para FIGHTER SCALE = SNES cresceram de 193 KB para 339 KB. Para
caber:

- os quadros reduzidos também dividem páginas (`reduce_effect`);
- o empacotador ganhou os finais livres dos bancos 1, 23, 31 e 44
  (`SNES_WINDOWS`);
- ele enche primeiro os bancos que os cenários não podem usar (`stage_bank`).
  Os cenários são encaixados pelo linker no que sobra dos outros; sem isso
  faltavam 47 KB para eles.

Sobram cerca de 80 KB nos bancos dos cenários. Se a ligação falhar com
`No room for section "StgN..."`, o problema é esse espaço.

## Validação

- `tools/test_solid_projectile_headless.py ROM`: paletas e soma de cores.
- `tools/test_kyokugen_projectile_anim_headless.py ROM`: todos os quadros.
- `tools/test_doom_moves_headless.py`: clipe de cada golpe do Dr. Doom.
- `tools/tests/test_projectile_translucency.py` e
  `tools/tests/test_projectile_calibration.py`.

# Golpes de Krauser, Geese, Mr. Big, Kasumi, M. Bison, Yuki, John, Duck King e Eiji

Criado em 28/12/2026; Duck King e Eiji entraram em 29/12/2026.

Os nove não estão no KOF'98, então não há medida do arcade. Os golpes que
estavam incompletos, e alguns que faltavam, saem agora dos pacotes MUGEN em
`assets/characters/`, tique a tique, pelos mesmos roteiros dos golpes do arcade
(`MIGRACAO_GOLPES_ARCADE_2026-12-27.md`).

- `tools/mugen_moves.py` simula os estados do CNS e grava
  `tools/mugen_moves.json`. Rode-o depois de editar e antes de montar.
- `arcade_moves.table()` junta os dois JSON.
- `tools/import_mugen_projectiles.py` extrai a arte dos projéteis.
- Dano: valor da origem × 200/104 (Yuki × 0,36, porque a origem dela usa
  números maiores). Supers por contato têm teto de 120 de 200
  (`MAX_SUPER`); os do KOF'98 ficam até 124.

## O que mudou

| Personagem | Corrigidos | Novos |
|---|---|---|
| Krauser | Kaiser Kick forte (49), Leg Tomahawk (51), Kaiser Wave (85, 86, 88), Gigantic Cyclone MAX (87), Kaiser Inferno (109, 110), Unlimited Desire (111-113) | Lift Up Blow (116): 624+A/C; Gigantic Cyclone (117): 624624+A/C |
| Geese | Rashomon MAX (87), Raimei Gouha Nage (107), Shinkuu Nage (108) | Raging Storm MAX (88): 236236+A+C; Rashomon (109): 624624+D; Deadly Rave (110-112): 2363214+A, C ou A+C; Gedan Atemi Uchi (113): 426+B |
| Mr. Big | Bou Dotsuki Spinning (85, 86, 89), Blaster Wave (87, 88, 110), Drum Shot (109) | nenhum |
| Kasumi | Tatsumaki Souda (50), Kasane Ate (52, 53), Taikuu Kasane Ate (56, 57), Chou Kasane Ate (85-87) | Senkou Nagashi (60): 214+A/C até três vezes; Kasane Ate no ar (61): 236+A/C no ar |
| M. Bison | Psycho Crusher (48, 49), Double Knee Press (50, 51), Devil Reverse (52), Head Press (54), Mega Psycho Crusher (85), Knee Press Nightmare (86), Final Psycho Crusher (87), Knee Press Nightmare MAX (88) | nenhum |
| Yuki | Kaban no Nakami (48), Vaulting Over (50), Furimawasu (52), Hyakuretsu Terekakushi (53), Yuki Trap (85, 87), Naku Ko wa Tsuyoi (86, 88), Ai no Kusanagi MAX (89) | versões fortes (55, 56, 57); Hamburger (104): 22+B+D, devolve vida; Ai no Kusanagi normal (109): 2426+A/C; Slide Kick (58): 3+B; Deadly Rainbow (59): 3+C; Bag Drop (61): 2+A no ar; arremessos com C (64) e com D (60) |
| John | soco forte no ar (24), Mega Smash (48, 49), Overdrive Kick (54, 55), supers (85-89) | Low Kick (60): 6+B; Lily Pick (61): 4+B no ar; arremesso com D (62) |
| Duck King | Head Spin (48, 49), Flying Spin (50, 51), Dancing Dive (52, 53), Break Storm (54, 55), arremessos (64 e, no ar, 65), Break Spiral (85), Beat Rush (86), High Bound Spiral (87), Super Pumping Machine (89) | High Bound Spiral no ar (105): 236214+A+C no ar; Duck Dance (104): 22+A+C ou C+D; 6+A (59); 3+B (60) |
| Eiji | Ryuuei-jin (50, 51), Kikouhou (107), Mukuro Nui (108), Zantetsuha (85-87), Zantetsu Tourouken (109, 110), Yamikari (111) | Kikouhou forte (61); arremesso com D (62) |

## Kaiser Wave

Krauser ergue os braços, carrega (segurando o botão) e solta a onda em
meia-lua: azul no normal, vermelha no MAX. É a arte dele; não foi preciso usar
a de Rugal, porque o desenho é um só e a versão vermelha só troca a paleta. O
dano por contato continua 26, 30 e 34, com cinco contatos (130, 150 e 170).

## M. Bison

- A energia do Psycho Crusher é um projétil sem dano preso ao corpo (`bola`
  com modo 16). Só a metade de cima está na ROM; a de baixo sai espelhada
  (`vfold`). Nos supers ela tem 59% do tamanho da origem.
- Devil Reverse e Head Press sobem na altura da origem e podem ser guiados no
  ar (`dirige`). O soco dos dois só sai com A ou C no ar; a CPU o solta na
  descida. Isto substitui `MBISON_HEAD_PRESS_2026-11-06.md`.
- Final Psycho Crusher: some, entra pela borda de trás em chamas, cruza a tela
  e volta ao lugar (`casa`). Vai para a borda 3 ticks antes de se mover, para
  dar tempo de carregar o desenho.
- Os dois Knee Press Nightmare só continuam se a última joelhada acerta. No
  MAX o encontro no alto é a 112 px (160 na origem).

## Yuki

- Todos os especiais e supers de um botão aceitam o fraco e o forte, como na
  origem. Antes só o fraco funcionava.
- Kaban no Nakami: o objeto sai em arco, em quatro trechos retos. O bit 7 do
  modo de `bola` (128) só segue o trecho seguinte se o objeto ainda voa; sem
  ele, cada trecho acertava de novo. Colado no rival o objeto nasce à frente
  dele e passa, como na origem.
- Ai no Kusanagi: os corredores levam o dano (5 × 17; MAX, 5 × 24). A moto do
  MAX só pega quem escapou deles, porque o motor não acerta o rival caído.
- A troca de desenho contra Kyo, Kyo Nests e Kyo Ash saiu: na origem os
  corredores aparecem contra qualquer rival. Substitui a atualização de
  2026-11-12 de `YUKI_KUSANAGI_2026-11-09.md`.

## John

- Supers 88 e 89 são cadeias de explosões, não agarrões; a CPU agora os usa a
  qualquer distância.
- Soco forte no ar: a origem acerta duas vezes, o port uma, com 17 de dano. Se
  o botão sai tarde no pulo para a frente, ele ainda não alcança o rival.

## Duck King

- Cada força tem o seu comando: Head Spin 236+A/C, Flying Spin 214+A/C no ar,
  Dancing Dive 214+B/D, Break Storm 623+B/D.
- Beat Rush (214236+A): a investida acerta uma vez. Cada golpe seguinte pede um
  botão, como na origem: A, B, A, C, C, D, C, 236+C, 236+C. Inteiro são 14
  acertos e 111 de dano. A CPU aperta sozinha enquanto acerta.
- No Super Pumping Machine e no fim do Beat Rush o rival fica deitado ou no ar
  também durante a pausa do acerto (`AmHPoseFar`).

## Eiji

- Comandos do pacote: Kikouhou 236+A/C; Mukuro Nui 236+A/C no ar; Zantetsuha
  2363214+A, C ou A+C; Zantetsu Tourouken 2363214+B/D, MAX com B+D; Yamikari
  6321463214+A, C ou A+C.
- Kikouhou acerta pelo corpo; a energia é desenho preso a ele (`bola`, modo 16).
- Zantetsuha usa a arte do pacote, não mais a esfera da Athena. Nasce a 50 px
  (64 na origem) para alcançar quem está colado.
- Mukuro Nui: a kunai desce em diagonal e só acerta entre os pés e a cabeça do
  rival (`PH_diveFar`). Colado (30 px) ela passa por cima, como na origem.
- Yamikari: a capa da origem não cabe em uma pose (96 tiles).
  `tools/cel_fit.py` a encolhe em volta do corpo e tira as listras; o corpo
  fica como é.

## Modo SNES (FIGHTER SCALE)

`ArcMul` usa `AP_T1` e `AP_T2` como rascunho, e `AmoPut` guardava neles o
projétil que estava montando. Com a escala ligada, todo projétil de roteiro
perdia altura, direção, dano e duração, e a escrita caía em outra memória.
`AmScale` agora os preserva. Valia para todos os lutadores com `bola`: o Raging
Storm MAX do Geese, por exemplo, tirava 200.

## Cache de sprites do lutador

Defeito antigo do motor (`DTF_high` e `DfcStoreFar`, em `fast_paths.asm`), de
todos os lutadores: se a magia ou a faísca usa um número de células que não é
múltiplo de 4, o corpo começa no meio de um byte da tabela alta de sprites.
Nesse caso o cache devolvia o byte velho, e parte do objeto que saía pela
direita reaparecia na esquerda. Além disso, o último byte não era copiado, e
as últimas células do corpo encolhiam para 8x8. Os dois casos foram corrigidos.

## Limites do motor

- Cada lutador tem um projétil. A chuva de explosões do Mr. Big é um objeto que
  muda de lugar. As explosões ficam a 58-92 px do corpo (89-125 na origem) para
  alcançar também quem está colado.
- Ao acertar, o objeto de um super gruda no rival até o último contato
  (`ProjPinIfMultiFar`): as explosões do Mr. Big só mudam de lugar se erram.
- Empurrão no chão: o `ground.slidetime` da origem vai em `slide`. Sem ele o
  motor não freia o rival (`SlideBrakeFar`), que vai longe demais para o golpe
  seguinte da cadeia.
- No Rashomon a origem joga o rival para fora da tela; aqui ele é guiado até o
  alto e desce diante de Geese.
- A onda cabe em 16 células de 16x16, por isso fica com cerca de metade do
  tamanho da origem.

## Espaço na ROM

- Na opção FIGHTER SCALE = SNES, os projéteis dos nove usam os desenhos
  normais, só reposicionados (`SNES_SHARED_FX`).
- O empacotador ganhou os finais livres dos bancos 23, 30, 45, 46 e 83. O banco
  122 parece livre, mas é onde o ligador põe a arte dos finais: deixe-o fora.
- Também entraram os finais livres dos bancos 59, 64, 84, 85, 109, 111 e 112,
  e saíram os estados do Bison que os roteiros substituem.
- Com Yuki e John entraram as janelas livres dos bancos 31, 82 e 117.
- Os metasprites de Duck King e Eiji ficam no formato compacto do modo SNES e
  são abertos na WRAM (`COMPACT_METAS`, `FscPackFar`). Os outros seguem no
  formato antigo; incluir mais lutadores ali libera mais espaço.
- Os roteiros passaram dos limites do banco 0: o que não cabe vai para o banco
  117, `$1400-$2000` (`SPILL`). `AmRd0`-`AmRdB` escolhem o banco pelo endereço.
- Folga: `PVS pool ... slack 36380`, maior buraco 20672 bytes.

## Fora desta rodada

- Krauser: Kaiser Suplex (estado 1400) e os supers do modo alternativo
  (3000/3010/3020). Geese: versão alternativa do Double Reppuken (1060).
- M. Bison: distância e comando dos teleportes, arremesso com D e CD aéreo.
- Yuki: Kyo's Mu Shiki (3800-3850), por falta de espaço (10 KB de arte e 186
  bytes de roteiro). O 49 e o 51 fortes fazem o golpe do fraco; na origem só
  mudam 3 e 5 ticks.
- John: o 53 forte mantém a trajetória do fraco, para não passar do rival.
- Duck King: a sequência de normais A, B, C/D (estados 260-265) e as fintas 460
  e 650, porque o motor não cancela um normal em outro pelo contato. O Duck
  Dance só dá o dano: o que ele libera na origem já sai livre no port.
- Eiji: o golpe extra do MAX Tourouken (3130/3131). Kotsu Hazaki, Tenmakyaku,
  Kageutsushi e Kasumi-giri já estavam certos e não mudaram.
- O teste `test_category_d_batch2_headless.py` falha no Haoh Shikou Ken do
  Takuma; a falha já existia na `main` em 29/12/2026.
- Mai (58/59), Chris (111) e Lucky (88/89/103) têm clipe próprio na ROM que
  nunca aparece (`ARTE_ARCADE_EFEITOS_2026-12-23.md`).

## Validação

- `tools/test_mugen_moves_headless.py`: cada golpe na ROM, a 30 e a 110 px, a
  cadeia do Senkou Nagashi, o Gedan Atemi Uchi contra golpe baixo e alto e o
  Beat Rush inteiro com os botões. Com `--snes`, o mesmo no modo SNES.
- `tools/tests/test_mugen_moves.py`: tabela em dia e limites de dano.
- `tools/test_krauser_kaiser_wave_headless.py`,
  `tools/test_geese_projectiles_headless.py` e
  `tools/test_geese_raging_storm_headless.py`.
- `tools/test_vega_specials_headless.py`: todos os comandos do M. Bison.
- `tools/test_yuki_kusanagi_headless.py`: mesmo desenho contra os três Kyos.
- Não medidos: o golpe defendido, o uso pela CPU e os sons, de ouvido.

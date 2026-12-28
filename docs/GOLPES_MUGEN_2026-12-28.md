# Golpes de Krauser, Geese, Mr. Big, Kasumi e M. Bison (28/12/2026)

Os cinco não estão no KOF'98, então não há medida do arcade. Os golpes que
estavam incompletos, e alguns que faltavam, saem agora dos pacotes MUGEN em
`assets/characters/`, tique a tique, pelos mesmos roteiros dos golpes do arcade
(`MIGRACAO_GOLPES_ARCADE_2026-12-27.md`).

- `tools/mugen_moves.py` simula os estados do CNS e grava
  `tools/mugen_moves.json`. Rode-o depois de editar e antes de montar.
- `arcade_moves.table()` junta os dois JSON.
- `tools/import_mugen_projectiles.py` extrai a arte dos projéteis.
- Dano: valor da origem × 200/104. Supers por contato têm teto de 120 de 200
  (`MAX_SUPER`); os do KOF'98 ficam até 124.

## O que mudou

| Personagem | Corrigidos | Novos |
|---|---|---|
| Krauser | Kaiser Kick forte (49), Leg Tomahawk (51), Kaiser Wave (85, 86, 88), Gigantic Cyclone MAX (87), Kaiser Inferno (109, 110), Unlimited Desire (111-113) | Lift Up Blow (116): 624+A/C; Gigantic Cyclone (117): 624624+A/C |
| Geese | Rashomon MAX (87), Raimei Gouha Nage (107), Shinkuu Nage (108) | Raging Storm MAX (88): 236236+A+C; Rashomon (109): 624624+D; Deadly Rave (110-112): 2363214+A, C ou A+C; Gedan Atemi Uchi (113): 426+B |
| Mr. Big | Bou Dotsuki Spinning (85, 86, 89), Blaster Wave (87, 88, 110), Drum Shot (109) | nenhum |
| Kasumi | Tatsumaki Souda (50), Kasane Ate (52, 53), Taikuu Kasane Ate (56, 57), Chou Kasane Ate (85-87) | Senkou Nagashi (60): 214+A/C até três vezes; Kasane Ate no ar (61): 236+A/C no ar |
| M. Bison | Psycho Crusher (48, 49), Double Knee Press (50, 51), Devil Reverse (52), Head Press (54), Mega Psycho Crusher (85), Knee Press Nightmare (86), Final Psycho Crusher (87), Knee Press Nightmare MAX (88) | nenhum |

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

- Na opção FIGHTER SCALE = SNES, os projéteis dos cinco usam os desenhos
  normais, só reposicionados (`SNES_SHARED_FX`).
- O empacotador ganhou os finais livres dos bancos 23, 30, 45, 46 e 83. O banco
  122 parece livre, mas é onde o ligador põe a arte dos finais: deixe-o fora.
- Também entraram os finais livres dos bancos 59, 64, 84, 85, 109, 111 e 112,
  e saíram os estados do Bison que os roteiros substituem.
- Folga: `PVS pool ... slack 19532`, maior buraco 2688 bytes.

## Fora desta rodada

- Krauser: Kaiser Suplex (estado 1400) e os supers do modo alternativo
  (3000/3010/3020). Geese: versão alternativa do Double Reppuken (1060).
- M. Bison: distância e comando dos teleportes, arremesso com D e CD aéreo.
- Mai (58/59), Chris (111) e Lucky (88/89/103) têm clipe próprio na ROM que
  nunca aparece (`ARTE_ARCADE_EFEITOS_2026-12-23.md`).

## Validação

- `tools/test_mugen_moves_headless.py`: cada golpe na ROM, a 30 e a 110 px, a
  cadeia do Senkou Nagashi e o Gedan Atemi Uchi contra golpe baixo e alto.
- `tools/tests/test_mugen_moves.py`: tabela em dia e limites de dano.
- `tools/test_krauser_kaiser_wave_headless.py`,
  `tools/test_geese_projectiles_headless.py` e
  `tools/test_geese_raging_storm_headless.py`.
- `tools/test_vega_specials_headless.py`: todos os comandos do M. Bison.
- Não medidos: o golpe defendido, o uso pela CPU e os sons, de ouvido.

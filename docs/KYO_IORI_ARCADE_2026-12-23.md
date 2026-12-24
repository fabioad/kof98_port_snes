# Kyo e Iori: medidas do arcade vindas do outro port (2026-12-23)

Origem: projeto `kof98_n64_rea/kof98_64/kof98_snes_port`, que mediu os golpes
no MAME. O motor de lá é C com tabelas próprias; o código não encaixa aqui.
O que veio foram os números.

## Arquivos

- `tools/arcade_moves/kyo_iori_timing.json`: duração, janelas ativas, caixas,
  dano, deslocamento e altura de cada golpe; velocidade do Yami Barai.
- `tools/arcade_moves/extract_timing.py`: gera o arquivo acima a partir do
  `assets/anim/moves.json` da origem.
- `tools/arcade_moves/capture_moves.py`, `driver.lua`: captura no MAME. Precisam
  do estado salvo `build_tmp/mame/sta/kof98/fight.sta`, que ficou na origem.
- `docs/KYO_IORI_REFERENCIA_ARCADE.md`: comandos e danos da origem. Descreve
  aquele port (L e R são diferentes daqui).

## O que mudou no jogo

| Yami Barai do Iori | antes | agora | arcade |
|---|---|---|---|
| fraco: velocidade | 3 px/tick | 4 | 3,97 |
| forte: velocidade | 4 px/tick | 7 | 7,06 |
| fraco: dano (barra de 200) | 14 | 19 | 10 de 103 |
| forte: dano (barra de 200) | 18 | 21 | 11 de 103 |

A velocidade é a inclinação da posição da chama entre soltar da mão e tocar a
borda da tela; depois disso a posição medida fica presa na borda.

## O que já estava certo

- Botões: Y, B, X, A = A, B, C, D nos dois ports.
- Normais: já usam `umfe_normal_anims.json` e `umfe_close_anims.json`.
- Início dos especiais: 17 golpes comparados, todos no mesmo tick do arcade
  (`tools/tests/test_arcade_moves_timing.py`). A 100 Shiki do Kyo fica fora: a
  primeira caixa do arcade (ticks 2 a 5) não existe no `.air` daqui.

## O que não veio

- Sprites de efeito, sparks e sons da ROM do arcade não foram copiados. Os
  daqui continuam os mesmos.
- Projétil do Kyo: não há medida dele na origem; segue 3 e 4 px/tick.
- Projéteis dos outros lutadores: a origem só capturou Kyo e Iori.

Sem build: falta rodar `tools/test_iori_yami_projectile_headless.py` na próxima
ROM (já espera 19 e 21).

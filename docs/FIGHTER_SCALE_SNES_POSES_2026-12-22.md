# FIGHTER SCALE = SNES: golpes com animação parada (22/12/2026)

## Causa

As poses reduzidas têm em média 2 KiB e vêm sempre do `.msu`, então os bytes
passam duas vezes pelo barramento (MSU → WRAM → VRAM). Só no vblank, 97% delas
precisavam de dois quadros, ou três quando cruzavam uma página de 8 KiB. Só um
lutador lê o MSU por quadro: com os dois se mexendo eram 4 a 6 quadros por pose,
e as poses curtas dos golpes eram descartadas antes de aparecer.

## Correção

- **Leitura na barra preta** (`BarStageFar`, `src/engine/bar_stage.asm`). A
  barra de baixo já é blank forçado a partir da linha 209. A leitura MSU → WRAM
  acontece ali, em até 13 linhas (com 14 o quadro perdia o NMI), e o vblank faz
  só WRAM → VRAM. O que não coube na barra sai no mesmo vblank (`SprTailFar`).
  Só roda em SNES.
- **Poses alinhadas no `.msu`** (`Reducer._place`, `tools/fighter_scale.py`).
  Cada pose começa num setor de 512 bytes e não cruza página de 8 KiB. O
  arquivo cresceu de 115,0 para 122,2 MB.
- **Fim de bloco perdido** (`SprRoomFar`, nos dois modos). A conta de espaço
  dava uma linha de folga e o código gasta cerca de três: o fim de um bloco
  longo caía fora do vblank e o último tile ficava com o desenho antigo.
- **Envio recusado** (nos dois modos). Vai o que cabe já na primeira recusa, e
  um pedaço recusado não sobrevive a uma troca de pose.

## Medição

Snes9x, CPU x CPU, 900 quadros por luta, modo SNES. O atraso de seek do cartão
foi simulado; não houve teste em console.

| Elenco | Quadros por pose | Poses descartadas |
| --- | --- | --- |
| Todos, sem atraso | 3,68 → 1,65 | 12,9% → 1,8% |
| 12 lutas, 1 ms | 4,00 → 1,96 | 14,5% → 3,2% |
| 12 lutas, 3 ms | 4,65 → 2,37 | 21,5% → 6,9% |
| 12 lutas, 6 ms | 6,81 → 3,48 | 34,5% → 13,4% |
| 12 lutas, 12 ms | 8,64 → 4,52 | 43,3% → 17,9% |

Quadros perdidos: 288 → 290 em 29700. Poses com tile errado: 72 → 0.
ARCADE: 4,08 → 3,96 quadros por pose.

ROM e `.msu` precisam ser do mesmo build (o CRC de layout mudou).

Testes: `tools/test_snes_pose_rate_headless.py` compara cada pose na VRAM com o
`.msu`; `tools/tests/test_snes_pose_layout.py` confere o alinhamento e o prazo
da leitura na barra.

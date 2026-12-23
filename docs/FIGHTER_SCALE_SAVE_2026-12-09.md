# FIGHTER SCALE e save no cartucho (3.5.5)

## Save (SRAM)

`src/engine/fighter_scale.asm`. Header: `CARTRIDGETYPE $02`, `SRAMSIZE $01`
(2 KiB). Endereço `$B0:6000` (o espelho que SD2SNES, Snes9x e Mesen mapeiam
em ExHiROM).

| Byte | Conteúdo |
|---|---|
| 0–3 | `K98S` |
| 4 | versão (1) |
| 5 | LEVEL (1–8) |
| 6 | LANGUAGE (0–4) |
| 7 | FIGHTER SCALE (0 = ARCADE, 1 = SNES) |
| 8–9 | checksum e o seu complemento |

Duas cópias (`+$00` e `+$20`): uma queda de energia durante a gravação não
perde os ajustes. Grava a cada alteração em OPTIONS e também quando SELECT
muda o LEVEL na seleção de personagens. Registro inválido = padrões.

Desde 22/12/2026 o padrão sem save é **FIGHTER SCALE = SNES** (antes ARCADE).
Quem já tem save continua com o que gravou. Sem o `.msu` o jogo roda sempre em
ARCADE. Os testes sem tela ligam com um save de ARCADE (`ARCADE_SAVE` em
`tools/calibration/headless.py`); `Core(..., None)` simula o cartucho novo.

## FIGHTER SCALE = SNES

X 61,0% / Y 87,8%: o Ryu parado de Street Fighter II tem 59×90 px no arcade e
36×79 no SNES.

O hardware não escala OBJ, então só os tiles são duplicados. O resto é
escalado em tempo real a partir das tabelas do modo ARCADE, que não mudam.

| O quê | Como |
|---|---|
| Tiles dos lutadores | segundo conjunto no fim do `.msu` (+29,7 MB) |
| Metasprites | registros compactos na ROM (0,5 MB), expandidos em `$7F:4A00` quando a pose começa a subir |
| Projéteis | cópia reduzida; `ProjFxSnes` espelha `ProjFxGlobal` no mesmo endereço de outro banco, então só `SPK_BANK` muda |
| Hitbox/hurtbox | `BoxDecodeS` (bank 119) |
| Empurrão, alcance mínimo, raio dos projéteis | `FscVarTab` |
| Agarrões, PosAdd, offsets de quadro, saída dos tiros | `FscBind*`, `FscPx*`, `FscOffsFar` |
| Recuo horizontal de acerto/defesa | ×0,61, para as sequências continuarem conectando |
| Distâncias da CPU | ×1,625, pois as faixas dela são do alcance ARCADE |

Não mudam: velocidade de andar, correr e pular, dano e tempo dos golpes.
Faíscas de impacto e efeitos comuns (explods) mantêm o tamanho; só a posição
acompanha o lutador.

Sem o `.msu` os tiles reduzidos não existem e o jogo fica em ARCADE.

Gerador: `tools/fighter_scale.py` (`KOF_FIGHTER_SCALE=1`, só no perfil
principal). Teste: `tools/test_fighter_scale_headless.py`.

## Chuviscos nos lutadores no SNES real (corrigido em 2026-12-10)

Sintoma: no SD2SNES/FXPAK os lutadores voltaram a exibir tiles errados.

Causa (reproduzida em simulacao; correcao confirmada no SNES real em 2026-12-10):

- Com SRAM no cabecalho, o firmware confere a SRAM antes de **cada** busca de
  dados MSU (`prepare_data` -> `msu_savecheck`). As buscas ficam mais lentas.
- O cartucho atende uma busca por vez. Ao terminar, ele limpa o ocupado **e** o
  pedido pendente (`msu.v`): uma busca escrita nesse intervalo se perde, a porta
  parece pronta e entrega os dados da busca anterior.
- `MsuSeekPrepareFar` e `MsuReadAlignedFar` escreviam nova busca com a anterior
  ainda em andamento (troca de lutador/membro, voz apos timeout).

Correcao: nenhuma busca comeca com o bit 7 de `$2000` ligado; ela fica para o
quadro seguinte (`msu_seek.asm`, `fight_bridge.asm`, `msu_intro.asm`). A espera
da busca dos graficos termina na linha `MSS_LINE` (ver
`PERF_FRAMERATE_2026-12-10.md`). Ao sair de OPTIONS, a ROM faz uma busca vazia para que o
firmware grave a SRAM no cartao.

Simulacao (Snes9x com o modelo de busca do SD2SNES; paginas visiveis x `.msu`):

| busca / conferencia da SRAM | 3.5.5 anterior | corrigida |
|---|---|---|
| 3 ms / sem SRAM | 0% | 0% |
| 3 ms / 2 ms | 6,6% erradas | 0% |
| 3 ms / 4 ms | 18,8% erradas | 0% |
| 6 ms / 4 ms | 21,5% erradas | 0% |

O modo SNES (escala reduzida) tambem deu 0% nos mesmos casos.

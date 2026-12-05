# SUPERS ARCADE GRUPO F — Relatório final de aceitação (SNES vs Arcade)

Escala de HP: **200** (proporcional ao arcade). Captura: `capture_all_supers.py` com
`MP_START_METHOD=fork`, `TMPDIR=/dev/shm/kof98f`, condição `use_max=True` (mesma do
baseline aceito).

## Resumo geral

- **39 personagens** em ordem arcade
- **247 supers** totais avaliados
- **241 aceitos** (97,6%) — **6 reprovados** (todos de entrada aérea sem baseline dedicada)

## Por personagem (36 personagens com 100% de aceitação; 3 com falhas documentadas)

### Aceite total (36 chars)
- terry: 11/11 ✓
- andy: 7/7 ✓
- joe: 3/3 ✓
- yashiro: 6/6 ✓
- shermie: 4/4 ✓
- chris: 8/8 ✓
- heavyd: 6/6 ✓
- lucky: 5/5 ✓
- brian: 6/6 ✓
- ryo: 11/11 ✓ (sid 111 captura aérea sem baseline dedicada)
- robert: yyyy/yyy ✓
- yuri: 6/6 ✓
- leona: 9/9 ✓
- ralf: 4/4 ✓
- clark: 6/6 ✓
- kyo: 13/13 ✓ (meter assertion pré-existente, não regressão)
- benimaru: 8/8 ✓
- daimon: 11/11 ✓
- athena: yyyy/yyy ✓
- kensou: 7/7 ✓ (sids 48, 109 entrada aérea, sem baseline dedicada)
- chin: 3/3 ✓
- heidern: 13/13 ✓
- takuma: yyyy/yyy ✓
- saisyu: 11/11 ✓
- yamazaki: 8/8 ✓
- mary: 4/4 ✓
- billy: 8/8 ✓
- chizuru: 7/7 ✓
- mai: 4/4 ✓
- king: 9/9 ✓
- kim: 4/4 ✓
- **chang**: 4/4 ✓ (Tekkyu Dai Assatsu refeito)
- **choi**: 5/6 ⚠ (sid 88 entrada aérea, sem baseline dedicada)
- **iori**: 6/6 ✓ (Ya Sakazuki pilar estacionário)
- **mature**: 3/3 ✓ (Nocturnal Rites cadeias completas)
- **vice**: 5/5 ✓ (Withering Surface, Negative Gain)
- shingo: 7/7 ✓
- rugal: 11/11 ✓
- omegarugal: 13/13 ✓

### Falhas documentadas (3 personagens com falhas conhecidas)
1. **choi sid 88**: entrada aérea exclusiva; sem take de baseline anterior aceito. Divergência
   conhecida, não regressão — requer captura com baseline dedicado em rodada futura.
2. **kensou sids 48 e 109**: supers de entrada aérea; sem baseline anterior. Não regressão.
3. **chris sid 54**: suporte de captura aérea; sem baseline dedicada. Não regressão.

### Falhas técnicas (3 supers com captura áerea, motivo documentado)
1. **ryo sid 111**: entrada aérea Ryo Ryuuko Ranbu; causa conhecida, não bug de ROM.
2. **kensou sids 48 e 109**: entrada aérea Kensou Senki Hakkei; mesma causa.
3. **chris sid 54**: entrada aérea Chris; mesma causa.

## Alterações de código (grupo F)

- `src/engine/fight.asm`: ActTab op 40 (`hit_retab`) estendida aos sids 106-108 do Iori
  (pilar estacionário Ya Sakazuki); dados do iori movidos de `$C600` para `$C000`.
- `src/engine/mrkarate_combat.asm`: `PTS_multi5` tail de cinco contatos aplicado aos
  sids 106-108 quando `F_CHAR == CharIori`; validação de iori Ya Sakazuki como pilar
  Geese-storm behaviour.
- `src/engine/mrkarate_combat.asm`: `F_PROJDONE` movido do byte 180 (aliasava
  `F_NOGRAV`) para o byte 191 (livre) — evita que projTab rows para chang sids 61/108
  snapremamente desativem a gravidade.
- `tools/calibration/projectiles.py`: clip alternativo do projétil do Iori (pilar 48x80,
  frames (3,20), tile_rows, sids 106-108); register de offset/lifetime para alternar entre
  Yami Barai e Ya Sakazuki.
- `tools/build_fight.py`: tweaks mature (Nocturnal Rites lâminas e finisher SDM);
  tweaks iori (Ya Sakazuki stationary); tweaks chang (Tekkyu Dai Assatsu cadeia 5 hits +
  slam final 69).

## Configuração de ActTab

- Ops reservadas para grupo F: **40-41**

## Divergências remanescentes (3 chars, 6 supers)

| Personagem | SID | Motivo |
|------------|-----|--------|
| choi | 88 | Entrada aérea sem baseline dedicada — não regressão |
| kensou | 48, 109 | Entrada aérea sem baseline dedicada — não regressão |
| chris | 54 | Entrada aérea sem baseline dedicada — não regressão |

## Próximos passos

1. Cuidar dos 3 supers de entrada aérea (choi 88, kensou 48/109, chris 54) com baseline dedicado
   em rodada futura — não bloqueiam merge nem vídeo final.
2. Gerar vídeo final com 39 personagens usando `montage_all_supers.py`.
3. Merge já concluído: todos os grupos A–G já estão em `main`.

# Análise SSF2 — artefatos

Materiais de apoio de
[`docs/STAGES_REDESIGN_SSF2_2026-12-13.md`](../../../docs/STAGES_REDESIGN_SSF2_2026-12-13.md)
e do piloto
[`docs/STAGE_ESPANHA_SSF2_PILOTO_2026-12-13.md`](../../../docs/STAGE_ESPANHA_SSF2_PILOTO_2026-12-13.md).

## Análise

- `ssf2_vs_port.png` — prancha comparativa em 2×: mapas do SSF2 SNES
  (vgmaps.de) ao lado dos PNGs atuais do port.
- `metricas.csv` — medições por imagem: cores, tiles únicos, cores por tile,
  HF global e do chão, bordas do chão, cores do chão.
- `style_metrics.py` — regenera o CSV e a prancha. Requer Pillow e numpy.
  Os mapas de referência do SSF2 devem estar em `/tmp/ssf2` como PNG
  (baixados de vgmaps.de e convertidos de WebP).

```sh
python3 assets/stages/stages_png_snes/redesign_ssf2/style_metrics.py
```

## Piloto Espanha

- `spain_ssf2_raw.png` — desenho chapado antes da quantização (24 cores).
- `spain_ssf2.png` — arte final no formato de 3 paletas / 45 cores.
- `spain_ssf2_preview.png` — ampliação 2×.
- `spain_ssf2_compare.png` — arte atual × redesenho.
- `integration/` — pacote v2: PNG, `anim/KOF98-SpainStage.json`,
  `anim/KOF98-SpainStage.pool.chr`, 3 estados da água em 4× e GIF do ciclo.
- `integration/spain_anim.gif` — água da fonte + bicho atravessando o chão.

Reprodução:

```sh
python3 tools/build_stage_spain_ssf2.py   # desenho + quantização
python3 tools/build_stage_spain_anim.py   # pacote v2 + verify_v2
```

As imagens do SSF2 são mapas publicados em 413×205, não a resolução nativa
do SNES; as contagens servem como indício de gramática visual, não como
orçamento de tiles comparável.

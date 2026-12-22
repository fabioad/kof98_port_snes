# Cenários vindos do port N64 → SNES

Estes são os **cenários ativos do build** desde 22/12/2026. Substituem
`stages_v2` (ARCADE) e `stages_snes450` (FIGHTER SCALE = SNES), que ficam no
repositório só como histórico.

A arte original é do KOF '98, extraída no projeto irmão `kof98_snes_port`
(`kof98_n64_rea/kof98_64`): 320×224 por cenário, com os 8 valores do contador
de auto-animação do LSPC. Nada aqui depende daquele diretório para compilar.

| Caminho | Conteúdo |
| --- | --- |
| `frames/*.png` | Entrada: os 8 quadros empilhados (320×1792), cores RGB555 exatas. |
| `json/*.json`, `stages.json` | Descritores originais (proveniência) e período da animação. |
| `arcade/*`, `snes/*` | Pacotes prontos, lidos direto pelo build: `.chr`, `.map`, `.pal`, `.pool.chr`, `.json` (clipes) e `.png` (prévia da pose 0). |

## Refazer

```sh
python3 tools/import_n64_stages.py /caminho/para/kof98_snes_port   # frames/
python3 tools/stage_n64_quant.py [--gif DIR] [NOME ...]            # arcade/ e snes/
```

Nenhum dos dois roda no `make`. `--gif` grava comparações animadas (original em
cima, SNES embaixo). Orçamentos, geometria e o caso da China estão explicados
no cabeçalho e nas constantes de `tools/stage_n64_quant.py`.

O nome de cada PNG em `arcade/` define a ordem dos cenários (`stageidx`), e com
ela a música e as regras da campanha: não renomeie.

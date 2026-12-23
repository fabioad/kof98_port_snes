# Cenários vindos do port N64 → SNES

Estes são os **cenários ativos do build**, nos modos ARCADE e SNES. Substituem
`stages_v2` e `stages_snes450`, que ficam no repositório só como histórico.

A arte original é do KOF '98, extraída no projeto irmão `kof98_snes_port`
(`kof98_n64_rea/kof98_64`): 768×224 por cenário, a largura inteira do arcade,
com os 8 valores do contador de auto-animação do LSPC. Nada aqui depende
daquele diretório para compilar.

| Caminho | Conteúdo |
| --- | --- |
| `frames/*.png` | Entrada: os 8 quadros empilhados (768×1792), cores RGB555 exatas. |
| `json/*.json`, `stages.json` | Descritores originais (proveniência) e período da animação. |
| `wide/*` | Pacotes prontos, lidos direto pelo build: `.chr`, `.anim.chr`, `.pal`, `.json` (mapa, cargas por coluna, clipes) e `.png` (prévia da pose 0). |

`USAWharfStage-B` usa os tiles e o mapa de `USAWharfStage` e só tem a paleta
própria.

## Refazer

```sh
python3 tools/import_n64_stages.py /caminho/para/kof98_snes_port   # frames/
python3 tools/stage_n64_quant.py [--gif DIR] [NOME ...]            # wide/
```

Nenhum dos dois roda no `make`. Orçamentos, geometria e o caso da China estão
explicados no cabeçalho de `tools/stage_n64_quant.py`.

O nome de cada PNG em `wide/` define a ordem dos cenários (`stageidx`), e com
ela a música e as regras da campanha: não renomeie.

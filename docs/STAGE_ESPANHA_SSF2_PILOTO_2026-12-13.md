# Piloto Espanha no estilo SSF2

Data: 13/12/2026. Status: arte + clip prontos e verificados; **ainda não
trocados no build ativo**.

Análise que originou o piloto:
[`STAGES_REDESIGN_SSF2_2026-12-13.md`](STAGES_REDESIGN_SSF2_2026-12-13.md).
Artefatos: `assets/stages/stages_png_snes/redesign_ssf2/`.

## O que foi feito

Redesenho completo dos 512×224 da Espanha, desenhado por código (formas
chapadas + motivos repetidos), sem IA — a geração por imagem falhou por
créditos e o resultado procedural deu mais controle sobre tiles e paleta.

O que veio do arcade e foi preservado:

- três arcos mouriscos grandes em vez de cinco pequenos;
- colunas douradas com capitel e base, em ritmo de pares;
- fonte ao centro, em silhueta clara contra nicho escuro;
- pátio claro ao fundo, moldura escura e lanternas nas laterais;
- plantas nos cantos;
- as duas animações reais do SFF: a água da fonte (BG 10) e o bicho que
  atravessa o chão (BG 20).

O que mudou em relação à arte v2:

| Item | v2 (arcade reduzido) | Piloto SSF2 |
| --- | --- | --- |
| Arquitetura | 5 arcos, relevo fotográfico, dither | 3 arcos, 1 motivo 16×16, 3–4 tons por material |
| Fundo dos arcos | céu + palácio detalhado | 3 bandas de céu + arcada chapada |
| Fonte | 3.515 cores na origem, água ruidosa | silhueta creme em 4 tons, nicho escuro atrás |
| Chão | foto de pedra polida, HF 2,06 | treliça mourisca dourada, 1 motivo, HF 22,7 |
| Cores | 41 | 21 |
| Tiles únicos | 970 | 370 (348 no alocador) |
| Cores por tile | 5,53 | 2,84 |

## Números

Medidos com `assets/stages/stages_png_snes/redesign_ssf2/style_metrics.py`:

| Métrica | v2 | Piloto | Faixa alvo |
| --- | ---: | ---: | --- |
| Tiles únicos | 970 | 370 | ≤ 512 no alocador |
| Tiles no alocador | 463 | 348 | ≤ 512 |
| Cores | 41 | 21 | 45 (3×15) |
| Cores/tile | 5,53 | 2,84 | ≤ 6 |
| HF global | 10,73 | 11,40 | 9–23 |
| HF do chão | 2,06 | 22,73 | 9–23 |
| Bordas do chão | 25,4% | 30,6% | 25–55% |
| Cores do chão | 7 | 9 | 8–25 |
| Pool de animação | 141 | 15 | ≤ 64 |

O chão saiu do extremo "chapa lisa" (HF 2,1) para o meio da faixa, com um
único motivo periódico. A treliça é desenhada em 1 px dourado sobre azul
escuro; o contraste é alto de propósito, porque é o único elemento claro
da metade inferior.

## Animação

O clip antigo animava 33 células em 7 estados e custava 141 tiles. O novo
anima só o que o olho lê como água:

| Item | Valor |
| --- | --- |
| Células | 10 |
| Estados | 3 |
| Tiles de pool | 15 |
| Pixels alterados por pose | 0 / 19 / 19 |
| Sequência | pose 0 (26), 1 (18), 2 (18), 1 (16) = 78 ticks |
| Pose 0 | idêntica à arte estática (sem salto na primeira troca) |

As poses acendem quatro brilhos de 2×2 px na água da bacia e deslocam a coroa
do jato central. É o mesmo princípio do SSF2: a superfície não se mexe, o
brilho se mexe.

O bicho do chão (SFF grupo 20, 9 poses) fica como **mover OBJ**, no mesmo
mecanismo da gaivota da Coreia (352 ticks de travessia), e não entra no
tilemap. Por isso ele não aparece na arte estática nem no pool.

## Verificação

```
$ python3 tools/build_stage_spain_anim.py
KOF98-SpainStage: 348 tiles estaticos, rmse 0.0089
clip: 10 celulas, 15 tiles de pool, pixels alterados por pose [0, 19, 19]
OK  KOF98-SpainStage: static 348/512, png-vs-ppu diff px 0, pool 15/160,
    clips 1, clip errors 0
```

O `verify_v2.py` passa pelo caminho independente: converte o PNG com o
`emit_stage` real, decodifica o CHR/mapa/CGRAM como o PPU e confere cada
estado do clip contra a arte. Zero diferenças de pixel.

## Como reproduzir

```sh
# desenho + quantização + prévias
python3 tools/build_stage_spain_ssf2.py
# pacote v2 (PNG + clip + pool) + verificação
python3 tools/build_stage_spain_anim.py
```

Saídas:

| Arquivo | Conteúdo |
| --- | --- |
| `redesign_ssf2/spain_ssf2.png` | arte final no formato do pipeline |
| `redesign_ssf2/spain_ssf2_preview.png` | ampliação 2× |
| `redesign_ssf2/spain_ssf2_compare.png` | atual × redesenho |
| `redesign_ssf2/integration/KOF98-SpainStage.png` | PNG pronto para o v2 |
| `redesign_ssf2/integration/anim/KOF98-SpainStage.json` | clip de 3 estados |
| `redesign_ssf2/integration/anim/KOF98-SpainStage.pool.chr` | 15 tiles 4bpp |
| `redesign_ssf2/integration/spain_anim_states.png` | 3 estados da água em 4× |
| `redesign_ssf2/integration/spain_anim.gif` | água + bicho em ciclo |

## Para entrar no build

1. Backup do estágio ativo: `git show HEAD:assets/stages/stages_v2/...` ou
   copiar o PNG/anim atuais.
2. Copiar `integration/KOF98-SpainStage.png` e `integration/anim/*` para
   `assets/stages/stages_v2/` e `assets/stages/stages_v2/anim/`.
3. Rodar `python3 tools/build_stages.py` e confirmar que o pool da Espanha
   aparece com 15 tiles.
4. Testar no emulador: troca de cenário, câmera, HUD, luta completa e a
   cadência da água (78 ticks).
5. Comparar com a mesma câmera e recorte do antes/depois.

## Riscos e pendências

- **Estilo isolado.** A Espanha vai ficar mais chapada que os outros nove
  cenários até a Fase 3. É o esperado num piloto, mas a mistura é visível no
  modo arcade.
- **Bicho OBJ.** O `obj_resident` da Coreia é o modelo, mas a gaivota hoje é
  especificação no JSON; o loader de OBJ de cenário precisa aceitar o segundo
  clip. Sem isso, o bicho fica só na prévia.
- **Fonte estilizada.** A silhueta lê bem, mas perde o jato em arco do
  arcade; se a intenção for manter o arco, é trocar as cortinas por duas
  parábolas de 2 px.
- **Chão no limite de HF.** 22,7 está no topo da faixa; se a treliça
  competir com os sprites em movimento, reduzir o dourado para `GOLD_D` puro.

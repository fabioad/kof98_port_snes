# Redesenho SSF2 dos 4 cenários com IA — 2026-12-14

Rua japonesa, Coreia, Bazar e Pátio ferroviário redesenhados a partir do
layout do `stages_v2`, no estilo chapado do Super Street Fighter II, usando
`openrouter/google/gemini-nano-banana-3` (~US$ 0,05 por imagem de 2K).

**Status (revisado):** os quatro pacotes `*_final` são apenas candidatos técnicos,
**não aprovados visualmente** e **não integrados** ao build. A comparação mostrou
perda de objetos e detalhes reconhecíveis. Não usar a seção de integração abaixo
até haver aprovação visual. O custo anterior (~US$ 0,65) era uma estimativa,
não uma leitura do saldo real; houve pelo menos mais uma geração depois dela.

Uma nova tentativa do Bazar, `ai/ready/bazar_rich/`, preserva mais bancas,
mercadorias, pessoas e piso de pedra. Passou no `verify_v2` (495/512 tiles,
0 erros de clip); sua comparação está em `bazar_rich/compare.png`. Ainda é
um **experimento**, não substitui `bazar_final` nem prova que o estilo SSF2
esteja aprovado. A próxima decisão é visual: manter a densidade de objetos,
mas remover apenas ruído de superfície, sem reduzir a cena a formas vazias.

Segunda rodada de candidatos ricos, também **sem integração**:
`ai/ready/{jpn,korea,bazar,yard}_rich/`. Comparação conjunta:
`ai/ready/ssf2_4_stages_rich_comparison.png`. `verify_v2` passa nos quatro
com clips intactos: japonesa 489/512, Coreia 502/512, Bazar 495/512,
Pátio 501/512 tiles. A comparação mostra preservação muito melhor da cena,
mas **não** uma vitória visual definitiva: japonesa e sobretudo Pátio ainda
têm ruído fotográfico perceptível. `style_metrics`/HF não medem fidelidade
de objetos ou qualidade de pixel art. Candidatos para revisão humana, não
aprovação automática.

## Resultado

| cenário | tiles | livres | cores/tile | HF | HF chão | bordas chão | v2 (tiles / c/tile / HF) |
|---|---|---|---|---|---|---|---|
| Rua japonesa (`KOF98-JpnStreetStage`) | 486 | 26 | 2,70 | 7,18 | 4,66 | 5,6% | 902 / 5,05 / 13,40 |
| Coreia (`KOF98-KoreaStage`) | 502 | 10 | 3,21 | 7,72 | 0,55 | 1,4% | 905 / 5,08 / 13,36 |
| Bazar (`KOF98-Mid.EastStage`) | 491 | 21 | 3,07 | 6,16 | 1,31 | 5,4% | 992 / 5,43 / 12,02 |
| Pátio (`KOF98-USAYardStage`) | 499 | 13 | 3,15 | 6,11 | 5,05 | 13,6% | 875 / 6,28 / 13,55 |

`tiles` é o consumo real de VRAM (padrões únicos entre flips e paletas),
medido pelo `verify_v2`; `HF` e `cores/tile` vêm do `style_metrics.py`.
Os números de tiles do v2 nessa tabela são padrões de 8×8 **sem deduplicação
por flips/paletas**, medidos pelo `style_metrics`; não são consumo de VRAM.
O v2 já cabe no limite de 512 tiles de VRAM. HF menor mede menos variação,
mas não comprova melhor arte: parte da redução veio da remoção indevida de
detalhes. A coluna "livres" dos candidatos é margem técnica, não aprovação.

Folha de contato: `assets/stages/stages_png_snes/redesign_ssf2/ai/ready/ssf2_4_stages.png`.

## Pacotes candidatos (não aprovados visualmente)

```
assets/stages/stages_png_snes/redesign_ssf2/ai/ready/<cenário>_final/
    KOF98-<...>Stage.png     arte 512x224, P, 3x15 cores
    anim/KOF98-<...>Stage.json + .pool.chr    clips originais, sem alteração
    preview.png              arte nova em 2x
    compare.png              v2 x arte nova
```

`verify_v2.py` passa nos quatro com `png-vs-ppu diff 0`, pool intacto
(160/160, 156/160, 160/160, 160/160) e **0 erros de clip** — as 16 animações
dos 4 cenários continuam válidas, sem gastar crédito em animação.

## Pipeline (`tools/stage_ai_adapt.py`)

```
python3 tools/stage_ai_adapt.py <jpn|korea|bazar|yard> <prancha.jpg> \
    --tag final --sigma 0.10 --lock --clean 1
```

1. **`fit`** — reduz a saída da IA (~1535x672) em etapas até 512x224.
2. **bilateral em OKLab** (`sigma_r 0.10`) — apaga textura fotográfica
   preservando contornos.
3. **`--lock`** — trava cada pixel numa das 45 cores do cenário *antes* do
   alocador. É o passo decisivo: sem ele o k-medoids usa dither para
   representar um tom que não existe na paleta, e o chão fica pontilhado.
4. **despeckle (`--clean`)** — filtro de moda 3x3 no mapa travado; a paleta
   tem cores quase iguais (ex. `#3A3131` e `#423A3A`) e sem isso o asfalto
   chapado vira xadrez de 1 px. `2` na japonesa, `1` onde há linhas finas
   (as tábuas do cais da Coreia).
5. **k-medoids** (`stage_requant.reduce_tiles`) com os tiles da pose 0
   reservados, então recomposição da pose 0 e gravação do PNG indexado.
6. **`verify_v2.py`** roda de verdade ao final; se falhar, o script retorna 1.

## O truque que destravou o estilo

A primeira leva (image-to-image fiel ao PNG v2) saiu como *fotografia
posterizada*: o modelo mantinha a textura da fonte e a quantização inventava
tons (um verde-cinza no lugar da tábua clara). A correção foi **passar a
paleta literal no prompt**, em hex, com o papel de cada cor:

> YOU MUST USE EXACTLY THESE 15 COLOURS AND NOTHING ELSE: `#3A528C #5A7BAD
> #D6D6B5 ...` — water: `#3A528C`; pier boards: `#A58452 #8C734A #7B4219
> #9C5221`; deepest shadows: `#211910`.

Os prompts que limitavam a cena a um grupo de 15 cores reduziram o erro de
quantização, mas também incentivaram a perda de elementos. O desenho precisa
voltar a preservar o conteúdo da referência. Cada tile ainda precisa caber em
um dos três grupos de paleta, independentemente da quantidade de cores
nomeadas no prompt.

## Integração (quando aprovado)

```sh
cd assets/stages/stages_png_snes/redesign_ssf2/ai/ready
for k in jpn korea bazar yard; do
  cp $k_final/KOF98-*.png ../../../../../stages_v2/
done
cd -
python3 tools/build_stages.py     # roda pelo make, confere e gera o build
make
```

Só o PNG estático é substituído; `anim/*.json` e `anim/*.pool.chr` ficam
como estão. O piloto da Espanha continua fora do build.

## Ressalvas conhecidas

- **Coreia**: o cais ficou com 2 faixas de tom (o modelo pintou as 4 tábuas
  em 2 tons), então o chão é bem chapado (HF chão 0,55). É o chão da luta:
  legível, mas sem textura. Se incomodar, uma geração pedindo quatro tons
  bem afastados resolve.
- **Rua japonesa**: o asfalto ficou escuro (sob o viaduto). Dá contraste com
  os sprites, mas é mais escuro que o v2.
- Sobram alguns pixels isolados de neon (1 px) na japonesa e no bazar,
  herdados de luzes da fonte; o despeckle remove a maioria.
- Pessoas em todos os cenários são silhuetas de 2 tons, sem rosto — de
  propósito, para caber no orçamento e casar com o SSF2.

## 2026-12-14 (b): pessoas e locomotiva do arcade

Pedido: as pessoas animadas de Japão e Bazar deveriam ser as do arcade
(mais definidas) e o Pátio deveria ficar só com o trem do meio, montado
como bloco de tiles ao estilo "chefe grande".

### Como foi feito

`tools/stage_people_arcade.py` (Japão, Bazar)

1. renderiza a camada de pessoas do `.sff` do arcade em cada pose, no
   mesmo instante dos estados do clip v2, e reduz para 512x224 em RGB
   pré-multiplicado (sem franja cinza no contorno);
2. cola só as silhuetas humanas sobre a prancha nova (carros, bancas e
   fundo ficam do desenho novo);
3. quantiza nas 45 cores do cenário; as células com gente recebem tiles
   reservados, e o fundo é reduzido com o que sobra;
4. reescreve o clip de pessoas: poses reduzidas a 4, células podadas por
   ordem de movimento, tudo dentro do segmento de pool já reservado;
5. `verify_v2.py` roda de verdade.

`tools/stage_yard_train.py` (Pátio) — **nada removido do cenário**

1. base: a prancha rica (`yard_rich`), com todos os elementos (trens da
   direita, prédios, gantry, cercas, trilhos);
2. apenas a **locomotiva central** é substituída pela do arcade, num bloco
   fixo de células com tiles dedicados (`LOCO_RECTS` = silhueta, `--dy`
   assenta nos trilhos) — o "chefe grande" de tiles;
3. dentro do bloco, o que não é locomotiva vem do fundo travado no mesmo
   grupo de paleta, então não há costura;
4. `--floor-flat` dá peso 0.22 às linhas do cascalho: o chão vira campo
   chapado (bom para os sprites) e os tiles liberados vão para prédios e
   trens;
5. os clips continuam: só as células totalmente cobertas pela locomotiva
   deixam de animar (o resto do clip de trem/fumaça segue).

### Resultado

| cenário | tiles | pool | clips | observação |
|---|---|---|---|---|
| Rua japonesa (`jpn_people`) | 479/512 | 160/160 | 7 | 4 poses, 21 células; 144 células de gente no estático |
| Bazar (`bazar_people`) | 492/512 | 160/160 | 3 | 4 poses, 18 células; 200 células de gente |
| Pátio (`yard_train_keep`) | 490/512 | 160/160 | 3 | locomotiva em 182 células / 234 padrões dedicados; cenário completo |

Comparação: `ai/ready/ssf2_people_train.png`. `verify_v2` OK nos três
(`png-vs-ppu diff 0`, 0 erros de clip).

### Custos e limites medidos

- Colar **todas** as pessoas do arcade, sem curadoria, não cabe: Japão ia a
  577/512 e Bazar a 658/512 só no estático. Foi preciso limitar às células
  que realmente animam.
- Preservar as silhuetas completas consome 177 (Japão) e 231 (Bazar)
  padrões, então o **fundo perde detalhe** para pagar a conta — é o preço
  direto de ter pessoas nítidas com 512 tiles.
- Só as células que mudam de pose animam; o resto da multidão fica na pose
  estática (correto, mas sem balanço).
- No Pátio, o bloco do trem custa ~234 tiles. Para caber sem remover nada,
  o cascalho do chão foi achatado (`--floor-flat 56`); prédios, trens e
  gantry continuam lá, com um pouco menos de micro-detalhe.
- `ai/ready/yard_train_final/` (versão anterior, sem os trens da direita)
  foi um mal-entendido e **não** é o candidato válido: use
  `yard_train_keep/`.
- Se a prioridade for fundo rico a qualquer custo, o caminho alternativo é
  reduzir a locomotiva (bloco menor, mais fundo) — piora o trem.


## 2026-12-14 (c): as quatro pranchas escolhidas

Pranchas aprovadas: `ai/jpn_c.jpg`, `ai/korea_rich.jpg`, `ai/bazar_a.jpg` e,
no Pátio, composição `ai/yard_mix.png` = trens chapados do `yard_a` por cima
do resto do `yard_rich`, com máscara gaussiana de 7 px (transição suave).

O `stage_ai_adapt.py` mantinha as 45 cores do v2, o que **lavava** as cores
novas (asfalto cinza-azulado do `jpn_c` virava oliva). Novo pipeline em
`tools/stage_pack_rebuild.py`:

1. paletas 3x15 desenhadas para a prancha, com peso extra nos pixels das
   poses do arcade (para os clips não ficarem sem cor);
2. clips **requantizados** nessas paletas — o movimento continua o do
   arcade, só as cores acompanham a arte;
3. mediana 3x3 antes das paletas: sem ela o alocador faz dither no asfalto;
4. estática com a pose 0 exata de cada clip, verificada pelo `verify_v2`.

| cenário | tiles | pool | clips |
|---|---:|---:|---:|
| Rua japonesa | 491/512 | 160 | 7 |
| Coreia | 505/512 | 160 | 3 |
| Bazar | 500/512 | 160 | 3 |
| Pátio | 497/512 | 160 | 3 |

`verify_v2` OK nos 10. Prévia com os clips aplicados:
`redesign_ssf2/preview/ssf2_escolhidos_na_rom.png` e um GIF por cenário.

# Redesenho dos cenários no estilo do Super Street Fighter II (SNES)

Data: 13/12/2026. Status: análise e proposta de arte; nada implementado.
Referência visual: mapas de SSF2 SNES em
<https://vgmaps.de/maps/snes/super-street-fighter-ii-the-new-challengers>.

Prancha comparativa: [`ssf2_vs_port.png`](../assets/stages/stages_png_snes/redesign_ssf2/ssf2_vs_port.png)
Medições: [`metricas.csv`](../assets/stages/stages_png_snes/redesign_ssf2/metricas.csv)
Reprodução: [`style_metrics.py`](../assets/stages/stages_png_snes/redesign_ssf2/style_metrics.py)

## Resumo

1. O problema não é o orçamento de 512 tiles. O port já cabe no limite. O que
   difere é **onde os tiles são gastos**: o SSF2 concentra a variedade em
   poucas formas grandes e repete motivos; o port distribui variedade em
   textura fina e dithering.
2. Espanha, Rugal e Porto vêm de fontes com ~2.500–3.500 cores e dithering
   fotográfico; o Bazar, mesmo com 15 cores, tem dither em toda a superfície.
   São os que mais parecem "grosseiros". O problema sobrevive à redução de
   paleta porque está na estrutura do desenho, não na contagem de cores.
3. Três regras resolvem a maior parte: **silhueta em 3 valores**, **um motivo
   periódico por superfície** e **chão com 1–2 motivos e contraste moderado**.
4. A animação já tem a arquitetura certa (poses reais, patches residentes,
   troca só de tilemap) e cobre os 10 cenários; o custo é que sete pools
   encostam no teto de 160 tiles, porque os clips animam retângulos inteiros.
   O piloto da Espanha anima só os brilhos da água e cai de 141 para 15 tiles.
5. Próximo passo recomendado: pilotos em **Espanha** (pior caso) e **China**
   (melhor caso), com critério de aceite novo, antes de tocar nos outros oito.

## 1. O que o SSF2 faz

Os mapas do site não estão na resolução nativa do SNES (413×205), então as
contagens abaixo servem como **indício de gramática visual**, não como
orçamento de tiles comparável. O que se mantém em qualquer escala:

| Cenário SSF2 | Cores | Cores/tile | HF | Bordas no chão | Cores no chão |
| --- | ---: | ---: | ---: | ---: | ---: |
| Japão (Ryu) | 95 | 6,8 | 10,6 | 53% | 17 |
| China (Chun-Li) | 73 | 5,2 | 12,2 | 27% | 8 |
| Espanha (Vega) | 79 | 6,6 | 18,8 | 54% | 16 |
| EUA (Ken) | 90 | 5,0 | 13,1 | 38% | 25 |
| URSS (Zangief) | 91 | 6,7 | 15,6 | 57% | 22 |

O que a prancha mostra, e que os números confirmam:

1. **Silhueta primeiro.** Cada cenário lê como 2–4 manchas escuras: o telhado
   de Ryu, a grade da Espanha, a massa de lojas da China. O detalhe é
   secundário.
2. **Motivo repetido, não textura.** O telhado de Ryu é um único motivo de
   telha repetido centenas de vezes. O piso da Espanha é um único motivo
   amarelo/azul. A China usa um leque de pedra no chão inteiro. A variedade
   está concentrada em 3–5 pontos (letreiro, fonte, personagens).
3. **Poucos valores por material.** Cada superfície tem 3–4 tons. Não há
   gradiente; quando há transição, é dither em faixa estreita (céu, água).
4. **Chão projetado.** O chão ocupa 30–40 px, tem 1–2 motivos, 8–25 cores e
   contraste moderado. Nunca é chapado, nunca é cascalho: é **padrão**.
5. **Multidão agrupada.** Pessoas viram uma massa de 4–6 cores; uma ou duas
   figuras ganham pose. É isso que permite animar barato.
6. **Cor com papel.** O SSF2 tem mais cores que o port (73–95 contra 14–45) e
   ainda assim parece mais plano, porque cada cor pertence a um material.

## 2. Diagnóstico dos dez cenários

Chão: HF mede ruído de alta frequência; "bordas" mede o quanto o chão muda
de pixel para pixel. SSF2 fica em HF 9–23 e bordas 27–57%. O port está nos
extremos: chapado demais ou ruidoso demais.

| Cenário | Grau | O que causa o aspecto "grosseiro" | Elementos do arcade a preservar |
| --- | --- | --- | --- |
| Espanha | A | Fonte com 3.515 cores; colunas com gradiente e dither; chão virou marrom chapado (HF 3,5; 6 cores no ready); arcos com o mesmo valor do fundo, sem profundidade | Arcos mouriscos, colunas douradas, fonte ao centro, pátio, moldura escura |
| Bazar (Mid. East) | A | 1.692 tiles na fonte; dither em todas as superfícies; blocos 8×8 visíveis; arquitetura e mercadoria competem | Rua de pedra dourada, toldos, guarda-sóis, bancas, público, fachada ornamentada |
| Rugal | A | 2.774 cores; maquinário orgânico com gradientes; piso xadrez sem motivo legível | Portal turquesa central, simetria, máquinas escuras, lâmpadas, piso marrom com passarela dourada |
| Porto (USAWharf) | A | 2.491 cores; cena noturna ruidosa; galpão e veículos sem silhueta limpa | Galpão laranja com cesta, van, carro, velas, skyline, doca, poças |
| Coreia | B | Cascalho do primeiro plano é o pior ruído do conjunto (HF 15,1; 34% de bordas com 12 cores); água texturizada | Casas claras, canal, barcos, colina, ponte vermelha, postes e fiação |
| China | B | Massa escura de árvores e pedras; deck com veios; contraste baixo entre planos | Pavilhão de telhado curvo, árvores, penhascos, rio/ceu, deck âmbar, remador |
| Rua japonesa | B | Excesso de veículos e letreiros; o chão quase desaparece (HF 5,8); leitura poluída | Vigas vermelhas, 3 veículos, público, faixa de pedestres, brilho da rua ao fundo |
| Pátio ferroviário | B | Cascalho e tijolo com ruído; locomotivas detalhadas demais para 512 tiles | Prédios industriais, cerca, placa de sinal, trilhos, locomotiva laranja, locomotiva grande, céu salmão |
| Templo japonês | C | Escuro, mas coerente; ruído nos veios da madeira e no telhado | Templo quebrado, portal azul, colunas, lua, assoalho |
| Porto B | C | Já tem 16 cores, mas repete o ruído do Porto | Mesmo layout com céu vermelho; deve ser **palette swap** do Porto |

## 3. Regras de redesenho (style bible)

1. **Teste dos 3 valores.** Converta para 3 valores; se o cenário deixa de ser
   reconhecível, a composição está errada. Mirar 2–4 formas dominantes.
2. **Três planos + oclusor.** Fundo em 2–3 bandas chapadas; meio com 2–4
   formas grandes; chão com 1–2 motivos; no máximo um oclusor de primeiro
   plano (moldura, grade, viga).
3. **Um motivo por superfície.** Telha, tijolo, pedra, água, madeira, grade.
   Repetir com H/V flip. Proibido textura única em área maior que 32×32.
4. **Terraços de valor.** Cada material com 3–4 tons, sem gradiente. Dither
   só em transição de céu/água e em menos de 10% da área.
5. **Chão.** 30–40 px de altura, 8–25 cores, 1–2 motivos, bordas entre 25% e
   55%, HF entre 9 e 23. Uma linha de 1 px mais clara no encontro com o
   cenário. Nada de alto contraste atrás da linha de luta.
6. **Multidão.** Massa de 4–6 cores, silhuetas agrupadas; 1–2 figuras com
   pose real. Não desenhar cada rosto.
7. **Contorno.** 1 px escuro só em objeto de primeiro plano e silhueta-chave.
   Nada de contorno no céu ou em textura.
8. **Cor com papel.** Uma dominante e um acento por cenário. As três paletas
   passam a ser famílias: A = céu/água/frio; B = pedra/arquitetura/quente;
   C = acentos/público/folhagem. Não espalhar as 45 cores.
9. **Detalhe-herói.** No máximo duas regiões com detalhe fino (rosto, placa,
   fonte). O resto é chapado.
10. **Leitura sob sprites.** O terço central é a área mais calma; o detalhe
    vai para as bordas e para cima.

## 4. Orçamento e pipeline

**Manter** 512 tiles estáticos, 3 paletas (45 cores) e flips. O redesenho não
precisa de mais tiles: motivos repetidos **liberam** orçamento, que deve ir
para 2–3 heróis e para as poses de animação.

O que muda é o critério de aceite. Hoje `stage_requant.py` otimiza erro OKLab
contra `hires/`, e isso **premia o ruído**: quanto mais fiel à foto com
dither, melhor a nota. Proposta:

- manter o erro de média 4×4 que já existe (é o que o olho lê como bloco);
- penalizar tile com mais de 6 cores e pixel isolado de minoria (1 px);
- penalizar HF no chão e no céu;
- bonificar repetição (menos tiles distintos por área);
- medir por região: herói, arquitetura, chão, céu.

Passe de limpeza depois da quantização, antes do orçamento de tiles:

1. filtro de moda 3×3 apenas onde o contraste local é baixo;
2. remoção de specke de 1 px;
3. junção de cores com ΔE < 2;
4. reconstrução de contorno em objetos-chave.

Atlas de motivos: 16–24 motivos de 8×8/16×16 por cenário, com flips. O cenário
é montado sobre o atlas; tiles únicos só nas ilhas de herói. É o método do
SSF2 e é o que faz "menos recorte" significar "menos tiles", não "menos
detalhe".

## 5. Animações

**Estado atual (pipeline v2):** todos os 10 cenários já têm clip. O pool é
**por cenário**, com teto de 160 tiles, e sete cenários encostam no teto.

| Cenário | Clips | Pool | Células do maior clip |
| --- | ---: | ---: | ---: |
| China | 1 | 160 | 43 |
| Rua japonesa | 7 | 160 | 15 |
| Templo | 5 | 160 | — |
| Coreia | 3 | 156 | — |
| Bazar | 3 | 160 | — |
| Rugal | 1 | 160 | — |
| Espanha | 1 | 141 | 33 |
| Porto | 3 | 160 | — |
| Porto B | 3 | 160 | — |
| Pátio | 3 | 160 | — |

O modelo está certo: poses reais do SFF, patch residente, troca só de
tilemap, chão e pés fixos. O problema é econômico: o clip da fonte da Espanha
anima **todo** o retângulo de 33 células em 7 estados e custa 141 tiles — só
para mover água. O piloto mostra que 10 células e 3 estados bastam, com 15
tiles.

Regras:

- animar **silhueta contra fundo chapado**, acima da cintura, pés fixos;
- 2 poses bastam; 3 para ciclo (remador, dançarina, gaivota);
- 1 clip focal + 1 ambiente por cenário;
- cadência: público/roupa 30–40 ticks por ciclo; água 18–24; fogo/energia
  12–20; gaivota 9 por pose. Atualizar a cada 2–4 frames, não todo frame;
- fases iniciais diferentes para não sincronizar;
- paleta travada entre poses; H-flip para inverter direção;
- o patch inclui o fundo chapado; **nunca animar textura**;
- **animar o brilho, não a superfície**: 3–4 pontos de 2×2 px que acendem em
  fases diferentes custam 6–10 tiles e leem como água corrente.

Receitas sugeridas (tiles = poses residentes):

| Cenário | Clip | Poses | Células | Tiles | Ciclo (ticks) |
| --- | --- | ---: | ---: | ---: | ---: |
| China | remador (existe) + lanterna | 3 + 2 | 16 + 3 | 48 + 6 | 78 / 80 |
| Japão | público + estudantes (existem) + sinal | 2 + 2 + 2 | 8 + 8 + 2 | 32 + 4 | 72 / 60 / 120 |
| Templo | lanterna + vaga-lumes (OBJ) | 2 | 4 | 8 | 90 / 60 |
| Coreia | observador + gaivota (existem) + ondulação | 2 + 3 + 2 | 4 + OBJ + 3 | 8 + 12 + 6 | 48 / 27 / 40 |
| Bazar | 3 clips (existem) + toldo | 2 | 3 | 58 + 6 | 100 |
| Rugal | portal + faísca | 3 + 2 | 8 + 2 | 24 + 4 | 60 / 24 |
| Espanha | água da fonte (**feito**) + bicho (OBJ) | 3 | 10 | 15 + OBJ | 78 / 352 |
| Porto | água + bandeira + público | 3 + 2 + 2 | 4 + 3 + 4 | 12 + 6 + 8 | 54 / 90 / 60 |
| Porto B | reusa os clips do Porto | — | — | 0 | — |
| Pátio | vapor + sinal | 3 + 2 | 6 + 2 | 18 + 4 | 50 / 120 |

Consequências:

- nenhum cenário precisa de mais de ~64 tiles de pool; o redesenho da Espanha
  caiu de 141 para 15 tiles e liberou 126;
- como o pool já é carregado por cenário, a economia vira espaço para um
  segundo clip, não para ampliar a reserva;
- o `stage_budgets` do `stage_animations.json` diz 32 tiles para o Bazar, mas
  o pipeline v2 usa 58–160. A fonte de verdade é o `anim/*.json` do v2; o
  arquivo antigo é só especificação.

## 6. Plano de execução

1. **Fase 0 — especificação.** Fixar as 10 regras, o atlas de motivos, as
   famílias de paleta e o novo script de aceite. 1–2 dias.
2. **Fase 1 — piloto Espanha.** É o pior caso e o que mais prova o método:
   arcos chapados, chão com motivo, dançarinas e público animados. Validar no
   emulador.
3. **Fase 2 — piloto China.** É o melhor caso: medir o que se preserva e o
   que se perde ao achatar. Ajustar a régua.
4. **Fase 3 — demais cenários**, nesta ordem de impacto: Bazar, Rugal, Porto,
   Coreia, Rua japonesa, Pátio, Templo, Porto B (palette swap).
5. **Fase 4 — animações por cenário** com patches esparsos e cadência nova.

## 7. Critérios de aceite

- 512 tiles, 45 cores, `verify_v2.py` sem diferenças.
- Silhueta legível em miniatura de 128×56 e em 3 valores.
- Chão dentro das faixas: HF 9–23, bordas 25–55%, 8–25 cores, 1–2 motivos.
- Nenhum tile com mais de 6 cores; nenhum specke de 1 px em área chapada.
- 1–2 clips animados por cenário, ≤ 64 tiles, pool por cenário.
- Luta completa no emulador: câmera, super, HUD, VRAM e cadência estáveis.
- Comparação antes/depois com a mesma câmera e o mesmo recorte.

## 8. Riscos e decisões pendentes

- **Gargalo de produção.** O ganho vem do redesenho manual; IA acelera a
  composição, mas reintroduz ruído. O passe de limpeza e a métrica nova são
  obrigatórios, não opcionais.
- **Paleta por família** pode não cobrir todos os materiais; testar na Espanha
  (pedra, dourado, turquesa, pele, tecido) antes de padronizar.
- **Pool por cenário** já existe no loader v2; o risco agora é o inverso:
  liberar tiles e não ter um segundo clip desenhado para usar o espaço.
- **Não aumentar tiles** sem mapear as faixas de VRAM, como já registra a
  proposta de 17/11.
- **Porto B** deve ser palette swap do Porto, não um desenho novo; isso
  economiza tiles e garante consistência.

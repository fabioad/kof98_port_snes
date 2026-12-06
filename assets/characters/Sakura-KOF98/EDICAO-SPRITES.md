# Sakura: contornos reforçados

O arquivo ativo é `Sakura.sff`; o `.def` existente já aponta para ele.
A cópia original está em `backups/Sakura.original.sff`.

Foram editadas 527 imagens da personagem em 92 grupos. Com os 46 quadros
vinculados, 573 entradas recebem o novo contorno. As outras 1.503 entradas
(efeitos, retratos e demais elementos) permanecem intactas.

O contorno externo ganhou um pixel nativo, com azul quase preto na roupa,
marrom na pele e vermelho escuro nas luvas/sapatos. Usa exclusivamente os
índices já existentes na paleta compartilhada. Todos os pixels opacos originais
foram preservados. As dimensões foram expandidas em dois pixels e os eixos
compensados em um, mantendo o alinhamento das animações e caixas de colisão.
É uma adaptação dos contornos; não redesenha anatomia ou sombreamento interno.

Referências locais: Kyo, Kasumi, Athena e Yuri, em
`/run/media/fabio/Dados/Fabio/kof98_port_snes/assets/characters`.

## Reproduzir e validar

```sh
node tools/thicken_outlines.mjs
python3 tools/validate_sprites.py
./testar-ikemen.sh
```

A conversão sempre parte do backup e não acumula engrossamentos. A validação
verifica as 2.076 entradas, índices, vínculos, paletas, eixos e a preservação dos
pixels originais. Veja `output/validation.json` e `output/comparacao.png`
(pares antes/depois: guarda, soco e chute agachado).

O teste de abertura do IKEMEN foi tentado em uma cópia temporária do runtime.
O sandbox negou a conexão aos sockets X11 e Wayland (`Operation not permitted`),
impedindo a conferência visual em jogo nesta sessão. O script acima abre Sakura
editada contra Kyo fora do sandbox e não altera a instalação do IKEMEN.

`output/estudo-contorno.png` é somente um estudo visual gerado com a ferramenta
imagegen integrada. Prompt: preservar Sakura, pose e roupa; reforçar o contorno
externo em aproximadamente um pixel nativo, com azul quase preto para roupa e
marrom escuro para pele, inspirado em KOF98; manter pixel art e transparência.
O SFF final usa o processamento determinístico de pixels indexados em JavaScript.

## Stand com ritmo de KOF98

`tools/stand_kof98.py` gera a Action 0 com 14 passos (59 ticks) a partir dos
quadros 0,0..0,6 com o contorno reforçado:

- intercalações de 1 px no balanço do corpo. Os pés ficam fixos e uma linha
  da coxa/joelho é duplicada ou removida;
- pausas curtas no topo e no fundo do balanço (5 ticks), como nos stands de
  KOF98;
- a fita da bandana atrasada um passo em relação ao corpo e sempre em
  movimento, inclusive nas pausas, como a bandana do Kyo ou o cabelo de
  Iori/Athena.

Os sprites novos são 0,7..0,15, inseridos logo após 0,6 com a mesma paleta.
Os vínculos foram ajustados. Backups: `backups/Sakura.pre-stand-kof98.{sff,air}`.
Prévias: `output/sakura-stand-novo.gif`, `output/sakura-stand-antes-depois.gif`
e `output/sakura-stand-quadros.png`.

```sh
python3 tools/stand_kof98.py preview   # só gera as prévias
python3 tools/stand_kof98.py apply     # grava no SFF/AIR (recusa se já aplicado)
```

Se `thicken_outlines.mjs` for rodado de novo, ele reconstrói o SFF a partir do
original e apaga os quadros 0,7..0,15. Depois dele, rode `apply` novamente.

## Roupa SFV (uniforme com colete)

`tools/sfv_outfit.py` troca só a roupa dos 536 quadros únicos do corpo
(grupos < 6000 com a paleta compartilhada), usando como referência
`assets/sakura_sf5/Img_sfv_sakura.webp` e `sakura_sfv.jpg`. Pele, cabelo,
rosto, pulseiras, contornos, eixos e transparência não mudam.

Como a paleta continua com 15 cores, a roupa é refeita por regiões em cada
quadro:

- saia azul -> preta-arroxeada (índices 13-15 na paleta);
- tronco da blusa perto da cintura -> colete preto com debrum rosa; mangas,
  ombros e gola seguem brancos. A barriga exposta e a ponta do lenço perto da
  cintura entram no colete;
- lenço amarelo -> rosa (o índice 9 vira rosa, também usado no debrum e na
  listra da meia);
- tênis vermelho + meia branca -> bota marrom; meia preta até meia-canela
  com listra rosa;
- faixa da cabeça e fitas -> vermelho.

A paleta nova também vai para `act/act01.act` (Pal.Defaults = 4), usada como
paleta base do P2. As outras ACTs não mudam e seguem coerentes por índice.
Os ícones 9000/9001 herdam a paleta, então o lenço deles fica rosa e a gola
mais escura, mas os pixels não foram redesenhados.

```sh
python3 tools/sfv_outfit.py preview   # prévias em output/sfv-outfit-*
python3 tools/sfv_outfit.py apply     # grava Sakura.sff, Sakura_classic.sff
                                      # e act01.act
```

### No jogo (SNES)

A roupa SFV é a padrão: `Sakura.sff` é o SFF da Sakura normal. A roupa
clássica do KOF98 fica em `Sakura_classic.sff`, que é cópia exata do SFF
anterior à troca, com os mesmos quadros, eixos e caixas. No jogo, ela é a
personagem oculta `sakuraclassic`:

- **Seleção:** segure **L+R** ao confirmar a Sakura. Funciona só para
  jogador humano e com o arquivo `.msu` presente, como a Li-Fen na célula da
  Chun-Li. A CPU nunca escolhe a clássica.
- **Build** (`tools/build_fight.py`, bloco "Sakura clássica"): clona a
  config da Sakura já ajustada e espelha automaticamente todas as tabelas por
  personagem que têm linha `"sakura"`. As falas de vitória são as da Sakura
  (`QUOTE_ALIASES`), e o projétil reaproveita o mesmo atlas.
- **Engine:** `MkSelectFar` (`src/engine/mrkarate.asm`) faz a troca. O
  Shoryuken de 5 hits (`cancel_gate.asm`) e o Shinkuu de 8 contatos
  (`mrkarate_combat.asm`) aceitam `CharSakuraclassic`.

O `apply` sempre parte de `backups/Sakura.pre-sfv-outfit.sff` e
`backups/act01.pre-sfv-outfit.act`, então pode ser repetido depois de mudar
os parâmetros. Depois de gravar, ele relê o SFF e confere pixels e paletas.
Se `thicken_outlines.mjs` ou `stand_kof98.py apply` forem rodados de novo,
apague esse backup antes de reaplicar a roupa. Os PNGs indexados com a roupa
nova ficam em `assets/sakura_sf5/sakura_sfv/` para conferência ou retoques
manuais.

Limitação conhecida: em poucas animações (120/121/800), as pontas da fita
são largas e grudadas nas costas. Nelas só a faixa da testa fica vermelha e
as pontas continuam brancas.

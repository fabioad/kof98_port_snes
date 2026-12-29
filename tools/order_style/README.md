# order_style: desenho -> retrato de ORDER SELECT do KOF'98

Converte um desenho de outro traço para o estilo dos retratos de
`assets/select_characters/order_select_chars/`. Roda em CPU, sem serviço externo;
o `uv` baixa as dependências (PyTorch CPU, OpenCV) na primeira vez.

    uv run --script order_style.py gera modelo.pt desenho.png saida.png --base 125 --folha previa.png

`--base` é a linha do desenho onde o busto é cortado (logo abaixo do peito). É o
ajuste que mais importa: a cabeça deve ficar com cerca de metade da altura.

| opção | efeito |
|---|---|
| `--topo N` | 1ª linha usada do desenho (padrão: topo da figura) |
| `--altura 95` | altura final em pixels |
| `--cores 28` | máximo de cores opacas; use 15 para caber em uma paleta |
| `--luz 1.5` | força da luz (vinda de cima) medida nos retratos |
| `--sombra 0.6` | 0 = sombras do desenho, 1 = proporção de sombra do KOF |
| `--traco 1` | reforço de linhas finas: boca, nariz, mechas, listras |
| `--paleta desenho` | mantém as cores do desenho em vez dos tons do KOF; melhor quando a origem já é pixel art ou tem sombra muito dura |
| `--rede 1` | intensidade da rede; abaixo de 1 suaviza rostos que saíram duros |
| `--fundo 2d83c7` | cor do fundo; remove também os vãos fechados (entre braço e corpo, por exemplo) |
| `--tolerancia`, `--franja` | recorte do fundo; dispensáveis se o PNG já for transparente |
| `--espelha` | vira o retrato |

## Como funciona

1. Separa a figura do fundo liso, corta o busto e reduz à escala dos retratos.
2. Aplica a luz medida nos retratos (regressão claro/escuro x volume).
3. Uma U-Net pequena, treinada para desfazer uma "pintura" dos retratos (borrão,
   contraste lavado, JPEG), devolve contraste, linha escura e pixel duro.
4. Cada material (pele, cabelo, cada pano) recebe os tons do material mais
   parecido entre os retratos.

## Treino

    uv run --script order_style.py treina ../../assets/select_characters/order_select_chars modelo.pt

Não ponha retratos gerados na pasta de treino. Para medir em retratos inéditos,
treine com `--fora yuri,kyo,...` e rode `avalia` com a mesma lista.

## Limites

Converte traço, luz e cor; não muda pose, expressão nem anatomia. Funciona melhor
com fundo liso e cabeça de pelo menos ~50 px de altura no desenho.

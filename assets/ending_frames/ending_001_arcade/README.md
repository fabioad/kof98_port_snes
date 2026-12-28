# Ending 001 — derrota do Omega Rugal (arcade)

Primeira cena depois de vencer o Omega Rugal no KOF'98 de arcade: Rugal ferido, o detonador,
a tela vermelha com o cronômetro, a explosão, o navio em chamas e o helicóptero. Termina
onde entra o cartão `STAFF`.

Extraída da ROM com a técnica da abertura (`assets/video/opening_n64`): nada foi filmado. O
MAME gravou, quadro a quadro, a VRAM, a paleta e a RAM. Aqui estão as peças lidas da C-ROM e a
lista do que muda em cada quadro.

![linha do tempo](linha_do_tempo.png)

## O que há aqui

| Pasta | Conteúdo |
|---|---|
| `tiles/` | 1.190 tiles de 16×16 em 4 bpp. `tiles.crom`: 128 bytes por tile, na ordem dos chips (64 do ímpar, 64 do par). `tiles.json`: número de cada tile na C-ROM. `tiles.png`: folha em cinza, 32 por linha |
| `sprites/` | 63 peças montadas em PNG com transparência. `montagens.json`: tiles de cada peça. `acoes.json`: animações da ROM (personagem `$28`) |
| `cena/` | A animação: peças, posições e paletas, só quando mudam |
| `quadros/` | Quadros prontos de 160×112, sem repetição, e um `.csv` por versão com a ordem e a duração |
| `som/` | `cena.flac` (48 kHz, gravado do MAME na versão americana) e `comandos.csv` (o que o 68000 mandou ao Z80) |
| `codigo/` | Código da cena em assembly e C, paletas da ROM, textos do elenco e a vida dos objetos |
| `previa_*.mp4` | Prévia ampliada 4×, para assistir |

## Três versões

| Nome | Quadros | Diferença |
|---|---|---|
| `americana` | 3.595 | sem sangue, roupa azul — é a das referências em `endinng_001` |
| `japonesa` | 3.593 | com sangue |
| `japonesa_cor2` | 3.593 | com sangue e a segunda cor do Rugal (verde) |

O código testa `$10A848` (0 = Japão) e cria um objeto de sangue por cima de cada pose do Rugal.
A segunda cor vale quando `$10A851` (ou `$10A862`, no lado 2) é 1. As duas japonesas foram
obtidas forçando esses bytes no MAME.

O quadro é de 1/59,1856 s; a cena dura 60,7 s.

## Tamanho

A cena é **160×112** no próprio arcade: uma janela em x 80–239, y 32–143, com os créditos do
elenco embaixo. Não existe arte maior na ROM; as referências em tela cheia são ampliação de
vídeo. Todos os sprites saem sem zoom.

## Formato de `cena/*.json`

`trechos` é uma lista em ordem; cada item vale por `dura` quadros a partir de `t`:

- `pecas`: `[montagem, x, y]`, de trás para a frente, em coordenadas da tela 320×224 (subtraia
  80 e 32 para a janela). Ausente = igual ao trecho anterior.
- `paletas`: linhas que mudaram. A chave é o número da linha em hexadecimal; o valor, as cores
  1–15 em palavras do Neo Geo (`D R0 G0 B0 RRRR GGGG BBBB`). `fundo` é a cor atrás de tudo.

Em `montagens.json`, `colunas` lista os tiles de cima para baixo como `tile:paleta:espelho`
(1 = horizontal, 2 = vertical), ou `null` onde não há tile. `016_clarao_cheio` e `001_moldura`
são as tiras que o jogo usa para o clarão e para esconder o que passa da janela.

## Código

O diretor é o objeto fixo `$108500`: cada fase grava a próxima rotina nele mesmo.

| Arquivo | Conteúdo |
|---|---|
| `cena.asm`, `cena.c` | 149 rotinas, `$087F18`–`$089567`: diretor, Rugal, destroços, cronômetro, navio, helicóptero |
| `motor.asm`, `motor.c` | 39 rotinas do motor que a cena chama: objetos, animação, paletas, brilho, texto |
| `paletas_rom.json` | listas (id → linha) e as cores de `$2D77F0 + id·32` |
| `elenco.json` | os 10 cartões do CAST (ponteiros em `$0B9DFC`) |
| `objetos.txt` | quando cada objeto entra em cada rotina, medido na versão americana |

- **Entrada:** `$0331BC` grava `$087F18` no diretor quando o índice do rival vencido
  (`$10A7EB`) é `$0D` ou mais. A saída é `$08958A` (STAFF).
- **Sincronia:** os objetos conversam por bits em `$1085CA`–`$1085CF`.
- **Claros e escuros:** `brilho_sobe`/`brilho_desce` somam ou tiram um valor de todas as
  cores da lista em `+$C2`; `paletas_transicao` mistura duas listas (o vermelho do detonador e
  o sépia do final).
- **Pular:** o bit 4 de `$10DA83` leva direto ao STAFF (`diretor_testa_pular`).

Os `.c` são a saída do Ghidra, para leitura; não formam um programa compilável. Os tipos estão em
`decomp/kof98/_motor/kof98.h`. Os nomes das rotinas são nossos, dados pelo que cada uma faz.

## Verificação

`ending_extract.py confere` monta os quadros usando **só os arquivos desta pasta** e compara com
os snapshots do MAME: 10.781 quadros nas três versões, nenhum pixel diferente dentro da janela.

Não foi conferido: o som das versões japonesas (só a americana foi gravada; a prévia japonesa usa
o som dela) e o texto do elenco, que fica fora da janela e está apenas em `elenco.json`.

## Como refazer

Os scripts ficam em `tools/kof98_re/`. O save state no quadro do KO está em
`work/kof98_re/ending/st/kof98/ko.sta` (MAME 0.285).

```sh
# 1. captura, uma pasta por versão: us (sem EP_POKE), jp e cor2
#    jp:   EP_POKE="10A848=0"
#    cor2: EP_POKE="10A848=0 10A851=1 10A862=1"
EP_OUT=<cap>/us/out EP_PNG=1 EP_LIM=4800 mame kof98 -rompath . -bios us -video none -sound none \
  -nothrottle -state_directory work/kof98_re/ending/st -state ko -snapshot_directory <cap>/us/snap \
  -snapname '%g/%i' -autoboot_script tools/kof98_re/ending_probe.lua
# 2. peças, cena e quadros; depois a conferência
python3 tools/kof98_re/ending_extract.py extrai kof98.zip work/kof98_re/re/prog.bin <cap> <saida>
python3 tools/kof98_re/ending_extract.py confere <cap> <saida>
# 3. código
python3 tools/kof98_re/ending_code.py work/kof98_re/re/prog.bin work/neogeo/sp-j2.sp1 \
  <cap>/us/out 217 work/ghidra/ghidra-headless <saida>/codigo
# 4. som, a partir de um -wavwrite com o mesmo save state
python3 tools/kof98_re/ending_sound.py <a.wav> <cap>/us/out 217 3595 <saida>/som
```

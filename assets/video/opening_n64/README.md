# Abertura animada

`opening.opn` é a abertura do KOF '98 que toca com o `.msu`: 2.711 quadros do
arcade, na cadência original, em 256×224. Ela vem do port SNES do projeto
`kof98_n64_rea` (`kof98_64/kof98_snes_port`), que redesenha cada quadro a
partir das ROMs do Neo Geo e só envia ao SNES os tiles que mudam.

O arquivo é gerado por `tools/build_opening_stream.py` (formato no cabeçalho do
script) e basta para o build; a pasta do outro projeto só é necessária para
gerá-lo de novo:

    python3 tools/build_opening_stream.py <kof98_snes_port>/game/data/intro

A frase SPECIAL EDITION do arcade virou SNES EDITION, no mesmo centro, com
`tools/build_opening_snes_edition.py`. Ele parte do `opening.opn` original, que
lê do git, e só muda os pacotes 795 a 854. Quem gerar a abertura de novo precisa
rodá-lo depois, passando o arquivo novo e atualizando o `SHA` do script.

- `tools/build_fight.py` copia o arquivo para dentro do `kof98-snes.msu`;
- `src/engine/msu_opening.asm` é o player;
- as vozes são o `kof98-snes-1.pcm`, que começa junto com o primeiro pacote, no
  relógio do arcade (59,19 Hz). Um pacote vazio por segundo mantém o SNES
  (60,10 Hz) nesse relógio.

Sem o `.msu`, a ROM usa a abertura de telas paradas de `src/gen_menu/intro`.

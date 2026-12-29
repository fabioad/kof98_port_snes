# Áudio aprovado: timbres de Turtles in Time

Fonte das 20 músicas do jogo. São os módulos de
`kof98-turtles-soundtest.sfc`, copiados sem alteração.

- instrumentos: as 16 amostras de *TMNT IV: Turtles in Time* (SNES), inteiras,
  tiradas da ROM do usuário por `music/kof98_turtles_soundtest/tools/extract_bank.py`;
- arranjo: os mesmos MIDIs, tocados como o driver da Konami toca (som seco,
  corte seco, "eco" em uma segunda voz). Quem toca o quê está em
  `music/kof98_turtles_soundtest/tools/songs.py`;
- Cipher e Cipher Beta mantêm o andamento anterior, porque a abertura e a tela
  de título são cronometradas por eles;
- cada módulo cabe no limite de ARAM das lutas (43.622 bytes) e o soundbank
  fica bem abaixo do teto de 360.448 bytes.

```sh
python3 music/kof98_turtles_soundtest/tools/build_soundtest.py
python3 music/kof98_turtles_soundtest/tools/install_game_pack.py
```

`manifest.json` guarda os hashes aprovados; `tools/approved_music.py` recusa
módulo ou MIDI alterado. Para voltar ao som anterior (guitarra), aponte `PACK`,
em `tools/approved_music.py`, e `MUSIC_PACK`, em `Makefile.pvsnes`, para
`assets/audio/guitarra`.

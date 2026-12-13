# Áudio aprovado: timbres do Dracula X

Fonte dos módulos de música do port, convertidos de novo a partir dos MIDIs
por `music/ffg_hq/tools/mid2it_ffg.py`, mas com o banco de instrumentos do
**Castlevania: Dracula X (USA)** em vez do banco Capcom (Final Fight Guy).

- banco: `music/kof98_dx_soundtest/dx_bank/` (ondas de 46-72 amostras
  extraídas dos SPC do jogo, percussão do próprio Dracula X);
- brilho: os ciclos melódicos passam por um shelf de 2 polos em 2,2 kHz,
  calibrado contra `music/esaka.mp3` (o agudo de 4-16 kHz cai de 16% para
  3,8%); a percussão e o loop de ruído não são filtrados;
- arranjo: idêntico ao pack FFG (8 canais, prioridade por família, estéreo
  por canal MIDI, envelopes com release curto);
- volume global de cada módulo normalizado para a mesma sonoridade do pack
  anterior (`music/ffg_energy/candidates/*.spc`), com pico limitado;
- teto do soundbank: o banco de música ocupa os bancos 51-55 e a metade baixa
  do 56 (abaixo de `RalfData`), 360.448 bytes no total. Com os três endings
  também no banco DX (gerados por `tools/build_cj_music.py` e
  `tools/build_jl_music.py`, fora deste pack), o soundbank fecha em
  356.158 bytes, 4.290 de folga, e nenhuma música precisa ser cortada
  (`stg8` segue em 280 s, como no pack FFG).

Gerado por:

```sh
python3 music/kof98_dx_soundtest/tools/build_game_pack.py
python3 music/kof98_dx_soundtest/tools/install_pack.py
```

`manifest.json` liga cada módulo ao destino, ao MIDI de origem e aos hashes
aprovados; `tools/approved_music.py` recusa payload ou MIDI alterado.
O pack anterior continua intacto em `assets/audio/ffg/`.

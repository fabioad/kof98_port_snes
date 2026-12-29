# Áudio aprovado: linha mais variada na guitarra (3.7.2)

Pacote anterior; o jogo usa agora `assets/audio/turtles`. São os módulos **GUITARRA** ouvidos e aprovados
em `kof98-guitarra-soundtest.sfc`, copiados sem alteração.

- notas, andamento, bateria e acompanhamento: iguais aos do pack anterior
  (`assets/audio/dx`, mais `assets/audio/cj` e `assets/audio/jl` nos endings);
- a linha mais variada de cada música toca uma guitarra distorcida com ataque
  de palheta. O canal escolhido está em
  `music/kof98_dx_soundtest/guitar_lead_report.json`;
- a amostra (2.160 bytes em BRR) vem da SoundFont FluidR3_GM, © 2000-2002,
  2008 Frank Wen, licença MIT;
- soundbank: teto de 360.448 bytes (bancos 51-55 e a metade baixa do 56,
  abaixo de `RalfData`).

```sh
python3 music/kof98_dx_soundtest/tools/make_guitar_lead_test.py
python3 music/kof98_dx_soundtest/tools/install_guitar_pack.py
```

`manifest.json` guarda os hashes aprovados; `tools/approved_music.py` recusa
módulo ou MIDI alterado. Para voltar ao som anterior, aponte `PACK`, em
`tools/approved_music.py`, e `MUSIC_PACK`/`CJ_ITS`/`JL_ITS`, em
`Makefile.pvsnes`, para os packs antigos.

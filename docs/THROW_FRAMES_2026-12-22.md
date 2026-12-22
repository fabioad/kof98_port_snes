# Quadros completos nos arremessos (2026-12-22)

Pedido: arremessos normais, especiais, supers e MAX pareciam estranhos (Andy
que pula, Lucky segurando o oponente, Shermie), e quem sofre parecia sair da
tela por falta de quadros.

## Causas

1. **Atacante.** O slot 75 era desenhado com 1 a 3 poses-chave, herança dos
   bancos CHR em ROM. Os clipes da fonte têm de 5 a 21 poses.
2. **Fim do golpe.** `trim_air.py` havia fundido os últimos elementos de vários
   `.air` no anterior: o atacante congelava durante a recuperação.
3. **Vítima.** O MUGEN anima o preso com `ChangeAnim2`, em clipes do *atacante*
   (815, 820, 1820...). O port mostrava uma pose genérica do começo ao fim.
4. **Altura.** Entre duas janelas de `TargetBind` o motor usa a próxima; em Kim,
   King e Daimon a vítima subia antes da hora e passava do topo da tela.

## O que mudou

Tudo nas tabelas geradas. No motor (ASM) só mudou o endereço de `MatureData`.

- `tools/throw_frames.py` (novo) concentra a lógica.
- **Atacante**: a arte original de cada elemento vai para `cfg["_clip_art"]` e
  é admitida enquanto couber na janela de 64 KiB dos metasprites. O que não
  couber usa a pose admitida mais próxima. Duração, dano e som continuam nos
  mesmos elementos.
- **Recuperação**: os elementos cortados voltam a partir de `.air.orig`, só
  quando a soma dos ticks confere (clipes editados à mão ficam como estão).
- **Vítima**: `VICTIM_CELS` lista os cels usados pelo elenco. Cada um é um slot
  de um quadro no `PoseTab` (7 em diante; 0 a 6 seguem sendo do Clark), trocado
  por linhas `TargetPose` (op21) nos ticks da fonte. Mínimo de 3 ticks por pose.
  Supers de sequência sem clipe próprio alternam reações a cada contato.
- **Voo** (sid 77): recuo seguido dos quadros de queda do próprio personagem.
- **Bind**: a vítima fica na última altura até a fonte levantá-la
  (`hold_gaps`). Saem os ajustes de +35 px (King) e +24 px (Yuri), que
  compensavam a pose genérica.
- **Soltura**: Shermie, Yuri e Ralf soltam a vítima quando a fonte a lança, e
  não no fim da recuperação (`velocity_release`).
- **Iori**: o arremesso segue a linha do tempo do 810, não mais a do 1305.
- **Espaço**: quatro peças 8x8 vizinhas e exclusivas viram uma 16x16. Mesmos
  pixels e mesmo upload, com menos bytes de metasprite e menos entradas de OAM.
- **FIGHTER SCALE = SNES**: o conjunto reduzido ganha os mesmos quadros e
  encheu as janelas dele. `snes_plan` passa a usar sobras pequenas do pool de
  arcade quando `SNES_WINDOWS` acaba (nunca janelas acima de 32 KiB nem o
  banco 50).
- **Banco 59**: as tabelas de cada lutador crescem cerca de 1,6 KB e as da Mature
  passaram dos 16 KB que tinham. `MATURE_ORG` foi de `$C000` para `$B000`, no
  gerador e em `fight.asm`.

## Limites conhecidos

- Linhas por tempo só alcançam 126 ticks. Depois disso a vítima troca de pose
  apenas nas 16 linhas de elemento que o motor lê; os arremessos muito longos
  (Lucky, por exemplo) mostram menos trocas no trecho central.
- Clark mantém as poses próprias, já ajustadas.

## Verificação

- `python3 -m pytest tools/tests/test_throw_frames.py`
- `python3 tools/throw_frames.py` lista os cels e quem os usa.
- Geração completa das tabelas com os 65 lutadores: tudo coube, com 478.966 bytes
  livres no pool, e nenhuma seção fixa passou a colidir com outra.
- Falta conferir em jogo: esta mudança foi validada nas tabelas geradas, sem
  montar a ROM.

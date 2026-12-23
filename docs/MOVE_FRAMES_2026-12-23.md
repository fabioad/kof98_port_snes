# Quadros completos nos golpes (2026-12-23)

Pedido: todos os quadros de todos os golpes de todo o elenco.

## Causa

`tools/smooth_air.py` / `trim_air.py` haviam fundido elementos dos `.air` quando
o CHR ainda morava na ROM. Hoje ele vem do `.msu`, e o limite não vale mais.

O corte não era só visual. O CNS da fonte fala em número de elemento
(`AnimElem = 7`); num clipe cortado esse elemento não existe ou é outro. Em
Rugal, Vice e Leona havia sons e movimentos presos a elementos inexistentes, e
caixas de ataque fora de hora.

## O que mudou

- `tools/smooth_air.py --moves tools/move_frames.json` devolve os elementos a
  partir do `.air.orig`: 983 quadros em 322 clipes de 32 lutadores. Os clipes de
  arremesso tratados em `THROW_FRAMES_2026-12-22.md` ficaram de fora.
- `tools/umfe_normal_anims.json` e `tools/umfe_close_anims.json` foram regerados
  (`python3 tools/neogeo/umfe_anims.py`). **Repetir sempre que um `.air` mudar**:
  o gerador ignora a linha do arcade cujos elementos não batem.
- `tools/build_fight.py`: as caixas feitas à mão (`air_box_patch_frames`) de
  Eiji, Rugal, Leona, Vega e Heidern e o corte do sid 89 da Sakura foram
  renumerados para os clipes completos, com a mesma janela em ticks.
- `tools/tests/test_move_frames.py`: os clipes restaurados são iguais à fonte e
  o timing do arcade ainda encaixa nos normais.

## Efeito no ritmo

- O acerto muda de hora onde a caixa estava deslocada. Ex.: Vice sid 103, do
  tick 29 para o 2, como na fonte.
- Golpes mais longos: Rugal sids 52/53/66 (35 para 54 ticks), Vice 58/87 (50
  para 70), Shermie 104 (102 para 137), Geese 85/86 (41 para 54).
- Outros variam poucos ticks: cada pose fica na tela pelo menos o tempo do seu
  upload, e quadros curtos de 1 tick não cabem nesse mínimo.
- Rugal: os normais de perto A e C começam 1 tick depois do arcade (2 para 3 e 5
  para 6), por terem mais quadros que ticks.

- Normais no ar de Rugal, Vice e Leona acertam na hora da fonte (ticks 5 a 9, antes
  até 24): agora pegam na descida do pulo. Apertados no alto, passam por cima.
- Rugal: f+B e C no pulo neutro voltam a acertar duas vezes. A fonte tem dois
  ataques em cada um; o segundo se perdia no corte.

## Verificação (contra a ROM 3.7.2)

- 2.618 execuções pelo controle (normais e comandos dos 33 lutadores com tabela
  alterada, a duas distâncias): as únicas mudanças de dano são as descritas acima.
- Fluidez, 30 lutadores em CPU x CPU: 124 poses descartadas, contra 136.
- Mr. Big espera ~2,8 quadros por pose e passa do limite do teste (2,6). Já era
  assim na 3.7.2.
- Unitários: as mesmas 57 falhas de antes. Headless: 130 de 185 passaram;
  as outras falham também na 3.7.2, menos `voice_cancel` e `demo_loop`.
  `voice_cancel` depende do quadro exato em que uma voz de 1 bloco acaba.
  `demo_loop` não previa a variante do Wharf sem o Duck King e foi corrigido.

## Normais de perto (3.7.3)

197 normais de perto de 56 lutadores usam o desenho próprio (1147 de 1147 desenhos).

- `tools/close_normals.py`: `art_clip` acha o clipe na fonte. Tempo e caixas são
  os do arcade quando medidos, senão os da fonte.
- O segundo contato sai no elemento dele (op18, arg 1; `CloseContactFar`). Só o
  último empurra; antes o primeiro também empurrava (Terry HP: 44 px para 26).
- Mantêm o desenho de longe os golpes sem versão de perto na fonte: Vice,
  Chizuru, Yashiro Orochi, Dr. Doom, Jason, Lucia, CJ e alguns botões de outros.
- Chris Orochi: 230/210/250 são de perto na fonte (`P2bodydist X <= 34`) e o port
  os usava a qualquer distância. De longe agora saem 240/220/260. O 240 acerta
  duas vezes na fonte; aqui um contato leva a soma (`source_hits`).
- Shermie Orochi ganhou HP e HK de perto. O LK de perto usava o golpe do HK
  (33 de dano); agora usa o próprio (9).
- Rugal: `META_PACK` junta células 8x8 em 16x16 e abre espaço nos 64 KiB. Os 406
  desenhos anteriores ficaram idênticos, e as 5 poses de vítima couberam.
- Billy HK, Krauser HP e Ken LP de perto batem alto e passam por cima do Kyo
  agachado.

Verificação: 780 execuções de perto (65 lutadores) sem travar, 520 seleções
perto/longe, e 1.304 das 1.369 poses vistas na tela. O resto não cabe no
upload de alguns quadros. Unitários: as mesmas 57 falhas antigas. Headless: 54
falhas; a única nova é `snes_pose_rate`, por Brian (2,67; limite 2,6), que em dez
lutas melhorou de 2,52 para 2,48.

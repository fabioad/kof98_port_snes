# Trava de supers (super lock) — relatório de aceitação

Data: 2026-12-05

## O que é

Nos supers e MAXes de vários hits, o adversário tomava o primeiro golpe e era
empurrado ou arremessado para longe, escapando do resto da sequência: um super
que deveria acertar dez golpes acertava um ou dois. Agora, como no arcade, o
adversário fica **preso até o último hit**.

A implementação é no motor de luta (`src/engine/super_lock.asm`), não golpe a
golpe, então vale para **todos os personagens**, inclusive os exclusivos do
port (CJ, Chun-Li, Duck King etc.):

- sem empurrão nem arremesso enquanto o super não termina;
- o adversário acompanha o atacante como um *TargetBind* (se o atacante
  avança, o adversário é levado junto; num canto do cenário é o atacante que
  recua, então não dá para atravessar quem está encurralado);
- o *knockdown* é adiado para o contato final;
- os contatos intermediários têm *hitstop* curto (4 ticks), o final mantém o
  do HitDef;
- supers de projétil e agarrões seguem as regras próprias de antes.

## Orçamento de dano

Com todos os hits acertando, alguns supers passaram a tirar uma barra inteira
de energia. Foi aplicado um orçamento (`tools/calibrate_super_lock_damage.py`):
nenhum super tira mais do que **tirava antes da trava** nem mais de **meia
barra** (100 de 200 HP), o que for maior. 16 supers tiveram o dano por golpe
reescalonado; os demais ficaram como estavam.

## Resultados

- Auditoria tick-a-tick (`tools/audit_super_lock.py`): **233 sequências
  multi-hit presas corretamente**; restam 8 casos de *whiff* natural (o golpe
  erra por alcance mesmo a 24–40 px: benimaru 66, choi 113/117, kyo 89,
  mai 111, mary 87, mature 88, robert 87) — são limitações dos dados dos
  golpes, não falhas da trava.
- Captura completa dos **58 personagens** (39 do arcade + 19 exclusivos do
  port): **358 de 362 supers aceitos**. As 3 exceções restantes são
  `non_attack` por design (Kensou 48/109 e Chris 54 não são golpes de dano).
- **Zero regressões** em relação ao baseline anterior à trava
  (`tools/compare_super_takes.py`): todo super aceito antes continua aceito.
- Takuma 88 passou a ser aceito com a trava.

## Vídeo

`work/supers_lock_video.mp4`: guia completo regravado com a trava ativa,
todos os 58 lutadores.

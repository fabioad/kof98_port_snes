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

## Captura no chão (30/12/2026)

No arcade (medido no MAME), o Ryuuko Ranbu e os golpes do mesmo tipo põem o
rival **no chão, a uma distância fixa**, no quadro seguinte ao primeiro
contato, mesmo se ele foi pego no ar, e só o lançam no final. No port ele
ficava na altura do contato e encolhia até 22 px.

| Golpe | Distância | Onde está |
|---|---|---|
| Ryo 88/89, 111 | 67 px | `SUPER_CAPTURE` (`tools/build_fight.py`) |
| Robert / Mr. Karate 87 | 67 px | idem |
| Takuma 88/89, 58 | 70 px; 30 no canto | idem, com `CAPTURE_STAY` |
| Yuri 86/66 | 40 px no 1º hit, caindo até 30; 30 no canto | idem, com `CAPTURE_STAY` e `SUPER_CAPTURE_CLOSING` |
| Robert / Mr. Karate 85/86, King 85/86/108, Kim 107/108, Choi 114 | 67 px | `CAPTURE` (`tools/arcade_moves.py`) |

- `SUPER_CAPTURE` vai na 5ª coluna do LockTab (bit 7 = `CAPTURE_STAY`). O
  motor é `SLH_capture`/`LkCarry`, em `super_lock.asm`.
- `SUPER_CAPTURE_CLOSING` (bit 0 do LockTab) tira 1 px a cada 4 elementos da
  animação: o rival fica parado e a Yuri avança, como no arcade.
- `CAPTURE` vira os eventos 11 (prende) e 12 (solta) do roteiro, na trava de
  `AmHeld` (`arc_script.asm`).
- No canto o atacante recua até a distância cheia. Com `CAPTURE_STAY` ele
  fica a 30 px. A partir de 60 px (`HOLD_WALL`) vale também para o Chang 108,
  que antes atravessava o rival encurralado.
- Ficam de fora os golpes que no arcade seguram o rival no ar (Hou'ou Tenbu
  Kyaku, Hou'ou no Mai SDM, Haoh Shoukou Ken SDM, Ya Sakazuki).

Hits contra rival no ar, antes e depois: Takuma 88/89 1 → 10, Takuma 58
3 → 13, Ryo 88 7 → 15, Ryo 89 6 → 15, Ryo 111 19 → 24, Robert 85 13 → 14,
Robert 87 24 → 26, Kim 108 18 → 20. Entre 137 supers do elenco testados no
chão, só o SDM do Ryo mudou de dano (90 → 101; o último hit errava; no
arcade são 51 de 103, ou 99 de 200).

`src/snes/boot64.asm` passou a reservar $C0:FFE0-FFFF: o cabeçalho é gravado
ali depois da ligação e, com o banco 0 cheio, apagava `main`.

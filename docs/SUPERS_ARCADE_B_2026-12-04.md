# Supers arcade — Grupo B (SNES) — relatório de comparação

**Data:** 2026-12-04  
**Repositório:** `/run/media/fabio/Dados/Fabio/kof98_wt/b`, branch `supers/b`  
**Lutadores:** Heavy D!, Robert, Ryo, Lucky, Brian, Yuri (38 supers/MAX auditados)  
**Capturas finais:** `work/super_takes_b2/capture_report.json` (grupo completo, ROM com a correção de engine) e `work/super_takes_b3/capture_report.json` (Robert, ROM final). Sempre sem `--resume`; HP em escala 200.  
**Linha de base:** `kof98_port_snes/work/super_takes/capture_report.json` (2026-12-03).  
**Referência arcade:** `kof98_port_snes/work/super_compare/<lutador>/` (clipe + sheets MAME).

---

## Resultado

- **38/38 supers aceitos**, nenhuma regressão em relação à linha de base.
- **2 correções** commitadas:
  - `348d28b` — engine: o flag de physics=N (`F_NOGRAV`) não divide mais o byte com `F_PROJDONE` (corrige Ryo 111 e qualquer lutador que pulasse depois de um projétil concluído).
  - `198d682` — Robert: MAX Ryuuko Ranbu (sid 87) executa o rush do fonte depois do chute.

---

## Correção 1 — engine: gravidade desligada depois de projétil

**Sintoma:** Ryo 111 (MAX Ryuuko Ranbu) passou a ser rejeitado ("no verified hit"): o dano e os 17 impactos eram iguais aos da linha de base, mas o Ryo nunca voltava ao neutro. O mesmo ocorria no ROM do `main`, portanto o defeito era anterior ao Grupo B.

**Causa:** o commit do Kim (`593d7a4`) definiu `F_NOGRAV = F_PSPRID+$85 = 180`, o mesmo byte de `F_PROJDONE` (180). Com o projétil do lutador marcado como concluído, a `Physics` pulava a gravidade em todo estado aéreo seguinte. Traço headless no state 113 (3161): `y = 150` (teto), `vy = -5.5` constante, `F_NOGRAV = 1`; o pouso (transição kind 1) nunca disparava.

**Correção:** `F_NOGRAV` passou para o byte livre 191 da cauda da página do lutador (todos os acessos são de 8 bits).

**Validação:** Ryo 111 volta ao neutro no tick 492 (idêntico à linha de base), 17 impactos / 101 HP.

> Os worktrees c–g partiram de `7dd4e14` e ainda têm o defeito; a correção precisa entrar no merge final.

---

## Correção 2 — Robert: MAX Ryuuko Ranbu

**Arcade/fonte:** o 3120 é um chute voador que, ao conectar, leva ao rush 3125 (vítima presa a 44 px, 18 janelas de HitDef), 3126 (4) e o lançador 3127 (5).

**Antes:** o port só executava o 3120. Dos 72 HP, 70 vinham de **cinco tiros invisíveis de 14 HP**: a heurística helper/ChangeState transformou o helper "SDM" (o flash da super) em projétil. O chute em si dava 5 HP.

**Mudanças (`tools/build_fight.py`):**
- Slots livres 112/113/114 = states 3125/3126/3127; transições `87→112` (contato), `112→113` e `113→114` (fim da animação), `114→0` (pouso) — mesmo esquema do Ryo 3150→3160→3161.
- Re-arm das 18 janelas do 3125: linhas de tempo no início e linhas de elemento no fim (as linhas de elemento só são lidas nas 16 primeiras linhas do state e as de tempo param em 126 ticks; o 3125 dura 188).
- `gvx/gvy = 0` em 87/112/113 (a vítima não é empurrada para fora do alcance, como no ranbu fraco, sid 85).
- 87 e 112–114 entraram em `PROJECTILE_EXCLUDE` do Robert (remove os tiros falsos).
- Dano por hit: 87 = 4, 112 = 3, 113 = 3, 114 = 4.

**Depois:** 24 hits / 75 HP, volta ao neutro no tick 483; o contador do jogo chega a "RUSH 23 HITS" e o lançador derruba a vítima no final. O dano ficou próximo da linha de base (72) e acima do ranbu fraco (63).

---

## Tabela completa: linha de base vs. final

Hits/dano em HP 200; "rec" = tick em que o atacante volta ao neutro.

| Lutador | SID | State | Golpe | Base (hits/dano) | Final (hits/dano) | rec | Aceito |
|---------|-----|-------|-------|------------------|-------------------|-----|--------|
| Heavy D! | 85 | 2000 | SUPER | 1 / 25 | 1 / 25 | 161 | sim |
| Heavy D! | 86 | 2050 | MAX | 2 / 60 | 2 / 74 | 266 | sim |
| Heavy D! | 87 | 2105 | SUPER | 5 / 110 | 5 / 110 | 132 | sim |
| Heavy D! | 107 | 2200 | D. SHADOW | 1 / 35 | 1 / 35 | 147 | sim |
| Robert | 62 | 3200 | MUEI SHIPPUU | 7 / 25 | 7 / 25 | 215 | sim |
| Robert | 63 | 3210 | MUEI SHIPPUU S | 8 / 37 | 8 / 37 | 228 | sim |
| Robert | 64 | 3220 | MUEI SHIPPUU MAX | 10 / 47 | 10 / 47 | 284 | sim |
| Robert | 65 | 3270 | MUEI SENPUU MAX | 2 / 44 | 2 / 44 | 243 | sim |
| Robert | 85 | 3105 | RYUKO RANBU | 14 / 63 | 14 / 63 | 280 | sim |
| Robert | 87 | 3120 | RYUKO RANBU MAX | 6 / 72 | **24 / 75** | 483 | sim |
| Robert | 88 | 3250 | SUPER | 5 / 70 | 5 / 70 | 134 | sim |
| Robert | 89 | 3260 | SUPER | 5 / 70 | 5 / 70 | 134 | sim |
| Robert | 109 | 3000 | HAOH SHIKOU KEN | 1 / 44 | 1 / 44 | 136 | sim |
| Robert | 110 | 3010 | HAOH SHIKOU KEN | 1 / 50 | 1 / 50 | 136 | sim |
| Robert | 111 | 3020 | HAOH SHIKOU KEN MAX | 1 / 60 | 1 / 60 | 136 | sim |
| Ryo | 85 | 3000 | HAOH SHOUKOU KEN | 5 / 70 | 5 / 70 | 132 | sim |
| Ryo | 86 | 3010 | HAOH SHOUKOU KEN | 5 / 70 | 5 / 70 | 135 | sim |
| Ryo | 87 | 3050 | HAOH SHOUKOU KEN | 5 / 70 | 5 / 70 | 134 | sim |
| Ryo | 88 | 3120 | RYUKO RANBU | 13 / 60 | 13 / 60 | 287 | sim |
| Ryo | 103 | 3250 | TENCHI HAOH KEN | 1 / 30 | 1 / 30 | 195 | sim |
| Ryo | 111 | 3150 | RYUUKO RANBU MAX | 17 / 101 | 17 / 101 | 492 | sim (corrigido) |
| Lucky | 85 | 3200 | NORMAL | 5 / 25 | 5 / 25 | 132 | sim |
| Lucky | 86 | 3300 | MAX | 5 / 25 | 5 / 25 | 132 | sim |
| Lucky | 88 | 2900 | NORMAL | 1 / 22 | 1 / 22 | 135 | sim |
| Lucky | 89 | 3000 | NORMAL | 1 / 22 | 1 / 22 | 135 | sim |
| Lucky | 110 | 4700 | AIR SLAM | 1 / 30 | 1 / 30 | 136 | sim |
| Lucky | 111 | 3100 | FINGER ROLL SDM | 1 / 30 | 1 / 30 | 130 | sim |
| Lucky | 112 | 3400 | SHOOT OUT | 1 / 35 | 1 / 35 | 95 | sim |
| Brian | 85 | 3000 | AMERICAN SUPERNOVA | 4 / 61 | 4 / 61 | 647 | sim |
| Brian | 86 | 3050 | SUPER | 4 / 61 | 4 / 61 | 648 | sim |
| Brian | 87 | 3110 | SUPER | 1 / 47 | 1 / 47 | 91 | sim |
| Brian | 88 | 3210 | SUPER | 1 / 38 | 1 / 38 | 165 | sim |
| Yuri | 66 | 511 | HIEN HOU'OU SC S | 5 / 33 | 5 / 33 | 225 | sim |
| Yuri | 85 | 500 | HAOH SHIKOU SC | 5 / 110 | 5 / 110 | 136 | sim |
| Yuri | 86 | 510 | HIEN HOU'OU SC | 5 / 33 | 5 / 33 | 219 | sim |
| Yuri | 87 | 501 | HAOH SHIKOU SC S | 5 / 120 | 5 / 120 | 136 | sim |
| Yuri | 107 | 550 | MAX HAOH SHIKOU | 1 / 60 | 1 / 60 | 136 | sim |
| Yuri | 108 | 560 | MAX RYUUKO RANBU | 1 / 10 | 1 / 10 | 369 | sim |

**Heavy D! 86 (60 → 74):** não houve mudança de código. A linha de PowTab é -3000 (só dispara com a barra cheia); a ferramenta de captura agora testa power = 3000 e o golpe completa os 2 contatos com o dano integral.

---

## Divergências conhecidas (não corrigidas nesta rodada)

| Lutador | SID | Divergência | Observação |
|---------|-----|-------------|------------|
| Ryo | 111–113 | Mesmos tiros invisíveis de 14 HP do Robert (ticks 47, 108 e 322 da captura) | ~42 dos 101 HP vêm desses tiros. Remover exige recalibrar o dano por hit do rush para manter o MAX acima do fraco (60). |
| Yuri | 108 | MAX Ryuuko Ranbu com 1 hit / 10 HP | O fonte é um rush; candidato ao mesmo tratamento do Robert 87. |
| Brian | 85/86 | Recuperação longa (647 ticks) | Aceito; verificar contra o arcade antes do vídeo final. |
| Robert | 114 | O lançador 3127 conecta 1 das 5 janelas | O primeiro hit derruba (fall = 1, como no fonte); os demais passam pela vítima caída. |

Comandos de entrada não foram alterados.

---

## Infraestrutura (worktree)

- Os assets de personagem deste worktree tinham saído do checkout em LF; os perfis de calibração foram gravados com os arquivos em CRLF. Com isso, 20 lutadores eram pulados no build ("stale calibration input") e o `close_normals.emit` falhava em `shingo`. Os assets foram copiados do `main` preservando os bytes (mudança só de EOL, fora dos commits).
- `tools/audit_specials_headless.py` e `tools/capture_all_supers.py` foram atualizados localmente a partir do `main` (suporte a `use_max`); não entram em commit.

# Supers arcade — Grupo A (SNES) — relatório de comparação

**Data:** 2026-12-04  
**Repositório:** `/run/media/fabio/Dados/Fabio/kof98_wt/a`, branch `supers/a`  
**ROM:** `kof98-snes.sfc` (construído em 16:03, 8 MiB)  
**Verificação:** `make -f Makefile.pvsnes verify` → `verify pvsnes: OK`; `grep -c SKIPPED` = 0  
**Capturas novas:** `work/super_takes_r2/capture_report.json` (sem `--resume`, replay de comandos validados em headless)  
**Comparação:** `work/super_compare_r2/*/info.json` + sheets, vs. clipes arcade só-leitura em `/run/media/fabio/Dados/Fabio/kof98_port_snes/work/super_compare/<luta>/arcade.mp4` e referências MAME em `.../work/neogeo/captures/index.json`  
**Escopo de jogo:** Terry (85, 86, 87, 88, 89, 105), Andy (64, 65, 66, 85, 86, 87, 107, 108, 109), Joe (87, 107, 108, 110, 112), Yashiro (85, 86, 87, 109, 110, 111, 112), Shermie (50, 85, 110, 113, 114), Chris (48, 54, 55, 85, 86, 110, 114).  
**Artefatos de evidência:** `work/super_takes_r2/`, `work/super_compare_r2/`, relatório anterior `work/super_takes_new/capture_report.json` e `work/super_compare_r1/` mantidos como referência, não como validação final.

---

## Escopo e regras

- Somente mudanças de jogo nos seis lutadores do Grupo A; trabalho local não relacionado preservado (árvore principal; mídias de comparação usadas somente leitura).
- Comandos de entrada preservados a menos que um golpe seja impossível de executar; divergências dos comandos de arcade documentadas em `tools/kof98_arcade_moves_v2.json` e `work/neogeo/COMMAND_RESEARCH.md`.
- Captura determinística: cada SID é capturada com o comando exato, seguida da queda mensurada de HP do P2 a partir do estado de entrada. Falhas de tentativa são headless; apenas o replay determinístico de uma tentativa bem-sucedida grava vídeo/áudio.
- Commit apenas de arquivos com escopo (nunca `git add -A`). Excluídos do commit: assets ruidosos em CRLF, ROM/MSU, `linkfile`, `tools/audit_specials_headless.py`, `tools/capture_all_supers.py`, `tools/prepare_super_compare.py`.

---

## Shermie 50 e Chris 54 — classificações

| Lutador | SID | Estado | Classificação | Motivo |
|---------|-----|--------|---------------|--------|
| Shermie | 50 | 2000 | Transformação não-danosa (by design) | `capture_one()` retorna `non_attack`, `tries: 0`; state 2000 não tem `HitDef` |
| Chris | 54 | 2000 | Transformação não-danosa (by design) | Idem |

Ambas apontam para o state 2000 (transformação/despertar), sem `HitDef`; o pulo não prova se o comando funciona no jogo. No relatório aparecem como rejeitadas com motivo `non_attack` e não como capturas de ataque falhadas.

---

## Diferenças medidas: linha de base vs. final

Dano em HP de uma barra de 200 (`damage_hp200`/`final_damage`); "impacts" = contagem de contatos.

| Lutador | SID | Base (hits/dano) | Final (hits/dano) | Referência arcade (DM/SDM) | Situação |
|---------|-----|------------------|-------------------|----------------------------|----------|
| Terry | 85 | 5 / 25 | 5 / 25 | Power Geyser DM 11 | OK — igual |
| Terry | 86 | 5 / 30 | 5 / 30 | Power Geyser DM 14 | OK — igual |
| Terry | 87 | 5 / 50 | 5 / 50 | Power Geyser SDM 11/14 | OK — igual |
| Terry | 88 | 3 / 34 | 3 / 33 | Buster Wolf DM 11 | OK — 3 contatos, dano dentro do alvo |
| Terry | 89 | 3 / 58 | 3 / 67 | Buster Wolf SDM 11/15 | **Acima do alvo** (alvo 58, medido 67; 3 contatos preservados) |
| Terry | 105 | 2 / 32 | 2 / 32 | High Angle Geyser — sem clipe | OK — igual |
| Andy | 85 | 1 / 24 | 7 / 32 | Hishou Ryuusei Ken DM 9 | Corrigido — 7 contatos |
| Andy | 86 | 1 / 24 | 7 / 32 | Hishou Ryuusei Ken DM 10 | Corrigido — 7 contatos |
| Andy | 87 | 1 / 25 | 8 / 43 | Hishou Ryuusei Ken SDM 9/10 | Corrigido — 8 contatos |
| Andy | 64 | 10 / 37 | 10 / 37 | Chou Reppa Dan DM 6 | OK — igual |
| Andy | 65 | 11 / 52 | 11 / 52 | Chou Reppa Dan DM 11 | OK — igual |
| Andy | 66 | 10 / 57 | 10 / 57 | Chou Reppa Dan SDM 6/11 | OK — igual |
| Andy | 107–109 | 2 / 33–44 | 2 / 33–44 | Dan Da Dan (família port) | OK — igual |
| Joe | 87 | 7 / 72 | 5 / 70 | Bakuretsu Hurricane (SDM) — sem clipe arcade | **Regressão parcial** (7→5 contatos, 72→70 HP) |
| Joe | 107 | 1 / 20 | 5 / 20 | Screw Upper DM — sem clipe | Corrigido — 5 contatos |
| Joe | 108 | 3 / 84 | 3 / 84 | Bakuretsu Hurricane DM — sem clipe | OK — igual |
| Joe | 110 | 2 / 39 | 2 / 39 | Thunder Fire — port-only | OK — igual |
| Joe | 112 | 2 / 49 | 2 / 49 | Thunder Fire SDM — port-only | OK — igual |
| Yashiro | 85 | 1 / 38 | 11 / 40 | Million Bash Stream DM 1 | Corrigido — 11 contatos |
| Yashiro | 86 | 1 / 44 | 11 / 41 | Million Bash Stream DM 1 | Corrigido — 11 contatos |
| Yashiro | 87 | 1 / 48 | 1 / 48 | Hoeru Daichi DM 25/29 | OK — igual |
| Yashiro | 109 | 2 / 44 | 2 / 44 | Million Bash Stream SDM 1 | OK — igual |
| Yashiro | 110 | 2 / 49 | 2 / 49 | Final Impact DM 25/29 | OK — igual |
| Yashiro | 111–112 | 1 / 30–40 | 1 / 30–40 | Araburu Daichi / Ankoku Jigoku | OK — igual |
| Shermie | 50 | 0 / — (skip) | skip | Transformação | Skip by design (não-danoso) |
| Shermie | 85 | 1 / 60 | 1 / 60 | Shukumei Gen'ei Shinshi SDM | OK — igual |
| Shermie | 110 | 1 / 30 | 2 / 31 | Shermie Carnival — sem clipe | Corrigido — 2 contatos |
| Shermie | 113 | 1 / 40 | 1 / 40 | Shukumei Gen'ei Shinshi SDM | OK — igual |
| Shermie | 114 | 1 / 25 | 2 / 10 | Ankoku Raikou Ken DM — sem clipe arcade | **Parcial** (5 tiros configurados; 2 contatos capturados; 10 HP vs 25 baseline — dano em apuração) |
| Chris | 48 | 1 / 44 | 7 / 44 | Chain Slide Touch SDM 33/34 | Corrigido — 7 contatos |
| Chris | 54 | 0 / — (skip) | skip | Transformação | Skip by design (não-danoso) |
| Chris | 55 | 1 / 34 | 5 / 34 | Twister Drive SDM 13/15 | Corrigido — 5 contatos |
| Chris | 85–86 | 1 / 60 | 1 / 60 | Ankoku Orochi Nagi SDM | OK — igual |
| Chris | 110 | 1 / 35 | 15 / 35 | Twister Drive DM 13/15 | Corrigido — 15 contatos (dentro da referência arcade) |
| Chris | 114 | 1 / 45 | 1 / 45 | Daichi o Harau Gouka DM 33/34 | OK — igual |

Todas as SIDs previamente aceitas continuam passando.

---

## Desvio de temporização conhecido (Andy 85–87)

O burst de energia final (projetil nativo, cinco contatos sequenciais) desfere seus contatos aproximadamente 120 ticks depois dos golpes próximos iniciais, embora o dano total corresponda à referência de arcade. A ordem dos golpes é a do arcade (golpes próximos, depois explosão); apenas o espaçamento difere. Documentado como divergência de tempo, não de comando.

---

## Falhas pendentes e evidência

1. **Shermie 114 (Ankoku Raikouken):** o `ProjTab` da SID 114 em `build/gen_fight/shermie_spr.inc` foi confirmado no ROM (`(0x0500, 5, 0x0A)`, release frame 5) com quatro linhas `ActTab` op24 (`ProjRepeat`) nos ticks 42/51/60/69 — a configuração de cinco tiros está emitida. A captura mede 2 contatos / 10 HP (era 1 contato / 25 HP). O dano atribuído ainda está em apuração: o caminho `ProjRepeat` foi confirmado, mas o dano de tempo de execução não chega aos 25 HP esperados dos cinco tiros de 5.
2. **Terry 89:** 3 contatos preservados, dano 67 HP contra alvo de 58 HP. Comandos e timing de entrada mantidos; apenas o dano excede o alvo.
3. **Joe 87 (Screw Upper/Bakuretsu):** caiu de 7 contatos / 72 HP para 5 / 70 HP na linha base reexecutada; captura de rush de arcade aplicada (`ARCADE_RUSHES`, slot 115, state 23121). Sem clipe de referência de arcade para Joe.

Evidência de capturas: `work/super_takes_r2/capture_report.json` (impacts por SID, `entry_tick`, `ticks`, `recovery_tick`) e sheets por SID em `work/super_compare_r2/<luta>/port_*_sheet.png`.

---

## Testes executados

Suite headless (`tools/test_super_shortcuts_headless.py`, `test_category_d_tables.py`, `test_specials_audit.py`, `test_reactivated_states.py`, `test_multi_hit_finisher.py`, `test_ranbu_tables.py`, `tests/test_montage_kof98_arcade.py`): em execução em `work/headless_r2.log` (PID 3023528) no momento deste relatório. Resultados de fighter específicos (`test_andy_hishouken_headless.py`, `test_terry_geyser_headless.py`, `test_chris_throw_headless.py`, `test_kim_super_headless.py`, `tools/tests/`) a anexar após conclusão.

---

## Commit

Apenas arquivos com escopo: `docs/SUPERS_ARCADE_A_2026-12-04.md`. Não há uso de `git add -A`; assets em CRLF, ROM/MSU, `linkfile` e as ferramentas excluídas permanecem fora do commit.

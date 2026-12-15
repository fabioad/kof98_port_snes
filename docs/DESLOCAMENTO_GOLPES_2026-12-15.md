# Golpes que não deslocam — auditoria do elenco (15/12/2026)

Pergunta: existem golpes do elenco do port que deveriam avançar/recuar e
ficam plantados?

Resposta curta: **sim, e o padrão é sistemático**. Não é um golpe isolado: é a
segunda metade de vários especiais/supers (a fase que o MUGEN roda em outro
`Statedef`) e todo deslocamento escrito como `VelAdd`, `PosAdd` com janela de
tempo ou `velset` de fase intermediária. O extrator só leva para as tabelas
nativas o `velset` do `Statedef` **raiz** e os controladores ancorados em
`AnimElem`/`Time=N`; o resto depende de remendo manual (`state_vel`,
`POST_CAL_VEL`, `LUNGES`, `act_override`), e vários golpes ficaram sem o
remendo.

## Como foi medido

Duas passadas, ferramenta nova em `tools/audit_travel_headless.py`:

1. **Estática** — para cada sid compilado (>= 48, com HitDef/ReversalDef/
   Projectile e sem `TargetBind`), anda a cadeia de `ChangeState` automática
   do CNS de origem (até 2 saltos) e coleta o movimento horizontal declarado:
   `Statedef velset`, `VelSet`, `VelAdd`, `PosAdd`. Compara com as tabelas
   geradas (`build/gen_fight/<char>_spr.inc`): `EVelTab` (velocidade de
   entrada), `ActTab op5/op1` e `PosTab`. **96 candidatos.**
2. **Dinâmica** — entra cada candidato no core headless
   (`calibration/headless`) e mede o `x_range` do atacante enquanto o golpe
   está ativo. **96 medidos**: 13 deslocam (dx >= 2 px), **52 entram,
   acertam e devolvem dx = 0**, e 31 não entraram pelo comando genérico —
   21 deles não têm sequer regra de comando (slots mortos/duplicatas).

ROM usada como referência congelada: `kof98-snes.sfc` de 15/12 12:37 (cópia em
`/tmp/kof_audit/rom`, com o `.msu` ao lado). As tabelas lidas são as de
`build/gen_fight` (regeradas às 13:40 por um build que não chegou a linkar).
Revalidar depois de um build completo — nenhum número abaixo depende de
tabela nova, só de sid/estado estáveis.

Controle do método: Mary `62` (Straight Slicer), que tem `act_override`
conhecido, mede **32,5 px**; King `52/53`, que implementa o pulo do `1210`,
mede **76,5 px**. Nos dois casos o harness enxerga o deslocamento.

## Causa raiz (o que o extrator perde)

| Caminho na origem | O que acontece no port |
| --- | --- |
| `Statedef velset` de estado **de continuação** (ex.: 1601, 1210, 7010) | só o `velset` do estado raiz vira linha de `EVelTab`. Como o estado de continuação não tem sid próprio, a velocidade nunca é aplicada. |
| `VelAdd` | **não existe** ramo `veladd` em `parse_cns`/`build_fight`; toda aceleração horizontal é descartada. |
| `VelSet`/`PosAdd` com janela de tempo (`Time = [0,10]`, `Time = (34,42]`, `Time >= 0`, `Time = 3`) | o extrator só reconhece `Time = N`, `Time = 0` e `AnimElem`; janela cai fora. |
| `PosAdd` condicionado a `Command = "holdfwd"` | a condição só olha `var(2)`; o passo do Vulcan Punch (Clark) é descartado. |
| fase de continuação sem `sid` (1200 → 1210, 3500 → 3501, 8150 → 8160…) | ou a fase não entra em `FLATTEN`, e o golpe compila só o aquecimento, ou entra e o `install()` de `remaining_specials` **zera** `acts`/`posadds` do estado raiz (`acts[root]=[(0,5,0,0),(0,15,0,0)]`, `posadds[root]=[]`). Só o que estiver em `LUNGES`/`advance` volta. |

Os remendos existentes confirmam o diagnóstico: `LUNGES` já cobre o Vanishing
Rush do **Omega** Rugal (`1020`/`1025`, `velset x = 32/30`) e o mesmo golpe do
Rugal base (`1600`/`1610`, `velset x = 15`) ficou de fora; `state_vel` do Brian
comenta "punching in place"; o da Mary comenta "rose and fell in place".

## Confirmados (dx medido = 0, com dano)

`fonte` = velocidade/deslocamento declarado no CNS de origem.

### Prioridade 1 — o golpe muda de cara

| Personagem | sid / estado | Golpe | Fonte | Observação |
| --- | --- | --- | --- | --- |
| Rugal | 62 / 1600, 63 / 1610 | Vanishing Rush fraco/forte | `1601`/`1611` `velset = 15,0` | `FLATTEN` usa `(1600,1602)` e **pula o 1601**, que é o dash e o HitDef real; o dano vem do hit sintético (24/28). |
| Omega Rugal | 48 / 1000, 49 / 1005 | Dark Genocide fraco/forte | `1002`/`1007` VelSet 0,3–3 px/tick + `1003`/`1008` PosAdd 7 | as fases entram no flatten, mas o VelSet com `Time >= 0`/`var(58)` não vira op5. |
| Mr. Big | 48 / 1300, 49 / 1310 | Spinning Lancer | `1301` `velset 2,0` / `1311` `3,0` | flatten `[1300,1301]` / `[1310,1311,1312]` sem `LUNGES`. |
| Mr. Big | 85 / 3200, 86 / 3210 | Spinning + California | `3202` PosAdd 8 (elem 6–8) + VelSet 2 (elem 9) | posadd/velset em fase achatada. |
| Brian | 109 / 3500 | Big Bang Tackle | `3510` `velset 8` | fase 3510 não é importada; o golpe só tem o "start". |
| Kensou | 58 / 1200, 59 / 1230 | Ryu geki sai fraco/forte | `1210` `velset 6,-7`; `1240` `10,-9` | o ataque vira um corte em pé; o salto frontal não existe. |
| Kensou | 60 / 1600, 61 / 1650 | Ryuu renga chiryuu/tenryuu | `1610` VelSet 5,3 (`Time > 0`); `1660` `velset 10,-5` | idem. |
| Choi | 88 / 3500 | Ultimate Storm | `3501` `velset 11,11` | fase não importada. |
| Choi | 112 / 2400 | Ultimate Storm (ar) | `2401` `velset 11,-11.5` | idem. |
| Shermie | 60 / 7000, 61 / 7050 | Shajitsu no odori | `7010` `3,-8`; `7060` `4,-8` | achatado sem `LUNGES`. |
| Shermie | 85 / 8050 | SDM Shukumei, gen'ei, shinshi | `8060` `velset 8,0` | achatado sem `LUNGES`. |
| Chris | 48, 49 / 2250 | SDM Chain slide touch | `2260` PosAdd 7+7+6+6+5 (`Time = 1..5`) | ~31 px perdidos; PosAdd com `Time` intermediário não extrai. |
| Chris | 55 / 2150 | DM Twister drive | `2155` `1.9,-2` + `2160` `6.5,5.5` | 2160 fica fora do flatten. |
| Chris | 56 / 1200, 57 / 1250 | Glider stamp | `1210` `4,-8`; `1260` `8,-10` | confirmado no core com `hold=3`: entra (dano 22/26), dx 0. |
| Chris | 58 / 1400, 59 / 1450 | Shooting dancer thrust | `1410` VelSet 7 (`Time=[0,10]`); `1420` 9 (`[0,5]`) | ~115 px de deslize perdidos. |
| Chris | 85 / 8150, 86 / 8155 | SDM Ankoku orochi nagi | `8160` VelSet 12 (`Time=[12,14]`) | ~36 px. |
| Chris | 108 / 1500 | Direction change (ar) | `1510` `velset 3.2,-8` | mesmo pulo de King 52/53 (que anda 76 px). |
| Chris | 109 / 1600 | Shooting dancer step | `1610` VelSet 7 (`[0,10]`) + `1620` `3,-7.2` | — |
| Chris | 110 / 2100 | DM Twister drive | `2110` `1.8,-1.8` + `2120` `8.4,9` | 2120 fica fora. |
| King | 87 / 3500 | super (超必殺技演出) | `3510` `velset 3.2,-9.03` | o mesmo pulo em 52/53 anda 76 px; aqui o 3510 não é importado. |
| Yamazaki | 85 / 3140 | Lv5 (finish) | `3110` VelSet `ifelse(var(16),12,8)` no `AnimElem = 2` | fase não importada. |
| Lucky | 50 / 1050, 51 / 1060 (e 60/63) | Alleyoop | `1055` `2,-8.5`; `1065` `2,-10` | fase não importada. |
| Robert | 52 / 1500, 53 / 1510 | Ryu Zanshou | `1501` `-2.5,-8`; `1511` `-2.5,-10` | pulo para trás; ~40–60 px. |
| Mr. Karate | 52 / 1500, 53 / 1510 | Ryu Zanshou | idem | mesmo pacote do Robert. |
| Benimaru | 52 / 1200 | Shinkuu Katate Goma | `1201` PosAdd `-16` | recuo de 16 px. |
| Chin | 58 / 1550 | Long-walk-hell | `VelAdd +1` nos elems 3..36 | ~33 px; **VelAdd não existe no extrator**. |
| Chang | 86 / 3300 | super | PosAdd 4 px/tick em `Time = (34,42]` | ~36 px; janela de tempo. |
| Lucia | 85 / 3000, 87 / 3050 | DM | PosAdd `ifelse(p2bodydist x > 24, …)` | aproximação até o oponente perdida. |

### Lotes 1–3 — corrigido (15/12/2026)

Três canais, nenhum deles mexe em banco, tabela compilada à mão ou ABI:

* `LUNGES`/`KEEP_INVISIBLE` (lote 1) para movimentos que já passam pelo
  `FLATTEN`: acrescenta só linhas de ActTab/PosTab;
* `LUNGES` + `PROJECTILE_EXCLUDE` (lote 2) para o Ryu Zanshou, que estava
  modelado como projétil, e `posadd_extra` para Benimaru/Chang;
* sid próprio + `EVelTab`/`TransTab` (lote 3) para a fase aérea de Kensou e
  King, e o extrator de `VelAdd`/janelas `Time` (ver abaixo).

Os índices de elemento foram derivados do AIR com o mesmo clamp de duração do
`timeline()`, sem build.

| Personagem | sid | Golpe | O que entrou |
| --- | --- | --- | --- |
| Rugal | 62/63 | Vanishing Rush fraco/forte | 1601/1611 entram nas fases, `KEEP_INVISIBLE` mantém o elemento do dash e o `LUNGES` aplica `velset 15` (255/315 px no total da janela) |
| Mr. Big | 48/49 | Spinning Lancer | `velset 2,0` / `3,0` da fase 1301/1311 (elementos 6–8) |
| Mr. Big | 85/86 | Spinning + California | `velset 2` do elemento 3 ao 51 + as três PosAdd de 8 px (elementos 47–49) |
| Shermie | 60/61 | Shajitsu no odori | pulo `3,-8` / `4,-8` do início dos 7010/7060, com `land` |
| Shermie | 85 | SDM Shukumei | dash `8,0` da fase 8060 |
| Chris | 56/57 | Glider stamp | pulo `4,-8` / `8,-10` das fases 1210/1260, com `land` |
| Chris | 55 | Twister drive (DM) | pulo `1.9,-2` da 2155, parando no `VelSet x=0` dela |
| Chris | 48/49 | SDM Chain slide touch | PosAdds 7/6/5 nas vezes 1/3/5 da 2260 (~18 px) |
| Chris | 58/59 | Shooting dancer thrust | deslize `7` da 1410 + as PosAdd de 9 px da 1420 (~130 px) |
| Chris | 85/86 | SDM Ankoku orochi nagi | dash `12` da janela `Time 12..14` da 8160 |
| Yashiro | 55 | Niragu daichi fraco | PosAdds +8/+2/+8 e −12 (líquido +6 px) |
| Robert / Mr. Karate | 52/53 | Ryu Zanshou | `1500/1510` + `1501/1511` achatados com o pulo para trás (`-2.5,-8` / `-2.5,-10`) e fim em S_LAND; o "projétil" inferido foi removido (`PROJECTILE_EXCLUDE`) |
| Benimaru | 52 | Shinkuu Katate Goma | recuo de 16 px da fase 1201 no último elemento da 1200 (`posadd_extra`) |
| Chang | 86 | super | 32 px de caminhada de `Time = (34,42]` em dois PosAdd (elementos 10/11) |
| Kensou | 58/59 | Ryu geki sai | fases aéreas 1210/1240 viram os sids **104/105** (`StSpecial`, `EVelTab` 6,-7 / 10,-9, `velset_sids`, 12 de dano cada) e o root encadeia na TransTab |
| King | 87 | Illusion Dance | fase final 3510 vira o sid **118** (`StAirSpec`, `EVelTab` 3.2,-9.03, S_LAND no fim); o HitDef dela é `damage 0, fall 1`, então o total 5×14 não muda |

### Lote 3b — extrator: `VelAdd` e janelas `Time`

`source_motion_rows()` (em `tools/build_fight.py`) roda depois dos overrides
tardios e traduz o que o extrator estático descartava:

* **`VelAdd x`** → rampa de op5 (opção `a*0.85` por tick, teto de 10 px/tick),
  no máximo 12 linhas por janela, com stop no fim do estado;
* **`VelSet` com janela `Time = [a,b]` / `(a,b]` / `>= a` / `<= b`** → op5 no
  início, stop no fim, e a parte fracionária (< 1 px/tick, ex.: 0,5) vira 1
  px/tick por `round(frac*ticks)` ticks para preservar a distância;
* **`PosAdd` com janela** → op1 com `round(x*ticks)`.

Só age em estado-raiz de golpe (sid >= 48, estado >= 300, com
HitDef/ReversalDef/Projectile), sem `act_override`/`act_extra`/
`posadd_override`/`posadd_extra`/`state_vel`/`POST_CAL_VEL`/`velset_sids`,
sem linha op5 existente e fora das fases achatadas (`STRIKES`/`GRABS`). Isso
limita o efeito a 7 estados em todo o elenco:

| Personagem | estado | O que entrou |
| --- | --- | --- |
| Kensou | 1500/1525 | `VelSet Time=[9,35] x=1.3` → 32 px de caminhada |
| Chin | 1550/1750 | `VelAdd 1` nos elems 3..36 → rampa até ~7 px/tick |
| Billy | 1705 | `VelAdd 2` no elem 2 (empurrão curto) |
| Billy | 1710 | `VelAdd 1.5` nos elems 5..7 + `-0.5` na 1711 |
| Orochi Chris | 2301 | `VelSet` 6 em `Time 13..18` e 3 em `21..26` (dash do SDM) |

### Lote 4 — Kensou: dano do Shinryuu e tiros fantasma

- **58/59 (Ryu geki sai)**: o `ProjTab` trazia um tiro **inferido** de 8 de
  dano antes de cada contato (a fonte não tem `Projectile`/`Helper`; o
  heurístico de HitDef com dash inventou o tiro). Medido antes: 32 (8+24) e
  67 (8+30+29). Os sids entram em `projs_drop`: sobram 24 e 59 de melee, mais
  a fase aérea (12).
- **85/86 (Shinryuu Seiou Rekkyaku, `2363214K`)**: o arcade DM tira **34 HP**
  (`SH.DM` de `tools/arcade_super_damage_raw.json`). A cadeia 112–116 não dá
  5 contatos: o port re-arma o HitDef e mede **11** (112×2, 113×2, 114×3,
  115×1, 116×3), então o valor por contato tem de ser pequeno. Com o fator
  calibrado (×1.2696: 2→3, 3→4) ficou `slice_damage` 2,2,2,3,2 →
  DamageTab **3,3,3,4,3** e a medição fechou **11 contatos / 34 HP** (era 70
  com 6,6,6,8,8).

## Validação (build de 15/12, ROM de 15:48)

Medição no core headless, melhor tomada por dano (`dx` = deslocamento do
atacante enquanto o golpe está ativo):

| Golpe | sid | dx (px) | contatos / dano |
| --- | --- | --- | --- |
| Rugal Vanishing Rush fraco/forte | 62/63 | 149,8 | 1 / 24 · 1 / 28 |
| Mr. Big Spinning Lancer fraco/forte | 48/49 | 18 · 24 | 1 / 20 · 1 / 28 |
| Mr. Big Spinning + California | 85/86 | 135,2 | 1 / 60 |
| Shermie Shajitsu no odori fraco/forte | 60/61 | 123 · 144 | 1 / 20 · 1 / 24 |
| Shermie SDM Shukumei | 85 | 48 | 1 / 60 |
| Chris Shooting dancer thrust fraco/forte | 58/59 | 141,8 · 121,8 | 1 / 24 · 1 / 30 |
| Chris SDM Ankoku orochi nagi | 85/86 | 36 | 1 / 60 · 1 / 88 |
| Chris Twister drive (DM) | 55 | 18 | 5 / 84 |
| Yashiro Niragu daichi | 55 | 18 | 1 / 24 |
| Robert / Mr. Karate Ryu Zanshou fraco/forte | 52/53 | 36,1 · 45,2 | 1 / 14 |
| Benimaru Shinkuu Katate Goma | 52 | 16 | 1 / 22 |
| Chang super | 86 | 32 | 1 / 62 |
| Kensou Ryu geki sai fraco/forte | 58/59 | 32 · 66,9 | 1 / 24 · 3 / 72 |
| Kensou Senki Hakkei (extrator) | 64/65 | 95 | 1 / 3 |
| Kensou Shinryuu Seiou Rekkyaku | 85 | 76 | **11 / 34** |
| King Illusion Dance | 87 | 124,9 | 5 / 70 |
| Chin Long-walk-hell / Super | 58/110 | 134 · 133 | 1 / 69 · 15 / 131 |
| Billy Three Part Cane | 55 | 4 | 2 / 40 |

Notas: `hits = 0` na primeira varredura era o take de **maior dx** (o golpe
salta e erra); a 16 px todos acertam. Athena 1020/1030 (`49/58`) ficou em
`dx = 0`: a janela `Time = [9,33]` cai quase toda fora do clip curto do
teleporte, então a linha do extrator é inócua (não vale perseguir).

Ainda sem correção — diagnóstico revisado (o problema não é só velocidade):

| Personagem | sid | Por que não é um `LUNGE` |
| --- | --- | --- |
| Choi | 88 | o port já faz 5 contatos (5 × 19) na 3500 e falta a 3501 (`11,11`); o `damage` da 3501 é `Ceil(430 / 2**var(14))`, que o parse não resolve (860 → ~123 no port, contra 30/50 do arcade em `tools/arcade_super_damage.json`) — precisa calibrar o dano antes de acrescentar a fase |
| Choi | 112 | a 2401 é **grab** (`p2stateno 2411`), não strike |
| Chris | 108 | a 1510 é **arremesso aéreo** (`p1stateno 1520` / `p2stateno 1515`), não um strike: exige wiring de grab |
| Chris | 109/110 | 109 tem projétil no meio; 110 tem 15 contatos — achataria o multi-hit |
| Lucky | 50/51 | o dano (12) vem de projétil (bola) e a 1055/1065 é o pulo: achatar dobraria o dano |
| Omega Rugal | 48/49 | o `velset` da 1002/1007 é `var(58)`-gated: 0,3 px/tick para humano e 2 para a IA — o "plantado" humano é ~6 px, não vale o risco |
| Robert / Mr. Karate | — | feito acima; resta conferir no build que o Melee HitDef não duplica com o resto |

### Prioridade 2 — deslocamento pequeno / cosmético

| Personagem | sid / estado | Golpe | Fonte |
| --- | --- | --- | --- |
| Chun-Li | 57 / 1100 | Hyakuretsu Kyaku | PosAdd 18 + 5 **sob `var(2)`** (`holdfwd`); as linhas op1 não existem no binário, então mesmo com a condição ligada o passo não sai |
| Kensou | 50, 51 / 2150 | SDM Sen ki hakkei | VelSet `-5` em `Time = 3` (recuo) |
| Clark | 48 / 1000, 49 / 1010 | Vulcan Punch | PosAdd 1 px/tick com `Command = "holdfwd"` (~15–20 px) |
| Mary | 68 / 3800 | Mary's Typhoon Lv1 | `3801` `velset 2,-4.5` |
| Billy | 55 / 1710 | Three Part Cane (End) | VelAdd 1,5 nos elems 5–7 |
| Takuma | 108 / 1600 | Kohou fraco | `1601` VelSet 2 (1 elem) |
| Athena | 86 / 3050 | super | PosAdd `48*cos(0.4*time)*time*.03125` (alguns px) |
| Yashiro | 55 / 2100 | Niragu daichi fraco | PosAdd +8/+2 e −12 (líquido ≈ −2 px) |

Esses são diferenças reais, mas de poucos pixels ou de recuo; o corpo não
"atravessa" o golpe como nos casos P1.

## Falsos positivos (não são bug)

| Caso | Por quê |
| --- | --- |
| Chang `50` / 1100 | PosAdd `Ifelse(Gametime%2=0,1,-1)` é tremor de 1 px quando o oponente tem `movereversed`; líquido 0. |
| Chun-Li `108`, Linfen `108` | `VelAdd ifelse(Vel X > 0, .7, …)` só mantém o momento do pulo, não cria deslocamento. |
| Orochi `59/85–89`, CJ `61/87`, Lucia `86` | PosAdd `0` (ramo `var()` que o port já resolve para 0). |
| Iori `67` / 250 | é o normal de rebater (blowback), não um especial. |

## Slots sem comando (não afetam o jogo hoje)

`audit_specials_headless.character()` não acha regra de CmdTab para estes
sids (alguns são duplicatas do mesmo golpe em outro slot):

`sakura:89/107`, `sakuraclassic:89/107`, `leona:98` (V-Slasher), `vega:65`,
`brian:64/89/116`, `cj:58/61`, `omegarugal:103` (fase de movimento do
Vanishing Rush) e `omegarugal:109` (2310, Rugal Execution L), `mature:104`,
`choi:120`, `billy:60` (Fire Cane), `iori:67` (normal de rebater),
`kensou:51`, `shermie:86`, `lucky:60/63`, `lucia:86`, `orochi:86`.

Vale um segundo olhar: `leona:98` e `sakura:89/107` são golpes reais no
arcade. Se o comando deles está apontando para outro sid, o problema é de
wiring, não de deslocamento.

## Não confirmados

Com regra de comando, mas o setup genérico (24/48/64 px, `hold` 2–3, MAX)
não entrou; ficam como candidatos abertos:

| Personagem | sid / estado | Golpe | Fonte |
| --- | --- | --- | --- |
| Orochi Chris | 87 / 2301 | Ankoku orochi nagi (ataque) | VelSet 6 e 3 |
| Orochi | 59 / 3050, 85–89 | 大神 / 混 / 黄泉 | PosAdd `0` na maioria — provavelmente falso positivo |

Os do Orochi caem quase todos no ramo `0` do `ifelse(var())`; sem entrada
confirmada, ficam como ruído até uma medição dedicada.

## Como corrigir (ordem sugerida)

1. **Rushes achatados**: feito nos lotes 1–2 via `LUNGES`/`KEEP_INVISIBLE` e
   `posadd_extra` (Rugal, Mr. Big, Shermie, Chris, Yashiro, Robert, Benimaru,
   Chang).
2. **Fases não importadas**: feito para Kensou 1200/1230 e King 3500 no
   lote 3 (sid próprio + `EVelTab`/`TransTab`). Chris 108/109/110, Lucky
   1050/1060, Yamazaki 3140 e Choi 3500/2400 continuam abertos (grab,
   projétil, multi-hit ou dano do arcade a calibrar).
3. **Extrator**: feito no lote 3b (`source_motion_rows`): `VelAdd` vira rampa
   de op5 e `VelSet`/`PosAdd` com janela `Time` passam a gerar linhas. Só
   entram estados de golpe sem override e sem op5 existente, o que hoje dá 7
   estados; a lista pode crescer depois da validação, removendo os gates.
4. Re-rodar a auditoria depois de cada lote:

```
python3 tools/audit_travel_headless.py              # estático -> 96 candidatos
python3 tools/audit_travel_headless.py --measure    # + core headless (dx por golpe)
```

`--measure` usa `kof98-snes.sfc` + `.msu` do diretório do ROM; para evidência
congelada, copie os dois para uma pasta e passe `--rom`.

## Observação sobre o build

O `build/gen_fight` foi regerado às 13:40 mas o `kof98-snes.sfc` de referência
é de 12:37 (o build não chegou a linkar). Nenhum candidato depende de sid novo
do HEAD (Vanishing Rush do Omega Rugal), mas convém repetir a medição com a
ROM nova antes de fechar os consertos.

O lote 3 acrescenta três animações que nenhum sid usava (Kensou 1210/1240,
King 3510). Isso entra no pacote de sprites do build; se o orçamento de CHR/
MSU estourar, o primeiro suspeito são elas. Os lotes 1–3b só reutilizam clips
já compilados.

**Build de 15/12:** liga (ROM 8 MiB, 13,96% livre), tabelas novas conferem
(EVelTab 104 = 6,-7 · 105 = 10,-9 · 118 = 3,2,-9,03; TransTab 58→104→S_LAND,
59→105→S_LAND, 87→118→S_LAND; candidatos estáticos 96 → 62) e a medição em
runtime fechou (tabela acima).

O travamento da luta depois do `GO` que apareceu aqui era do WIP de engine
(três retornos de banco errados, todos no working tree não commitado):

1. `ComboTick` era chamado com `jsr`, mas termina em `jml CB_checkFar` e o
   `CB_checkFar` (movido para `fight_bridge.asm`) termina em `rtl` — sobrava
   1 byte de pilha por tick e, por volta do tick 241 (logo depois do `GO`),
   a pilha invadia o estado do jogo. Fix: `jsl ComboTick` em `fight.asm`.
2. `CB_checkFar` terminava em `rts` sendo chamado com `jsl`/`jml`. Fix: `rtl`.
3. `ComboDraw` (também em `fight_bridge.asm`) faz `jsl WriteBlockW` e
   `jsl CD_digit`, que vivem no banco 46 e terminavam em `rts`. Fix: os dois
   passaram a `rtl` e os três `jsr WriteBlockW` locais viraram `jsl`.

Esses três ajustes ficaram no working tree (fazem parte do refactor do WIP,
não foram commitados).

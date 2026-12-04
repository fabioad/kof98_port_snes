# Pesquisa de comandos: KOF ’98 arcade × port SNES

Data: 2026-12-04

- Personagens no escopo: **36**
- SIDs do vídeo preservados: **227** (mais 12 entradas `port_sid: null` exclusivas do arcade; total de linhas no JSON: 239)
- Linhas mapeadas com comando arcade: **170** (158 dos 227 SIDs do vídeo, mais as 12 entradas arcade-only)
- SIDs do vídeo sem contraparte arcade confirmada (`arcade_input: null`): **69**
- Auditoria literal de direções: **43 iguais**, **115 divergentes brutas**

## Fontes e regras

- Primária: [Kao Megura, KOF ’98 arcade FAQ v0.6](https://gamefaqs.gamespot.com/arcade/562642-the-king-of-fighters-98-the-slugfest/faqs/185)
- Primária: [pskakuge, command list original KOF ’98](https://pskakuge.com/game/snk_neogeo/kof98/command_kof98)
- Conferência: [AzulFria, Neo Geo CD FAQ](https://gamefaqs.gamespot.com/neogeocd/922320-the-king-of-fighters-98-the-slugfest/faqs/52561)

Botões arcade: A/C socos fraco/forte; B/D chutes fraco/forte. Evidência do port: `Y/B/X/A → A/B/C/D`.

ADVANCED: DM consome 1 stock; SDM usa o mesmo comando durante ABC MAX e consome 1 stock adicional. EXTRA: DM/SDM dependem de ABC carregado/MAXIMUM ou vida piscando; MAXIMUM e vida piscando permitem SDM.

## Como ler as divergências

O script `crosscheck_commands.py` compara literalmente direções. Portanto, muitas das 112 divergências brutas são **transcrições/equivalências de input do port** ou rotas sintéticas (`R/L`, acordes, fases internas), não prova de golpe errado. A contagem de discrepâncias confirmadas abaixo separa apenas casos em que o identificador/título/comportamento do port não corresponde semanticamente ao golpe arcade indicado ou em que não há contraparte acionável confirmada.

## Tabelas PORT × ARCADE

### kyo — Kyo Kusanagi

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Saishuu Kessen Ougi Mushiki (fraco) | `↓ ↘ → ↓ ↘ → + Y` | Saishuu Kessen Ougi "Mu Shiki" | `236236+A` | DM | high | light punch |
| 86 | Saishuu Kessen Ougi Mushiki (forte) | `↓ ↘ → ↓ ↘ → + X` | Saishuu Kessen Ougi "Mu Shiki" | `236236+C` | DM | high | heavy punch |
| 88 | 108-Shiki '99 | `↓ ↘ → ↓ ↘ → + Y+X` | Hyaku Hachi Shiki '99 attack phase | `—` | — | low | port-only |
| 89 | Chou Hissatsu Waza | `→ ↓ ← → ↓ ← + Y` | Ura Go Ni Juu Yon Shiki: Kamukura | `236236+A/C` | DM | medium | port label is generic; CNS 神塵 |
| 87 | MAX Saishuu Kessen Ougi Mushiki | `→ ↓ ← → ↓ ← + Y+X` | Ura Go Ni Juu Yon Shiki: Kamukura (SDM) | `236236+A/C` | SDM | high | ABC MAX + stock |
| 98 | Orochinagi fraco/Orochinagi forte | `↓ ↘ → + B+A` | Ura Hyaku Hachi Shiki: Orochi Nagi | `2141236+A/C hold` | DM | high |  |
| 101 | OROCHINAGI MAX | `↓ ↘ → ↓ ↘ → + A` | Ura Hyaku Hachi Shiki: Orochi Nagi (SDM) | `2141236+A/C hold` | SDM | high | ABC MAX + stock |
| 104 | OROCHINAGI S | `→ ↓ ← + B+A` | Ura Hyaku Hachi Shiki: Orochi Nagi | `2141236+C hold` | DM | high | strong |
| 107 | MUSHIKI 96 | `↓ ↙ ← ↓ ↙ ← + B` | Botu Mu Shiki (discarded variant) | `—` | — | low | apenas port |
| 109 | MUSHIKI 96 MAX | `↓ ↙ ← ↓ ↙ ← + B+A` | Botu Mu Shiki MAX (discarded variant) | `—` | — | low | apenas port |
| 111 | MAX MUSHIKI | `↓ ↙ ← ↓ ↙ ← + A` | Saishuu Kessen Ougi "Mu Shiki" (SDM) | `236236+A/C` | SDM | high | ABC MAX + stock |

### iori — Iori Yagami

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Ya Otome (forte)/Ya Otome (fraco) | `↓ ↙ ← ↓ → ↓ ↙ ← + Y+X` | Kin Sen Ni Hyaku Juu Itsu Shiki: Ya Otome | `2363214+A/C` | DM | high |  |
| 87 | Ya Otome finisher slice | `↓ ↘ → ↓ ↘ → + Y` | Ya Otome finisher phase | `—` | — | low | internal phase |
| 88 | 211-shiki finisher | `↓ ↘ → ↓ ↘ → + X` | Ura Sanbyaku Juu Itsu Shiki: Saku Tsumakushi | `—` | — | low | uncertain, finale phase |
| 89 | Saku Tsumakushi (MAX) | `↓ ↘ → ↓ ↘ → + Y+X` | Ura Sanbyaku Juu Itsu Shiki: Saku Tsumakushi (SDM) | `—` | SDM | low | uncertain |
| 106 | YA SAKAZAKI | `↓ ↙ ← + R` | Ura Hyaku Hachi Shiki: Ya Sakazuki | `2141236+A hold` | DM | high |  |
| 107 | YA SAKAZAKI S | `↓ ↙ ← + Y+X` | Ura Hyaku Hachi Shiki: Ya Sakazuki | `2141236+C hold` | DM | high |  |
| 108 | YA SAKAZAKI MAX | `↓ ↘ → ↓ ↘ → + R` | Ura Hyaku Hachi Shiki: Ya Sakazuki (SDM) | `2141236+A/C hold` | SDM | high | ABC MAX + stock |

### shingo — Shingo Yabuki

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Kakehourin (fraco) | `↓ ↙ ← ↓ → + Y` | Ge Shiki: Kake Hourin | `236236+A` | DM | high |  |
| 86 | Kakehourin (forte) | `↓ ↙ ← ↓ → + X` | Ge Shiki: Kake Hourin | `236236+C` | DM | high |  |
| 88 | Burning Shingo (fraco) | `↓ ↘ → ↓ ↘ → + Y` | Burning Shingo | `2141236+A` | DM | high |  |
| 89 | Burning Shingo (forte) | `↓ ↘ → ↓ ↘ → + X` | Burning Shingo | `2141236+C` | DM | high |  |
| 52 | MAX Burning Shingo | `↓ ↙ ← ↓ → ↓ ↙ ← + Y+X` | Burning Shingo (SDM) | `2141236+A/C` | SDM | high |  |
| 87 | MAX Kakehourin | `↓ ↘ → ↓ ↘ → + Y+X` | Ge Shiki: Kake Hourin (SDM) | `236236+A/C` | SDM | high |  |

### rugal — Rugal Bernstein

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Gigantic Pressure (fraco) | `↓ ↙ ← ↓ → + Y` | Gigantic Pressure | `2363214+A` | DM | high |  |
| 86 | Gigantic Pressure (forte) | `↓ ↙ ← ↓ → + X` | Gigantic Pressure | `2363214+C` | DM | high |  |
| 88 | Dead End Screamer (fraco) | `↓ ↘ → ↓ ↘ → + B` | Dead End Screamer | `236236+B` | DM | high |  |
| 89 | Dead End Screamer (forte) | `↓ ↘ → ↓ ↘ → + A` | Dead End Screamer | `236236+D` | DM | high |  |
| 56 | MAX Dead End Screamer | `↓ ↘ → ↓ ↘ → + Y+X` | Dead End Screamer (SDM) | `236236+B/D` | SDM | high |  |
| 57 | Rugal Excursion (fraco) | `↓ ↙ ← ↓ → + B` | Rugal Excursion (God Press) | `—` | — | low | port-only name |
| 68 | Rugal Excursion (forte) | `↓ ↙ ← ↓ → + A` | Rugal Excursion (God Press) | `—` | — | low | port-only |
| 114 | MAX Rugal Excursion | `↓ ↙ ← ↓ → + Y+X` | Rugal Excursion (SDM) | `—` | SDM | low | uncertain |

### saisyu — Saisyu Kusanagi

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Orochinagi fraco | `↓ ↙ ← ↓ → + Y` | Ura Hyaku Hachi Shiki: Orochi Nagi | `2141236+A hold` | DM | high |  |
| 86 | Orochinagi forte | `↓ ↙ ← ↓ → + X` | Ura Hyaku Hachi Shiki: Orochi Nagi | `2141236+C hold` | DM | high |  |
| 88 | Tsumugari fraco | `↓ ↘ → ↓ ↘ → + Y` | Sen Hyaku Ni Juu Nana: Tsumugari | `236236+A` | DM | high |  |
| 89 | Tsumugari forte | `↓ ↘ → ↓ ↘ → + X` | Sen Hyaku Ni Juu Nana: Tsumugari | `236236+C` | DM | high |  |
| 66 | Tsumugari MAX | `→ ↓ ← → ↓ ← + Y` | Tsumugari (SDM) | `236236+A/C` | SDM | high |  |
| 87 | Orochinagi MAX | `→ ↓ ← → ↓ ← + Y+X` | Orochi Nagi (SDM) | `2141236+A/C hold` | SDM | high |  |

### heidern — Heidern

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Final Bringer fraco | `↓ ↙ ← ↓ → + Y` | Final Bringer | `236236+A` | DM | high |  |
| 86 | Final Bringer forte | `↓ ↙ ← ↓ → + X` | Final Bringer | `236236+C` | DM | high |  |
| 88 | Heidern End fraco | `↓ ↙ ← ↓ → + B` | Heidern End | `2141236+B` | DM | high |  |
| 89 | Heidern End forte | `↓ ↙ ← ↓ → + A` | Heidern End | `2141236+D` | DM | high |  |
| 66 | Heidern End MAX | `→ ↓ ← → ↓ ← + Y` | Heidern End (SDM) | `2141236+B/D` | SDM | high |  |
| 87 | Final Bringer MAX | `→ ↓ ← → ↓ ← + Y+X` | Final Bringer (SDM) | `236236+A/C` | SDM | high |  |

### takuma — Takuma Sakazaki

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Haoh Shikou Ken fraco | `↓ ↙ ← ↓ → + Y` | Ryuuko Ranbu | `2363214+A` | DM | medium | port title mislabeled Haoh |
| 86 | Haoh Shikou Ken forte | `↓ ↙ ← ↓ → + X` | Ryuuko Ranbu | `2363214+C` | DM | high |  |
| 58 | Ryuuko Ranbu MAX | `→ ↓ ← → ↓ ← + Y` | Haoh Shikou Ken (MAX) | `—` | — | low | special/projectile not DM |
| 87 | Haoh Shikou Ken MAX | `→ ↓ ← → ↓ ← + Y+X` | Ryuuko Ranbu (SDM) | `2363214+A/C` | SDM | high |  |
| 111 | HAOH SHIKOU KEN | `↓ ↘ → ↓ ↘ → + Y` | Haoh Shikou Ken (light) | `—` | — | low | special in arcade |
| 113 | SHIN KISHIN GEKI | `↓ ↙ ← ↓ ↙ ← + Y` | Shin Kishin Geki | `236236+A close` | DM | high | close |
| 114 | KYOKUGEN KOHO MA | `↓ ↘ → ↓ ↘ → + B+A` | Kyokugen Koho | `—` | — | low | uncertain |

### clark — Clark Still

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Ultra Argentine fraco/Ultra Argentine forte | `→ ↓ ← → ↓ ← + Y` | Ultra Argentine Backbreaker | `6321463214+A/C close` | DM | high |  |
| 88 | Running Three fraco | `← ↓ → ← ↓ → + B` | Running Three | `4123641236+B/D` | DM | high |  |
| 86 | Running Three MAX | `← ↓ → ← ↓ → + L` | Running Three (SDM) | `4123641236+B/D` | SDM | high |  |
| 87 | Ultra Argentine MAX | `→ ↓ ← → ↓ ← + Y+X` | Ultra Argentine Backbreaker (SDM) | `6321463214+A/C close` | SDM | high |  |

### ralf — Ralf Jones

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Galactica Phantom fraco | `↓ ↙ ← ↓ → + Y` | Baribari Vulcan Punch | `2363214+A` | DM | high |  |
| 86 | Galactica Phantom forte | `↓ ↙ ← ↓ → + X` | Baribari Vulcan Punch | `2363214+C` | DM | high |  |
| 87 | Running Super fraco | `↓ ↙ ← ↓ → + B` | Umanori Vulcan Punch | `2141236+B` | DM | high |  |
| 88 | Running Super forte | `↓ ↙ ← ↓ → + A` | Umanori Vulcan Punch | `2141236+D` | DM | high |  |
| 89 | Ultra Vulcan fraco | `↓ ↘ → ↓ ↘ → + Y` | Galactica Phantom | `236236+A` | DM | high |  |
| 58 | Ultra Vulcan forte | `↓ ↘ → ↓ ↘ → + X` | Galactica Phantom | `236236+C` | DM | high |  |
| 59 | V-Slasher-ish MAX | `→ ↓ ← → ↓ ← + Y+X` | Baribari Vulcan Punch (SDM) | `2363214+A/C` | SDM | high |  |
| 60 | Galactica MAX | `→ ↓ ← → ↓ ← + Y` | Galactica Phantom (SDM) | `236236+A/C` | SDM | high |  |

### leona — Leona Heidern

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | V-Slasher fraco | `↓ ↘ → + Y (no ar)` | V-Slasher | `air 2363214+A` | DM | high | air only |
| 86 | V-Slasher forte | `↓ ↘ → + X (no ar)` | V-Slasher | `air 2363214+C` | DM | high | air only |
| 87 | Rebel Spark fraco | `↓ ↙ ← ↓ → + B` | Rebel Spark | `2141236+B` | DM | high |  |
| 89 | Grateful Dead | `→ ↓ ← → ↓ ← + Y+X` | Grateful Dead | `—` | — | low | special not DM |
| 59 | Gravity Storm | `↓ ↘ → ↓ ↘ → + B` | Gravity Storm | `236236+A` | DM | high |  |
| 88 | Rebel Spark forte | `↓ ↙ ← ↓ → + A` | Rebel Spark (SDM) | `2141236+B/D` | SDM | high |  |

### mature — Mature

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Heaven's Gate fraco/Heaven's Gate forte | `↓ ↙ ← ↓ → + B` | Heaven's Gates | `2141236+B/D` | DM | high |  |
| 87 | Nocturnal Rites fraco | `↓ ↘ → ↓ ↘ → + Y` | Nocturnal Lights | `236236+A/C` | DM | high |  |
| 88 | Nocturnal Rites forte | `↓ ↘ → ↓ ↘ → + X` | Nocturnal Lights (SDM) | `236236+A/C` | SDM | high |  |

### vice — Vice

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Withering Surface fraco | `↓ ↘ → ↓ ↘ → + Y` | Withering Surface | `236236+A` | DM | high |  |
| 87 | Withering Surface forte | `↓ ↘ → ↓ ↘ → + X` | Withering Surface | `236236+C` | DM | high |  |
| 88 | Negative Gain fraco | `→ ↘ ↓ ↙ ← → ↘ ↓ ↙ ← + B` | Negative Gain | `6321463214+A/C close` | DM | high | close |
| 58 | Withering MAX | `↓ ↘ → ↓ ↘ → + Y+X` | Withering Surface (SDM) | `236236+A/C` | SDM | high |  |
| 89 | Negative Gain forte | `→ ↘ ↓ ↙ ← → ↘ ↓ ↙ ← + A` | Negative Gain (SDM) | `6321463214+A/C close` | SDM | high |  |

### benimaru — Benimaru Nikaido

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Raikouken fraco | `↓ ↘ → ↓ ↘ → + Y` | Raikou Ken | `236236+A` | DM | high |  |
| 86 | Raikouken forte | `↓ ↘ → ↓ ↘ → + X` | Taikuu Raikou Ken | `236236+C` | DM | high |  |
| 89 | Electro Trigger | `↓ ↙ ← ↓ → + Y` | Elec-Trigger | `214214+P close` | DM | high |  |
| 66 | Raiko Katategoma | `↓ ↘ → ↓ ↘ → + B` | Raikou Katategoma | `—` | — | low | port-only |
| 87 | Raikouken MAX | `→ ↓ ← → ↓ ← + Y+X` | Raikou Ken (SDM) | `236236+A/C` | SDM | high |  |
| 88 | Electro Trigger MAX | `→ ↓ ← → ↓ ← + Y` | Elec-Trigger (SDM) | `214214+P close` | SDM | high |  |

### daimon — Goro Daimon

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Jigoku Gokuraku fraco | `→ ↓ ← → ↓ ← + X` | Jigoku Gokuraku Otoshi | `6321463214+A/C close` | DM | high |  |
| 89 | Arashi no Yama fraco | `← ↓ → ← ↓ → + A` | Arashi no Yama: Nekko Nuki | `4123641236+B/D close` | DM | high |  |
| 87 | Jigoku Gokuraku MAX | `→ ↓ ← → ↓ ← + Y+X` | Jigoku Gokuraku Otoshi (SDM) | `6321463214+A/C` | SDM | high |  |
| 88 | Arashi no Yama MAX | `→ ↓ ← → ↓ ← + Y` | Arashi no Yama (SDM) | `4123641236+B/D close` | SDM | high |  |

### omegarugal — Omega Rugal

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Golpe especial — SID 85 | `→ ↓ ← → ↓ ← + A` | Gravity Smash / boss route | `—` | — | low | uncertain |
| 86 | Golpe especial — SID 86 | `↓ ← ↓ ← + X` | Gigantic Pressure | `2363214+A/C` | DM | high | Omega Rugal |
| 87 | Golpe especial — SID 87 | `→ ↓ ↘ → ↓ ↘ → + A` | Destruction Omega / projectile route | `—` | — | low | uncertain |
| 59 | SPECIAL | `↓ → ↓ ← + Y` | special/internal | `—` | — | low | internal |
| 60 | SPECIAL | `↓ → ↓ ← + X` | special/internal | `—` | — | low | internal |
| 61 | SPECIAL | `↓ → ↓ ← + R` | special/internal | `—` | — | low | internal |
| 62 | SPECIAL | `↓ → ↓ → + A` | landing/internal | `—` | — | low | internal |
| 63 | SPECIAL | `↓ → ↓ → + B+A` | projectile/internal | `—` | — | low | internal |
| 64 | SPECIAL | `↓ → ↓ → + Y` | special/internal | `—` | — | low | internal |
| 65 | SPECIAL | `↓ → ↓ → + Y+X` | special/internal | `—` | — | low | internal |
| 88 | Golpe especial — SID 88 | `→ ↓ ↘ → ↓ ↘ → + B` | Rugal Execution | `236236+A/C` | DM | high | Omega Rugal |
| 89 | Golpe especial — SID 89 | `→ ↓ ↘ → ↓ ↘ → + X` | Destruction Omega | `236236+B/D` | DM | high | Omega Rugal |
| 109 | RE2 | `↓ ↙ ← + Y` | RE2 internal | `—` | — | low | internal |

### terry — Terry Bogard

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | POWER GEYSER SC | `↓ ← → + Y` | Power Geyser | `21416+A` | DM | high |  |
| 86 | POWER GEYSER SC | `↓ ← → + X` | Power Geyser | `21416+C` | DM | high |  |
| 88 | state 3200 | `↓ ↘ → ↓ ↘ → + Y` | Buster Wolf | `236236+A` | DM | medium | absent Kao normal list; port evidence |
| 87 | POWER GEYSER SC | `↓ ← → + Y+X` | Power Geyser (SDM) | `21416+A/C` | SDM | high |  |
| 89 | state 3250 | `↓ ↘ → ↓ ↘ → + Y+X` | Buster Wolf (SDM) | `236236+A/C` | SDM | medium | port evidence |
| 105 | HIGH ANGLE GEYSE | `↓ ↘ → ↓ ↘ → + B` | High Angle Geyser | `236236+B` | DM | high |  |

### andy — Andy Bogard

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | HISHO RYUSEI KEN | `↓ ↘ → ↓ ↘ → + Y` | Hishou Ryuusei Ken | `236236+A` | DM | high |  |
| 86 | HISHO RYUSEI KEN | `↓ ↘ → ↓ ↘ → + X` | Hishou Ryuusei Ken | `236236+C` | DM | high |  |
| 64 | CHOU REPPA DAN | `↓ ↘ → ↓ ↘ → + B` | Chou Reppa Dan | `2141236+B` | DM | high |  |
| 65 | CHOU REPPA DAN S | `↓ ↘ → ↓ ↘ → + A` | Chou Reppa Dan | `2141236+D` | DM | high |  |
| 66 | CHOU REPPA DAN M | `↓ ↘ → ↓ ↘ → + B+A` | Chou Reppa Dan (SDM) | `2141236+B/D` | SDM | high |  |
| 87 | HISHO RYUSEI KEN | `↓ ↘ → ↓ ↘ → + Y+X` | Hishou Ryuusei Ken (SDM) | `236236+A/C` | SDM | high |  |
| 107 | DAN DA DAN | `↓ ↙ ← ↓ ↙ ← + B` | Dan Da Dan | `—` | — | low | EX Andy move/port family |
| 108 | DAN DA DAN S | `↓ ↙ ← ↓ ↙ ← + A` | Dan Da Dan | `—` | — | low | EX Andy move/port family |
| 109 | DAN DA DAN MAX | `↓ ↙ ← ↓ ↙ ← + B+A` | Dan Da Dan (SDM) | `—` | SDM | low | EX family |

### joe — Joe Higashi

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 87 | Golpe especial — SID 87 | `↓ ↘ → ↓ ← + Y+X` | Bakuretsu Hurricane Tiger Kakato (SDM) | `2363214+P` | SDM | high |  |
| 107 | SCREW UPPER | `↓ ↙ ← + Y` | Screw Upper | `236236+C` | DM | high |  |
| 108 | BAKURETSU HURRIC | `↓ ↘ → ↓ ↘ → + B` | Bakuretsu Hurricane Tiger Kakato | `2363214+P` | DM | high |  |
| 110 | THUNDER FIRE | `↓ ↘ → ↓ ↘ → + Y` | Thunder Fire | `—` | — | low | port-only/hidden |
| 112 | THUNDER FIRE MAX | `↓ ↘ → ↓ ↘ → + Y+X` | Thunder Fire (SDM) | `—` | SDM | low | port-only/hidden |

### ryo — Ryo Sakazaki

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | HAOH SHOUKOU KEN | `→ ← ↓ → + Y` | Haou Shoukou Ken | `641236+A` | DM | high |  |
| 86 | HAOH SHOUKOU KEN | `→ ← ↓ → + X` | Haou Shoukou Ken | `641236+C` | DM | high |  |
| 88 | RYUKO RANBU fraco | `↓ ↘ → ↓ ← + X` | Ryuuko Ranbu | `2363214+P` | DM | high |  |
| 87 | HAOH SHOUKOU KEN | `→ ← ↓ → + Y+X` | Haou Shoukou Ken (SDM) | `641236+A/C` | SDM | high |  |
| 103 | TENCHI HAOH KEN | `↓ ↘ → ↓ ↘ → + B` | Tenchi Haou Ken (SDM) | `236236+P` | SDM | high |  |
| 111 | RYUUKO RANBU MAX | `↓ ↙ ← ↓ ↙ ← + B+A` | Ryuuko Ranbu (SDM) | `2363214+P` | SDM | high |  |

### robert — Robert Garcia

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | RYUKO RANBU fraco | `↓ ↘ → ↓ ← + X` | Ryuuko Ranbu | `2363214+P` | DM | high |  |
| 88 | Golpe especial — SID 88 | `↓ ↙ ← ↓ → + B` | Muei Senpuu Juudan Kyaku | `—` | — | low | port family |
| 89 | Golpe especial — SID 89 | `↓ ↙ ← ↓ → + A` | Muei Senpuu Juudan Kyaku | `—` | — | low |  |
| 62 | MUEI SHIPPUU | `↓ ↘ → ↓ ↘ → + B` | Muei Shippuu Juudan Kyaku | `236236+B` | DM | high |  |
| 63 | MUEI SHIPPUU S | `↓ ↘ → ↓ ↘ → + A` | Muei Shippuu Juudan Kyaku | `236236+D` | DM | high |  |
| 64 | MUEI SHIPPUU MAX | `↓ ↘ → ↓ ↘ → + B+A` | Muei Shippuu Juudan Kyaku (SDM) | `236236+B/D` | SDM | high |  |
| 65 | MUEI SENPUU MAX | `↓ ↙ ← ↓ → + B+A` | Muei Senpuu Juudan Kyaku (SDM) | `—` | SDM | low |  |
| 87 | RYUKO RANBU S | `↓ ↘ → ↓ ← + Y+X` | Ryuuko Ranbu (SDM) | `2363214+P` | SDM | high |  |
| 109 | HAOH SHIKOU KEN | `↓ ↙ ← ↓ ↙ ← + B` | Haou Shoukou Ken | `641236+A` | DM | high |  |
| 110 | HAOH SHIKOU KEN | `↓ ↙ ← ↓ ↙ ← + A` | Haou Shoukou Ken | `641236+C` | DM | high |  |
| 111 | HAOH SHIKOU KEN | `↓ ↙ ← ↓ ↙ ← + B+A` | Haou Shoukou Ken (SDM) | `641236+A/C` | SDM | high |  |

### yuri — Yuri Sakazaki

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | HAOH SHIKOU SC | `→ ← ↙ ↘ → + Y` | Haou Shoukou Ken | `641236+A` | DM | high |  |
| 86 | HIEN HOU'OU SC | `↓ ↘ → ↘ ← + B` | Hien Hou'ou Kyaku | `2363214+B` | DM | high |  |
| 87 | HAOH SHIKOU SC S | `→ ← ↙ ↘ → + X` | Haou Shoukou Ken | `641236+C` | DM | high |  |
| 66 | HIEN HOU'OU SC S | `↓ ↘ → ↓ ↘ → + A` | Hien Hou'ou Kyaku | `2363214+D` | DM | high |  |
| 107 | MAX HAOH SHIKOU | `↓ ↘ → ↓ ↘ → + Y+X` | Haou Shoukou Ken (SDM) | `641236+A/C` | SDM | high |  |
| 108 | MAX RYUUKO RANBU | `↓ ↘ → ↓ ↘ → + B+A` | Ryuuko Ranbu / Hien Rekkou family | `—` | — | low | uncertain port label |

### athena — Athena Asamiya

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | SHINING CRYSTAL | `→ ↓ ← → ↓ ← + Y` | Shining Crystal Bit | `6321463214+A/C` | DM | high | ground or air; cancel ABCD |
| 86 | Golpe especial — SID 86 | `↓ ↘ → ↓ ↘ → + Y` | Crystal Shoot (follow-up) | `214+A/C during Shining Crystal Bit hold` | DM | high | follow-up |
| 87 | Golpe especial — SID 87 | `↓ ↘ → ↓ ↘ → + B` | Phoenix Fang Arrow | `air 236236+B/D` | DM | high | air only |
| 88 | SHINING CRYSTAL | `→ ↓ ← → ↓ ← + X` | Shining Crystal Bit (SDM) | `6321463214+A/C` | SDM | high |  |

### kensou — Sie Kensou

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Golpe especial — SID 85 | `↓ ↘ → ↓ ← + A` | Hit by Choryuu Renken victim phase | `—` | — | low | not actionable |
| 50 | SPECIAL | `↓ ↘ → ↓ ↘ → + Y` | Senki Hakkei (SDM) | `236236+A/C close` | SDM | high | close |
| 52 | SPECIAL | `↓ ↙ ← ↓ → + Y` | Choryuu Renken (SDM) | `—` | SDM | low | uncertain |
| 110 | SEN KI HAKKEI | `↓ ↙ ← ↓ ↙ ← + B` | Senki Hakkei | `236236+A/C close` | DM | high |  |
| 111 | CHOURYUU RENKEN | `→ ↓ ← → ↓ ← + B` | Choryuu Renken | `—` | — | low | uncertain |

### chin — Chin Gentsai

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | ZAKE FIREBALL X | `↓ ↘ → ↓ ↘ → + Y` | Gouran Enpou | `—` | — | low | uncertain |
| 86 | ZAKE FIREBALL Y | `↓ ↘ → ↓ ↘ → + X` | Gouran Enpou | `—` | — | low | uncertain |
| 87 | DOBLE ZAKE FIREB | `↓ ↘ → ↓ ↘ → + R` | Gouran Enpou double | `—` | — | low | uncertain |
| 48 | TAKE EXPLOTION | `↓ ← ↓ ← + Y` | Gou'en Shourai | `—` | — | low | uncertain |
| 58 | LONG WALK HELL | `↓ ← ↓ ← + B` | Long Walk Hell | `—` | — | low | port-only |
| 110 | SUPER LONG WALK | `↓ ↘ → ↓ ↘ → + B` | Super Long Walk Hell | `—` | — | low | port-only |
| 111 | HYPER LONG WALK | `→ ↓ ← → ↓ ← + B` | FireBall | `—` | — | low | uncertain |

### king — King

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Golpe especial — SID 85 | `↓ → ← + B` | Illusion Dance | `2363214+B` | DM | high |  |
| 86 | Golpe especial — SID 86 | `↓ → ← + A` | Illusion Dance | `2363214+D` | DM | high |  |
| 87 | Golpe especial — SID 87 | `↓ ← → + B` | Surprise Rose | `623+A/C` | DM | high | special not DM |
| 108 | MAX ILLUSION DAN | `↓ ↘ → ↓ ↘ → + Y+X` | Illusion Dance (SDM) | `2363214+B/D` | SDM | high |  |
| 109 | SILENT FLASH | `↓ ↘ → ↓ ↘ → + Y` | Silent Flash | `214214+B/D` | DM | high |  |
| 110 | SILENT FLASH S | `↓ ↘ → ↓ ↘ → + X` | Silent Flash (SDM) | `214214+B/D` | SDM | high |  |
| 111 | SURPRISE ROSE | `↓ ↘ → ↓ ↘ → + B` | Surprise Rose strong | `—` | — | low | special |
| 112 | SURPRISE ROSE S | `↓ ↘ → ↓ ↘ → + A` | Surprise Rose MAX | `—` | SDM | low | uncertain |
| 113 | DRAGOONER | `↓ ↙ ← ↓ ↙ ← + Y+X` | Dragooner | `—` | — | low | MAX2/hidden port-only |

### mai — Mai Shiranui

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 87 | GEKKA BOTAN | `↓ ↘ → ↓ ↘ → + R` | Gekka Botan hit phase | `—` | — | low | internal |
| 48 | HANA ARASHI DM | `↓ ↘ → ↓ ↘ → + Y` | Hana Arashi (DM/ex family) | `—` | — | low | uncertain |
| 50 | CHOU HISSATSU DM | `↓ ↙ ↓ → + B` | Chou Hissatsu Shinobi Bachi | `2141236+B/D` | DM | high |  |
| 111 | MAX2 | `↓ ↘ → ↓ ↘ → + B+A` | Mizudori no Mai / MAX2 | `—` | SDM | low | uncertain |

### chizuru — Chizuru Kagura

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Golpe especial — SID 85 | `↓ ↘ → ↓ ↘ → + B` | Rimen Ichi Katsu: Sanrai no Fujin | `236236+B/D` | DM | high | kick route |
| 86 | Golpe especial — SID 86 | `↓ ↘ → ↓ ↘ → + A` | Rimen Hachi Juu Go Katsu: Reigi no Ishizue | `2141236+A/C` | DM | high |  |
| 87 | Golpe especial — SID 87 | `↓ ← ↓ ← + X` | Sanrai/Reigi MAX route | `—` | SDM | low | uncertain |

### kim — Kim Kaphwan

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | HOU'OH TENBU KYA | `↓ ↘ → ↓ ← + B (no ar)` | Hou'ou Tenbu Kyaku | `air 2363214+B` | DM | high | air only |
| 86 | HOU'OH TENBU KYA | `↓ ↘ → ↓ ← + A (no ar)` | Hou'ou Tenbu Kyaku | `air 2363214+D` | DM | high | air only |
| 87 | HOU'OH TENBU KYA | `↓ ↘ → ↓ ← + B+A (no ar)` | Hou'ou Tenbu Kyaku (SDM) | `air 2363214+B/D` | SDM | high |  |
| 107 | HOUOU KYAKU | `↓ ↙ ← ↓ ↙ ← + B` | Hou'ou Kyaku | `21416+B/D air or ground` | DM | high |  |
| 108 | HOUOU KYAKU MAX | `↓ ↙ ← ↓ ↙ ← + B+A` | Hou'ou Kyaku (SDM) | `21416+B/D` | SDM | high |  |
| 109 | HOUOU HITEN KYAK | `↓ ↘ → ↓ ↘ → + B` | Hou'ou Hiten Kyaku | `—` | — | low | uncertain |
| 111 | HOUOU HITEN KYAK | `↓ ↘ → ↓ ↘ → + A` | Hou'ou Hiten Kyaku | `—` | — | low | uncertain |
| 112 | HOUOU HITEN KYAK | `↓ ↘ → ↓ ↘ → + B+A` | Hou'ou Hiten Kyaku (SDM) | `—` | SDM | low | uncertain |

### chang — Chang Koehan

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | TEKKYUU DAY-BOKU | `↓ ← ↓ ← + B` | Tekkyuu Dai Bousou | `—` | — | low | uncertain |
| 86 | TEKKYUU DAY-ASSA | `↓ ← ↓ ← + X` | Tekkyuu Dai Assatsu | `—` | — | low | uncertain |
| 87 | TEKKYUU DAI SEKA | `↓ ↙ ← ↓ → + Y` | Hidden Start Dance | `—` | — | low | port-only hidden |
| 108 | TEKKYUU DAI ASSA | `↓ ↙ ← + Y+X` | Tekkyuu Dai Assatsu Lv2 | `—` | — | low | uncertain |

### choi — Choi Bounge

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | TOPPA L | `↓ → ↓ → + Y (no ar)` | V-Slasher hit landing phase | `—` | — | low | internal |
| 86 | TOPPA S | `↓ → ↓ → + X (no ar)` | Shin Chouzetsu Rinne Tenshou Zan strong stance | `—` | — | low | uncertain |
| 87 | Golpe especial — SID 87 | `↓ ← ↓ ← + Y` | Shin Chouzetsu Tatsumaki Shinkuu Zan | `6321463214+P movable` | DM | high |  |
| 88 | SHAKUSHI MAX2 | `↓ ↘ → ↓ ↘ → + Y (no ar)` | Shakushi MAX2 | `—` | — | low | port-only MAX2 |
| 112 | ULTIMATE STORM | `↓ ↘ → ↓ ↘ → + B` | Ultimate Storm | `—` | — | low | uncertain |
| 113 | ZAN EN GETSU RIN | `↓ ↙ ← ↓ ↙ ← + B` | Zan En Getsu Rin part 1 | `—` | — | low | uncertain |
| 117 | ZAN EN GETSU RIN | `↓ ↙ ← ↓ ↙ ← + L` | Zan En Getsu Rin part 2 | `—` | — | low | follow-up |
| 118 | HOUOU KYAKU MAX | `↓ ↙ ← ↓ ↙ ← + R` | Hou'ou Kyaku (SDM) | `2363214+B/D` | SDM | high |  |

### yashiro — Yashiro Nanakase

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | FINAL IMPACT W | `↓ ↘ → ↓ ↘ → + Y` | Million Bash Stream | `2141236+A/C mash` | DM | high |  |
| 86 | FINAL IMPACT S | `↓ ↘ → ↓ ↘ → + X` | Million Bash Stream | `2141236+A/C mash` | DM | high |  |
| 87 | Golpe especial — SID 87 | `↓ ↙ ← ↓ → + B` | Hoeru Daichi | `236236+A/C hold` | DM | high | Orochi Yashiro move |
| 109 | MAX MILLION BASH | `↓ ↘ → ↓ ↘ → + Y+X` | Million Bash Stream (SDM) | `2141236+A/C` | SDM | high |  |
| 110 | FINAL IMPACT | `↓ ↙ ← ↓ ↙ ← + A` | Final Impact | `236236+A/C hold` | DM | high |  |
| 111 | ARABURU DAICHI | `→ ↓ ← + B` | Araburu Daichi | `236236+B/D` | DM | high | Orochi Yashiro move |
| 112 | ANKOKU JIGOKU | `→ ↓ ← → ↓ ← + B` | Ankoku Jigoku Gokuraku Otoshi | `6321463214+A/C close` | DM | high | Orochi Yashiro close throw |

### shermie — Shermie

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Golpe especial — SID 85 | `↓ ↘ → ↓ ↘ → + A` | Shukumei Gen'ei Shinshi (SDM) | `236236+B/D` | SDM | high | Orochi Shermie |
| 110 | SHERMIE CARNIVAL | `↓ ↘ → ↓ ↘ → + Y` | Shermie Carnival | `4123641236+A/C close` | DM | high |  |
| 113 | SHUKUMEI | `↓ ↙ ← + Y+X` | Shukumei Gen'ei Shinshi (SDM) | `236236+B/D` | SDM | high |  |
| 114 | ANKOKU RAIKOUKEN | `↓ ↘ → ↓ ↘ → + Y+X` | Ankoku Raikou Ken | `236236+A/C` | DM | high | Orochi Shermie |

### chris — Chris

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 48 | SPECIAL | `↓ ↘ → ↓ ↘ → + Y` | Chain Slide Touch (SDM) | `236236+A/C` | SDM | high |  |
| 55 | SPECIAL | `↓ ↙ ← ↓ ↙ ← + A` | Twister Drive (SDM) | `214214+B/D` | SDM | high |  |
| 85 | Golpe especial — SID 85 | `↓ ↙ ← ↓ → + Y` | Ankoku Orochi Nagi (SDM) | `2141236+A/C hold` | SDM | high | Orochi Chris |
| 86 | Golpe especial — SID 86 | `↓ ↙ ← ↓ → + X` | Ankoku Orochi Nagi (SDM) | `2141236+A/C hold` | SDM | high | Orochi Chris |
| 110 | TWISTER DRIVE | `↓ ↘ → ↓ ↘ → + B+A` | Twister Drive | `214214+B/D` | DM | high |  |
| 114 | DAICHI O HARAU G | `↓ ↙ ← + Y+X` | Daichi o Harau Gouka | `236236+A/C` | DM | high | Orochi Chris |

### lucky — Lucky Glauber

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Golpe especial — SID 85 | `↓ → ↓ → + B` | Spinning Bird Kick-like normal/special | `—` | — | low | port-only |
| 88 | Golpe especial — SID 88 | `↓ → ↓ → + Y` | Death Bound phase 1 | `—` | — | low | internal |
| 89 | Golpe especial — SID 89 | `↓ → ↓ → + X` | Death Bound phase 2 | `—` | — | low | internal |
| 86 | Golpe especial — SID 86 | `↓ → ↓ → + A` | Start SDM | `—` | SDM | low | uncertain |
| 110 | AIR SLAM | `↓ ↙ ← ↓ ↙ ← + A` | Air Slam | `—` | — | low | internal |
| 111 | FINGER ROLL SDM | `→ ↓ ↘ + Y+X` | Finger Roll SDM | `—` | SDM | low | uncertain |
| 112 | SHOOT OUT | `↓ ↘ → + B+A` | Shoot Out taunt | `—` | — | low | taunt |

### heavyd — Heavy D!

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | Golpe especial — SID 85 | `↓ → ↓ → + B` | D. Crazy | `2141236+A/C` | DM | high |  |
| 87 | Golpe especial — SID 87 | `↓ → ↓ → + X` | D. Magnum release | `236236+A/C hold/release` | DM | high |  |
| 86 | Golpe especial — SID 86 | `↓ → ↓ → + A` | D. Crazy (SDM) | `2141236+A/C` | SDM | high |  |
| 107 | D. SHADOW | `→ ↓ ← + B` | D. Shadow | `—` | — | low | special no primary counterpart |

### brian — Brian Battler

| SID | Port | Comando port | Arcade | Input arcade | DM/SDM | Conf. | Observação |
|---:|---|---|---|---|---|---|---|
| 85 | AMERICAN SUPERNO | `↓ → ← + Y` | American Supernova | `236236+A` | DM | high |  |
| 86 | Golpe especial — SID 86 | `↓ → ← + X` | American Supernova | `236236+C` | DM | high |  |
| 87 | Golpe especial — SID 87 | `↓ ↘ → ↓ ↘ → + Y` | Galaxy Cyclone | `—` | — | low | uncertain |
| 88 | Golpe especial — SID 88 | `↓ ↘ → ↓ ↘ → + B` | Big Bang Tackle | `236236+B/D` | DM | high |  |

## Entradas exclusivas do arcade adicionadas

As seguintes linhas usam `port_sid: null` porque são golpes arcade confirmados sem SID acionável confirmado no recorte do vídeo. Elas **não** foram usadas para substituir fases internas ou rotas ambíguas do port:

- Yuri: Hien Rekkou `236236+A/C`.
- Mai: Mizudori no Mai `236236+A/C`; Hou’ou no Mai `214214+A/C`.
- Kensou: Shinryuu Seiou Rekkyaku `2363214+B`; Shinryuu Tenbu Kyaku `2363214+D`; Niku Man o Kuu `214214+A/C`.
- Chin: Gouran Enpou `236236+A/C`; Gou’en Shourai `2363214+A/C` (sem correspondência confirmada com as famílias Zake FireBall/Long Walk do port).
- Shermie: Shermie Flash `6321463214+A/C` close.
- Chris: Chain Slide Touch `236236+A/C` (o recorte do port mostra rota SDM/fase).
- Lucky: Hell Bound `236236+A/C`; Lucky Driver `236236+B/D` close.

## Dez casos mais críticos

1. **kyo 89/87** — Port chama Chou Hissatsu/MAX Mu Shiki, mas CNS identifica 神塵 (Kamukura); não confundir com Mu Shiki.
2. **kyo 88** — Fase de ataque de 百八拾弐式('99), não um DM independente nem Mu Shiki.
3. **kyo 107/109** — CNS diz ボツ無式: variantes descartadas de Mu Shiki, exclusivas do port, sem comando arcade final.
4. **iori 88/89** — Família Saku Tsumakushi/finalização, não Ya Sakazuki simples; mapeamento permanece incerto.
5. **shingo 85/86 × 88/89** — Direções do port parecem invertidas, mas CNS confirma Kake Hourin e Burning Shingo nos estados corretos; não trocar identidades por direção.
6. **takuma 85/86/87** — Título do port diz Haoh Shikou Ken, mas CNS e arcade confirmam Ryuuko Ranbu; Haoh Shikou Ken é especial/projétil.
7. **takuma 111/113/114** — Haoh Shikou Ken especial, Shin Kishin Geki close DM e Kyokugen Koho não são intercambiáveis apesar de direções semelhantes.
8. **rugal 85/86** — Gigantic Pressure do Rugal normal; não substituir por Rugal Execution/Destruction Omega, que são de Omega Rugal.
9. **athena 86/87** — Crystal Shoot é follow-up segurável de Shining Crystal Bit; Phoenix Fang Arrow é aéreo. Estados do port não autorizam tratar tudo como Shining Crystal Bit igual.
10. **chizuru 85/86/87** — Reigi no Ishizue (2141236+P) e Sanrai no Fujin (236236+K) divergem entre fontes/rotas do port; MAX permanece incerto.

## Discrepâncias confirmadas e exclusividades

- Kyo 88: fase interna/ataque de 108-Shiki ’99, sem DM arcade independente confirmado.
- Kyo 107/109: variantes “botu/descartadas” de Mu Shiki, exclusivas do port.
- Kyo 89/87: identidade CNS 神塵 (Kamukura), divergindo do título simplificado do port.
- Iori 87/88/89: fases/finalizações internas de Ya Otome/Saku Tsumakushi; não são entradas arcade autônomas confirmadas.
- Takuma 85/86/87: rótulo do port conflita com CNS/arcade (Ryuuko Ranbu, não Haoh Shikou Ken).
- Takuma 58/111: Haoh Shikou Ken é especial/projétil no arcade, não super equivalente direto.
- Ralf 85/86: rótulo Galactica Phantom no port, mas CNS indica Baribari Vulcan Punch/clássico.
- Leona 89: Grateful Dead não é DM/super independente confirmado no arcade.
- Benimaru 66: Raikou Katategoma aparece como exclusivo/port-only sem comando primário confirmado.
- King 87/111/112: Surprise Rose é especial/família especial, não DM comum; MAX/incidência seguem incertos.
- Kensou 85: estado da vítima de Choryuu Renken, não entrada acionável.
- Athena 86: Crystal Shoot somente como follow-up de Shining Crystal Bit, não super independente.
- King 113 Dragooner, Choi 88 Shakushi MAX2, Chin Long Walk Hell e fases Lucky/Death Bound: rotas ocultas/port-only ou internas sem fonte primária arcade.
- Orochi Yashiro/Shermie/Chris aparecem dentro de yashiro/shermie/chris do port; permanecem kits separados no arcade.
- Omega Rugal tem vários estados genéricos/internos; somente Gigantic Pressure, Rugal Execution e Destruction Omega foram confirmados quando aplicável.

## Contagem de auditoria

- Flags brutas de direção divergente: **115** (a maioria decorre das hipóteses/transcrições `624624 ↔ 6321463214`, `214214 ↔ 2141236`, `21426 ↔ 2141236/2363214`, rotas `R/L` e fases internas).
- Discrepâncias confirmadas/semânticas listadas acima: **15**.
- Sem contraparte arcade confirmada no JSON (`null`): **69**.

## Lacunas de confiança

As linhas com `confidence: low` e `arcade_input: null` não devem ser substituídas por analogia de direção. As principais lacunas concentram-se em Omega Rugal genérico, Chin, Lucky, Kensou, Choi/Zan En Getsu Rin, Kim Hou’ou Hiten Kyaku, Brian Galaxy Cyclone, fases internas e golpes MAX2/ocultos.

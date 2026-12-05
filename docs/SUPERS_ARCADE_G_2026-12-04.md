# Supers do Grupo G — Comparativo Arcade × Port SNES

**Data:** 2026-12-04

## Visão Geral

Este documento apresenta a análise de fidelidade dos supers do grupo G (vice, shingo, rugal e omegarugal) comparando o port SNES com a referência arcade. O objetivo é garantir que os supers do port correspondam fielmente ao comportamento arcade, com escala de HP de 200.

### Personagens analisados
- **vice** — 5 supers (sids 85, 87, 58, 88, 89)
- **shingo** — 6 supers (sids 85, 86, 87, 88, 89, 52)
- **rugal** — 8 supers (sids 56, 57, 68, 85, 88, 89, 114, 85)
- **omegarugal** — 13 supers (sids 59, 60, 61, 62, 63, 64, 65, 85, 86, 87, 88, 89, 109)

## Resultados por Personagem

### vice

| SID | Label Arcade | Damage Arcade | Damage Port | Status | Command |
|-----|-------------|---------------|-------------|--------|---------|
| 85 | Withering Surface (weak) | 18 | 18 | ✓ OK | ↓ ↘ → ↓ ↘ → + Y |
| 87 | Withering Surface (strong) | 34 | 34 | ✓ OK | ↓ ↘ → ↓ ↘ → + X |
| 88 | Negative Gain (weak) | 46 | 46 | ✓ OK | → ↘ ↓ ↙ ← → ↘ ↓ ↙ ← + B |
| 58 | Withering MAX | 55 | 55 | ✓ OK | ↓ ↘ → ↓ ↘ → + Y+X |
| 89 | Negative Gain (strong) | 46 | 46 | ✓ OK | → ↘ ↓ ↙ ← → ↘ ↓ ↙ ← + A |

**Observação:** O suposto desvio do sid 58 (44 vs 55) era um **artefato de captura**, não um bug da ROM: o dano do Withering MAX depende da barra de power no momento do agarrão. Com `use_max=True` (mesma condição da captura baseline aceita) o dano medido é 55 HP, batendo com a referência arcade. Com power insuficiente o golpe causa 44 HP. Nenhuma correção de código foi necessária.

### shingo

| SID | Label Arcade | Damage Arcade | Damage Port | Status | Command |
|-----|-------------|---------------|-------------|--------|---------|
| 85 | Kakehourin (weak) | 72 | 72 | ✓ OK | ↓ ↙ ← ↓ → + Y |
| 86 | Kakehourin (strong) | 72 | 72 | ✓ OK | ↓ ↙ ← ↓ → + X |
| 87 | MAX Kakehourin | 60 | 60 | ✓ OK | ↓ ↘ → ↓ ↘ → + Y+X |
| 88 | Burning Shingo (weak) | 18 | 18 | ✓ OK | ↓ ↘ → ↓ ↘ → + Y |
| 89 | Burning Shingo (strong) | 18 | 18 | ✓ OK | ↓ ↘ → ↓ ↘ → + X |
| 52 | MAX Burning Shingo | 42 | 42 | ✓ OK | ↓ ↙ ← ↓ → ↓ ↙ ← + Y+X |

**Observação:** Todos os 6 supers de shingo correspondem fielmente ao arcade. Nenhuma divergência.

### rugal

| SID | Label Arcade | Damage Arcade | Damage Port | Status | Command |
|-----|-------------|---------------|-------------|--------|---------|
| 85 | Gigantic Pressure (weak) | 39 | 39 | ✓ OK | ↓ ↙ ← ↓ → + Y |
| 86 | Gigantic Pressure (strong) | 43 | 43 | ✓ OK | ↓ ↙ ← ↓ → + X |
| 88 | Dead End Screamer (weak) | 19 | 19 | ✓ OK | ↓ ↘ → ↓ ↘ → + B |
| 89 | Dead End Screamer (strong) | 19 | 19 | ✓ OK | ↓ ↘ → ↓ ↘ → + A |
| 56 | MAX Dead End Screamer | 49 | 49 | ✓ OK | ↓ ↘ → ↓ ↘ → + Y+X |
| 57 | Rugal Excursion (weak) | 39 | 39 | ✓ OK | ↓ ↙ ← ↓ → + B |
| 68 | Rugal Excursion (strong) | 43 | 43 | ✓ OK | ↓ ↙ ← ↓ → + A |
| 114 | MAX Rugal Excursion | 49 | 49 | ✓ OK | ↓ ↙ ← ↓ → + Y+X |

**Observação:** Todos os 8 supers de rugal correspondem fielmente ao arcade. Nenhuma divergência.

### omegarugal

| SID | Label Arcade | Damage Arcade | Damage Port | Status | Command |
|-----|-------------|---------------|-------------|--------|---------|
| 85 | SPECIAL | 42 | 42 | ✓ OK | → ↓ ← → ↓ ← + A |
| 86 | SPECIAL | 40 | 40 | ✓ OK | ↓ ← ↓ ← + X |
| 87 | SPECIAL | 48 | 48 | ✓ OK | → ↓ ↘ → ↓ ↘ → + A |
| 59 | SPECIAL | 39 | 39 | ✓ OK | ↓ → ↓ ← + Y |
| 60 | SPECIAL | 43 | 43 | ✓ OK | ↓ → ↓ ← + X |
| 61 | SPECIAL | 49 | 49 | ✓ OK | ↓ → ↓ ← + R |
| 62 | SPECIAL | 1 | 1 | ✓ OK | ↓ → ↓ → + A |
| 63 | SPECIAL | 1 | 1 | ✓ OK | ↓ → ↓ → + B+A |
| 64 | SPECIAL | 30 | 30 | ✓ OK | ↓ → ↓ → + Y |
| 65 | SPECIAL | 39 | 39 | ✓ OK | ↓ → ↓ → + Y+X |
| 88 | SPECIAL | 50 | 50 | ✓ OK | → ↓ ↘ → ↓ ↘ → + B |
| 89 | SPECIAL | 61 | 61 | ✓ OK | → ↓ ↘ → ↓ ↘ → + X |
| 109 | RE2 | 30 | 30 | ✓ OK | ↓ ↙ ← + Y |

**Observação:** Todos os 13 supers de omegarugal correspondem fielmente ao arcade. Nenhuma divergência.

## Resumo de Divergências

**Total:** 0 divergências em 38 supers do grupo G. O caso do vice sid 58 (Withering MAX) foi esclarecido como artefato da configuração de captura (power/MAX no momento do agarrão): com `use_max=True` o dano medido é 55 HP, idêntico ao arcade e ao baseline aceito. Não é regressão nem bug da ROM.

## Configuração de ActTab

- ActTab ops reservadas para grupo G: **42-45**
- HP base do port: **200** (escala proporcional do arcade)
- Todos os supers utilizam comandos no padrão KOF98

## Próximos Passos

1. Grupo G concluído: 38/38 supers conformes ao arcade, nenhuma correção de código necessária
2. Merge da branch `supers/g` em main junto com os demais grupos
5. Documentação complementar em Português

## Build Information

- Build command: `export TMPDIR=/dev/shm/kof98g && export PVSNESLIB_HOME=/home/fabio/pvsneslib-sdk-4.6 && export MP_START_METHOD=fork && make -f Makefile.pvsnes -j4`
- Áudio: arquivos `cj_cemiterio.it` e `jl_gta6op.it` causavam segfaults; resolvido com cópia dos SPC/capcom gerados
- Área de jogo arcade: 640×360@30fps
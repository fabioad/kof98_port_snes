# Benimaru: orçamento do Raiko Katategoma (2026-12-06)

## Problema

O `Raiko Katategoma` (sid 66, estado 3300) usava o dano do source
(`35` por contato após a escala do port) em cinco impactos:

```
35 + 35 + 31 + 31 + 27 = 159 HP
```

Isso consumia 80% da barra de 200. O orçamento dos supers/MAX do port é
67..100 HP (piso de 1/3 da barra e teto de meia barra).

## Correção

`tools/build_fight.py` passou a fixar `slice_damage[66] = 16`. Com o
decaimento de combo do motor (1º/2º contato cheios, 3º/4º −1/4 e 5º −3/8),
o resultado fica:

```
16 + 16 + 14 + 14 + 12 = 72 HP
```

A entrada `66` foi removida de `tools/calibration/super_floor_damage.json`,
porque o piso `1.3077` voltaria a inflar o valor depois da correção.

## Verificação

- `DamageTab[66] = 16` no `build/gen_fight/benimaru_spr.inc`.
- Captura headless: 5 impactos, 72 HP, sem congelamento.
- Nenhum outro sid do Benimaru foi alterado.

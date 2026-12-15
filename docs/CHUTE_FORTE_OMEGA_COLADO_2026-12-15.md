# Chute forte em pé do Omega Rugal colado — 15/12/2026

## Sintoma

O chute forte em pé (sid 8, estado 240) do Omega Rugal só acertava com o
oponente a partir de ~32 px. Colado (menos que isso) passava em branco. O
chute fraco (X), o soco forte (B) e o fraco (Y) acertavam colados.

## Causa

- `AIR 240` (o chute **longe**) só tem caixa de ataque nos elementos 5 e 6, e
  a borda mais próxima fica em **x = +55** (compilada: 55..114). O estado 240
  não tem `PosAdd` — diferente do fraco (210), que avança 28+8+13 px.
- Com `BODY_SEP = 24 px`, o hurtbox do oponente colado termina por volta de
  x = 36 → a caixa em 55 não encosta.
- No arcade quem resolve isso é o normal de proximidade (fonte 241, caixa em
  +31), mas o port não empacota essa arte: o sistema de "proximity normals"
  (`close_normals.py`) **reusa a animação/CHR do normal longe** e troca só os
  parâmetros do HitDef. Resultado: em curta distância o dano era o do normal
  de perto, mas a caixa continuava sendo a do chute longe.

## Correção

`atk_box_add` no `AIR 240`, elementos 5 e 6 (0-based), com a caixa do normal
de perto da fonte (em pixels de origem, escalada como as demais):

```python
_orug.setdefault("atk_box_add", {}).update({
    240: (5, 6, (30, -78, 60, -42)),
})
```

A caixa nova cobre de ~28 px (já escalada) até a caixa existente, então o
chute passa a conectar colado sem mudar o alcance máximo.

## Verificação (build de 15/12 16:34)

Dano medido contra o Kyo parado, por distância entre os eixos:

| dist | antes | depois |
| --- | --- | --- |
| 6..28 | **0** | 32 |
| 32..40 | 32 | 32 |
| 44..64 | 34 | 34 |

Chute fraco (X): 15 colado / 31 longe — inalterado. Soco forte (B): 18 / 14 —
inalterado.

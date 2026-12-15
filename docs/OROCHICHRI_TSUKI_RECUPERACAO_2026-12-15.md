# Orochi Chris: recuperação do Tsuki wo Tsumu no Honoo (15/12/2026)

Golpe: 月を摘む炎 (Tsuki wo Tsumu no Honoo), o DP+P do Orochi Chris —
slots 50 (fraco) e 51 (forte).

## Sintoma

Depois de descer, o lutador demora muito para se recuperar — ou não se
recupera e fica na pose aérea até levar um golpe.

## Fonte (CNS do pacote)

| Estado | Papel |
| --- | --- |
| 1200 / 1210 | invocação no chão: `PosAdd x = 7` nos elementos 1..5, `HitDef` no elemento 6, `ChangeState` para 1201/1211 quando `animtime = 0` |
| 1201 / 1211 | fase aérea: `velset = 1.8,-6.5` (fraco) / `2.8,-9.2` (forte), `VelAdd y = .5`, `HitDef`, e a saída **`Pos Y >= 0 && Vel Y > 0 → 1202`** |
| 1202 | pouso: `anim = 1202`, `PosSet y = 0`, `ChangeState` para 0 (ou 11 se estiver segurando baixo) no `animtime = 0` |

## O que o port fazia

- Os slots 50/51 foram religados para as fases aéreas **1201/1211** (é nelas
  que está o `HitDef` de verdade), com `state_vel` (1.8, -6.5) e (2.8, -9.2).
- O alvo de pouso (1202) **não tem slot** no port, então a linha de pouso
  (`kind 1`) do `TransTab` nunca foi gerada: a `TransTab` dos dois slots ficou
  **vazia**.
- O handler desses slots é o `StAirSpec`, que só sai do estado pelo `TransTab`.
  Resultado: ao tocar o chão o lutador continua no clipe aéreo — e o último
  frame de `1201`/`1211` tem **255 ticks** (é a pose "segura até pousar" da
  fonte). Daí a impressão de congelamento na pose do pulo.

O próprio motor documenta o caso em `StateRet`:

> a special whose landing target is not a wired port state kept its looping
> animation on the last frame forever.

## Correção

Duas linhas de pouso no `extra_trans` (`tools/build_fight.py`, bloco do
`orochichris`), iguais às que o Mirror Flame (52/53) já usa:

```python
(50, 17, 1, 0), (51, 17, 1, 0)
```

`S_LAND` (17) é a recuperação de pouso padrão do port; o `Physics` deixa
`Vel Y > 0` com `Pos Y = 0` no toque, que é exatamente a condição `kind 1`
do `TransAir`.

## Antes / depois (estático, tabelas geradas)

`TransTab` do personagem, antes:

```
52 -> 17 kind 1      ; Mirror Flame (já correto)
53 -> 17 kind 1
59 -> 11 kind 0
...                  ; nada para 50/51
```

Depois: `50 -> 17 kind 1` e `51 -> 17 kind 1`.

Não há mudança de dano, animação, velocidade de entrada ou alcance: o fraco e
o forte continuam com `state_vel` (1.8, -6.5) e (2.8, -9.2), e a fase aérea é
a mesma. Só o fim do golpe muda — pousa e recupera em vez de ficar na pose.

# Supers sem dano: cura e transformações (2026-12-06)

Resultado: **358 golpes com dano + 4 efeitos verificados**. Os quatro casos
crônicos deixam de ser falhas de captura: dois curam de verdade e dois são
transformações by-design com invulnerabilidade conferida.

## O que estava errado

Os quatro casos crônicos do relatório de supers (`chris 54`, `shermie 50`,
`kensou 48` e `kensou 109`) eram pulados como `non_attack`. Não havia dano
inventado, mas dois deles também não faziam o efeito do original:

- **Kensou 2000/2050 (Niku Man o Kuu)** — `LifeAdd +10` a cada mordida no
  source. O extrator descartava `LifeAdd` próprio, então o golpe só mostrava
  a animação.
- **Chris/Shermie 2000** — despertar com `NotHitBy` e `AttackMulSet`/
  `DefenceMulSet`. O `NotHitBy` já funcionava (`F_INVUL=$FF` durante o
  clipe); os multiplicadores de status ficam em helpers do source, que o
  port não tem.

## Implementação

### Kensou (cura real)

`parse`/`build_fight` agora emite as mordidas como ActTab `op25`
(`AO_selfheal`) e o recuo final do SDM como `op28` (`AO_selfdamage`). Os
valores do source estão numa barra de 1000; o port usa 200, então cada
`+10` vale `+2` HP.

| sid | estado | efeito | HP final |
|---|--------|--------|----------|
| 109 | 2000 | 8 mordidas de +2 | 100 → 116 |
| 48 | 2050 | 16 mordidas de +2 e −28 de recuo | 100 → 132 → 104 |

O `AA_row` só varre 16 linhas de elemento, por isso as mordidas usam tempos
exatos de estado (`$80|t`) calculados a partir dos elementos 6..20 do
`AnimTab` compilado.

### Chris/Shermie (by-design verificado)

As duas transformações continuam sem atacar. O efeito que o port consegue
representar — invulnerabilidade total durante o clipe — é verificado no
teste headless (`F_INVUL=0xFF`). Os bônus de ataque/defesa do source
dependem de `AttackMulSet`/`DefenceMulSet` e de helpers de timer; ficam
documentados como by-design, sem dano falso.

`capture_all_supers.py` passou a marcar esses casos como
`reason="by_design"` (com `by_design=True`), em vez de tratá-los como
captura rejeitada.

## Teste

```sh
python3 tools/test_nonattack_supers_headless.py
```

O teste entra nos quatro comandos, exige recuperação para o estado 0, Kyo
com 200 HP (nenhum dano), a cura esperada do Kensou e `F_INVUL=0xFF` nas
transformações.

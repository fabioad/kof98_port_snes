# Oniyaki forte: alcance das caixas (2026-12-13)

Soco forte cancelado em **Oniyaki forte** (DP + botão forte) não fechava combo,
enquanto o mesmo soco cancelado em **Oniyaki fraco** fechava. A diferença está
na primeira janela de contato:

| versão | 1ª caixa (x0,y0,x1,y1) | alcance |
| --- | --- | --- |
| fraca (anim 1100) | `12,-64,59,-33` | 59 |
| forte (anim 1110/1111/1113, quadro 2) | `12,-84,51,-45` | 51 |
| forte cruzado (anim 1112, quadro 2) | `16,-84,55,-45` | 55 |

O soco forte empurra a vítima para ~52–58 px; o fraco alcança (59) e o forte
não (51). O resto da animação (a coluna que sobe, `8,-132,47,-61`) tem o mesmo
alcance 47 nas duas versões.

## Correção

`tools/build_fight.py` passa `atk_reach_pad = {1110: 8, 1111: 8, 1112: 8,
1113: 8}` para `kyo`, `kyonests` e `kyoash`. O mecanismo já existente
("Per-action attack-box reach" em `build_char`) soma o pad à borda frontal
(`x1`) de **toda** caixa de ataque dessas animações:

- 1ª caixa: 51 → **59** (igual à versão fraca, que é a referência que fecha
  combo); no cruzado 55 → 63.
- Coluna que sobe: 47 → 55 (o forte ganha um pouco mais de alcance no
  anti-aéreo, coerente com a versão forte).

Os três Kyos compartilham a CNS/CMD; cada variante tem o seu AIR, e os três
Airs trazem os mesmos retângulos, então uma única tabela cobre todos.

O pad é aplicado no build (então vale para ARCADE e para o conjunto SNES, que
escala estas mesmas caixas em tempo real). Não mexe em hurtbox, dano nem
velocidade.

## Verificar depois do build

1. Single VS, Kyo: soco forte → DP + forte deve conectar e mostrar o combo
   (igual ao DP + fraco).
2. DP + forte no neutro ainda erra à distância de antes + ~8 px.
3. `kyonests` e `kyoash` (L/R na célula do Kyo) com o mesmo teste.

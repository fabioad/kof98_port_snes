# Jason e Lucia: quadros finos no andar (15/12/2026)

## Sintoma

Andando para frente ou para trás, um ou dois quadros do ciclo de caminhada
aparecem visivelmente mais finos na horizontal que os outros — o corpo
"pinça" no meio da passada.

## Causa

É a própria arte importada: o ciclo de caminhada gira o tronco, e nos quadros
mais girados a silhueta fica bem mais estreita. Larguras do conteúdo (px de
origem, sem padding):

**Jason** — andar para frente (`anim 20` / slot 1):

```
60  52  52  49  49  48  48  48  54  54  54
```

**Jason** — andar para trás (`anim 21` / slot 2):

```
45  45  45  45  61  48  48  48  42  42  46
```

**Lucia** — os dois sentidos (`anim 20` e `21`, mesmas peles / slots 1 e 2):

```
54  59  54  48  46  44  55  56  47  48  46  43
```

Nada no pipeline descartava pixels (`art_loss.json` sem entradas para os dois
e o "SNES scale ... 0 px lost" do build), então os quadros finos eram os
próprios cels estreitos.

## Correção

Novo passe `match_frame_widths` (`tools/build_fight.py`), pedido por
personagem em `width_match_sids`:

```python
for _wm_c in ("jason", "lucia"):
    if _wm_c in CHARS:
        CHARS[_wm_c].setdefault("width_match_sids", []).extend([1, 2])
```

O passe mede a largura da silhueta (caixa do conteúdo) de cada quadro do
clipe, tira a **mediana** e reamostra **só os quadros mais estreitos** para
essa largura, com vizinho-mais-próximo (os índices de paleta continuam
válidos, então a cor não muda). O eixo é escalado junto com o quadro, então o
pé continua no mesmo lugar; a altura não muda.

Os quadros de passada (mais largos que a mediana) não são encolhidos: o
"esticado" da passada continua.

Quadros ajustados:

| Personagem | Slot | Sprites (grupo,número) | largura |
| --- | --- | --- | --- |
| Jason | 1 (frente) | 20,3 .. 20,7 | 49/49/48/48/48 → **52** |
| Jason | 2 (trás) | 21,8 · 21,9 | 42 → **45** |
| Lucia | 1 e 2 | 21,4 · 21,5 · 21,8 · 21,10 · 21,11 | 46/44/47/46/43 → **48** |

## Observações

- Só os sprites do andar foram tocados: para os dois personagens esses
  grupos (`20`, `21`) só aparecem nos clips de caminhada (Air 20/21; o Air 190
  do Lucia, que usaria o grupo 21, não está ligado a nenhum slot).
- Caixas de colisão, dano e velocidade não mudam — só a largura desenhada.
- O passe roda depois de `sprites` ser montado e antes do empacotamento de
  CHR, então vale para as duas escalas (arcade e o set reduzido do
  OPTIONS > FIGHTER SCALE = SNES).

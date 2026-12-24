# Queda do adversário arremessado no canto — 15/12/2026

> **Substituído em 23/12/2026:** o KOF'98 não tem quique na parede. A vítima agora para
> no canto e cai reto. Ver `FISICA_ARCADE_2026-12-23.md`.

## Sintoma

Arremesso normal (Eiji × Geese, mas o caminho vale para todo o elenco): a
vítima é lançada, bate no canto direito da tela e termina deitada em
`x = STAGE_R` com metade do sprite fora da tela — "foi parar embaixo e quase
fora da tela". Acontece só do lado direito; no canto esquerdo a vítima quica
de volta para dentro do palco.

## Causa

`ThrowFlightMove` (`src/engine/fight.asm`) limita a vítima a
`STAGE_L/R ± THROWCORNER` e devolve metade da velocidade no sentido contrário:

```
    lda FP+F_VX,x
    eor #$FFFF.w     ; nega
    inc a
    lsr a            ; metade
    sta FP+F_VX,x
```

A negação só deixa a velocidade no sentido certo quando ela aponta para
dentro da parede. No canto esquerdo `vx` é negativa, a negação vira positiva
e o `LSR` está correto. No canto direito `vx` é **positiva**: a negação vira
negativa (`$FB80` para 4,5 px/tick) e o `LSR` lógico joga fora o bit de sinal,
devolvendo `$7DC0` = **+32192**. O `AddXClamped` seguinte empurra o corpo
direto para `STAGE_R` (232), onde ele cai e fica deitado no limite da tela.
Nos ticks seguintes o mesmo `LSR` recicla o valor (`$4120`, `$5F20`, …), o que
produzia o "deslize" até a borda.

## Correção

Troca do `LSR` por um deslocamento **aritmético** (`cmp #$8000` + `ROR A`,
mesmo idioma de `FscAsr` em `src/engine/fighter_scale.asm`), que repõe o bit
de sinal: o quique do canto direito passa a ser `-576` (2,25 px/tick para
dentro), como o do canto esquerdo já era.

Para o banco de batalha não crescer (ele está cheio até o último byte), o
mesmo patch enxuga o clamp:

- o `ldx fofs` depois de `AddXClamped` saiu — a rotina preserva X;
- os dois `sta FP+F_X,x` viraram um só, em `TFM_store`.

Resultado: **−1 byte** no total, sem dependência de flags de chamadores e sem
caso especial para `vx = 0`.

## Validação

- `tools/tests/test_throw_corner_bounce.py` (novo) lê o bloco emitido e
  emula a sequência: exige `cmp #$8000`/`ror a`, proíbe `lsr a` e confere que
  as duas paredes devolvem a velocidade para dentro do palco.
- Reprodução no emulador (Snes9x headless, ROM de 15/12 12:37) antes do
  patch: Eiji em x=100 arremessa Geese em x=125; no tick 85 a vítima chega em
  x=216 com `vx` corrompida e no tick 96 salta para x=232, terminando deitada
  na borda direita.
- **A ROM não foi recompilada nesta alteração** (pedido do autor: só commit).
  A conferência em jogo fica para o próximo build.

## Fora do escopo

O back throw no canto posiciona a vítima em `STAGE_R` já durante o hold
(bind `dx` sem espaço). O quique corrigido a traz de volta ao palco no
release, mas o hold em si continua encostado na borda.

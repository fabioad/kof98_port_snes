# De 58 para 59 fps, e sem perda com o save no SD2SNES (3.5.5)

## O que fazia o jogo perder quadros

1. **Espera pelo .msu no fim do quadro.** `MsuSeekPrepareFar` podia esperar a
   busca ate a linha 220 (antes, 1024 leituras, ~73 linhas sem olhar onde o
   quadro estava). Depois dela ainda vinha a copia da OAM, ~20 linhas, e o
   vblank da linha 225 era perdido. A voz (`MsuReadAlignedFar`) tinha o mesmo
   problema. O save piorava isso: o SD2SNES confere a SRAM a cada busca.
2. **Copia da OAM em todo quadro.** `WaitFightPresent` copiava `OAMBUF` (544
   bytes, MVN) para `oamMemory`, so porque o NMI da PVSnesLib envia de la.
3. **SPC travado.** Cada "ROUND n" usava `spcLoadEffect`, que so acumula na
   RAM do SPC. Com as musicas maiores (cenarios 2 e 8), uma disputa longa
   passava de $FFFF, dava a volta sobre o driver e matava o som; a partir dai
   cada voz custava ~14 quadros de espera. Ja existia na 3.5.2.

## Mudancas

- `msu_seek.asm`: `MsuWaitLine` espera olhando o scanline (`MSS_LINE` 212).
- `fight_bridge.asm`: na folga do quadro, a voz espera ate `VQ_WAIT_LINE`
  (150) e retoma a mesma busca no quadro seguinte (`MV_SEEK`).
- `fast_paths.asm`, `boot64.asm`: `FightNmi` substitui o NMI da PVSnesLib e
  envia `OAMBUF` direto; a copia saiu.
- `fast_paths.asm`: `RoundVoiceStreamFar` toca "ROUND n" por streaming.

## Resultado

24 pares CPU x CPU, Snes9x:

| | antes | depois | pior par antes | pior par depois |
|---|---|---|---|---|
| ARCADE | 58,12 | 59,05 | 54,08 | 56,63 |
| SNES | 59,36 | 59,55 | 58,69 | 59,15 |

Snes9x com o modelo de busca do SD2SNES (1 ms por busca + conferencia da SRAM;
os tempos sao estimativas):

| conferencia | ARCADE antes / depois | SNES antes / depois |
|---|---|---|
| 1 ms | 55,10 / 59,21 | 57,57 / 59,31 |
| 2 ms | 52,73 / 59,30 | 55,28 / 58,55 |

Paginas de lutador erradas: 0 nos dois modos, em todos os tempos simulados.

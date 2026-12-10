# FIGHTER SCALE = SNES proporcional (3.5.6)

Sugestao de um jogador: a altura do SNES (87,8%) fica, mas a largura deixa de
ser espremida (61%) e acompanha a altura. Os lutadores de KOF ja sao magros, e
assim mantem as proporcoes do arcade. O Kyo parado passa de 37x91 para 53x91
pixels (60x103 no ARCADE).

## O que mudou

- `tools/fighter_scale.py`: `SCALE_X` 0,61 -> 0,878. O `.msu` passa de 96 para
  104 MB (`MSU_LAYOUT` $A4EB).
- `fighter_scale.asm`: a coluna SNES de `FscVarTab` (empurrao, alcance minimo,
  raio e saida dos projeteis), o recuo de acerto/defesa (x0,875) e a distancia
  da CPU (x1,14) seguem a nova largura. Hitboxes e agarroes usam as tabelas
  geradas, entao acompanham sozinhos.
- Poses e projeteis grandes demais para a pagina de graficos (cerca de 40 poses
  dos 60 lutadores) sao desenhados ate 15% menores em vez de perder pedacos
  (`FIT`).

## Quadros por segundo

A pose maior custava mais tempo enquanto esperava o `.msu`. Duas mudancas:

- `FscPrepFar` expande a pose so uma vez, e nao a cada quadro de espera. A
  identidade do registro fica nos bytes 5 a 8 do metasprite em WRAM, que o jogo
  nao usa.
- `SprPrepOne` nao prepara a pose de um lado enquanto o outro ocupa a porta do
  `.msu` (so no modo SNES).

24 pares CPU x CPU, modo SNES (entre parenteses, o pior par):

| | 3.5.5 | 3.5.6 |
|---|---|---|
| Snes9x | 59,55 (59,15) | 59,57 (59,22) |
| SD2SNES simulado, 1 ms + 1 ms | 59,31 (57,97) | 59,58 (58,87) |
| SD2SNES simulado, 1 ms + 2 ms | 58,55 (55,68) | 59,59 (58,98) |

O ARCADE nao mudou (59,05). Paginas de lutador erradas: 0 nos dois modos.

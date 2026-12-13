# FIGHTER SCALE = SNES: Billy e Chang no tamanho dos demais (3.5.7)

Billy (0,85) e Chang (0,80) têm o sprite do modo ARCADE reduzido por orçamento
(o blob de metasprite não cabe na janela de 64 KiB sem cortar poses). No modo
**FIGHTER SCALE = SNES** essa redução extra não é necessária: o conjunto
reduzido já é gerado a 87,8% e é armazenado em registros compactos.

Agora eles são gerados para o conjunto SNES a partir dos cels **em tamanho
cheio** e reduzidos pelos mesmos 0,878 dos outros lutadores, então aparecem
com a mesma altura relativa de Kyo, Terry etc. O ARCADE não muda.

## O que mudou

`tools/build_fight.py`

- `SNES_FULL_SCALE = {"billy", "chang"}`: no `build_char`, quando o perfil
  carrega o conjunto SNES (`KOF_FIGHTER_SCALE=1`, só o PRO), esses dois
  lutadores montam um segundo dicionário de sprites **sem `char_scale`**
  (`coord_scale` apenas) e o `Reducer` (0,878) consome esse conjunto. O
  deslocamento de grade (`spr_shift`, em pixels do ARCADE) é dividido por
  `char_scale` para ficar no mesmo espaço dos cels cheios.
- `snes_box_gain(char_scale)`: as hitboxes continuam vindo das tabelas do
  ARCADE (que já trazem `char_scale`). Para o desenho maior, o motor precisa
  do fator extra `1/char_scale` depois da passada de 0,878. O id vai no byte
  que era padding em `SnesCharTab+5`:
  `1 = 1.171875` (+1/8 +1/32 +1/64, Billy), `2 = 1.25` (+1/4, Chang),
  `3 = 1.375`; `0` = sem correção (todo mundo).

`src/engine/fighter_scale.asm`

- `FscRow` guarda o id por lado em `HO_GID` (`$7E7F0B`), e `SettingsBootFar`
  zera os dois no boot.
- `FscBoxFar` aplica `FscGrow` nas quatro coordenadas quando o id do lado é
  diferente de zero. `FscGrow` usa deslocamento aritmético (soma de frações
  binárias), preservando o sinal, com erro < 1 px. Só roda com
  `FSC_ON` e apenas para os dois lutadores.

`src/engine/hit_box_far.asm`

- `SetBoxSide` grava em `HO_SIDE` (`$7E7F08`) o lutador dono das caixas sendo
  decodificadas. Chamado em `MakeBox` (a partir de `fofs`) e antes das duas
  chamadas de `BoxUnion` em `HitBoxTest` (a partir de `aofs`/`vofs`). `Y` é
  preservado em `FscBoxFar`, porque `MakeBox` caminha pelas caixas com ele.

## O que verificar no próximo build

1. `make -f Makefile.pvsnes` (perfil PRO) sem erro em
   `FIGHTER SCALE: no ROM window for ...` — os blobs de Billy/Chang crescem
   (~+38% e ~+56% de área).
2. `python3 tools/test_fighter_scale_headless.py` — os pares `terry/chang` e
   `mai/billy` checam a altura: se Chang passar de 120 px, ajustar o limite
   do teste (é um sanity check, não uma especificação).
3. Olho: Billy vs Kyo parados lado a lado no modo SNES devem ter a mesma
   altura de sprite; um golpe no ombro dele deve conectar (hurtbox cresceu
   junto).
4. ARCADE: Billy e Chang devem continuar exatamente como antes (o corte é
   só no conjunto SNES).

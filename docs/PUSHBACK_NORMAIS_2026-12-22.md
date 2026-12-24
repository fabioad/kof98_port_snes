# Afastamento (pushback) dos normais no chão — port × arcade (22/12/2026)

> **24/12/2026:** o recuo no canto deixou de ser instantâneo
> (`CornerRecoilFar` / `GuardCornerRecoilFar` não existem mais). Ver
> `CANTO_RECUO_2026-12-24.md`.
>
> **Voadoras (24/12/2026):** no arcade um normal aéreo empurra quem está no
> chão **28 px**, fraco ou forte, no acerto e na defesa (MAME: Ryo, Kyo, Terry
> e Iori, contatos de 10 a 51 px de altura). O port não freava esse empurrão:
> 62 px no fraco e 172 px, até a borda, no forte. Agora `SlideBrakeFar` freia
> também os estados 23 a 26, e `limit_normal_pushback` usa o orçamento de
> 28 px para eles: 29 a 30 px nos 64 lutadores medidos. Teste:
> `tools/test_air_normal_push_headless.py`.

Pergunta: o empurrão dos golpes normais no chão do port está igual ao do
KOF '98 arcade (`kof98.zip`)?

Resposta curta: **no acerto, sim; na defesa e no canto, não.** Foram
corrigidos o empurrão na defesa (curto em todo o elenco), o CD defendido
(longo demais ou curto demais conforme o lutador) e o recuo do atacante no
canto (defesa, canto esquerdo e layout SNES). Commit sem build: os números
"depois" abaixo são calculados a partir do motor e precisam ser conferidos
com os probes depois do próximo build.

Ghidra não foi necessário: a regra do arcade sai direto da posição X dos
lutadores na RAM (`+0x18`), por frame, no MAME.

## Como foi medido

### Arcade (MAME)

- `tools/neogeo/pushback_arcade.py` lê os logs por frame que o
  `umfe_probe.lua` já tinha gravado (`work/neogeo/umfe/<char>.log`, 38
  lutadores, normais de perto/longe/agachado e CD, acerto, defesa agachada e
  defesa em pé, várias distâncias). Para cada contato mede a distância que a
  vítima anda do contato até poder agir (`push`) e quanto o atacante anda no
  mesmo intervalo (`self`).
- Canto: `umfe_probe.lua` ganhou `UMFE_X1` (X inicial do P1, padrão 0x140).
  Com `UMFE_X1=690` a vítima fica presa na borda direita (~736) e o recuo vai
  para o atacante.

Regra do arcade (sem exceção por personagem, golpes de um contato):

| Golpe | Acerto | Defesa (agachada e em pé) | Canto, acerto e defesa (recuo do atacante) |
|---|---|---|---|
| Fraco (A/B, perto/longe/agachado) | 28–29 px | 29 px | 28–29 px |
| Forte (C/D, perto/longe, cr.C) | 62–63 px | 63 px | 63 px |
| CD | derruba | 85 px | 72 px (85 menos o avanço do próprio CD) |

O empurrão freia (11, 10, 7, 7, 5, 4, 4, 3, 2, … px por tick, ~17 ticks no
forte) e começa depois do hitstop, tanto no acerto quanto na defesa.

### Port (headless)

- `tools/probe_pushback_headless.py`: mesmos golpes, mesmas distâncias, a
  partir de X=34 (o cenário vai de 24 a 232 e o CD batia na parede com a
  posição central). Espera os dois lutadores parados antes de cada medição.
  Na defesa, segura trás durante o blockstun (ver "Pendências").
- `tools/probe_corner_push_headless.py [--snes]`: recuo no canto, direito e
  esquerdo, acerto e defesa, layouts ARCADE e SNES.

ROM medida: `kof98-snes.sfc` de 19/12 10:14 (v3.6.3, igual ao HEAD de
código).

## O que o port fazia

### Meio da tela (38 lutadores, golpes de um contato)

| | Arcade | Port | Diferença |
|---|---|---|---|
| Fraco, acerto | 28 | 29,0 | +1 |
| Forte, acerto | 63 | 62,0 | −1 |
| Fraco, defesa | 29 | **25,8** | −3,2 (todo o elenco) |
| Forte, defesa | 63 | **59,2** | −3,8 (todo o elenco) |
| CD, defesa | 85 | **144+** (bate na parede) na maioria; 12–61 em Kensou, Shermie, King, Vice, Lucky, Mai, Mature, Leona | |

Normais ainda mais curtos na defesa, porque a velocidade de defesa do CNS
era menor que o teto e o `min()` a mantinha: Chizuru cl.B 16 / cl.D e far D
32, Chris e Kensou far C 32 e cr.D 16, Shermie cl.B/far B/cr.D 16, Lucky
cr.A/cr.B 16, Mature far C 37, Leona cr.C 30 / cr.D 48, Mai cr.C 48, Choi
far C 56, Vice far D 40.

Causa do −3,2/−3,8: na defesa a vítima desliza em velocidade constante
(`StGHit`). O gerador dividia a distância pela janela (`min(blockstun,
slidetime)` = 9 / 17), mas o `StGHit` decrementa `F_SLIDE` e zera `F_VX`
antes do `Physics`, então a velocidade só é aplicada em 8 / 16 ticks:
824 × 8 / 256 = 25,75 px e 948 × 16 / 256 = 59,25 px, exatamente o medido.

O CD usava a velocidade crua do CNS (Kyo: 10,5 px/tick por 20 ticks) e uma
janela de 4–21 ticks conforme o lutador; nunca passou pelo limitador dos
normais.

### Canto (Kyo)

| | Arcade | Port ARCADE (antes) | Port SNES (antes; alvo 27/32) |
|---|---|---|---|
| Fraco, acerto, canto direito | 28 | 28 | 28 (alvo 24) |
| Forte, acerto, canto direito | 63 | 63 | **28** (alvo 53) |
| Fraco, acerto, canto esquerdo | 28 | **63** | **63** (alvo 24) |
| Fraco, defesa | 28 | **19,3** | **16,3** (alvo 24) |
| Forte, defesa | 63 | **22,2** | **18,8** (alvo 53) |
| CD, defesa | 72 | **43** | **35** (alvo 61) |

- Defesa: `HO_guard` ainda usava o "×6 da velocidade" antigo.
- Canto esquerdo: `CornerRecoilFar` tirava o módulo com `and #$7FFF`; um
  empurrão para a esquerda (negativo) virava um número enorme e todo golpe
  contava como forte (63 px).
- Layout SNES: a velocidade já vem escalada por 27/32 (`FscVelXFar`); o
  forte (3050 → 2573) ficava abaixo do limiar fixo de 3000 e contava como
  fraco (28 px), e o recuo não era escalado.

## O que mudou

### Gerador (`tools/build_fight.py`)

- `guard_slide_velocity(target, window)` = `target × 256 // (window − 1)`.
- Normais (`limit_normal_pushback`): a velocidade de defesa no chão passa a
  ser **definida** (não mais limitada) para 29 / 63 px: 928 ($03A0) no fraco
  e 1008 ($03F0) no forte. Isso também corrige os normais com velocidade de
  CNS baixa. O Dr. Doom (`NORMAL_COMBO_EASE`) continua com o teto dele.
- CD (`NORMAL_CD_GUARD_PUSH = 85`): velocidade de defesa para 85 px. Nos CDs
  que derrubam (todos menos o da Chizuru, que no port não derruba), a janela
  de deslize vira o blockstun (21): no acerto o caminho de queda (`HO_kdown`)
  não lê `SlideTab`. Kyo: 1088 × 20 / 256 = 85 px.

### Motor

- `fight.asm`, `HO_guard`: o teste de canto na defesa foi para depois de
  `F_SLIDE`/`F_HTIMER` (rótulo `HO_gcp`) e chama `GuardCornerRecoilFar`.
- `super_lock.asm`, `GuardCornerRecoilFar` (novo): para normais no chão
  (estados 5–8 e 19–22) e o CD (67), recuo = |F_VX| × (F_SLIDE − 1), a
  distância exata que a vítima deixou de andar: 29 / 63 / 85 px (o layout
  SNES já vem em 27/32 no `F_VX`). Especiais, supers e o resto mantêm os 6
  ticks antigos.
- `super_lock.asm`, `CornerRecoilFar`: módulo em complemento de dois; limiar
  (3000) e recuo (28 / 63) passam por `FscVelXFar`. No layout ARCADE e no
  canto direito nada muda.

### Esperado depois do build

| | Arcade | Port ARCADE | Port SNES |
|---|---|---|---|
| Fraco, defesa | 29 | 29,0 | 24,5 |
| Forte, defesa | 63 | 63,0 | 53,2 |
| CD, defesa | 85 | 85,0 | 71,7 |
| Canto, fraco (acerto/defesa, dois lados) | 28 | 28 / 29 | 23,6 / 24,5 |
| Canto, forte (acerto/defesa, dois lados) | 63 | 63 / 63 | 53,2 / 53,2 |
| Canto, CD defesa | 72 | 85 − avanço do CD | 72 − avanço |

O acerto no meio da tela não muda (29 / 62).

Para conferir:

    ./work/pushback/run.sh   # ou: python3 tools/probe_pushback_headless.py --char kyo ...
    python3 tools/probe_corner_push_headless.py
    python3 tools/probe_corner_push_headless.py --snes

## Pendências (medidas, não corrigidas)

1. **Normais de perto de 2 acertos** (Andy, Brian, Chang, Clark, Heidern,
   Kim, Leona, Mary, Rugal, Saisyu, Terry cl.C; Chin, Heavy D, King, Mary,
   Robert, Yamazaki cl.D): no acerto o port empurra 103 px contra 62–90 no
   arcade. O contato intermediário empurra ~41 px antes do segundo (o
   `close_normals.asm` diz zerar esse empurrão), e o segundo chega 2 ticks
   mais tarde que no arcade (hitstop 8 em vez de 11, timing antigo desses
   golpes). Na defesa o resultado varia de 0 a 78 px (Kim cl.C: 0,2; o
   segundo contato não conecta). No arcade o primeiro empurrão é cortado
   pelo segundo contato (Kim 0 px, Terry 11 px) e o total é 62–103 px.
   Precisa de iteração com build.
2. **Defesa durante o blockstun**: no arcade o segundo golpe de uma sequência
   é defendido mesmo com o direcional solto (a vida fica em 103 com o P2
   segurando ↑). No port o `GuardCheckFar` exige trás também em `S_GHIT`;
   soltando, o segundo acerto pega. Não é empurrão, mas muda a pressão.
3. **Deslocamento do próprio atacante** (animação, não empurrão), diferença
   de 8 px ou mais no acerto (`self`, arcade / port): Ralf far C 0 / −32,
   cl.C +16 / −32, cl.D e far D +24 / −8; Mary cl.B e far B 0 / −15, cl.C e
   far C 0 / −26, cl.D 0 / +18, cr.C +32 / +15; Vice cl.B e far B 0 / −24;
   Leona cl.D +6 / +45, far D +8 / +45, far C +16 / 0; Choi far C +39 / 0,
   cr.C +20 / +8; Joe cr.C +24 / +8; Mai cl.C +20 / 0, far C +10 / 0; Chin
   cl.D +24 / 0; Chizuru far D +14 / 0; Terry cl.D e far D 0 / +16; Athena
   cl.D 0 / +10, far D +20 / +10; Benimaru cl.D 0 / +10, far D +6 / +14;
   Kyo far D 0 / +8; Takuma cl.D e far D 0 / +8; Rugal cl.C e far C 0 / +8;
   Mature cl.D +8 / 0; Yamazaki far C +8 / 0. Vêm de velset/posadd do CNS
   importados (ou ausentes) e mudam a separação final do golpe.
4. **Perfil do deslize na defesa**: o port desliza em velocidade constante
   (8 / 16 / 20 ticks); o arcade freia como no acerto. A distância total
   agora bate; o formato não.
5. **CD da Chizuru** não derruba no port (no arcade todo CD derruba). A
   janela dele continua a do CNS (4 ticks); 85 px em 3 ticks seria um
   teletransporte, então para CD que não derruba a velocidade só é limitada
   (fica a do CNS, ~6 px na defesa).
6. **Quedas** (cr.D e CD no acerto): os logs do arcade terminam com a vítima
   ainda no ar, então a distância da queda não foi comparada.

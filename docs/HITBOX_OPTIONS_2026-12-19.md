# HITBOX em OPTIONS e contadores de stun na luta (2026-12-19)

## Opção HITBOX

- Fica em **OPTIONS**, logo abaixo de **FIGHTER SCALE**, com os valores
  **ON / OFF**.
- O padrão é **OFF**.
- Funciona com ou sem o arquivo `.msu` (não depende do `msuok`).
- É salva na bateria junto com LEVEL, LANGUAGE e FIGHTER SCALE. O registro
  de save subiu para a versão 2 (`"K98S"`, versão 2) e ganhou os bytes
  `+10` (0/1) e `+11` (`+10 ^ $5A`), além de entrar no checksum. Saves da
  versão 1 são descartados e voltam ao padrão (HITBOX OFF) até serem
  regravados.
- As linhas SOUND TEST e EXIT desceram uma posição (índices 4 e 5).
- A seleção normal dos lutadores também foi corrigida: `MkDoomPickFar`
  devolvia o valor mascarado do direcional em vez de VEGA quando L+R não
  estava pressionado na célula do Vega; agora só L+R escolhe Dr. Doom e
  qualquer outra combinação mantém Vega.

## Overlay de hitboxes

Desenhado na BG3 (camada acima dos sprites), usando os 18 tiles livres
366..383 que o `tools/build_fight.py` gera no `hud.chr`:

| Cor | Tilemap | Caixa |
|---|---|---|
| Azul | paleta 3 (`$2C00`) | hurtboxes (`F_HURTBOX`, puladas quando `F_INVUL != 0`) |
| Vermelho | paleta 6 (`$3800`) | attack boxes (`F_ATKBOX`) e projéteis com hitbox (`SPK_ATTR` bit 7) |
| Verde | paleta 4 (`$3000`) | push box (largura `FSC_BODYSEP/2`, do topo da união de hurt até os pés) |
| Branco | paleta 3, cor 3 | cruz `+` no eixo/ chão do lutador |

O estilo segue o `default.ini` do odabugs/kof-combo-hitboxes: borda sólida
de 1 px e preenchimento pontilhado (25%), com snap de 4 px em X e 8 px em Y.
As caixas usam os mesmos registros compactos/largos do motor (`BoxDecodeFar`
em `hit_box_far.asm`) e passam pelo `FscBoxFar` quando FIGHTER SCALE está em
SNES (`FSC_ON`), inclusive o ajuste de 8 px do chão.

Projéteis usam o slot de `SPARKS` como centro e `ProjRadiusFar` (o mesmo raio
do combate, menos a margem de 12 px, com mínimo de 6 px; altura 24 px).

O overlay aparece em qualquer luta (`gamestate` 1 ou 2) de todos os modos,
exceto enquanto o menu de pausa ou a lista de comandos está aberto
(`PZ_ON`/`CL_OPEN`); nesses casos as caixas são removidas e reconstruídas ao
voltar.

## Contadores de stun

Durante a luta, acima da vítima, aparece:

- **HITSTUN nn** em amarelo (paleta 5) durante `S_HIT`;
- **BLOCKSTUN nn** em branco (paleta 3) durante `S_GHIT` ou `S_AGUARD`.

`nn` é o valor original travado no início do stun (11 para fraco, 19 para
forte, 9/17 de defesa, etc.), não o contador que diminui. O texto acompanha a
posição da vítima (centralizado no X, logo acima do topo da hurtbox) e
permanece por 90 frames depois que o stun acaba, para dar tempo de ler.

## Implementação

- `src/engine/hitbox_overlay.asm` (banco 31, seção FREE):
  - `HbBuildFar`: roda uma vez por tick de lógica, depois de `FightTick` /
    `KoTick`. Mantém uma chave compacta de posição/quadro das caixas, estado
    de stun e projéteis; quando nada muda, só atualiza o temporizador de stun
    e sai. Quando muda, usa um pipeline de duas fases (para espalhar o custo
    por dois quadros): a fase A faz o snapshot das linhas ativas, restaura as
    células antigas da HUDMAP e registra a geometria nova em `HB_LOG`; a fase
    B aplica as faixas de HUD e desenha o log congelado em `HB_COMP` (ordem
    push → hurt → attack → projétil → texto/cruz).
  - O log tem registros de 12 bytes; a cruz do eixo é anexada ao último
    retângulo do lutador (bits 4..15 do word de flags) e os contadores de
    stun usam um único registro de texto (L..R, linha, valor e tipo), em vez
    de um registro por glifo.
  - O renderizador usa tabelas de escritores especializados por largura ×
    altura (`HB_TBL_HBFAST` para 8×10 e `HbFastTbl2` para 6×4 altos) e um
    caminho genérico para tamanhos raros; os tiles de canto/borda foram
    corrigidos para fechar o retângulo também nas caixas altas.
  - Orçamento adaptativo: lê o contador V (`$213D`) antes de cada fase e
    adia a fase para o quadro seguinte quando restam menos de 80 linhas
    (fase A) ou 65 linhas (fase B) para o próximo vblank. Em quadros pesados
    o overlay cede o tempo à lógica do jogo, mantendo os 60 fps; em quadros
    normais o rebuild completo roda em ~2 quadros lógicos.
  - `HbNoteFar` (início de `FlushHudRange`): marca as linhas ativas cobertas
    por uma DMA de HUD para recomposição; uma DMA completa de 2 KiB força um
    rebuild completo.
  - `HbPresentFar` (após `FP_present_vis_done`): envia por DMA (canal 6) as
    linhas sujas/notadas em `HB_COMP` para `BG3MAP`, checando orçamento de
    vblank por linha (`VblankRoomFar`); linhas que não couberem ficam para o
    próximo quadro.
- `src/engine/fight.asm`: `ML_hb_after_tick` chama `HbBuildFar` depois de
  `FightTick`/`KoTick` (para o orçamento de scanlines enxergar o trabalho já
  gasto pela lógica); hooks em `FlushHudRange` (`HbNoteFar`),
  `FP_present_vis_done` (`HbPresentFar`), `ProjRadiusFar`, e chamada de
  `HbInitFar` no boot.
- `src/engine/frame_present.asm`: `VblankRoomFar` em `FramePresentBudget`.
- `src/engine/hit_box_far.asm`: `BoxDecodeFar` (decodifica com `BoxDecode`).
- `src/engine/menus.asm`: strings `OptHitbox`, `OptOn`, `OptOff`,
  `OptHitboxPtrTab`.
- `src/engine/options.asm`: linha HITBOX, `OAD_hitbox` independente de MSU,
  linhas SOUND TEST/EXIT em 4/5.
- `src/engine/fighter_scale.asm`: save versão 2 com HITBOX e checksum.
- `src/snes/fight_bridge.asm`: `HitboxComposed` (`$7E:C800`, 2 KiB),
  `HitboxState` (`$7E:D300`, 256 B), `HitboxLog` (`$7E:D400`, 7 KiB: log,
  linhas antigas, linha de HUD, tabelas de attrs, cache local).
- `tools/build_fight.py`: `_hitbox_tiles()` gera os tiles 366..383 e emite
  `HB_TILE0 = 366` no `hud.inc`.
- `Makefile.pvsnes`: dependência de `hitbox_overlay.asm` nos objetos do
  `fight_bridge`.

### Desempenho

No harness headless de 10 s de luta CPU vs CPU (Kyo vs Iori, 600
quadros) o HITBOX ON mede **595/600 presents**, contra **597/600** com
HITBOX OFF no mesmo harness — ou seja, o modo HITBOX mantém os 60 fps na
prática (a pequena diferença é de quadros pesados ocasionais; o orçamento
adaptativo adia a fase do overlay em vez de derrubar o quadro do jogo). Antes
das otimizações eram ~410–423/600. O gravador do vídeo continua capturando
apenas quadros efetivamente apresentados (`framecnt` mudou) por segurança,
mas em execução normal o jogo agora apresenta todos os quadros.

## Testes

- `python3 tools/test_options_headless.py` — 6 linhas desenhadas, HITBOX
  default OFF/ON/OFF, navegação pelos dois pads, SOUND TEST/EXIT deslocados,
  seis modos abrindo seleção.
- `python3 tools/test_throw_tech_headless.py` — 13/13 casos de agarrão.
- `tools/capture_hitbox_showcase.py` — seleção de todos os 64 ids (0..63)
  no roster SNESFEST, incluindo as formas escondidas (Omega Rugal, Kyo
  Nests/Ash, Mr. Karate, Dr. Doom, CJ, Li-Fen, Sakura Clássica, Orochi
  Chris/Shermie/Yashiro), 32 pares sem repetição, um round por cena,
  HITBOX ON.
- O roster tem 65 formas selecionáveis; o 65º id (64, Orochi escondido com
  L+R no Chris) não entra no vídeo porque 32 pares usam exatamente 64
  lutadores (os ids 0..63 do `CharSelTab`).

## Vídeo

`python3 tools/capture_hitbox_showcase.py --output work/videos/hitbox_showcase_2026-12-19.mp4`

Saída: `work/videos/hitbox_showcase_2026-12-19.mp4` (22,5 min, 334 MB, 81.260 quadros, 32 cenas com K.O., razão de tempo 1,021) e `.json` ao lado, com
cabeçalho em duas linhas por cena (`NN/32  P1 vs P2` e
`HITBOX ON • 1 ROUND • CPU vs CPU`), imagem de jogo 512×448 (2× nearest)
com faixa de cabeçalho, total 512×504, e áudio reacelerado pelo fator de
slowdown do emulador.

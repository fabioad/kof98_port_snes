# Hitstun, blockstun e hitboxes no padrão KOF '98 UMFE (2026-12-18)

## Fontes

- **Dream Cancel Wiki, página de sistema do 98UMFE.** O site bloqueia
  acesso automatizado (Cloudflare), então os valores vieram dos trechos
  indexados pelos buscadores. Eles foram conferidos no arcade (abaixo).
- **kof-combo-hitboxes** (odabugs). O overlay lê a memória do jogo em tempo
  real e não traz tabelas prontas. O layout de RAM que ele usa para o 98UM
  (motor NeoGeo) vale para o KOF '98 arcade, então as caixas e os tempos
  foram medidos direto no MAME com esse layout.

## Medição no arcade (MAME)

`tools/neogeo/umfe_probe.lua` (sonda) e `tools/neogeo/umfe_measure.py`
(driver e resumo) rodam o KOF '98 a partir dos savestates
`work/neogeo/states3/kof98/2p_<char>.sta` e registram, por frame:

- as quatro caixas de cada lutador (`+0x90/95/9A/9F`, bit ativo em `+0x7C`)
  e a pushbox (`+0xA4`);
- o contador de hitstop da vítima (`+0x148`), a vida e a altura.

Cada normal (perto, longe, agachado e CD) é testado acertando, defendido
agachado e defendido em pé, em várias distâncias. Depois do contato, a
vítima segura ↑: o primeiro frame no ar, menos a latência do pulo, é o
primeiro frame em que ela pode agir. O mesmo vale para o atacante.

    UMFE_TMP=/tmp/x UMFE_JOBS=8 python3 tools/neogeo/umfe_measure.py run [chars]
    python3 tools/neogeo/umfe_measure.py summary

Foram medidos os 38 lutadores selecionáveis do arcade (≈10 min com 8
processos). O resultado fica em `work/neogeo/umfe/arcade_frames.json`.

Savestates novos (`tools/neogeo/mk2p.sh`): Andy, Athena, Brian, Heidern e
Vice. Os de Rugal e Shingo em `states3` estavam errados (os dois eram Rugal
contra a CPU) e foram refeitos pela seleção de personagem (Rugal no cid 144,
Shingo no 148). O Omega Rugal não é selecionável no arcade e fica sem
medição.

### Regra de sistema confirmada

| Golpe | Hitstop | Hitstun | Blockstun |
|---|---|---|---|
| Fraco (A/B em pé, perto, agachado) | 11 | 11 | 9 |
| Forte (C/D em pé, perto, agachado) | 11 | 19 | 17 |
| Pulo fraco | 11 | 11 | 9 (regra) |
| Pulo forte, entrando fundo | 11 | 19 | 17 (regra) |
| CD | 11 | derruba | 21 |
| Normal de comando (UMFE) | 11 | 19 | 17 |

- 178 de 182 contatos fracos deram 11/9 e 157 de ~190 fortes deram 19/17.
  As exceções são golpes que derrubam ou têm vários acertos (o contador
  mede outra coisa nesses casos).
- O blockstun é sempre o hitstun − 2.
- Pulo forte que acerta alto, no começo do pulo, deu 11 em vez de 19. O port
  usa 19 para todos os pulos fortes (o caso comum, entrando fundo).

## O que o port fazia

- Hitstun **15** (fraco) e **23** (forte), **iguais na defesa**. Os valores
  vinham de uma medição antiga que contava os ~4 frames de latência do pulo
  como hitstun. O hitstop (11) já estava certo.
- Não havia blockstun separado: `HitTimeTab` tinha um só valor por golpe.

Resultado: todo normal deixava a vítima presa 4 frames a mais no acerto e
6 a mais na defesa. Isso dava vantagem demais, combos e pressão mais fáceis
do que no arcade.

## O que mudou

### Motor (`src/engine/fight.asm`)

- `HitTimeTab` agora guarda `hitstun | blockstun << 8`.
- O caminho de acerto usa o byte baixo.
- `HO_guard` usa o byte alto. Se ele for 0, usa o hitstun (os golpes sem
  blockstun próprio continuam como antes).
- Na defesa, o deslize de empurrão nunca dura mais que o blockstun.
- Os normais de perto leem o mesmo campo (`CNFields` em `close_normals.asm`).
  O empacotamento vale para eles também.

### Gerador (`tools/build_fight.py`, `tools/close_normals.py`)

- `limit_normal_pushback`: normais em 11/9 (fraco) e 19/17 (forte); CD com
  blockstun 21 (`UMFE_HITSTUN`, `UMFE_GUARDSTUN`, `UMFE_CD_GUARDSTUN`).
- Normais de comando: 19/17 (`UMFE_COMMAND_STUN`). Antes era `max(…, 23)`.
- `pack_hittime()` monta a palavra. O hitstun é limitado a 255: só o
  agarrão do Chang tinha 900, e o fim do agarrão já solta a vítima.
- Impulso do empurrão de 1472/3008 para **1593/3050**. A janela de deslize
  é `min(hittime, slidetime)`; com hitstun menor, o impulso antigo dava
  26,8 px. O novo mantém os 29/62 px medidos no arcade.
- Especiais e supers: tempo de defesa do arcade (seção própria abaixo). O
  hitstun deles continua o do CNS.
- Dr. Doom mantém o `NORMAL_COMBO_EASE` (30/40) sem blockstun próprio.

### Normais de longe trocados pelos de perto

Comparando caixas **e** timing do arcade com o AIR, cinco lutadores usavam
como normal de longe o estado de perto do MUGEN. Correção em
`UMFE_FAR_NORMALS`, aplicada depois do perfil de calibração (que corrige
por estado e continua válido):

| Lutador | Antes (longe) | Agora | Evidência |
|---|---|---|---|
| Mai | 200/210/220/230 | 205/215/225/235 | `Mai.cmd`: 200… exigem `P2BodyDist X <= 15` |
| Yuri | 200/202/204/206 | 201/203/205/207 | o CNS faz `ChangeState` por distância, que o port não executa |
| Ralf | 202/204/206 | 203/205/207 | idem Yuri |
| Mature | C 210, D 230 | 211, 231 | `Mature.cmd`: 210/230 só em `p2bodydist [-20,20]` |
| Kensou | B 230 | 220 | `kensou.cmd`: 230 só com `P2bodydist X <= 15` |

Na tabela de perto (`close_normals.SOURCE`):

- **King**: C e B estavam trocados (o cl.C tinha os dados do cl.B).
- **Mai**: passou a usar 200/210/220/230.

A Choi também diverge: o C de longe do arcade bate com a animação 210, mas
o estado 210 do CNS usa a animação 220 e dispara o HitDef no elemento 7
dela. Ficou como está, só com a caixa corrigida (abaixo).

### Hitboxes de ataque

`tools/neogeo/umfe_boxes.py` compara a união das caixas de ataque do
arcade com a do AIR em cada normal de longe, agachado e CD. Quando alguma
borda difere mais de 8 px, grava a caixa do arcade em
`tools/umfe_attack_boxes.json`. O build substitui as `Clsn1` dos elementos
ativos dessas animações pela caixa do arcade (último passe de caixas, depois
dos patches existentes). O passe seguinte (timing e hurtboxes) tem
prioridade sobre este; o JSON fica como reserva.

- 76 animações de 13 lutadores: Billy, Chang, Chin, Chizuru, Choi, King,
  Leona, Lucky, Mai, Mary, Ralf, Shingo e Yuri.
- Kyo, Iori, Benimaru, Clark, Daimon, Heavy D, Joe, Kim, Robert e outros já
  batiam (diferença ≤ 8 px) e não mudaram. O Kensou passou a bater depois
  da troca do B de longe.
- Os normais de perto do port tocam a animação e as caixas do normal de
  longe (`close_normals.asm`). Por isso o alcance deles é o da animação de
  longe, e eles não têm caixa própria.

`tools/neogeo/umfe_compare.py [chars]` lista, por normal, o timing
(startup/ativo/total) e as caixas do arcade lado a lado com o AIR original.

### Timing e hurtboxes dos normais

`tools/neogeo/umfe_anims.py` gera `tools/umfe_normal_anims.json` a partir dos
logs por tick. Para cada normal de longe, agachado e CD, ele registra do
aperto até o primeiro tick em que o P1 volta a agir, com uma caixa por
tick. O comprimento dos elementos do AIR é redistribuído (programação
dinâmica) para que:

- elementos com `Clsn1` caiam nos ticks com caixa de ataque no arcade, e os
  sem caixa caiam fora deles. Assim startup, ativo e recuperação ficam
  iguais aos do arcade;
- cada elemento cubra ticks com as mesmas caixas, sempre que possível.

Cada elemento recebe então as hurtboxes do arcade do seu trecho e, se já
tinha `Clsn1`, a caixa de ataque. A ordem e a quantidade de elementos não
mudam, porque as janelas de HitDef, os cancelamentos (`CancelTab`) e a
maioria das tabelas do port são indexados por elemento. Quando o clip
termina no elemento ativo, um elemento de recuperação (cópia do primeiro)
é acrescentado no fim.

- 333 animações de 38 lutadores; 120 tiveram o timing alterado. Todas ficam
  exatamente no startup/ativo/recuperação do arcade (só são gravadas assim).
- Elemento de recuperação acrescentado: Rugal cr.B, Vice cr.B/cr.C/cr.D.
- Ficaram com o timing do autor (a estrutura do AIR não comporta a do
  arcade): Chin cr.C, Chris cr.C, Mary cr.C, Vice far B e far D.
- Ficaram de fora por compartilhar a animação com outro estado: CD do Chin
  (com o sid 88), CD do Rugal e do Shingo (com o sid 75) e a 230 da Mary
  (dois normais).
- O build confere se os sprites do clip final continuam os mesmos e avisa
  ("UMFE timing for anim N skipped") se não. No build atual nenhum clip foi
  pulado.
- Os normais de perto têm corpo próprio (seção seguinte).

### Normais de perto: timing e caixas próprios

No port o normal de perto toca os mesmos sprites do de longe (orçamento de
ROM), mas agora com o timing e as caixas do arcade. `umfe_anims.py` também
grava `tools/umfe_close_anims.json`: para cada normal de perto medido, um
corpo de animação `{nome}AnimCN{sid}` com os mesmos elementos e sprites do
clip final de longe, redistribuídos sobre o log do normal de perto.

- Elementos de transição recebem 1 tick emprestado do elemento anterior.
- Quando o clip de longe tem mais elementos de startup/ativo do que o
  arcade tem ticks, cada elemento fica com 1 tick e a recuperação paga o
  excesso: o total continua o do arcade (marcado `approx`).
- 141 corpos, 20 aproximados. Os 11 normais de perto de dois acertos no
  arcade ficam de fora e mantêm o timing antigo.
- A palavra 15 do perfil de perto (`close_normals.py`) guarda o rótulo do
  corpo (0 = usa o clip de longe). Os perfis passam a existir sempre que há
  um corpo de perto, mesmo sem HitDef de perto próprio; nesse caso usam a
  linha do longe, sem o fator de dano.
- Motor: `CloseNormalAnimFar` (`close_normals.asm`), chamado em `ES_vdone`
  depois da leitura da `AnimTab`, troca o ponteiro quando `CN_PROFILE` está
  ativo e o estado é 5–8. As janelas de HitDef continuam indexadas por
  elemento, por isso os corpos preservam os índices.
- O build pula o corpo se o clip mudou ("UMFE close anim N skipped"): Yuri
  (4), Mai (4) e Kensou (1), cujos estados de longe foram trocados em
  `UMFE_FAR_NORMALS`. O C de perto da Mature (aproximado) ficou de fora por
  espaço: as tabelas dela enchem até o byte o fim do banco 59
  (`UMFE_CLOSE_SKIP`).

Kyo × Kyo, contato contado do aperto (`probe_hitstun_headless.py --close`):
cl.A 5, far A 5, **cl.C 7, far C 14**.

### Hurtboxes fora dos ataques

`tools/neogeo/umfe_poses.py` (sonda em modo `pose`/`victim`) grava
`tools/umfe_pose_hurt.json`: 731 clipes de 38 lutadores (parado, andando,
agachado, pulando, correndo, defendendo, levando golpe, caindo, etc.).

- Entram as caixas de id 1–11: as de defesa (10/11) são o corpo enquanto o
  lutador defende.
- Cada elemento do AIR recebe o conjunto de hurtboxes mais frequente no seu
  trecho de tempo; clipes em loop usam um período detectado.
- Só é aplicado quando os sprites batem e o clip não tem caixa de ataque.
  Yuri 41–43 ficaram de fora (clip diferente).
- Os ids de caixa são de 1 byte: quando um lutador passa de 255 conjuntos,
  os raros são dobrados no mais parecido (Kyo 1, Billy 53, CJ 129).

### Especiais e supers: tempo de defesa

`tools/neogeo/umfe_specials.py` lê os movimentos de comando do CMD do MUGEN
de cada lutador (o mesmo arquivo que o port usa), executa cada especial e
super de chão a 60 px da vítima no arcade (entrada sequencial na sonda,
ex.: `2,3,6A`, `4*40,6C` para carga), acertando, defendido agachado e
defendido em pé. Cada golpe roda num MAME separado, a partir do savestate
limpo.

- A sonda grava o número da ação do P1 (`+0x72`). Os normais (0x50–0x74 e
  os normais de comando, medidos na mesma rodada) são descartados: quando o
  comando do CMD não é o do arcade, o jogo solta um normal no lugar.
- O resultado é o tempo que a vítima fica presa depois do último contato
  defendido (hitstop + blockstun). Agachado e em pé precisam concordar
  dentro de 1 tick.
- 141 sids medidos (139 golpes). **124 dão 28**: 11 de hitstop + 17 de
  blockstun, a classe forte, projéteis incluídos. As exceções ficam com o
  valor medido: 24 no 421B do Kyo e nos 214B/D de Joe e Kim; 17–19 no
  214A do Brian, 623C da Athena e 63214B/D da Vice; 27–49 no 214C da
  Mature, 236C do Heavy D, 63214A do Takuma, 623B do Rugal e 623A da Mai.
- Os especiais que não saíram no arcade (comando do CMD diferente) e o
  elenco convidado recebem a regra: 28. São 672 sids marcados `"rule": true`
  em `tools/umfe_special_guard.json`.
- No port, `build_fight.apply_special_guard` grava o blockstun como
  `total − PauseTab[sid]`, porque o motor congela os dois lutadores durante
  a pausa e só depois conta o blockstun (mínimo 1: alguns supers têm pausa
  32 no port). Os normais de comando são gravados depois e continuam em
  19/17.
- Projéteis: o motor deixava a vítima presa 10 ticks, sem pausa. Agora usa
  `PROJ_GUARD_STUN` = 28 (`fight.asm`), o mesmo total do arcade.

### Especiais e supers: hitstun no acerto e congelamento dos supers

A mesma rodada mede o acerto. Os contatos são as quedas de vida da vítima
(o contador `+0x148` só anda na defesa). Para cada contato, o hitstop são
os ticks em que o timer de animação do P1 (`+0x7A`) e a posição/altura da
vítima ficam parados. O total do acerto é medido do último contato até a
vítima voltar a agir, só quando ela fica de pé (ação 0x03, no chão).

- 83 sids com total de acerto: **30** em 33 (11 + 19, a regra dos
  especiais de corpo), **42** em 24 (projéteis, sem hitstop), e 21–26,
  31, 34, 43, 51 nos demais.
- No port: `hittime = total − pausa`. Golpes não medidos que não derrubam
  recebem a regra de 30. Os que derrubam (inclusive no `slice_no_fall`,
  como o build emite) mantêm o tempo do CNS.
- Projétil no acerto: o motor entrava no hit com `F_HTIMER` 0 (o stun era a
  duração da animação de reação). Agora `PH_hit` grava `PROJ_HIT_STUN` = 41
  (a vítima volta a agir 42 ticks depois do contato, como no arcade).
- Os supers do arcade congelam pouco nos golpes intermediários e muito no
  golpe final que lança (Kyo 236236A: 1, 1, 2, 50; Yashiro: 7, 7, 7, 7,
  44). O port usava uma pausa só por sid (Kyo 85/86: 32 em todos os
  golpes). Agora o byte da `PauseTab` pode ser dividido: bit7 ligado, bits
  5–6 = classe da pausa por golpe (1/2/7/11), bits 0–4 = pausa final ÷ 2.
  `PauseSplitFar` (`close_normals.asm`) decodifica nos dois pontos de
  `CH_P1PAUSE` (acerto e defesa), guarda a final em `FINPAUSE` ($5270), e
  `HO_kdown` a aplica no contato que derruba. Na defesa vale só a pausa por
  golpe. 16 supers usam o byte dividido (Kyo 85–89, Shingo 88/89, Ralf
  85/86, Ryo 88/89, Yuri 86, Robert 85/86, Yashiro 85/86); os demais ficam
  com a pausa do último contato, até 62.
- Supers no MAME: a sonda dá estoque de poder escrevendo em `P1+0x1E3`
  (`UMFE_POKE=1E3=3`); os bytes do medidor (`+0xE1/E3/E4/EA`) não liberam
  super. Os comandos vêm do arcade (`kof98_arcade_moves_v2.json`), não do
  CMD. O primeiro experimento de cada MAME perde as entradas de meia-lua,
  por isso há um experimento de aquecimento antes.

    UMFE_TMP=/tmp/x UMFE_JOBS=10 python3 tools/neogeo/umfe_specials.py run [chars]
    python3 tools/neogeo/umfe_specials.py summary

### Escape de arremesso normal (投げ外し)

**Problema.** No port, qualquer toque novo de A ou B (Y/B do SNES) durante
o agarrão soltava o arremesso, sem exigir direção. O soco ou chute fraco da
CPU, ou um botão apertado por acaso, desfazia o arremesso. C e D nunca
soltavam. A janela só começava a contar depois dos 8 ticks de pausa do
agarrão, e o que era apertado nessa pausa se perdia.

**Regra do arcade/UMFE.**
- Wiki do UMFE (共通テクニック, <https://w.atwiki.jp/kof98umfe/pages/15.html>):
  「通常投げでつかまれた瞬間、4 or 6＋任意のボタン」. Sem 4/6 não há escape,
  por isso andar + 2B contra arremesso é uma escolha de risco. 6/4+C+D dá o
  CD e também o escape.
- O UMFE mantém a regra do '98 original. A análise de sistema do k-c-e.jp
  (<https://k-c-e.jp/kof98/systemanalyze/advanced.html>) diz: alavanca para
  o lado + qualquer um de A–D, só no modo ADVANCED, nunca nos agarrões
  (つかみ系), comandos ou supers. Ela mede a janela de cada arremesso como
  (x, y): de x quadros antes até y quadros depois do agarrão. A maioria é
  (2, 8), por exemplo Kyo, Benimaru, Daimon e Terry, ou seja, cerca de 10
  quadros.
- O kofoni (KOF '98) e o template de 98UM dizem o mesmo. O template de 98UM
  pede o botão igual ao do arremesso (C→C, D→D). Fica o wiki do UMFE, que
  aceita qualquer botão.
- Teste no MAME (`umfe_probe.lua`, 7º campo `teclas@quadro:duração`,
  arremesso 4C/4D do Kyo P2 contra o P1): nenhuma combinação soltou o
  arremesso, de 4/6+A–D a botão sozinho, em todos os quadros de 3 a 15.
  Isso vale também sem as escritas de RAM da sonda (`UMFE_NOE849`,
  `UMFE_NOPOWER`). O 6C do próprio P1 também não sai nesses quadros, então
  a sonda provavelmente não entrega a entrada no quadro que o jogo lê. A
  regra segue as fontes escritas.

**O que mudou** (`VH_techable` em `src/engine/fight.asm`, rotinas
`TechLatchFar`/`TechPressFar`/`TechDmgNoteFar`/`TechRefundFar` em
`src/engine/close_normals.asm`):
- O escape exige 4 ou 6 seguro no momento do toque, mais um toque novo de
  qualquer botão de ataque (A/B/C/D; R = CD; L incluído). Botão sozinho não
  solta mais.
- Toques durante os 8 ticks de pausa do agarrão ficam guardados em `TECHPR`,
  já com a direção conferida, e valem no primeiro tick depois da pausa.
- `ESCWIN` = 2 ticks depois da pausa, ou seja, 10 ticks a partir do
  agarrão, perto da janela (2, 8) do arcade. Os 2 quadros antes do agarrão
  não são aceitos: o toque precisa ser novo.
- O 1 ponto de vida que o `TargetLifeAdd` do arremesso tira no tick do
  agarrão é devolvido no escape (`TECHDMG`): no arcade, um arremesso
  escapado não causa dano.
- Agarrões de comando, supers e contra-agarrões continuam sem escape. Os
  toques guardados são descartados nesses casos.
- `FINPAUSE` (da etapa anterior) estava em $5270, em cima de `GIRL_PTR`
  (sobreposição da introdução do Mr. Big, $5270–$5282). Foi movido para
  $5284, com `TECHPR` em $5286 e `TECHDMG` em $528A.

Teste: `tools/test_throw_tech_headless.py` (Kyo × Kyo, P2 humano), 13/13.
Os casos cobrem:
- arremesso quando não há entrada, com A/B/C/D sozinhos ou só com 4;
- escape com 4A/6C/4+R dentro da pausa e 4D/6B logo depois (dano 0);
- arremesso quando o 4C chega 1 tick tarde (tick 9 depois do agarrão) ou
  quando a alavanca é solta antes do botão.

A janela aceita até o tick 8 depois do agarrão, como o y = 8 do arcade.
Testes de arremesso (back/counter grab/Choi/Chris/aéreo/Mr. Karate) passam.
Os headless seguem com as mesmas 3 falhas antigas, e os combos letais com as
mesmas 6 (D01, D14, D38, D41, D44, D45). `test_ai_headless.py` falha porque
lê os contadores da CPU 8 bytes adiante (`$4688`; o motor usa `$4680`).
Lidos no endereço certo, a CPU de nível 9 usa MAX (13), supers (6) e
arremessos (7).

## Verificação

`tools/probe_hitstun_headless.py` lê o `F_HTIMER` da vítima quando o
hitstop global acaba (Kyo × Kyo):

    farA/farB/crA/crB  hit 11, guarda 9
    clC/farC/farD/crC  hit 19, guarda 17
    CD                 guarda 21

Nenhum caso diverge da UMFE. Com `--specials --char kyo|iori|terry` a sonda
defende e acerta especiais: o 236A do Kyo dá blockstun 17 e hitstun 19
depois da pausa 11; os projéteis 236A de Iori e Terry dão 28 na defesa e 42
no acerto, sem pausa (o total do arcade). O 623A do Kyo dá blockstun 20
(total medido 31). `--super` mostra as pausas do 236236A do Kyo:
1, 1, 1, 1, 50 (arcade 1, 1, 2, 50). `--close` mostra o contato dos normais
de perto e de longe.

Os testes headless que passavam continuam
passando (`test_arcade_light_chains_headless.py` com 29,0/62,0 px,
`test_close_hits_headless.py`, `test_combo_reset_headless.py`, etc.).

Replays de death combo com tempo fixo (`tools/kof98_death_combos.json`):

- **D05** (Terry × Chizuru) deixou de fechar porque foi achado com o hitstun
  antigo; foi regravado pelo buscador e fecha em KO (14 acertos, 200 de dano,
  sem relaxar a abertura).
- **D41** (Andy × Choi) e **D44** (Yuri × Choi) também não fecham mais com as
  entradas antigas; o buscador não achou KO no orçamento de tempo e as
  entradas originais foram mantidas.
- **D06** (Joe × Yamazaki) e **D33** (Saisyu × Billy) deixaram de fechar com
  os normais de perto e as hurtboxes de pose do arcade; foram rebuscados e
  fecham em KO (D06 com gap 60; D33 com C no lugar do D).
- **D01, D14, D38, D45** já falhavam antes desta mudança.
- **arcade_grab_hitstun**, **close_normals** (falha na King já antes desta
  mudança) e **guard_normal_cancel** também já falhavam antes.
- O timing novo dos normais e o tempo de defesa dos especiais não
  quebraram nenhum outro teste nem combo. O `test_guard_cancel_headless.py`
  passou a ler o medidor na entrada da explosão: a explosão (CD) pode
  acertar dentro da janela do teste e somar o ganho do atacante.

## O que ainda não segue o arcade

- **Normais de perto**: os 11 de dois acertos no arcade, os 9 cujos
  estados de longe mudaram (Yuri, Mai, Kensou) e o C da Mature mantêm o
  timing do clip de longe. Os 20 aproximados têm total e ativo do arcade,
  mas startup mais longo.
- **Cinco normais com estrutura diferente** (Chin cr.C, Chris cr.C, Mary
  cr.C, Vice far B e far D) e **três animações compartilhadas** (CD de Chin,
  Rugal e Shingo; a 230 da Mary) mantêm o timing do autor MUGEN. Só a
  caixa de ataque do arcade foi aplicada, quando divergia.
- **Hitstun dos especiais que derrubam** continua o do CNS (o tempo no
  chão é do motor). Os golpes não medidos que não derrubam usam a regra 30.
- **Pausa dos supers não medidos** (convidados e comandos que não saíram)
  continua a do CNS, uma por sid.
- **Especiais aéreos e de carga com comando trocado no CMD** (ex.: Heidern,
  cujo CMD usa meia-lua no lugar da carga) não saem no arcade e ficam com a
  regra de 28.
- **Omega Rugal** não é selecionável no arcade: usa as regras do Rugal e de
  sistema.
- **Elenco convidado**: recebe as regras de sistema (hitstun/blockstun dos
  normais, empurrão, 28 na defesa dos especiais e dos projéteis), mas não
  tem caixas nem timing de referência.

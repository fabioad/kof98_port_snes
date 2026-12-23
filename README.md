# KOF '98 SNES — um port de fã para Super Nintendo

**Versão 3.7.3** (arquivo `VERSION`, mostrada no canto superior direito da tela título) · [Notas da versão 2.0.2](docs/RELEASE_NOTES_V202.md)

**Português (Brasil)** · [English](#english)

---

## 🇧🇷 Português (Brasil)

### Uma carta de amor ao SNES

Há uns 30 anos, quando vi **Street Fighter Alpha 2** rodando no Super
Nintendo, fiquei boquiaberto. Na época, aquilo parecia impossível: personagens
grandes, animação fluida, efeitos, vozes... tudo em um console de 16 bits.
Aquele jogo me marcou e me mostrou uma coisa que nunca esqueci: **o SNES,
quando alguém se dedica de verdade, pode chegar a lugares que pareciam
inimagináveis.**

O tempo passou, mas a vontade de ver o SNES ser levado ao limite ficou. Este
port de **The King of Fighters '98** nasceu dessa obsessão: pegar um jogo de
luta enorme, cheio de sistemas, personagens e efeitos, e fazer tudo caber em
um hardware que muita gente já considerava "no limite" nos anos 90.

Não é um emulador, nem um wrapper, nem uma ROM oficial. É um motor de luta
próprio em **65816 + PVSnesLib**, com assets convertidos de pacotes MUGEN/KOF
'98, rodando de verdade no SNES (ou em um emulador compatível).

### O que você vai encontrar

- **50 entradas de lutador**, incluindo o elenco de KOF '98, convidados e
  formas ocultas, mais as **4 formas Orochi** (Orochi, Orochi Chris, Orochi
  Shermie e Orochi Yashiro).
- **10 cenários** convertidos para o SNES.
- **6 modos de jogo**, além da demonstração automática e das opções.
- Sistema de **power gauge**, MAX, supers, SDM e Quick SDM.
- **Chains, cancelamentos, especiais, supers, projéteis, agarrões,
  contra-ataques, bloqueio alto/baixo/aéreo, chip damage e blowback**.
- **IA com níveis de 1 a 8**, com personalidade própria por personagem.
- **Modo TREINO/PRACTICE** com command list, meter infinito e CPU parada.
- **Team Play 3 vs 3**, Survivor com final próprio e campanha Single Play.
- **Paletas espelhadas** para lutas entre o mesmo personagem.
- **CPU vs CPU a ~59 fps** no par de referência (era ~52; a matriz completa
  saiu de ~46–54 para ~53–59). Ver a
  [nota técnica de framerate](docs/PERF_FRAMERATE_2026-11-09.md).
- Música e efeitos via SPC700/SNESMOD; gráficos, vozes e extras podem ser
  streamados do arquivo MSU-1.

### Números do port

| Item | Valor |
| --- | --- |
| Lutadores | **54 entradas** (50 do elenco-base + 4 formas Orochi) |
| Cenários | **10** |
| Modos | **6**: Single Play, Single VS, Team Play, Team VS, Survivor e Practice |
| Rounds | Melhor de 3 (duas vitórias) |
| IA | Níveis **1 a 9** |
| Resolução | 256×224, padrão SNES |
| ROM | **8 MiB** (`kof98-snes.sfc`) |
| Dados MSU-1 | **~104 MB** opcionais (`kof98-snes.msu`) |

### Lutadores

O elenco reúne a família KOF '98 e alguns convidados especiais:

- **KOF '98:** Kyo, Iori, Shingo, Terry, Andy, Joe, Ryo, Robert, Yuri, Athena,
  Kensou, Chin, King, Mai, Chizuru, Kim, Chang, Choi, Yashiro, Shermie, Chris,
  Yamazaki, Blue Mary, Billy, Lucky, Heavy D!, Brian, Geese, Krauser, Mr. Big,
  Eiji, Saisyu, Heidern, Takuma, Clark, Ralf, Leona, Mature, Vice, Benimaru,
  Daimon, Rugal e Omega Rugal.
- **Formas Orochi:** Orochi, Orochi Chris, Orochi Shermie e Orochi Yashiro.
- **Convidados:** Ryu, Ken, Chun-Li, Sakura e Vega.
- **Variantes de Kyo:** Kyo Nests e Kyo Ash.

Formas ocultas:

- **Omega Rugal:** segure **L+R** na célula do Rugal.
- **Kyo Nests / Kyo Ash:** use **L** ou **R** na célula do Kyo.
- **Orochi Chris / Orochi Shermie / Orochi Yashiro:** segure **L** na célula
  do Chris, da Shermie ou do Yashiro.
- **Orochi:** segure **L+R** na célula do Chris.
- O Rugal normal depende do CHR streamado do MSU-1; sem o arquivo, a célula
  mostra Omega Rugal e o Rugal normal fica indisponível. As formas Orochi
  também exigem o `.msu`.
- Nas campanhas **SINGLE PLAY**, **TEAM PLAY** e **SURVIVOR**, o trio Orochi
  aparece **obrigatoriamente** na **antepenúltima** luta (um dos três; no Team
  Play, o trio inteiro). Na **penúltima**, o **Orochi** é garantido se você
  não perdeu nenhum round; se já perdeu algum, ele entra por sorteio (1 em 2)
  e o oponente normal fica no lugar. Quando ele aparece, a luta é de **um
  round só**: vencendo o primeiro round você vai direto para a última luta
  (no Team Play ele entra sozinho no time da CPU; se o seu membro cair, a
  luta acaba em derrota). No SURVIVOR perder um round encerra a run, então o
  Orochi é sempre garantido.

### Sistemas de jogo

- **Controles de 4 botões** com macros nos ombros: L = esquiva, R = blowback,
  L+R = taunt. Combinações de direção + botão reproduzem os comandos MUGEN
  (QCF, QCB, DP, HCF, HCB, charge, double motions etc.).
- **Chains e cancelamentos:** normais leves encadeiam; normais fortes abrem
  cancelamento para especiais e supers depois de conectar.
- **Power gauge e MAX:** ative o MAX com **Y+B+X** e gaste o medidor em supers,
  versões MAX/SDM e Quick SDM.
- **Defesa:** bloqueio alto, baixo e aéreo, chip damage, pushback, guard crush
  no blowback (CD), contra-ataques/reversals por personagem e agarrões.
- **Movimentação:** dash, backdash, pulo, esquiva parada (L), rolamento para
  frente/trás (L + direção) e blowback (R).
- **Combos e juggle:** contador de hits, decaimento de combo, projéteis,
  faíscas de impacto, tremor de tela e KO.
- **Modos de jogo:** campanha Single Play, versus local, Team Play 3v3,
  Team VS, Survivor e Practice.
- **Practice:** command list no menu de pausa, meter cheio, vida protegida,
  relógio parado e CPU idle para testar setups.
- **Attract demo:** após alguns segundos sem input, a ROM mostra uma luta
  CPU vs CPU e depois entra na abertura.
- **Opções e sound test:** ajustes de jogo e audição das faixas.
- **Save no cartucho:** LEVEL, LANGUAGE e FIGHTER SCALE ficam gravados na
  SRAM assim que são alterados e voltam ao religar o console.
- **FIGHTER SCALE** (OPTIONS): **SNES** (padrão sem save) ou **ARCADE**. SNES
  reduz lutadores, projéteis, hitboxes e colisões para 87,8%, a altura do Ryu de
  Street Fighter II no Super Nintendo, sem afinar ninguém. Exige o `.msu`.
- **Áudio:** 20 músicas com a linha mais variada de cada uma na guitarra,
  preservando as notas e o andamento. Fontes aprovadas em
  [`assets/audio/guitarra`](assets/audio/guitarra/README.md).
- **Paletas P2:** em espelho, o segundo jogador recebe a próxima paleta do
  pacote de origem.
- **IA:** perfis de zoner, rush, grappler e equilibrado; a agressividade,
  defesa, anti-aéreo, agarre e uso de super sobem com o nível.
- **Dash da CPU:** de longe ela corre e ataca ao chegar, ou corre, pula e
  acerta a voadora na altura do adversário; se encostar, emenda um golpe no
  chão, que pode virar especial ou super. A frequência cresce com o nível.

### Com MSU-1

Com o arquivo `kof98-snes.msu` ao lado da ROM:

- Todas as **54 entradas** ficam disponíveis.
- Os tiles de personagem são streamados do MSU-1.
- As vozes streamadas e o final do Survivor (13 stills) funcionam.
- O attract demo pode sortear o roster completo.
- A **abertura da seleção de personagens**: a animação de 1 s do logo
  "THE KING OF FIGHTERS" (extraída do vídeo de referência, 256×224 em
  4 bpp) toca junto com o tema da seleção e o anúncio "THE KING OF
  FIGHTERS", e termina entrando na tela de seleção. Sem o `.msu` ela é
  simplesmente pulada.
- Para jogar com **CJ**, segure **L+R** sobre **John** e confirme. CJ não
  ocupa outro espaço na seleção e pode aparecer como adversário da CPU em
  Single Play, Team Play e Survivor. Em luta, **L** esquiva no lugar,
  **L + direção** rola para frente ou para trás, e dois toques na direção
  fazem o dash correspondente.
- O jogo usa o arquivo para gráficos, vozes e extras; música e efeitos
  continuam saindo do SPC700/SNESMOD.

**Importante:** copie sempre `kof98-snes.sfc` e `kof98-snes.msu` do **mesmo
build**, com o mesmo nome-base, na mesma pasta. Use um emulador com suporte a
MSU-1. Se o `.msu` estiver ausente, antigo ou de outro build, a tela
**MSU-1 CHECK** (a primeira do jogo) mostra `UNAVAILABLE` ou os sprites podem
aparecer como blocos de tiles.

### Sem MSU-1

Sem o arquivo `.msu`, o jogo continua rodando, mas o único lutador residente
na ROM é o **Terry**:

- **Terry** é o único personagem jogável sem o `.msu` — os tiles dele são o
  único CHR de lutador ligado na ROM.
- Kyo, Iori, Shingo, Benimaru, Omega Rugal e os convidados têm os tiles
  streamados do arquivo `.msu` e ficam indisponíveis na seleção.
- O attract demo, o Survivor e os adversários da campanha usam apenas o
  elenco da ROM; o final do Survivor cai no final normal.
- Música, efeitos, HUD, cenários e o núcleo da luta continuam funcionando.

### Controles

| Botão | Ação |
| --- | --- |
| Direcional | Andar, agachar, pular |
| **Y** | Soco fraco |
| **X** | Soco forte |
| **B** | Chute fraco |
| **A** | Chute forte |
| **L** | Esquiva parada |
| **L + trás/frente** | Rolamento para trás/frente |
| **R** | Blowback (CD) |
| **L + R** | Taunt |
| **START** | Confirmar/avançar nos menus; no Single/Team Play, START no lado da CPU abre a seleção daquele lado |
| **SELECT** | Muda o nível da IA na seleção; durante a luta, abre o menu de pausa (CONTINUE / COMMAND LIST / EXIT) |

### Desculpas e compromisso

Se você encontrou um bug, um golpe que não saiu como deveria, uma voz
cortada, um efeito errado ou um comportamento estranho: **desculpe**. Este é
um projeto de fã, feito com muito carinho, mas ainda em evolução. Alguns
golpes secundários, versões MAX, variações e efeitos ainda estão em
adaptação, e não é um port 1:1 perfeito do original.

A ideia é continuar corrigindo e melhorando. Se algo quebrou, por favor
reporte com o personagem, o modo, o golpe e, se possível, uma gravação ou
save state. Os bugs serão corrigidos nas próximas versões.

### Agradecimentos

Este port não existiria sem os **mitos que extraíram os assets no passado**.
A lista aparece na tela **MSU-1 CHECK**, a primeira do jogo:

```text
THANKS FOR IKARUGA, ZELGADIS,
NEOGOUKI, OHGAKI, M.M.R.,
AHURON, LE@N, MDK, JUANXOC,
TESTP, JERZY, 119WAY, ARMIN_IUF,
FERVICANTE, KAMRANBERNSTEIN,
KOOPAKOOT, SANDER71113, EHNYD,
MOUSER, H", VICE, BRAZOMBIE,
GONZO-, JIN, J.LEE, BLUE BLOOD
```

Muito obrigado também à comunidade MUGEN, aos mantenedores do PVSnesLib e do
WLA-DX, à cena SNES/SPC700 e aos desenvolvedores de emuladores como Snes9x,
Mesen e bsnes, que tornam possível testar e preservar tudo isso.

A guitarra das músicas vem da SoundFont **FluidR3 GM**, © 2000-2002, 2008
Frank Wen, distribuída sob a licença MIT.

Se eu esqueci alguém, me avise: o crédito é de vocês.

### Como compilar

Requisitos: PVSnesLib **4.6+**, WLA-DX (incluído no PVSnesLib) e Python 3.

```sh
make pvsnes PVSNESLIB_HOME=/caminho/para/pvsneslib
make pvsnes-verify PVSNESLIB_HOME=/caminho/para/pvsneslib
```

A saída é a build principal, agora no perfil **PRO**: arte em escala 1.0 para
quase todo o elenco, com exceções por personagem (Chang 0.80, Billy 0.85,
Rugal 0.94, Chun-Li 0.99 e Omega Rugal 0.94):

```text
kof98-snes.sfc   # ROM de 8 MiB
kof98-snes.msu   # dados MSU-1 (~104 MB)
```

Para jogar com o roster completo, mantenha os dois arquivos juntos. Para jogar
sem MSU-1, use apenas o `.sfc`.

O perfil **MID** é o antigo default: arte HI ajustada com base 0.88. Ele tem
artefatos próprios e não altera o build principal:

```sh
make pvsnes-mid PVSNESLIB_HOME=/caminho/para/pvsneslib
make pvsnes-mid-verify PVSNESLIB_HOME=/caminho/para/pvsneslib
```

A saída é `kof98-snes-mid.sfc` + `kof98-snes-mid.msu`. Veja
`docs/HI_BUILD.md` para escala, isolamento e riscos.

A build estável 0.81 continua disponível como variante:

```sh
make pvsnes-old PVSNESLIB_HOME=/caminho/para/pvsneslib
make pvsnes-old-verify PVSNESLIB_HOME=/caminho/para/pvsneslib
```

A saída é `kof98-snes-old.sfc` + `kof98-snes-old.msu`.

Para testar a arte HI em escala 1.0 no hardware:

```sh
make pvsnes-hi PVSNESLIB_HOME=/caminho/para/pvsneslib
```

A saída é `kof98-snes-hi.sfc` + `kof98-snes-hi.msu`; os builds PRO e MID não
são alterados.

### Por dentro

- `src/engine/fight.asm` — núcleo do motor de luta em 65816.
- `src/snes/fight_bridge.asm` — ponte ASM e mapa de memória do build PVSnesLib.
- `tools/build_fight.py` — converte SFF/AIR/CNS/CMD em tabelas compactas.
- `tools/build_stages.py` e `tools/build_audio.py` — cenários e áudio.
- `docs/` — documentação técnica, lista de golpes e relatórios de validação.
- [Proposta de melhoria dos stages e animações](docs/STAGES_QUALIDADE_ANIMACOES_PROPOSTA_2026-11-17.md) — adaptação das artes HD, poses reais e avaliação do orçamento do SNES.
- [Piloto do cenário da China](docs/STAGE_CHINA_PILOTO_2026-11-17.md) — detalhes do templo priorizados e três poses reais do remador, dentro do limite de 512 tiles estáticos.
- [Piloto do bazar](docs/STAGE_BAZAR_PILOTO_2026-11-17.md) — detalhes das fachadas e bancas priorizados, com gestos reais do público e do comerciante.

O build experimental standalone (`make`) gera `build/boot-*.sfc` com WLA-DX
puro. O build principal é o híbrido PVSnesLib.

O `.msu` é instalado por arquivo temporário + `rename`, nunca por `cp` direto
sobre o arquivo em uso. Se um emulador estiver aberto durante o build, ele
continua lendo o arquivo antigo até ser reaberto; feche e abra de novo para
pegar o build novo.

### Aviso legal

Projeto de fã, **não oficial e sem fins comerciais**. The King of Fighters,
SNK, Street Fighter, Capcom e todos os personagens, nomes, músicas e artes
pertencem aos seus respectivos detentores. Os assets foram convertidos a
partir de pacotes disponibilizados pela comunidade; todo o crédito aos autores
originais.

---

<a id="english"></a>
## 🇺🇸 English

**Version 3.7.3** (`VERSION` file, shown in the title screen's top-right corner) · [2.0.2 release notes](docs/RELEASE_NOTES_V202.md)

### A love letter to the SNES

About 30 years ago, when I saw **Street Fighter Alpha 2** running on the Super
Nintendo, I was blown away. At the time, it looked impossible: large
characters, smooth animation, effects, voices... all on a 16-bit console. That
game left a mark on me and taught me something I never forgot: **the SNES,
when someone truly commits to it, can reach places that once seemed
unimaginable.**

Time passed, but the desire to see the SNES pushed to its limits stayed. This
port of **The King of Fighters '98** was born from that obsession: take a huge
fighting game full of systems, characters and effects, and make it fit on
hardware that many people already considered "maxed out" back in the 90s.

This is not an emulator, a wrapper or an official ROM. It is a custom fighting
engine written in **65816 + PVSnesLib**, with assets converted from
MUGEN/KOF '98 packages, running for real on the SNES (or a compatible
emulator).

### What you will find

- **50 fighter entries**, including the KOF '98 cast, guest characters and
  hidden forms.
- **10 stages** converted for the SNES.
- **6 game modes**, plus the attract demo and options.
- **Power gauge**, MAX mode, supers, SDM and Quick SDM.
- **Chains, cancels, specials, supers, projectiles, throws, counters,
  high/low/air blocking, chip damage and blowback**.
- **AI levels 1 to 8**, with per-character personality.
- **PRACTICE mode** with a command list, infinite meter and an idle CPU.
- **3v3 Team Play**, Survivor with its own ending, and a Single Play campaign.
- **Mirror-match palettes** when both players pick the same fighter.
- **CPU vs CPU at ~59 fps** on the reference pair (up from ~52; the full
  matrix moved from ~46–54 to ~53–59). See the
  [framerate technical note](docs/PERF_FRAMERATE_2026-11-09.md).
- Music and sound effects through SPC700/SNESMOD; graphics, voices and extras
  can be streamed from the MSU-1 file.
- 20 music tracks with the most varied line of each on a guitar, preserving
  their notes and timing; sources live in
  [`assets/audio/guitarra`](assets/audio/guitarra/README.md).

### Port numbers

| Item | Value |
| --- | --- |
| Fighters | **54 entries** (50 base roster + 4 Orochi forms) |
| Stages | **10** |
| Modes | **6**: Single Play, Single VS, Team Play, Team VS, Survivor and Practice |
| Rounds | Best of 3 (first to two wins) |
| AI | Levels **1 to 9** |
| Resolution | 256×224, standard SNES |
| ROM | **8 MiB** (`kof98-snes.sfc`) |
| MSU-1 data | **~104 MB** optional (`kof98-snes.msu`) |

### Fighters

The roster brings together the KOF '98 family and a few special guests:

- **KOF '98:** Kyo, Iori, Shingo, Terry, Andy, Joe, Ryo, Robert, Yuri, Athena,
  Kensou, Chin, King, Mai, Chizuru, Kim, Chang, Choi, Yashiro, Shermie, Chris,
  Yamazaki, Blue Mary, Billy, Lucky, Heavy D!, Brian, Geese, Krauser, Mr. Big,
  Eiji, Saisyu, Heidern, Takuma, Clark, Ralf, Leona, Mature, Vice, Benimaru,
  Daimon, Rugal and Omega Rugal.
- **Orochi forms:** Orochi, Orochi Chris, Orochi Shermie and Orochi Yashiro.
- **Guests:** Ryu, Ken, Chun-Li, Sakura and Vega.
- **Kyo variants:** Kyo Nests and Kyo Ash.
- **Li-Fen (Lin Fen):** Chun-Li's adopted younger sister, a hidden alternate
  with her older sister's moves, her own redesigned art, portraits, voice bank
  and an 85%-of-Chun-Li height scale.

Hidden forms:

- **Omega Rugal:** hold **L+R** on Rugal's cell.
- **Kyo Nests / Kyo Ash:** press **L** or **R** on Kyo's cell.
- **Li-Fen:** hold **L+R** on Chun-Li's cell.
- **Orochi Chris / Orochi Shermie / Orochi Yashiro:** hold **L** on Chris,
  Shermie or Yashiro's cell.
- **Orochi:** hold **L+R** on Chris's cell.
- Regular Rugal requires streamed MSU-1 CHR; without the data file the cell
  shows Omega Rugal and regular Rugal is unavailable. The Orochi forms also
  require the `.msu`.
- In **SINGLE PLAY**, **TEAM PLAY** and **SURVIVOR**, the Orochi trio shows
  up **unconditionally** in the **antepenultimate** fight (one of the trio;
  the whole trio in Team Play). In the **penultimate** fight **Orochi** is
  guaranteed when you have not lost a single round; if you already dropped
  one he only appears by chance (1 in 2) and the normal pick stays. When he
  does show up the bout is a **single round**: win the first round and you go
  straight to the last fight (Team Play sends Orochi in alone as the CPU
  team; if your member falls, the confrontation is lost). In SURVIVOR a lost
  round ends the run, so Orochi is always the guaranteed one.

### Game systems

- **Four-button controls** with shoulder macros: L = dodge, R = blowback,
  L+R = taunt. Direction + button combinations reproduce MUGEN commands
  (QCF, QCB, DP, HCF, HCB, charge, double motions, etc.).
- **Chains and cancels:** light normals chain; heavy normals open special and
  super cancels after connecting.
- **Power gauge and MAX:** activate MAX with **Y+B+X** and spend meter on
  supers, MAX/SDM versions and Quick SDM.
- **Defense:** high, low and air blocking, chip damage, pushback, blowback
  (CD) guard crush, character-specific counters/reversals and throws.
- **Movement:** dash, backdash, jump, standing dodge (L), forward/back roll
  (L + direction) and blowback (R).
- **Combos and juggles:** hit counter, combo decay, projectiles, impact
  sparks, screen shake and KO.
- **Game modes:** Single Play campaign, local versus, 3v3 Team Play, Team VS,
  Survivor and Practice.
- **Practice:** command list in the pause menu, full meter, protected health,
  frozen timer and idle CPU for testing setups.
- **Attract demo:** after a few seconds without input, the ROM plays a
  CPU vs CPU fight and then enters the opening.
- **Options and sound test:** game settings, five victory-quote languages
  (English, Portuguese, Spanish, French and Japanese) and music playback.
  Japanese uses an 8x8 kana glyph cache and kana-only quotes (no kanji).
- **Battery save:** LEVEL, LANGUAGE and FIGHTER SCALE are written to the
  cartridge's SRAM as soon as they change and come back at power-on.
- **FIGHTER SCALE** (OPTIONS): **SNES** (default without a save) or
  **ARCADE**. SNES scales fighters, projectiles, hitboxes and collisions to 87.8%, the height of
  Street Fighter II's Ryu on the Super Nintendo, at their own proportions.
  Needs the `.msu`.
- **P2 palettes:** in a mirror match, the second player gets the next palette
  from the source package.
- **AI:** zoner, rush, grappler and balanced profiles; aggression, defense,
  anti-air, throw and super usage scale with the level.

### With MSU-1

With `kof98-snes.msu` next to the ROM:

- All **54 entries** are available.
- Character tiles are streamed from the MSU-1 file.
- Streamed voices and the 13-still Survivor ending work.
- The attract demo can pick from the full roster.
- The game uses the file for graphics, voices and extras; music and sound
  effects still come from the SPC700/SNESMOD.

**Important:** always copy `kof98-snes.sfc` and `kof98-snes.msu` from the
**same build**, with the same base name, in the same folder. Use an emulator
with MSU-1 support. If the `.msu` is missing, stale or from another build, the
**MSU-1 CHECK** screen (the first screen of the game) shows `UNAVAILABLE`, or
sprites may appear as tile blocks.

### Without MSU-1

Without the `.msu` file, the game still runs, but the only ROM-resident
fighter is **Terry**:

- **Terry** is the only playable character without the `.msu` — his tiles are
  the only fighter CHR linked into the ROM.
- Kyo, Iori, Shingo, Benimaru, Omega Rugal and the guests stream their tiles
  from the `.msu` file and are unavailable on the select screen.
- The attract demo, Survivor and campaign opponents use the ROM roster only;
  the Survivor ending falls back to the normal ending.
- Music, sound effects, HUD, stages and the core fight still work.

### Controls

| Button | Action |
| --- | --- |
| D-pad | Walk, crouch, jump |
| **Y** | Light punch |
| **X** | Strong punch |
| **B** | Light kick |
| **A** | Strong kick |
| **L** | Standing dodge |
| **L + back/forward** | Back/forward roll |
| **R** | Blowback (CD) |
| **L + R** | Taunt |
| **START** | Confirm/advance in menus; in Single/Team Play, START on the CPU side opens that side's character select |
| **SELECT** | Changes the AI level on the select screen; during a fight, opens the pause menu (CONTINUE / COMMAND LIST / EXIT) |

### Apologies and commitment

If you ran into a bug, a move that did not come out as expected, a cut voice,
a wrong effect or any strange behavior: **I am sorry**. This is a fan project
made with a lot of care, but it is still evolving. Some secondary moves, MAX
versions, variations and effects are still being adapted, and this is not a
perfect 1:1 port of the original.

The plan is to keep fixing and improving it. If something breaks, please
report the character, mode, move and, if possible, a recording or save state.
Bugs will be fixed in future updates.

### Credits

This port would not exist without the **legends who extracted the assets in
the past**. Their names are shown on the **MSU-1 CHECK** screen, the first
screen of the game:

```text
THANKS FOR IKARUGA, ZELGADIS,
NEOGOUKI, OHGAKI, M.M.R.,
AHURON, LE@N, MDK, JUANXOC,
TESTP, JERZY, 119WAY, ARMIN_IUF,
FERVICANTE, KAMRANBERNSTEIN,
KOOPAKOOT, SANDER71113, EHNYD,
MOUSER, H", VICE, BRAZOMBIE,
GONZO-, JIN, J.LEE, BLUE BLOOD
```

Thank you also to the MUGEN community, the PVSnesLib and WLA-DX maintainers,
the SNES/SPC700 scene, and the developers of emulators such as Snes9x, Mesen
and bsnes, who make it possible to test and preserve all of this.

The guitar in the music comes from the **FluidR3 GM** SoundFont, © 2000-2002,
2008 Frank Wen, released under the MIT license.

If I forgot anyone, please let me know: the credit belongs to you.

### How to build

Requirements: PVSnesLib **4.6+**, WLA-DX (bundled with PVSnesLib) and
Python 3.

```sh
make pvsnes PVSNESLIB_HOME=/path/to/pvsneslib
make pvsnes-verify PVSNESLIB_HOME=/path/to/pvsneslib
```

Output is the main **PRO** build: 1.0-scale art for almost the whole roster,
with per-character exceptions (Chang 0.80, Billy 0.85, Rugal
0.94, Chun-Li 0.99 and Omega Rugal 0.94):

```text
kof98-snes.sfc   # 8 MiB ROM
kof98-snes.msu   # MSU-1 data (~104 MB)
```

To play with the full roster, keep both files together. To play without
MSU-1, use only the `.sfc`.

The **MID** profile is the previous default: tuned HI art at a 0.88 base.  It
has its own artifacts and does not modify the main build:

```sh
make pvsnes-mid PVSNESLIB_HOME=/path/to/pvsneslib
make pvsnes-mid-verify PVSNESLIB_HOME=/path/to/pvsneslib
```

Output is `kof98-snes-mid.sfc` + `kof98-snes-mid.msu`. See
`docs/HI_BUILD.md` for scale, isolation and known risks.

The stable 0.81 build is still available as a variant:

```sh
make pvsnes-old PVSNESLIB_HOME=/path/to/pvsneslib
make pvsnes-old-verify PVSNESLIB_HOME=/path/to/pvsneslib
```

Output is `kof98-snes-old.sfc` + `kof98-snes-old.msu`.

To test the HI art at 1.0 on hardware:

```sh
make pvsnes-hi PVSNESLIB_HOME=/path/to/pvsneslib
```

Output is `kof98-snes-hi.sfc` + `kof98-snes-hi.msu`; the PRO and MID builds
are not modified.

### Under the hood

- `src/engine/fight.asm` — the 65816 fighting engine core.
- `src/snes/fight_bridge.asm` — ASM bridge and memory map for the PVSnesLib
  build.
- `tools/build_fight.py` — converts SFF/AIR/CNS/CMD into compact tables.
- `tools/build_stages.py` and `tools/build_audio.py` — stages and audio.
- `docs/` — technical documentation, move lists and validation reports.

The standalone experimental build (`make`) produces `build/boot-*.sfc` with
plain WLA-DX. The main build is the PVSnesLib hybrid.

The `.msu` is installed through a temporary file + `rename`, never by a direct
`cp` over the file in use. If an emulator is open during the build, it keeps
reading the old file until reopened; close and reopen it to pick up the new
build.

### Legal notice

Fan project, **unofficial and non-commercial**. The King of Fighters, SNK,
Street Fighter, Capcom and all characters, names, music and artwork belong to
their respective rights holders. Assets were converted from packages shared
by the community; all credit goes to the original authors.

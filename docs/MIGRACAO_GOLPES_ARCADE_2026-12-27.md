# Golpes do arcade nos 38 personagens clássicos (27/12/2026)

Os 38 personagens clássicos passaram a usar os comandos, tempos, trajetórias,
caixas, danos, continuações e cancelamentos medidos na ROM do KOF'98
(`decomp/kof98/**/dados.json`, medido no MAME). Personagens fora dos 38 não
mudaram. Golpes que só o port tem foram mantidos.

Entraram também 19 golpes de comando, o Black End A/C da Vice e 45 arremessos
(38 no D, 7 aéreos).

## Arremessos

- C continua com a animação do port e tira o mesmo dano do arcade.
- D e aéreos são golpes novos, com roteiro próprio.
- O rival escapa dos arremessos de chão com frente ou trás + botão, na mesma
  janela do C. Dos aéreos não há escapada.

## Como funciona

1. `tools/kof98_re/port_moves.py` e `cancels.py` geram, fora da compilação,
   `tools/arcade_moves.json`, `tools/arcade_cancels.json` e
   `tools/arcade_throws.json` (dano dos arremessos C).
2. `tools/arcade_moves.py` aplica as tabelas durante `tools/build_fight.py`.
3. `src/engine/arc_script.asm` (banco 117) executa um roteiro por tick para
   cada golpe: velocidade, gravidade, pouso, acertos, projéteis, agarrões,
   continuações.

`KOF_ARCADE_MOVES=0` compila sem a migração e `KOF_ARCADE_MOVES_ONLY=kyo,iori`
limita a migração a alguns personagens.

`tools/arcade_grab_scale.json` guarda a correção do dano dos agarrões e dos
projéteis. É recalibrado com `compare_port.py --calibra`, uma única vez por ROM.

## Sistemas (Advanced e Extra juntos)

| Sistema | Regra |
| --- | --- |
| DM | gasta 1 nível; de graça com vida abaixo de 1/6 |
| SDM | em MAX gasta 1 nível; fora do MAX gasta 3; de graça em MAX com vida baixa |
| Modo MAX | A+B+C, gasta 1 nível e dura 1024 ticks |
| Carga | A+B+C+D segurados, 8 pontos por tick |
| Rolamentos | 33 ticks, 90 px, invencíveis do tick 1 ao 22 |
| Esquiva | L, com o golpe da esquiva |
| Cancelamento de defesa | L ou A+B (rolamento), R ou C+D (golpe), gasta 1 nível |
| Provocação | SELECT, tira 262 pontos da barra do rival |

O cancelamento de defesa só vale enquanto o rival ainda está sendo defendido.
Um dos botões pode já estar apertado quando o outro desce.

## Comandos

- A lista de comandos usa o nome e a categoria do arcade.
- Um golpe só sai no chão ou no ar conforme o despachante do arcade. O Psycho
  Sword da Athena vale nos dois; o Rai'oh Ken da Yuri e o M. Dynamite Swing da
  Mary só no chão; o Phoenix Fang Arrow só no ar.
- No mesmo movimento, quem pede dois botões vem antes de quem pede um
  (`promote`), senão Beads Destruction e Gekka Botan nunca saíam.
- Golpes só do port cuja entrada é de outro golpe no arcade ganharam comando
  novo (`PORT_COMMANDS`):

| Personagem | Golpe | Comando |
| --- | --- | --- |
| Chris | Taiyou o Iru Honoo (111) | 214+B |
| Chris | Tsuki o Tsumu Honoo (112) | 214+D |
| Saisyu | 720 Shiki Enju (56, 57) | 236+B, 236+D |
| Shermie | Mugetsu no Raiun (112) | 623+A/C |
| Yashiro | Musebu Daichi (54) | 236+A/C |
| Yashiro | Niragu Daichi (55) | 214+A/C |
| Yashiro | Kujiku Daichi (108) | 623+B/D |

  Takuma 85/86 (Ryuuko Ranbu) e Chris 109 (Shooting Dancer Step) ficam sem
  comando: a versão do arcade já está no jogo. Billy 62 era a carga de energia
  antiga, hoje um sistema de todos.
- As investidas do Choi (`choi_air.asm`) tiram 19 na primeira e 17 depois de
  uma virada, os 10 e 9 de 103 do arcade.

## Dai Senpuu do Billy

O leque de bastões enche sozinho o limite de 64 células de sprite, e o corte
levava partes do corpo. `BODY_FIRST` em `tools/build_fight.py` guarda o corpo
inteiro, apaga os rabiscos pretos soltos do leque e só corta as pontas dele.

## Como conferir

    python3 tools/kof98_re/compare_port.py kof98-snes.sfc build/gen_fight work/kof98_re/mig/tl.json kyo
    python3 tools/kof98_re/compare_cancels.py kof98-snes.sfc build/gen_fight kyo
    python3 tools/capture_moves_video.py                # vídeo de todos
    python3 tools/capture_moves_video.py --corrigidos   # só os golpes de FIXED
    python3 tools/capture_moves_video.py --ensaio       # lista dano e acertos, sem gravar

`compare_port.py` executa cada golpe pelo estado, na ROM, e compara trajetória,
instante e dano dos acertos com a tabela. Em uma compilação anterior à final, 869 de 916 golpes
batem. Os 47 restantes diferem em um acerto pequeno, no instante de um acerto
ou na trajetória; nem todos foram investigados um a um. Alguns são só da
medição: os aéreos que ela não encena e o Vertical Arrow (B) da Mary, com 1
quadro de defasagem.

Nos testes de `tools/tests`, os que descreviam linhas do pacote original de um
golpe migrado são pulados por `tools/tests/measured.py`.

## Correções de 28/12/2026

Golpes refeitos à mão ficam em `tools/kof98_re/port_only.py` (`EXTRA`); o
casamento entre golpe do port e do arcade, em `FIX`, `NEW` e `LATE` de
`tools/kof98_re/move_pairs.py`. Tudo vira `tools/arcade_moves.json`.

- **Projéteis**: a velocidade vem da tabela do arcade, com a fração inteira
  (`SparkMoveFar`), vezes 224/256 do mundo do port. A bola some quando ela ou o
  corpo do dono acerta (`SparkShed`), em vez de atravessar o rival.
- **Versões Orochi e Omega Rugal**: usam o roteiro do arcade do parente
  clássico (`KIN`) mais os golpes próprios.
- **Contra-ataques** (`ArcRevFar`): aparar um golpe aéreo zera a queda do rival,
  para a resposta alcançá-lo.
- **Custo de barra**: `costs()` cobra 1 barra nos supers Orochi de Chris,
  Shermie, Yashiro e Orochi Yashiro. "Segurar/soltar botão" não gasta barra.
- **Entrada dos supers do Lucky** (108, 109 e 111): `EARLY` tira a caixa de
  ataque do corpo; só a bola acerta.
- **Musasabi do chão da Mai**: só mergulha com o soco segurado e perto do canto
  do cenário, como no arcade.
- **Arremessos dos Orochi**: `C_THROWS` (`move_pairs.py`) põe o arremesso C do
  arcade no Orochi Yashiro e no Orochi Chris, cujos pacotes não tinham um que
  funcionasse. `cmd_remap` não mexe mais nas regras `ARC*`. O Orochi Chris não
  tem os desenhos do arremesso com D: o Step Turn sai com C e com D.
- **Cor da Leona**: os desenhos vindos da Orochi Leona usam os índices 29-31
  (cabelo vermelho); `build_char` troca por 13-15.
- **Disco cinza** (`MagicBurst`): não existe no arcade e saía por cima de
  Athena, Kensou, Mature e Ralf; os personagens da tabela não o criam mais.
- **Clarão da King**: só valia no cancelamento (`PrevStateNo >= 1000`), que o
  conversor não testa; saiu dos supers normais.
- **Espaço na ROM**: a parte livre do banco 84 (`$E800-$FFFF`) foi entregue ao
  empacotador.

## Kyo Nests e Kyo Ash (29/12/2026)

São o Kyo com outra roupa: os desenhos têm os mesmos números, então os dois
usam as medidas do Kyo, sem cópia dos JSON.

- `SAME` (`tools/arcade_moves.py`) diz de quem cada um herda, e `measured()` lê
  a linha certa nas tabelas de golpes, cancelamentos e arremessos. É diferente
  de `KIN`, que é um parente com golpes próprios.
- `build_fight.py` copia do Kyo as caixas dos normais e dos golpes de perto, as
  caixas do corpo e a defesa dos especiais. `arcade_combat.py` copia o tempo de
  parada dos supers.
- Roteiros iguais entram na ROM uma vez só (`emit()`).
- As tabelas dos três dividem um pacote (`TWIN_TABLES`), que saiu do banco 60
  para o empacotador; a parte livre desse banco (`KYO_FREE`) foi junto.

Uma correção nas tabelas do Kyo passa a valer para os três.

Na ROM, `compare_port.py` e `compare_cancels.py` dão o mesmo resultado nos três:
25 de 26 golpes e 17 de 20 cancelamentos batem com o arcade. Antes eram 5 e 10
em cada variante. As diferenças que restam são do próprio Kyo: o instante de
alguns acertos do Mu Shiki SDM (88) e as janelas dos normais 6 e 22.

## Sons

`tools/arcade_sounds.py` junta os códigos de som que o arcade dispara em cada
golpe, e os clipes ficam em `assets/audio/kof98_moves/`. Golpes só do port usam
a tabela `PORT`. Os normais sem som ganharam o balanço genérico.
A sonda não gravou alguns golpes, e os sons deles foram postos à mão (`SOM` em
`port_only.py`):

- **Do arcade**: Billy 48 e Heidern 55/56. No arcade eles são mudos quando
  ninguém os acerta; o som só sai quando o contra-ataque pega.
- **Adaptados**, porque o golpe só existe no port: Leona 52/53, Mai 108 e a
  preparação do Dan Da Dan do Andy (107-109), com sons deles mesmos.
- **Orochi Chris 89**: como ele se transforma no Orochi, usa "Saa", o estrondo
  e "Mu ni kaerou" do Marokare (`F001.wav` a `F003.wav`, tirados do `.snd` do
  Orochi do port).

## Limites conhecidos

- Quando o port não tem os desenhos do KOF'98 (Yuri, Chin, entre outros), os
  quadros próprios são esticados sobre os tempos do arcade.
- O Tsubame Otoshi aéreo da Yuri tem só 42% dos desenhos do arcade.
- Orochi Nagi segurado (Kyo 104, Saisyu 85/86) usa o dano da versão solta:
  4 a 6 pontos de diferença em 200.
- Ya Otome segurado do Iori (106/107): o dano segurado não foi medido no
  arcade; o port tira 80 contra 39 da versão solta.
- O Shining Crystal Bit MAX da Athena no chão usa a versão aérea, a única
  medida.
- Congelamento e vantagem dos combos, e o uso dos arremessos novos pela CPU,
  não foram medidos.
- As telas de final 1, 3, 4, 6, 7, 9 e 22 são lidas do `kof98-snes.msu`. ROM e
  `.msu` precisam ser da mesma compilação.

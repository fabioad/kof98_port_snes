# Choi: Senpuu Hien Shitotsu e combos aéreos (24/12/2026)

Pedido: dar ao Choi os combos aéreos do vídeo de arcade
`twitter_genkiman2727yzp_2135954395267551608.mp4`. No vídeo, até quatro
investidas acertam a vítima no ar e o Tatsumaki ainda a pega caindo (4 + 3
acertos).

**Estado: código pronto, sem ROM montada.** A montagem foi dispensada no
pedido, então nada disto foi visto rodando. Ver "Falta conferir".

## O que faltava

O port só tinha a primeira investida (sid 109), sem preparo, sem mudança de
direção e sempre derrubando.

## Comando

- Segurar ← e → + chute (fraco ou forte).
- Durante a investida: direção + qualquer botão. Até três vezes.

## Medidas do arcade (MAME, quadro a quadro)

| | Fraco | Forte |
|---|---|---|
| Preparo | 18 quadros | 24 quadros |
| Velocidade | 7 px, sobe 2 | 9 px, sobe 4 |
| Gravidade | 0,25 | 0,25 |

| Direção | Horizontal | Vertical | Fim |
|---|---|---|---|
| → ou ← | 9 | 0, gravidade 0,25 | chão |
| ↗ ou ↖ | 6,36 | sobe 6,36, gravidade 0,25 | 19 quadros, depois cai |
| ↑ | 0 | sobe 9 | 15 quadros, depois cai |
| ↘ ou ↙ | 6,36 | desce 6,36 | chão |
| ↓ | 0 | desce 9 | chão |

- A virada começa 5 quadros depois do aperto. São 16 quadros girando parado
  no ar e então sai a nova investida.
- A virada vale nos primeiros 12 quadros, mesmo sem acertar, e de novo logo
  depois de um contato. Direção sem botão ou botão sem direção não fazem nada.
- Dano de 8 a 10 em 103. Congelamento de 11 quadros.
- Vítima em pé só recua. Vítima no ar sai com o arco do CD e pode ser
  acertada outra vez antes de cair.

## Como ficou no port

| Sid | Estado / clipe | Papel |
|---|---|---|
| 54, 55 | 1100 / 1100 | preparo fraco e forte |
| 109 | 1101 / 1160 | primeira investida e as horizontais |
| 56 | 1105 / 1105 | cambalhota |
| 66, 68 | 1110 / 1190, 1180 | diagonal para cima, para cima |
| 59, 98 | 1110 / 1130, 1120 | diagonal para baixo, para baixo |
| 57 | 1191 / 811 | queda |
| 58 | 1102 / 1102 | pouso |

- `src/engine/choi_air.asm` (banco 117) conduz a sequência uma vez por
  quadro. As investidas para trás são as da frente com o lutador virado.
- `ChoiHitFar` derruba a vítima só quando ela está no ar; `ArcKnockdownFar`
  usa o arco do CD.
- `ChoiJuggleFar` deixa as investidas e o Tatsumaki (107/108) acertarem de
  novo uma vítima que uma investida lançou, até ela tocar o chão. Os outros
  golpes seguem a regra normal.
- O aperto vem do buffer de comandos, então apertar durante o congelamento
  vale. O port é mais tolerante que o arcade, que exige o aperto no fim dele.

## Limites

- A CPU faz só a primeira investida: ela não usa o buffer de comandos.
- O teto de altura do port (150 px) corta o fim da investida ↑ quando ela
  parte de muito alto.

## Verificação

- `tools/tests/test_choi_air_combo.py`: sids, velocidades e transições, sem
  precisar de ROM.
- `choi_air.asm` montado sozinho, com símbolos falsos, fora do projeto.

## Falta conferir na próxima montagem

1. O link: o banco das tabelas do Choi cresceu com os clipes novos.
2. `tools/test_choi_specials_headless.py`.
3. Em jogo: as oito direções, o limite de três viradas, a investida em
   vítima no ar e o Tatsumaki na sequência.

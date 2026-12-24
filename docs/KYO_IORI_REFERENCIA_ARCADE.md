# Gameplay implementado

Fluxo: abertura animada original (~45 s; START de qualquer controle pula) → título original com “PRESS 1P OR 2P START” piscando → START → seleção com Kyo e Iori animados (LEFT/RIGHT escolhe o lutador, UP/DOWN escolhe o cenário — o nome aparece em “STAGE …” no topo —, A/START confirma, B volta) → luta contra a CPU em melhor de 3 rounds no cenário escolhido (os 9 do jogo, mais USA WHARF B: JPN STREET, CHINA, KOREA, MID EAST, SPAIN, USA YARD, JPN TEMPLE, USA WHARF, USA WHARF B, RUGAL; todos com a largura original, paralaxe e animações) → tela de vitória/derrota com placar (START volta ao título). USA WHARF B mantém a animação do cais e altera o fundo para vermelho; é variante do port, não id próprio do jogo original. A CPU controla o outro personagem; não há modo 2P nem escolha do adversário. O controle que aperta START no título (1P ou 2P) é o que joga. Parado cerca de 13 s no título, a abertura recomeça.

Introdução de cada round (120 quadros): “ROUND n” por 30 quadros, depois “READY” com a voz original e, 69 quadros depois (o mesmo intervalo do arcade no MAME), “GO” com a voz original; o controle começa no quadro 120. Fim de round: “KO” ou “TIME”, 100 quadros, lutadores continuam animando (queda do KO com deslocamento de raiz).

## Botões

| SNES | Neo Geo | Função |
|---|---|---|
| Y / B / X / A | A / B / C / D | soco fraco, chute fraco, soco forte, chute forte |
| L | C+D | golpe que derruba para longe (também no ar) |
| R | A+B | rolamento; com trás+R, para trás; invulnerável |
| SELECT | – | gasta 1 estoque e liga o MAX; sem estoque, provocação |
| segurar para trás | – | defesa (agachado contra rasteiras, em pé contra golpes aéreos) |
| frente, frente / trás, trás | – | corrida / recuo rápido |

Daqui em diante A, B, C e D são os botões do Neo Geo. Cada lutador tem golpes diferentes de longe, de perto (menos de 58 px), agachado e no pulo para os quatro botões, e dois arremessos (C ou D colado, com frente ou trás). Golpe normal que acerta pode ser cancelado num especial. Os comandos valem por 14 quadros e aceitam o botão um pouco antes da hora.

## Kyo (virado para a direita)

| Golpe | Comando | Dano no teste |
|---|---|---:|
| Goufu You | → B | 3 |
| 88 Shiki | ↘ D | 9 |
| Naraku Otoshi | no ar, ↓ C | 7 |
| 114 Shiki Aragami | ↓↘→ A | 7 |
| … 128 Shiki Kono Kizu | Aragami, ↓↘→ A ou C | 13 |
| …… 127 Shiki Yano Sabi / 125 Shiki Nanase | Kono Kizu, A ou C / B ou D | 13 / 13 |
| … 127 Shiki Yano Sabi, depois Ge Shiki Migiri Ugachi | Aragami, →↘↓↙← A ou C; depois A ou C | 17 / 14 |
| 115 Shiki Dokugami | ↓↘→ C | 8 |
| … 401 Shiki Tsumi Yomi, depois 402 Shiki Batsu Yomi | →↘↓↙← A ou C; depois → A ou C | 12 / 21 |
| 100 Shiki Oniyaki | →↓↘ A ou C | 11 / 16 |
| 75 Shiki Kai | ↓↘→ B ou D | 3 / 4 |
| 910 Shiki Nue Tsumi | ↓↙← A ou C | 6 |
| R.E.D. Kick | ←↓↙ B ou D | 16 / 18 |
| 212 Shiki Kototsuki You | →↘↓↙← B ou D | 15 |
| **Super:** Ura 108 Shiki Orochinagi | ↓↙←↙↓↘→ A ou C | 27; MAX 40 |
| **Super:** Saishuu Kessen Ougi Mushiki | ↓↘→↓↘→ A ou C | 40; MAX 46 |

## Iori

| Golpe | Comando | Dano no teste |
|---|---|---:|
| Yumebiki | → A, → A | 5, 10 os dois |
| Goufu In Shinigami | → B | 4 |
| Yuriori | no ar, ← B | 6 |
| 108 Shiki Yamibarai (projétil rente ao chão) | ↓↘→ A ou C | 10 / 11 |
| 100 Shiki Oniyaki | →↓↘ A ou C | 9 / 11 |
| 127 Shiki Aoihana | ↓↙← A ou C, três vezes | 3, 8, 8 |
| 311 Shiki Tsumagushi | →↓↘ B ou D | 5 |
| 212 Shiki Kototsuki In | →↘↓↙← B ou D | 16 |
| Kuzukaze | →↘↓↙←→ A ou C, perto | 0 (vira o adversário) |
| **Super:** Kin 1211 Shiki Yaotome | ↓↘→↘↓↙← A ou C | 30; MAX 35 |
| **Super:** Ura 108 Shiki Yasakazuki | ↓↙←↙↓↘→ A ou C | 20; MAX 20 |

O dano é o que `tools/test_moves.py` mede na distância do teste, de uma barra de 100; nos golpes em sequência inclui o que os anteriores tiraram. Os valores por acerto vêm da vida lida no original durante as capturas.

## Medidor, supers e MAX

- A barra de baixo mostra a carga e os estoques (até 3). Ela enche ao acertar, apanhar, acertar a defesa e soltar especiais.
- Um super gasta 1 estoque. Com o MAX ligado (SELECT, 1 estoque, 600 quadros, +25% de dano), o super sai na versão MAX e encerra o modo. Ou seja: super MAX = 2 estoques.
- O começo de um super apaga o cenário e mostra o clarão e o círculo de energia, como no original.
- O Yasakazuki prende quem é atingido numa poça de fogo: 10 perdas de 2 pontos e depois a queda. No MAX muda a coluna de chamas, não o dano; as capturas do original também tiram 2 por vez nas duas versões.

## Acertos

Cada golpe tem as janelas e as caixas de ataque lidas da memória do original (campo `0x90` da estrutura do lutador); nas chamas e no projétil vale a caixa da imagem na tela. O corpo atingido é uma caixa simples (±16 px, 88 px em pé, 58 agachado), não a original. As reações são leve (16 quadros), forte (24), queda, lançamento e preso no fogo; as de fogo pintam a vítima de laranja (Kyo) ou roxo (Iori). Acertos congelam os dois por 6 ou 9 quadros (4 no fogo, 5 na defesa, 0 nas sequências automáticas). A defesa anula golpes normais e deixa passar 1/8 do dano dos especiais, sem matar. Arremessos não têm defesa. Há um som por vez: a voz de um golpe não é cortada pelo impacto dele.

CPU: aproxima-se, alterna golpes normais e especiais, usa super quando tem estoque, continua parte das sequências que acertaram e defende em 3 de cada 5 segundos. É vencível (os testes vencem 2 a 0 e viram 2 a 1).

Relógio de 60 s (um segundo a cada 60 quadros de luta). Fim de round por KO ou tempo; em tempo esgotado vence quem tem mais vida, empate favorece a CPU. Dois rounds vencem a partida. A arena tem 768 px em todos os cenários; carros, animais e o primeiro plano não afetam a luta. A câmera anda no máximo 8 px por quadro e espera a coluna do cenário chegar à VRAM.

Fora do escopo: modos Advanced/Extra e times, 2P, fuga de arremesso, contragolpe na defesa, guard crush, desmaio, caixas de corpo originais. Ver `RISKS.md`.

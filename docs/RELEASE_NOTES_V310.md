# Notas da versão v3.1.0

### 🥊 Supers de vários hits agora prendem o adversário até o fim

No arcade, quando um super de vários golpes acerta o primeiro hit, o adversário
fica preso na sequência até o último. No port ele era empurrado ou arremessado
para longe já no primeiro contato e escapava do resto — um super que deveria
acertar dez golpes acertava um ou dois.

Agora funciona como no arcade, para **todos os personagens**, inclusive os
exclusivos do port. Alguns exemplos do antes → depois:

| Super | Hits antes → depois |
|---|---|
| Ralf — Galactica Phantom (ralf 59) | 2 → **28** |
| Ralf — Vicious Vulcan Punch MAX | 2 → **23** |
| Kim — Hou'oh Kyaku MAX | 1 → **22** |
| Robert / Mr. Karate — Ryuuko Ranbu | 6 → **26** |
| Choi — Shin! Chouzetsu Tatsumaki | 15 → **28** |
| Chun-Li — Kikoshou | 7 → **20** |
| Chris — Chain Slide Touch | 1 → **15** |

No total, **90 supers** passaram a acertar mais golpes.

- O adversário acompanha o atacante durante a investida; num canto do cenário
  é o atacante que recua, sem atravessar quem está encurralado.
- O *knockdown* acontece só no último contato, como no arcade.
- Os contatos do meio da sequência têm pausa de impacto curta, mantendo o
  ritmo original dos supers.

### ⚖️ Dano equilibrado

Com todos os hits agora acertando, alguns supers passariam a tirar uma barra
inteira de energia. Para manter o equilíbrio do jogo, **nenhum super tira mais
do que tirava antes desta versão nem mais de meia barra** (o que for maior).
16 supers tiveram o dano por golpe ajustado; os demais ficaram como estavam.

### ✅ Verificação

- **358 de 362** supers capturados e verificados nos **58 personagens**
  (os 39 do arcade + os 19 exclusivos do port). As exceções são golpes sem
  dano por design (a captura exige queda de HP).
- Auditoria quadro a quadro: **233 sequências** com o adversário preso
  corretamente até o último hit.
- Nenhum super que funcionava antes deixou de funcionar.

### 📦 Como jogar

Baixe os três arquivos e deixe todos na mesma pasta, com os nomes como estão:

- `kof98-snes.sfc`: o jogo;
- `kof98-snes.msu`: os dados MSU-1 (elenco completo e vídeos). Ele também mudou
  nesta versão, então troque junto com o `.sfc`;
- `kof98-snes-1.pcm`: as vozes do arcade na abertura.

Use um emulador com suporte a MSU-1. Sem o `.msu`, o jogo roda com o elenco
reduzido. Sem o `.pcm`, a abertura toca só a música, sem as vozes.

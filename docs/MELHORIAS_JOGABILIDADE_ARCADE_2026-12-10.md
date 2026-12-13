# Próximo release: jogabilidade fiel ao arcade

Documento de planejamento. Base: ROM **3.5.6**. O que já está na ROM e o que
falta ficam na [seção 11](#11-estado-da-implementação-12122026).

**Objetivo:** quem joga KOF '98 no arcade deve fazer no port, com os mesmos
comandos, os mesmos atalhos, combos e death combos. Os personagens do port
também devem ter liberdade para criar combos novos.

**O release só termina com o vídeo da [seção 10](#10-entrega-final-obrigatória-o-vídeo):**
o port reproduzindo perfeitamente todos os combos e death combos dos vídeos.

## 1. Resumo

| Pergunta | Resposta na ROM 3.5.6 |
| --- | --- |
| Quantos dos 44 atalhos do vídeo saem completos? | **0** (em 10 o super sai, mas perde algum golpe do meio) |
| Quantos comandos de super do arcade soltam um super? | **53 de 84**; os outros 31 soltam outro golpe |
| Por que o atalho falha? | O especial curto "rouba" o botão do meio |
| Por que o death combo falha? | Agarrão não pega em hitstun, vítima caindo é intocável, o golpe empurra demais e faltam golpes de comando |

As cinco mudanças que mais destravam combos, em ordem:

1. **Regra da direção final** (J1): `↓↘→` e depois `←`, `↓` ou neutro + botão
   deve dar o golpe normal, sem perder a meia-lua já feita.
2. **Comandos de super iguais aos do arcade** (J2).
3. **Janela de comando que não corre durante o hitstop** (J3).
4. **Cancelamentos do arcade** (C1 a C4): golpes fracos em cadeia, golpes de
   comando e todos os supers.
5. **Agarrão em hitstun, empurrão e juggle do arcade** (D1 a D4).

## 2. Fontes

Vídeos em `melhorias_jogabilidade/` (todos recuperados em 12/12/2026):

| Arquivo | Duração | Conteúdo | Uso |
| --- | --- | --- | --- |
| `kof98-input-shortcuts.mp4` | 8:36 | 44 atalhos: combo clássico em cinza e atalho colorido, comando e contador na tela | Tabela da seção 4 |
| `kof98-atalhos-combos.mp4` | 8:24 | Aula com Kyo e Iori; mostra entrada e dano na tela | Regras da seção 3 e danos da seção 7 |
| `kof98-comandos-atalhos.mp4` | 23:00 | Aula narrada, 1ª parte | Regras da seção 3 |
| `kof98-comandos-atalhos_2.mp4` | 20:28 | Aula narrada, 2ª parte | Regras da seção 3 |
| `kof98-comandos-atalhos_3.mp4` | 26:46 | Aula narrada, 3ª parte: Yashiro, Chris, Yamazaki, Mary, Heavy D! e Omega Rugal | A53–A63 (seção 4) |
| `kof98-comandos-atalhos_4.mp4` | 21:01 | Respostas a comentários | Dicas V01–V09 (seção 2.1) |
| `kof98-comandos-atalhos_5.mp4` | 21:33 | Respostas a comentários | Dicas V10–V12 |
| `kof98-comandos-atalhos_6.mp4` | 18:48 | Respostas a comentários | Dicas V13–V17 |
| `kof98-death-combos.mp4` | 8:56 | 50 death combos | Tabela da seção 6 |

O que foi feito com eles: legendas lidas quadro a quadro, death combos vistos a
4 quadros por segundo, áudio transcrito localmente.

As partes 4 a 6 não são aula narrada: são respostas a comentários. O cartão do
comentário fica sobre o jogo e o autor demonstra a resposta — e às vezes mostra
que o inscrito errou. Para esta revisão os cartões foram lidos quadro a quadro
(OCR) e o áudio foi transcrito (`tools/transcribe_lessons.py`; saída em
`melhorias_jogabilidade/transcricoes/`). O veredito abaixo é o do vídeo, não o
da cartela.

### 2.1 O que as partes 4 a 6 acrescentam

| ID | Vídeo | Autor | O que a cartela diz | Veredito no vídeo | Onde encaixa |
| --- | --- | --- | --- | --- | --- |
| V01 | _4 0:36 | @Thomas7rbano13 | Joe: `C \| ↓↘→+B \| ←+A` substitui a meia-lua pra trás; valeria para Robert, Iori, Mary e Rugal | **Refutada.** Não sai no 98 (1:40–1:47). É atalho do **97** ("diagonal, trás, baixo e frente", 2:03) e nem na 2002 funcionou (2:19) | caso negativo N5 |
| V02 | _4 0:36 | @Thomas7rbano13 | Depois de `→→`, soltar o manche ao chegar perto e fazer o atalho | **Confirmada** (2:35–3:26): correndo, o `↓↘→+A` vira o golpe da corrida; soltando tudo perto, o atalho funciona | seção 9; J1 |
| V03 | _4 3:44 | @Thomas7rbano13 | A variante V02 vale para combos que precisam de `C`/`D` + comando + meia-lua pra trás | **Confirmada** com Iori, Rugal, Takuma, Blue Mary, Robert, Yuri e Joe | R1; A08–A10 |
| V04 | _4 4:23–8:50 | @RetrofightArena e @Thomas7rbano13 | Quatro combos básicos do Brian | **Quase todos:** o 1º só fecha com um hit da cabeçada; o 2º (corrida + `C` de perto) e o 3º saem; o 4º só fecha com a barra estourada | C2/C3; D36 |
| V05 | _4 9:00–11:50 | @silviosanchespro6778 | Quatro combos do Daimon | **Parcial:** só o 1º (`C` de perto, `↘+C`, giratória) sai. Os outros o autor não consegue reproduzir | A05; D02 |
| V06 | _4 13:32 | @kyo_sakanagi | Kyo: meia-lua com chute e meia-lua com soco, segurando a diagonal `↘` pra não sair golpe errado | **Parcial:** o soquinho sai, mas ele não emenda o especial | R2 |
| V07 | _4 19:04–20:18 | @ChuKiNoiA | Kyo: manter o `B` apertado, `↓↙←+A` (só o A), repetir `↓↙←+A` soltando o B | **Confirmada:** ele aceita o desafio e fecha o combo | A01, A45; J8 |
| V08 | _4 14:31–15:13 | @GAMEGENERATIONSGG | Dá para fazer golpe normal durante o especial se o comando do normal estiver dentro do comando do especial; vale para corrida e pulo | **Confirmada** e demonstrada com a Vice (`→↘↓↙←`, corrida, `→↘↓↙←+K`) | R1/R2; seção 5 |
| V09 | _4 15:35–18:20 | @FlipperWorld | Clark: correr e agarrar no especial na distância de uma rasteira; personagens que não cancelam chute fraco em especial | **Parcial:** a corrida + agarrão funciona (feita com a Vice); a parte da Chizuru ele não entende nem reproduz | A17; D12; C3 |
| V10 | _5 14:07–15:10 | @francibergmendes | Universal: `↓+B \| ↓↘→↓↘→+A` **segurando A** → chute fraco, soco fraco em pé e o "mortal" (demonstrado com a Yuri) | **Confirmada:** "realmente funciona!" | J8; seção 3; catálogo A64 |
| V11 | _5 9:28–11:05 | @palestra | O atalho do Joe vale para o Kyo, menos contra agachado; a magia do Kyo não sai após a rasteira de chute fraco | **Confirmada.** O inscrito Tony simplifica: rasteira, `↓↘→+A`, rasteira, `↓↘→+A` e o especial, sem segurar nada | seção 3 (Kyo) |
| V12 | _5 2:03–8:00 | @ReneeMichel e outros | Atalho para os pisões do Kim ("soco forte e piso em sequência") | **Confirmada, mas é bug:** `↓↓+K`, o atalho `↓,←,→` de recuperação, e sem barra o Kim volta rápido; dentro do bug os normais voltam a funcionar e o pisão repete. Ele só consegue 2 hits | seção 9 (bug); C3 |
| V13 | _6 10:00–11:00 | @powerrangerCLT | Chang: cancelar o giro da bola apertando rápido | **Confirmada:** qualquer soco repetido gira a bola; os **quatro botões juntos** cancelam, e dá para repetir | J2 (Chang); C3 |
| V14 | _6 11:01–14:02 | três inscritos | Chris: ficar agachado evita o empurrão; o combo depende da hurtbox e da altura da voadora | **Confirmada:** o `↓+A` no lugar do `A` em pé mantém o alcance; tirando o `→+A` pega em todos; contra Shermie não pega e a altura da voadora muda o resultado | D4, D6; C5; A59 |
| V15 | _6 0:30–2:00 | @dougies1818 | Atalho do Nicolai (2002 UM): meia-lua pra trás, toque pra frente e soco, depois meia-lua pra frente e soco | **Funciona, mas não comba:** o Horis sai e é cancelado no especial, e não pega nem em counter | R4; A46 |
| V16 | _6 15:33–17:49 | @JeffMalkaviano | Yamazaki: variação do especial com várias facadas | **Confirmada:** o especial tem 4 fases com barra normal e 4 com a estourada (7 golpes distintos) | C2 |
| V17 | _6 2:02–8:58 | @MannyVerso | Easter egg do casal de bicicleta no cenário do Japão | **Confirmada** com a tradução das 4 falas (Takeshi e Mika), sem relação com combate | seção 9 (extra) |

O que só se ouve no áudio, sem cartela:

- **Brian (4:23–8:50):** a voadora com chute forte tira mais que a cabeçada; e o
  especial de duas meias-luas pra frente pode ser quebrado no meio —
  `↓↘→`, toque pra trás, chute forte, `↓↘→`, chute — para pegar 5 hits em vez
  de 2–4.
- **Terry alternativo (8:46–9:24):** voadora, soco forte, soco fraco,
  `↓↘→+K`, carregando `↓` desde o golpe anterior, e `↑+P` no fim: 10 hits. É o
  único combo que ele conhece desse Terry (personagem só do port).
- **Leona (11:07–12:35):** `↓+B` fraco e `↑+P` dão 2 hits, com tempo exato —
  rápido demais ou o adversário defende.
- **Daimon (19:22–20:20):** o infinito do 96 não existe no 98; com tempo exato
  saem três repetições de anti-aéreo + rolada, depois não prende mais.
- **Vice (14:44–15:31):** `↓+B`, `↓+B`, `→↘↓↙←+B` — o primeiro `↓↘→` conta como
  metade do comando pra trás.
- **Chizuru (16:59–17:40):** não cancela `↓+B` em `↓↘→+A`.

Consequências para o plano:

1. **Nada de implementar a V01.** Ela não existe no 98; é o caso negativo
   N5, e o catálogo não tem entrada para ela.
2. **A V10 é a regra nova de verdade.** `↓+B` + `↓↘→↓↘→+A` segurando o botão
   vale para todo personagem com super de duas meias-luas; é o mesmo mecanismo
   da V07 (o especial sai na soltura) e fecha a J8.
3. **A V02/V03 e a V08 são a mesma família:** o atalho sobrevive à corrida e ao
   pulo desde que o comando do normal caiba no comando do especial. Entra na
   J1 como caso de teste, não como exceção.
4. **A V12 é bug.** O port não deve copiar; só entra na seção 9 se o objetivo
   for reproduzir o arcade byte a byte.
5. **V15 mostra o limite:** comando que sai e não comba é diferente de comando
   que não sai. O teste do port precisa separar as duas coisas.

**Como ler a confiança dos dados:**

- **[ROM]** medido na ROM 3.5.6 com o Snes9x headless.
- **[código]** lido no código ou nas tabelas geradas; não executado.
- **[vídeo]** visto ou ouvido nos vídeos.
- **[medir]** precisa ser medido no arcade (MAME) antes de implementar.

**Botões:** o texto usa os do arcade.

| Arcade | Golpe | Pad do SNES |
| --- | --- | --- |
| A | soco fraco | Y |
| B | chute fraco | B |
| C | soco forte | X |
| D | chute forte | A |

Nas tabelas, `|` separa um golpe do outro. Quase toda sequência de direções vai
numa só linha: `↓↘→+A`.

## 3. Como o arcade lê os comandos

Todos os atalhos vêm da mesma ideia: **fazer a primeira metade do super antes do
golpe normal e só a segunda metade depois**. Cinco regras tornam isso possível.

| # | Regra do arcade [vídeo] | Exemplo | Port 3.5.6 |
| --- | --- | --- | --- |
| R1 | O botão no meio não apaga as direções já feitas | `↓↘→←+C \| ↓↘→+A` = C e super | Histórico não é apagado, mas R2 impede o uso |
| R2 | Mudar ou soltar a direção antes do botão evita o especial: `←`, `↓` ou neutro | `↓↘→`, solta, `+C` = C normal | **Não.** O especial sai sempre [ROM] |
| R3 | Segurar um botão bloqueia especiais e supers; golpe de comando continua saindo. Também bloqueia corrida e superpulo | `C(segura) \| ↓↘→+A` = C e →+A | **Não existe** [código] |
| R4 | Existem comandos alternativos | `→↓→+P` = Shoryuken; `↓↙←↓↙←→+P` = Orochinagi | Só parte deles |
| R5 | Uma meia-lua sem golpe associado serve de primeira metade | Kyo: `↓↙←+D` não tem especial | Depende da tabela; o Kyo do port tem golpe ali |

Detalhes ouvidos nos vídeos que viram casos de teste:

- **Neutro evita agarrão:** com Kensou e Ralf, soltar o direcional antes do
  botão dá o golpe de perto sem virar arremesso.
- **Daimon:** `→↘↓↙←` + `↘+C` dá o C agachado e ainda completa o super.
- **Kyo e Benimaru:** quebrar com `↓` gera rasteira; para golpe em pé, use `←`.
- **Leona:** `↓↘→↗↑+D | →↘↓↙←+C` só funciona com o direcional terminando
  **reto para cima**.
- **Kensou:** o Senki Hakkei só sai perto; a cadeia fraca não pode afastar
  demais.
- **Terry:** o Power Geyser aceita `↓←→+P`, sem diagonais. O `↓` pode ficar
  segurado pelo tempo que o jogador quiser.
- **Ralf:** `↓↘→`, solta, `+C | ↓↙←+A` dá o C em pé e o super.

As partes 4 a 6 (seção 2.1) confirmam R1, R2 e R3 fora da aula, acrescentam uma
variação e derrubam outra:

- **Botão segurado até a soltura (V07, V10), confirmado:** o especial não sai
  enquanto o botão está apertado; ele sai quando o botão é solto, o que deixa o
  normal do meio passar. É o outro lado da R3.
- **Atalho com corrida (V02, V08), confirmado:** correndo ou pulando, o normal
  só sai se o comando dele couber no comando do especial; soltar o manche perto
  do adversário devolve o atalho.
- **Redução `←+A` (V01), refutada:** não vale no 98. O vídeo testa e mostra que
  é atalho do 97. A meia-lua tem de ser completa.

## 4. Os atalhos e o que o port faz hoje

Os 44 atalhos do vídeo de atalhos (`kof98-input-shortcuts.mp4`) foram testados
na ROM 3.5.6 com **20 variações de tempo**: 2 ou 3 quadros por direção, 1 a 16
quadros entre golpes, soltando ou segurando a direção. Distância de 26 px,
adversário Kyo parado, medidor cheio. Os atalhos A45–A63 entraram depois, com o
catálogo (`tools/arcade_shortcuts.py`).

"Super" é quantas das 20 vezes o super saiu. **Nenhum saiu completo.** Os 20
tempos não esgotam todas as possibilidades, mas a causa da falha aparece em
todos.

| ID | Vídeo | Personagem | Atalho | Super | O que sai no port |
| --- | --- | --- | --- | --- | --- |
| A01 | 0:18 | Kyo | `↓+B \| ↓↘→↓+A \| ↓↘→+A` | 7 | Super sem o ↓A, ou Aragami |
| A02 | 0:29 | Kyo | `↓↘→←+C \| ↓↘→+A` | 0 | C some, ou vira Dokugami |
| A03 | 0:40 | Benimaru | `↓↘→←+D \| ↓↘→+A` | 0 | Especial de `↓↘→+D` |
| A04 | 0:48 | Benimaru | `↓+B \| ↓↘→↓+B \| ↓↘→+A` | 4 | Super sem o 2º ↓B, ou especial de `↓↘→+B` |
| A05 | 0:59 | Daimon | `→↘↓↙←+C \| →↘↓↙←+A` | 18 | Super sem o C, tirando só 1 de vida |
| A06 | 1:11 | Terry | `↘+B \| ↘+A \| ↘+C \| ↘↓↙←→+A` | 0 | Burning Knuckle no lugar do Power Geyser |
| A07 | 1:23 | Joe | `↓+B \| ↓+B \| ↓↘→+A \| →↘↓↙←+A` | 19 | Super por `↓↙←+A`; faltam o 2º ↓B e o A |
| A08 | 1:36 | Joe | `C \| ↓↘→+B \| →↘↓↙←+A` | 8 | Super sem o →+B, que não existe no port |
| A09 | 1:47 | Ryo | `↓+B \| ↓+B \| ↓↘→+A \| ↓↘→+A` | 0 | Ko-Ou Ken |
| A10 | 1:59 | Robert | `C \| ↓↘→+B \| →↘↓↙←+A` | 0 | Só o C; falta o →+B |
| A11 | 2:12 | Yuri | `↓+B \| ↓↘→+A \| →↘↓↙←+B` | 0 | Ko-Ou Ken |
| A12 | 2:23 | Yuri | `↓↘→↓+C \| ↓↙←+B` | 0 | Ko-Ou Ken forte |
| A13 | 2:33 | Yuri | `↓+B \| ↓↘→+A \| ↓↘→+A` | 0 | Ko-Ou Ken |
| A14 | 2:43 | Leona | `↗ \| ↓↘→+D \| →↘↓↙←+C` (ar) | 0 | Pulo + D e, no chão, Moon Slasher |
| A15 | 2:51 | Leona | `↓↘→↗↑+D \| →↘↓↙←+C` | – | Não testado |
| A16 | 3:01 | Ralf | `↓↘→↓+C \| ↓↙←+A` | 0 | Vulcan Punch |
| A17 | 3:16 | Clark | `→↘↓↙←+C \| →↘↓↙←+A` | 0 | Especial de `↓↙←+C` |
| A18 | 3:29 | Kensou | `↓+B \| ↓↘→↓+A \| ↓↘→+A` | 15 | Super sem o ↓A |
| A19 | 3:40 | Kensou | `↓↘→+D \| →↘↓↙←+D` | 0 | Especial de `↓↘→+D` |
| A20 | 3:51 | Chin | `↓+B \| ↓↘→+B \| ↓↘→+C` | 0 | Especial de `↓↘→+B` |
| A21 | 3:59 | Chin | `↓↘→←+C \| ↓↘→+C` | 13 | Super sem o C |
| A22 | 4:08 | Chizuru | `↓+B \| ↓↙←↓+A \| ↓↘→+A` | 0 | Especial de `↓↙←+A` |
| A23 | 4:19 | Chizuru | `↓↘→+D \| ↓↘→+B` | 14 | Super sem o D |
| A24 | 4:30 | Mai | `↓+B \| ↓↙←+A \| ←↙↓↘→+B` | 0 | Ryuu Enbu |
| A25 | 4:41 | Mai | `↓↙←↓+C \| ↓↘→+B` | 0 | Ryuu Enbu forte |
| A26 | 4:50 | King | `↓↙←+D \| ↓↙←+B` | 0 | Especial de `↓↙←+D` |
| A27 | 5:02 | Kim | `↓+B \| ↓+A \| ←→+B` | 0 | Só o ↓B, ou especial de `↓↓+B` |
| A28 | 5:16 | Kim | `↓↘→+C \| ↓+B \| ←→+B` | 0 | Especial de `↓↓+B` |
| A29 | 5:30 | Choi | `↓+B \| ↓↘→↓+A \| ↓↙←+B` | 0 | Outro especial |
| A30 | 5:40 | Yashiro | `↓+A \| ↓↘→↓+A \| ↓↘→+A` | 0 | Especial de `↓↘→+A` |
| A31 | 5:51 | Yashiro | `↓+A \| →↘↓+A \| ↓↙←→+A` | 0 | Especial de `→↘↓↙←+A` |
| A32 | 6:02 | Shermie | `→↘↓↙←→+C \| →↘↓↙←+A` | 0 | Outro golpe (estado 7225), sem o C |
| A33 | 6:16 | Yamazaki | `↓+A \| ↓↘→↓+A \| ↓↘→+A` | 14 | Super sem um dos ↓A |
| A34 | 6:30 | Mary | `↓+B \| ↓↘→↓+A \| ↓↘→+B` | 0 | Outro especial |
| A35 | 6:43 | Billy | `↓+B \| ↓↘→+B \| ↓↘→+A` | 0 | Especial de `↓↘→+B` |
| A36 | 6:53 | Iori | `↓+B(segura) \| ↓+A \| ↓↘→+A \| solta B \| →↘↓↙←+A` | 0 | Yami Barai |
| A37 | 7:06 | Iori | `C(segura) \| ↓↘→+A \| solta C \| →↘↓↙←+A` | 0 | Yami Barai ou Aoi Hana |
| A38 | 7:20 | Mature | `↓+B \| ↓+B \| ↓↘→+A \| ↓↘→+A` | 0 | Especial de `↓↘→+A` |
| A39 | 7:31 | Takuma | `↓+B(segura) \| ↓+A \| ↓↘→+A \| solta B \| →↘↓↙←+A` | 0 | Ko-Ou Ken |
| A40 | 7:46 | Takuma | `C(segura) \| ↓↘→+A \| solta C \| →↘↓↙←+A` | 4 | Super sem o →+A |
| A41 | 7:59 | Heavy D! | `↓+B \| ↓+B \| ↓↙←↓+A \| ↓↘→+A` | 0 | Especial de `↓↙←+A` |
| A42 | 8:10 | Lucky | `↓+B \| ↓↘→↓+B \| ↓↘→+A` | 0 | Especial de `↓↘→+B` |
| A43 | 8:20 | Rugal | `↓+B \| ↓+A(segura) \| ↓↘→+B \| solta A \| →↘↓↙←+A` | 0 | Especial de `↓↘→+B` |
| A44 | 8:29 | Shingo | `↓↘→←+C \| ↓↘→+A` | 0 | Especial de `↓↘→+C` |

Cada atalho tem no vídeo a **versão clássica** do mesmo combo. Ela também deve
funcionar: o atalho é um caminho a mais, não um substituto.

Combos adicionais, vistos nas aulas:

| ID | Combo | Observação |
| --- | --- | --- |
| A45 | Kyo: `↓↙←+D \| ←↙↓↘→+C` | C e D em pé com Orochinagi |
| A46 | Kyo: `↓+B \| ↓↙←↓↙←+C \| →+C` | Rasteira fraca, C e Orochinagi pelo comando alternativo |
| A47 | Kyo: voadora, depois A02 | Tira mais de 50% da vida |
| A48 | Terry: `↓+B \| ↓↘→↓+A \| ↓↘→+K` | High Angle Geyser |
| A49 | Ralf: `↓↘→`, solta, `+C \| ↓↙←+A` | Usa o neutro para quebrar |
| A50 | Kensou: `↓↘→`, solta, `+D \| →↘↓↙←+D` | Colado no adversário, sem virar arremesso |
| A51 | Chin: `B \| ↓↘→+B \| ←↙↓↘→+C` | Dois chutes fracos em pé e super |
| A52 | Clark: voadora, depois A17 em MAX | Dano alto |

Os atalhos da **3ª parte** (`kof98-comandos-atalhos_3.mp4`) entraram no catálogo
como A53–A63 e ainda não estavam nesta tabela:

| ID | Personagem | Atalho | Observação |
| --- | --- | --- | --- |
| A53 | Joe | `↓+B \| ↓+B \| ↓↘→↓+A \| ↓↘→+A` | Super curto depois das duas rasteiras |
| A54 | Ryo | `↓+B \| ↓+B \| ↓↘→+A \| →↘↓↙←+A` | Em MAX |
| A55 | Chizuru | `↓↘→`, solta, `+D \| ↓↘→+B` | O `D` sai com o direcional solto |
| A56 | Choi | `D` no ar \| `↓+B` \| `↓↘→↓+A` \| `↓↙←+B` ou `+D` | Em MAX; 31 hits na aula |
| A57 | Choi | `↓+C \| ↓↘→→↘↓↙←+B` | 15 hits |
| A58 | Yashiro | `↓+A \| ↓+A \| →↘↓↙←→+A` | Super de 1 barra |
| A59 | Chris | `D` (ar) `\| C \| →+A \| ←↙↓↘→+D` | O `→+A` é golpe de comando |
| A60 | Yamazaki | `↓+B \| →↘↓↙←↓+B \| →↘↓↙←+A` | |
| A61 | Mary | `↓+B \| ↓↘→+B \| →↘↓↙←+A` | O `↓↘→+B` é golpe de comando |
| A62 | Heavy D! | `↓+A \| ↓+A \| ↓+A \| ↓↘→↓+A \| ↓↘→+A` | |
| A63 | Omega Rugal | `↓+B \| ↓+A \| ↓↘→+B \| →↘↓↙←+A` | `↓+A` segurado; o `↓↘→+B` é golpe de comando; solta A antes do super |

As partes 4 a 6 (**respostas a comentários**) trazem duas coisas para o
catálogo, em `tools/arcade_shortcuts.py`:

- **Redução `←+A` (V01):** **não entrou.** O vídeo testa e refuta: o `←+A` sai
  como soco normal no 98. Fica como caso negativo (N5).
- **Botão segurado (V10):** `↓+B | ↓↘→↓↘→+A` com o A apertado e segurado.
  O vídeo confirma e vale para quem tem super de duas meias-luas pra frente.
  Entrou como **A64** (Yuri, que foi quem o vídeo usou para demonstrar).

**Combos e atalhos que não devem pegar.** O arcade tem limites, e o port
deve respeitá-los:

| ID | Combo | No arcade |
| --- | --- | --- |
| N1 | Benimaru: duas rasteiras fracas e Raikouken **sem** MAX | Dá para defender; em MAX combina (12 hits) |
| N2 | Terry: A06 com Power Geyser em MAX | Não pega: a vítima fica longe demais |
| N3 | Kensou: A18 em MAX | Não pega: a vítima fica longe demais |
| N4 | Leona: A15 pulando na diagonal | O V-Slasher não sai |
| N5 | Joe: `C \| ↓↘→+B \| ←+A` (a redução da V01) | No 98 o `←+A` sai como soco normal; é atalho do 97. Medido no port: `test_shortcut_negative_headless.py` |

## 5. O que mudar no controle

### J1. Direção final (prioridade máxima)

**Hoje:** o motor aceita qualquer número de entradas extras entre a última
direção e o botão. Por isso `↓↘→←+C` ainda vale como `↓↘→+C`
(`CmdTry`, `src/engine/fight.asm:7030-7643`). Até com o direcional solto o
especial sai [ROM].

**Mudar para:** o último elemento de direção precisa estar **segurado, ou ter
sido solto há pouquíssimos quadros**, quando o botão é apertado. A tolerância
exata é [medir]. A meia-lua continua no histórico para o super seguinte.

### J2. Comandos de super do arcade

A tabela de comandos do port foi comparada com os comandos originais. Abaixo, os
**31** que hoje soltam outro golpe [código]; o do Terry também foi visto na ROM.

| Personagem | Super | Comando do arcade | O que o port solta |
| --- | --- | --- | --- |
| Kyo | Orochinagi | `↓↙←↙↓↘→+P` | 910 Shiki |
| Terry | Power Geyser | `↓↙←↙→+P` | Burning Knuckle |
| Andy | Chou Reppa Dan | `↓↙←↙→+K` | nada |
| Ryo | Ryuuko Ranbu | `↓↘→↘↓↙←+P` | especial (estado 1400) |
| Ryo | Tenchi Haou Ken | `↓↘→↓↘→+P` | Kohou |
| Robert | Haou Shoukou Ken | `→←↙↓↘→+P` | especial (estado 1100) |
| Yuri | Shin! Chou Upper | `↓↘→↓↘→+P` | Ko-Ou Ken |
| Leona | Gravity Storm | `↓↘→↓↘→+P` | Moon Slasher (no port é com K) |
| Ralf | Bari Bari Vulcan Punch | `↓↘→↘↓↙←+P` | Gatling Attack |
| Athena | Phoenix Fang Arrow (ar) | `↓↙←↙↓↘→+K` | especial (estado 1080) |
| Chin | Gouen Shourai | `↓↘→↘↓↙←+P` | especial (estado 1000) |
| Chizuru | Reigi no Ishizue | `↓↙←↙↓↘→+P` | especial (estado 1000) |
| King | Illusion Dance | `↓↘→↘↓↙←+K` | Venom Strike |
| King | Silent Flash | `↓↙←↓↙←+K` | especial (estado 1400) |
| Mai | Hou'ou no Mai | `↓↙←↓↙←+P` | especial (estado 1050) |
| Kim | Hou'ou Kyaku | `↓↙←↙→+K` | especial (estado 1100) |
| Kim | Hou'ou Tenbu Kyaku (ar) | `↓↘→↓↘→+K` | especial (estado 1200) |
| Chang | Tekkyuu Dai Bousou | `↓↘→↘↓↙←+P` | especial (estado 1000) |
| Chang | Tekkyuu Dai Assatsu | `↓↘→↓↘→+P` | especial (estado 1000) |
| Choi | Hou'ou Kyaku | `↓↘→↘↓↙←+K` | especial (estado 1600) |
| Yashiro | Million Bash Stream | `→↘↓↙←→+P` | especial (estado 2000) |
| Shermie | Shermie Flash | `→↘↓↙←` x2 `+P` | golpe do estado 7225 |
| Chris | Twister Drive | `↓↙←↓↙←+K` | especial (estado 7200) |
| Mary | M. Splash Rose | `↓↘→↓↘→+K` | especial (estado 1100) |
| Billy | Chou Kaen Senpuu Kon | `↓↘→↘↓↙←+P` | especial (estado 1600) |
| Billy | Dai Senpuu | `↓↘→↓↘→+P` | especial (estado 1500) |
| Iori | **Ya Otome** | `↓↘→↘↓↙←+P` | Aoi Hana (no port é `↓↙←↙↓↘→`) |
| Vice | Negative Gain | `→↘↓↙←` x2 `+P` | especial (no port é com K) |
| Heidern | Final Bringer | `↓↘→↓↘→+P` | especial (estado 1100) |
| Heavy D! | D. Crazy | `↓↙←↙↓↘→+P` | especial (estado 1000) |
| Rugal | **Gigantic Pressure** | `↓↘→↘↓↙←+P` | Reppuuken (no port é `↓↙←↙↓↘→`) |

Também corrigir:

- **Iori:** `↓↙←↙↓↘→+P`, que é o Ya Sakazuki, solta o Ya Otome.
- **Custo de 2 barras** onde o arcade cobra 1: Kensou (todos) e Chris
  (Chain Slide Touch).
- **Golpes que só o port tem** podem roubar um atalho do arcade. Exemplo: o Kyo
  do port tem especial em `↓↙←+D`, que no arcade não faz nada (A45). Ao colidir,
  o golpe extra muda de comando.
- Os outros 53 comandos soltam um super, mas é preciso conferir se é o **super
  certo**.

Fontes: `tools/kof98_arcade_moves.json` e os vídeos. Onde as duas discordam
(Million Bash Stream), vale o vídeo até medir no MAME. Antigos comandos do port
podem continuar como atalho extra se não colidirem com nada do arcade.

### J3 a J8. Janela, histórico e botões

| ID | Problema | Mudança | Onde |
| --- | --- | --- | --- |
| J3 | Todo o comando precisa caber em até 29 quadros (20 para muitos supers), e o relógio corre durante os 11 quadros de hitstop | Janela **por direção**, medida no arcade [medir], parada durante hitstop e clarão de super | `CmdScanCap`, `fight.asm:19631`; `input_profiles.json` |
| J4 | Botão no **mesmo quadro** da última direção nunca faz o especial: 3 de 3 falhas [ROM] | Uma entrada pode cumprir direção e botão | `fight.asm:7357`, `7609` |
| J5 | O histórico tem 16 posições e trata a posição 0 como vazia: **1 em 16 comandos some** [ROM] | Contador de entradas separado do índice; ao menos 24 posições | `fight.asm:6943`, `7261` |
| J6 | Depois de ~20 quadros agachado, `↓↘→` deixa de valer [ROM] | O `↓` segurado vale até ser solto | `fight.asm:7291` |
| J7 | O golpe apertado logo após `↓→` se perde enquanto o lutador levanta | Permitir golpe normal nesse estado | `StCUp`, `fight.asm:9737` |
| J8 | Segurar um botão não tem efeito | Regra R3: botão preso bloqueia especial, super, corrida e superpulo, mas não golpe de comando | novo, junto de `PushHist` |

Com 24 posições o histórico passa de 48 para 72 bytes por lutador e não cabe
mais nos `$40` reservados em `$7E4100`: precisa mudar de lugar.

### J9 a J12. Outras diferenças

| ID | Problema | Mudança |
| --- | --- | --- |
| J9 | Segurando defesa enquanto o adversário ataca, `↓↙←` vira golpe normal | Ler especiais também na guarda (`StGuard`, `fight.asm:10451`) |
| J10 | Combinação de dois botões só vale no mesmo quadro | Tolerância de poucos quadros [medir] |
| J11 | `→→` e `←←` também pulam entradas: uma meia-lua pode virar corrida | Exigir toques seguidos |
| J12 | Comandos alternativos incompletos | `→↓→` e `←↓←` já existem; incluir `↓↙←↓↙←→` (Orochinagi) e `↓←→` (Power Geyser, Hou'ou Kyaku) |

## 6. Os 50 death combos

Golpes identificados pela imagem; nomes com "?" precisam ser confirmados no
arcade. "Hits" é o contador no fim.

| Código | Mecânica exigida | Código | Mecânica exigida |
| --- | --- | --- | --- |
| CT | começa em counter hit | CO | depende do canto |
| XU | voadora cruzada (cross-up) | 2S | dois ou mais supers no combo |
| PJ | correr junto com o projétil | EX | vida vermelha: super de graça |
| GC | golpe de comando (`→+A`, `→+B`...) | CF | cadeia de golpes fracos |
| AG | agarrão em hitstun | JG | juggle: acertar no ar |
| LP | repetição (loop) | RF | refletir projétil |

| ID | Vídeo | Atacante × vítima | Sequência | Hits | Exige |
| --- | --- | --- | --- | --- | --- |
| D01 | 0:00 | Kyo × Mature | Super em counter; C; golpes de comando; MAX; Orochinagi SDM | 9 | CT GC 2S EX |
| D02 | 0:10 | Daimon × Billy | Voadora cruzada; →+B?; ↓C; Jigoku Gokuraku Otoshi SDM | – | CT XU AG |
| D03 | 0:21 | Benimaru × Billy | Voadora cruzada; Raijinken no ar; ↓B em cadeia; Raikouken SDM | 13+ | CT XU CF |
| D04 | 0:29 | Andy × Billy | Voadora; C; golpe de comando; Hishou Ryuusei Ken SDM | 9 | CT GC |
| D05 | 0:38 | Terry × Chizuru | Power Geyser em counter; golpes em pé; Power Geyser SDM | 5 | CT 2S EX |
| D06 | 0:44 | Joe × Yamazaki | Screw Upper SDM em counter; corrida, C, →+B, chutes; Bakuretsu Hurricane | 28 | CT GC 2S JG |
| D07 | 0:54 | Ryo × Chris | Haou Shoukou Ken; voadora cruzada com o projétil; C; Ryuuko Ranbu SDM | 26 | CT XU PJ 2S EX |
| D08 | 1:06 | Robert × Chris | Como D07, com golpe de comando | 29 | CT XU PJ GC 2S EX |
| D09 | 1:19 | Yuri × Chris | Como D07; Hien Hou'ou Kyaku SDM | 28 | CT XU PJ 2S EX |
| D10 | 1:28 | Leona × Chin | Brinco-bomba; voadora cruzada com a explosão; C; →+B; Rebel Spark SDM | 5+ | CT XU PJ GC |
| D11 | 1:37 | Ralf × Billy | Pulo curto com ataque; C; Umanori Vulcan Punch SDM | 23 | CT |
| D12 | 1:47 | Clark × Ralf | Voadora; C; →+B; Running Three SDM | – | GC AG |
| D13 | 2:00 | Athena × Billy | Reflete o super do Billy; Psycho Ball; voadora; C; →+B; finalização | 9+ | RF GC |
| D14 | 2:11 | Kensou × Billy | Choukyuudan; voadora; C; golpe de comando; super do dragão SDM | 14 | CT PJ GC |
| D15 | 2:21 | Chin × Billy | Voadora cruzada; C; Gouen Shourai? SDM | 4+ | XU |
| D16 | 2:28 | Chizuru × Billy | Voadora; C; ↓ fraco; C; Tenjin no Kotowari; super; Reigi no Ishizue? | 6+ | CT CF 2S |
| D17 | 2:37 | King × Billy | Super em troca de golpes; voadora; Silent Flash? SDM | 12 | CT 2S EX |
| D18 | 2:46 | Mai × Choi | Super em troca; MAX rápido; voadora; leques; SDM | 7 | CT PJ 2S |
| D19 | 2:55 | Kim × Terry | Hishou Kyaku; chute; pisões; Hou'ou Kyaku SDM | 26 | JG |
| D20 | 3:05 | Chang × Saisyu | Entrada cruzada; Tekkyuu Dai Bousou SDM; segundo super | 19+ | XU 2S |
| D21 | 3:15 | Choi × Chin | Tornado SDM em counter; golpes fracos; Hou'ou Kyaku | 17 | CT CF 2S |
| D22 | 3:26 | Yashiro × Athena | Final Impact carregado SDM em troca; segundo Final Impact na queda | – | CT JG CO 2S |
| D23 | 3:32 | Shermie × Chin | Voadora cruzada; C; →+B; Shermie Carnival SDM | – | CT XU GC AG |
| D24 | 3:43 | Chris × Billy | Voadora cruzada; ↓B em cadeia; A; golpe de comando; super | 12 | XU CF GC |
| D25 | 3:53 | Yamazaki × Brian | 4 repetições de corrida + golpe + Suna-kake; Drill | 10+ | LP AG |
| D26 | 4:03 | Mary × Terry | Rolamento; voadora cruzada; A em cadeia até 21; SDM pegando no ar | 21+ | CT XU CF JG |
| D27 | 4:24 | Billy × Robert | Chou Kaen Senpuu Kon SDM; pulo; C; golpe de bastão; segundo super | 18+ | CT JG 2S |
| D28 | 4:34 | Iori × Billy | **Yuri Ori repetido** em pulo curto cruzado; C; →+A; Ya Otome SDM | 9+ | CT XU LP GC EX |
| D29 | 4:48 | Mature × Terry | Rolamento; voadora cruzada; C; golpes fracos; Nocturnal Lights SDM | 14 | CT XU CF |
| D30 | 4:58 | Vice × Daimon | CD no ar em counter; especial aéreo repetido no canto | 37 | CT JG LP CO EX |
| D31 | 5:10 | Heidern × Athena | Cross Cutter e corrida junto; golpes; Final Bringer? SDM | 6 | CT PJ |
| D32 | 5:22 | Takuma × Brian | MAX rápido; pulo; C; golpes fracos; Ryuuko Ranbu SDM | 20+ | CT CF |
| D33 | 5:35 | Saisyu × Billy | Super no ar? em troca; voadora; C; golpe de comando; Orochinagi SDM | 7 | CT XU GC 2S EX |
| D34 | 5:42 | Heavy D! × Terry | Rolamento; ↓B, ↓A e A em cadeia; forte; super SDM | 28 | CF |
| D35 | 5:57 | Lucky × Mature | Hell Bound em troca; chute; Lucky Driver SDM | 11+ | CT JG 2S EX |
| D36 | 6:05 | Brian × Chang | Big Bang Tackle em counter; especiais em sequência; agarrão | 16+ | CT JG AG EX |
| D37 | 6:18 | Kyo × Athena | Yami Barai; pulos; C; golpes de comando; Orochinagi SDM no canto | 8 | PJ GC JG CO |
| D38 | 6:28 | Shingo × Billy | Super em troca (CRITICAL); ↓ forte; C; segundo super | 4 | CT 2S |
| D39 | 6:37 | Rugal × Billy | Kaiser Wave e corrida empurrando; voadora cruzada; ↓ fracos; chute; Gigantic Pressure SDM | 6+ | CT XU PJ CF |
| D40 | 6:48 | Terry × Choi | Power Wave e corrida junto; voadora com a onda; golpes; Power Geyser SDM | 7+ | CT PJ GC |
| D41 | 6:57 | Andy × Choi | Hishouken e corrida junto; super com o projétil; voadora; golpes; segundo super | 11 | CT PJ GC 2S |
| D42 | 7:08 | Joe × Billy | Hurricane Upper e corrida empurrando; voadora; C; chute; Screw Upper SDM | 12+ | XU PJ GC |
| D43 | 7:16 | Robert × Choi | Haou Shoukou Ken e corrida junto; voadora; C; golpe de comando; Ryuuko Ranbu | 19 | CT XU PJ GC 2S |
| D44 | 7:27 | Yuri × Choi | Haou Shoukou Ken e corrida junto; voadora; C; super SDM | 5+ | CT XU PJ 2S |
| D45 | 7:35 | Mai × Andy | CD em counter; **Shinobi Bachi repetido** no canto; SDM final | 18 | CT JG LP CO 2S EX |
| D46 | 7:47 | Billy × Mary | Chou Kaen Senpuu Kon SDM colado; chute; segundo super | 13 | 2S |
| D47 | 7:55 | Yashiro (Orochi) × Mature | Super carregado em troca; chute; agarrão SDM | – | CT AG 2S EX |
| D48 | 8:06 | Shermie (Orochi) × Billy | Voadora; C; Ankoku Raikou Ken SDM | 6+ | CT |
| D49 | 8:13 | Chris (Orochi) × Yashiro | Chama em counter; voadora; ↓ fraco; super da esfera | 8 | CT JG |
| D50 | 8:22 | Omega Rugal × Brian | Voadora cruzada; ↓B em cadeia; chute; Rugal Execution? SDM | 14 | XU CF |

Os death combos **não foram testados na ROM**: quase todos esbarram nas
mecânicas abaixo.

- **A vítima também age.** Em vários ela ataca, pula, rola ou troca golpe. O
  roteiro de teste precisa comandar os dois lados.
- **D47 a D49** usam as versões Orochi. No port os golpes delas estão misturados
  aos de Yashiro, Shermie e Chris; confirmar quais já existem.

## 7. O que mudar nos cancelamentos e no combate

### Cancelamentos

| ID | Hoje | Mudança | Destrava |
| --- | --- | --- | --- |
| C1 | Golpe normal não cancela em outro normal (`fight.asm:9590`) | Cadeia de fracos do arcade (↓B, ↓B, ↓A, A), por personagem [medir] | CF: 10 death combos e cerca de metade dos atalhos |
| C2 | Quase ninguém tem golpe de comando: só Iori, Rugal, Shingo, Sakura e CJ | Criar os do arcade (`→+A`, `→+B`, `↘+C`...) | GC: 17 death combos |
| C3 | Golpe de comando não cancela em nada | Normal → golpe de comando → especial ou super | GC |
| C4 | O filtro só aceita os estados 48–66 e 85–89 (`fight.asm:7517-7546`); muitos supers estão em 98–121 | Tabela de alvos por personagem | Orochinagi, High Angle Geyser, Screw Upper e outros |
| C5 | Todo normal cancela até o fim, inclusive rasteira e forte de longe | Copiar do arcade quais cancelam e em que quadros | Fidelidade |
| C6 | Golpe de perto usa a mesma animação do de longe (`close_normals.asm`) | Animação e dados próprios | Base de quase todo combo com C |

### Combate

| ID | Hoje | Mudança | Destrava |
| --- | --- | --- | --- |
| D1 | Agarrão nunca pega em hitstun (`fight.asm:11502`), e um toque cedo demais o anula até o fim do golpe (`11445`) | Agarrão **de comando** e super de agarrão pegam em hitstun; o arremesso comum continua não pegando. O gerador já tem o dado: ler o `hitflag` do CNS | AG; atalhos de Daimon, Clark e Shermie |
| D2 | Quem está caindo não pode ser atingido corpo a corpo (`DownedGateFar`, `mrkarate.asm:879`) | Liberar **golpe por golpe**, como no arcade; não abrir para todos | JG |
| D3 | CD em counter não deixa a vítima aberta a juggle | Estado próprio de queda | D30, D45 |
| D4 | Cada golpe empurra de 54 a 69 px, sem atrito (`tools/build_fight.py:11575`, `fight.asm:10318`) | Empurrão com atrito, medido no arcade | Todo combo de 3 golpes ou mais |
| D5 | No canto, o atacante recua de 25 a 36 px por golpe (`fight.asm:11749`) | Recuo do arcade | CO, LP |
| D6 | Voadora forte dá só 9 quadros de hitstun | Valores do arcade | Todo combo que começa em voadora |
| D7 | O empurrão segue o lado para onde o atacante olha, não a posição | Na voadora cruzada, empurrar para o lado certo | XU: 19 death combos |
| D8 | Projétil que acerta dá só 8 quadros de hitstun | Valores do arcade | PJ: 14 death combos |
| D9 | Counter e MAX aumentam também o empurrão (+25%) | Só o dano | CT |
| D10 | Vítima atingida no ar volta a poder agir | Queda até o chão | JG |
| D11 | Todo super termina derrubando | Seguir o arcade | 2S |
| D12 | MAX dura 4 s; o MAX rápido leva ~28 quadros e não combina | Medir e igualar | D18, D32 |
| D13 | Qualquer agarrão pode ser escapado por 12 quadros | Só o arremesso comum | AG |
| D14 | Tontura por contagem (12 golpes), sem força | Valor por golpe | Combos longos |

**Cuidado com D2:** no arcade a maioria dos golpes também **não** acerta quem
está caindo. Liberar geral criaria combos que o original não tem.

### Dano

Medido no modo treino de `kof98-atalhos-combos.mp4`, com Kyo e vida de 103:

| Golpe | Arcade | % da vida | Port (de 200) |
| --- | --- | --- | --- |
| ↓B | 4 | 4% | – |
| C de perto | 8–10 | 9% | 24 (12%) |
| Orochinagi sozinho | 28 | 27% | – |
| Orochinagi como 3º golpe | 24–27 | 23–26% | – |
| C + Mu Shiki | 45–47 | 45% | 76 (38%) |
| ↓B + C + Orochinagi | 40 | 39% | – |

Duas conclusões:

- **O arcade quase não reduz dano em combo.** O Orochinagi perde de 4% a 14% como
  terceiro golpe. O port corta 12,5% no 3º golpe, 25% no 5º e **37,5% do 8º em
  diante** (`fight.asm:11576`). Sem ajuste, alguns death combos podem não matar.
- **No port, o normal tira mais e o super tira menos** que no arcade.

Além disso, o port dá super grátis a qualquer um com menos de 25% de vida; no
arcade isso é do modo EXTRA.

## 8. Fases de trabalho

| Fase | Entrega | Critério para fechar |
| --- | --- | --- |
| **0. Medir o arcade** | Valores [medir] em um JSON: tolerância de comando, hitstun, empurrão, cadeias, golpes de comando, juggle, MAX, dano | Valores dos personagens dos vídeos, medidos no MAME |
| **1. Catálogo executável** | Atalhos e death combos em JSON + teste headless que os executa | O teste roda e mostra a linha de base desta página |
| **2. Controle** | J1 a J12 | Todo atalho solta os golpes na ordem certa |
| **3. Cancelamentos** | C1 a C6 | Os atalhos completam, com hits ligados |
| **4. Combate** | D1 a D14 e dano | Death combos conectam |
| **5. Personagens** | Ajuste um a um, A01–A64, as dicas V01–V17 e D01–D50 | Cada linha com o resultado do arcade |
| **6. Criatividade** | Combos novos (seção 9) | Ao menos 1 combo e 1 death combo por personagem |
| **7. Vídeo final** | Seção 10 | Vídeo completo e aprovado |

Ferramentas que já existem:

- **Port:** `tools/calibration/headless.py` (comandos, memória, vídeo e áudio);
  `boot_select` e `enter_fight` em `tools/test_counter_grab_headless.py`.
- **Arcade:** MAME com 36 savestates em `work/neogeo/states2/kof98/` e scripts em
  `tools/neogeo/`. Faltam savestates de Rugal e Shingo. Hoje os scripts fazem
  **um** comando por vez; a fase 0 precisa estendê-los para sequências.
- **Gravação:** `tools/make_combo_video.py` já monta arcade à esquerda e port à
  direita, com ID, comando e índice de tempos; `tools/arcade_cuts.json` guarda o
  trecho de cada caso e aceita caminho absoluto, então um clipe novo capturado
  no MAME entra sem mexer no código. `tools/capture_sakura_flower_video.py`
  continua sendo o modelo de captura.

Riscos a vigiar:

- **Quadros por segundo:** ler mais comandos custa tempo. Não pode cair abaixo
  dos ~59 fps atuais.
- **Testes antigos:** alguns exigem o comportamento atual, como
  `test_flexible_combos_headless.py` (sem cadeia) e
  `test_input_shortcuts_headless.py` (Ya Otome com `↓↙←↙↓↘→`). Devem ser
  **reescritos**, não apagados.
- **CPU:** com agarrões e cadeias novas, revisar a dificuldade.
- **FIGHTER SCALE = SNES:** empurrão e distâncias têm coluna própria; testar os
  combos nos dois modos.

## 9. Criatividade: combos próprios do port

O port deve permitir que o jogador **invente**. Por isso as mudanças são regras
gerais do motor, e não roteiros prontos para cada combo.

- **Sem trava contra combo longo.** Death combo e loop que o arcade permite são
  bem-vindos. Só se corrige o que trava o jogo ou não tem saída de início neutro.
- **Todos ganham as mesmas regras:** atalhos, segurar botão, cadeia, juggle e
  agarrão em hitstun valem também para quem não aparece nos vídeos, incluindo
  Geese, Krauser, Mr. Big, Eiji, Ryu, Ken, Chun-Li, Sakura, Vega, Kyo Nests, Kyo
  Ash, CJ, John, Jason, Lucia e os demais extras.
- **Meta por personagem:** ao menos 1 combo simples, 1 com super e 1 death combo,
  todos no catálogo e no teste.
- **Busca automática:** um script headless pode testar sequências e listar as que
  ligam. Serve para achar ideias e também infinitos não planejados.
- **Já há um combo de referência para um extras:** o Terry alternativo tem um
  combo de 10 hits visto na aula (seção 2.1), o que serve de piso para o que
  esperar dos outros.
- **Bug do Kim:** o loop de pisão do arcade é glitch, não regra (seção 2.1).
  Reproduzir bug é decisão de produto; a regra geral vale, o glitch não.
- **PRACTICE:** hoje a vida do boneco não baixa, então não dá para ver um death
  combo lá. Incluir a opção de dano real, com dano total e contador.

## 10. Entrega final obrigatória: o vídeo

**No final é necessário criar um vídeo em que o port reproduz perfeitamente todos
os combos e death combos dos vídeos/arcade.** Sem esse vídeo, o release não está
pronto.

**O que mostra**

1. Os **64 atalhos** (A01–A64), nas versões clássica e atalho, e as dicas dos
   inscritos (V01–V17) que virarem atalho no catálogo.
2. Os **50 death combos** (D01–D50), do primeiro golpe ao KO.
3. Os combos criados para os personagens do port (seção 9).

**O que é "perfeitamente"**

- Mesmos golpes, na mesma ordem, sem a vítima sair do combo.
- Mesmo número de hits do arcade. Diferença só com justificativa escrita.
- Death combo termina em **KO**, com a vida da vítima igual à do vídeo no início.
- Só comandos de controle, nos dois lados. **É proibido alterar a memória durante
  o combo**; vida, barra e posição só podem ser preparadas antes do primeiro
  golpe.
- ROM final do release, com o `.msu` do mesmo build, a 60 quadros e com som.

**Formato**

- Lado a lado: **arcade à esquerda, port à direita**, sincronizados no primeiro
  golpe.
- Legenda com ID, personagem e comando, e os botões apertados na tela.
- Gravado por script, para repetir a cada build. Fora do modo PRACTICE, que
  bloqueia o dano.
- Saída sugerida: `work/videos/combos_arcade_vs_port.mp4`, com índice de tempos.

**Aprovação**

- [ ] Atalhos: 64 de 64 (A01–A64), mais as dicas V01–V17 viradas atalho
- [ ] Combos e atalhos N1–N5 confirmados como **não** conectando
- [ ] Death combos: 50 de 50
- [ ] Ao menos 1 combo e 1 death combo criados por personagem do port
- [ ] O teste automático passa com os mesmos roteiros do vídeo
- [ ] Vídeo assistido do começo ao fim e aprovado por Fabio

---

## 11. Estado da implementação (12/12/2026)

Esta seção registra o que já está na ROM da branch `jogabilidade-arcade`.
Serve para retomar o trabalho sem refazer o que foi validado.

### Controle e comandos
- J1: a direção final precisa estar segurada no botão (ou solta há menos de
  5 ticks); quebrar de propósito entrega o normal e mantém o movimento no
  anel para o super seguinte.
- J2: comandos de super do arcade aplicados; 81 de 84 supers disparam super.
  Faltam Mai (Hou'ou no Mai, 214214+A/C), Billy (Chou Kaen Senpuu Kon,
  2363214+A/C) e a variante aérea da Athena — esta última já foi adicionada
  (QCFx2+B/D aéreo, `ARCADE_COMMANDS["athena"]`).
- O matcher aceita diagonais como os dois cardeais (rolar F,DF,D,DB,B completa
  D,DB,B) e corrigiu dois bugs reais: a checagem do elemento anterior do botão
  lia um word (`ct_ei|ct_j<<8`) e o `Y` ficava apontando para o elemento
  anterior, quebrando o atalho "botão + direção no mesmo tick" (DB+A, por
  exemplo). Isso destravou Daimon hcb,hcb+A e vários supers.
- Atalhos HCF/HCB opcionais, DP/RDP clássico e encurtado (teste
  `test_input_shortcuts_headless.py` passa).
- Segurar o botão não repete especiais; normais de comando continuam saindo.

### Combate
- K1: agarrão de comando/super pega vítima em `S_HIT`; o arremesso comum
  (sid 74) continua não pegando. Bit6 do byte de distância no CmdTab.
- K3: CD em counter marca a vítima (`CDJUGGLE`, lado 0/1) e mantém a janela
  de juggle aberta durante `S_HIT`/`S_DOWN`, até levantar. Testado com
  crB acertando a vítima caída (155→143).
- K4: empurrão com atrito 13/16; alvo 29 px (leve) e 63 px (forte), medidos
  no MAME (`work/neogeo/arcade_combat_baseline.json`).
- K7: o empurrão usa a posição relativa (vítima − atacante), não o facing;
  voadora cruzada empurra para o lado certo.
- K9: counter/MAX só aumentam o dano (+25%); o empurrão não é mais
  multiplicado por 1,25 (verificado: dano 24→30, VX igual).
- K10: vítima atingida no ar, ao fim do hitstun, entra em `S_DOWN` e cai até
  o chão (em vez de voltar a agir no ar).
- C1: cadeias fracas A→A e ↓B→↓B/↓A/A no acerto; normais são de um golpe só
  (latch `F_NORMHIT`).
- C7: especial conectado cancela em super (85–89) via
  `CmdTrySuperCancel` em `StSpecial`/`StAirSpec`; o scan não pode cair em
  outro especial nem em normal.
- O `CancelGate` aceita `F_NORMHIT` além de `F_HITDONE`: o re-arme do normal
  de perto limpa `F_HITDONE` 4 ticks depois e fechava a janela de cancelamento
  (Sakura/Chun-Li).

### Testes headless que passam
`test_arcade_grab_hitstun_headless`, `test_arcade_light_chains_headless`,
`test_shortcut_negative_headless`,
`test_counter_grab_headless`, `test_mary_grab_headless`,
`test_mature_vice_grabs_headless`, `test_projectile_speed_combo_headless`,
`test_cancel_headless`, `test_flexible_combos_headless`,
`test_input_shortcuts_headless`, `test_super_shortcuts_headless`,
`test_air_juggle_headless`, `test_air_throw_headless`, `test_combo_reset_headless`.

Vários testes antigos ainda usam esperas de 2–3 ticks e falham por timing do
harness (a captura de pad do core entrega o aperto ~5 quadros depois em alguns
pontos); devem ser reescritos com holds de 4–6 ticks, não apagados.

### Ainda falta
- C2/C3: golpes de comando do arcade (`→+A`, `→+B`, `↘+C`...) para todo o
  elenco e o cancelamento deles.
- C6: animação/dados próprios do normal de perto.
- K2: liberar OTG/juggle golpe a golpe conforme o arcade (hoje só Iori 87/88,
  CJ crC e a janela de CD em counter).
- K11–K14: knockdown dos supers, duração do MAX, escape do arremesso, tontura
  por dano.
- Mai/Billy: os dois supers restantes.
- Catálogo dos 50 death combos em `tools/kof98_death_combos.json` e o
  runner `tools/test_arcade_death_combos_headless.py` (valida a estrutura e,
  com `--require-scripted`, vira o portão do release).  Falta preencher os
  `inputs` de cada combo a partir da captura do arcade.
- K13 (escape só do arremesso comum) foi tentado e revertido: o gate quebrou
  o release do Goodnight/face-lock e do back throw.  Reimplementar com uma
  tabela por estado em vez de comparar o estado do dono no meio do bind.
- C2/C3 e K2: validar por personagem, não só um caso por mecanismo.
- Billy Chou Kaen Senpuu Kon: rota confirmada (sids 64/66, teste
  `test_arcade_mai_billy_headless.py`); hits e animação contra o MAME ainda
  não conferidos (afeta D27/D46).

**Hits contra o arcade (`tools/neogeo/arcade_replay.py`,
`tools/compare_contacts.py`):** na revisão de 13/12 os states 1P e 2P foram
gerados de novo (`work/neogeo/states2` e `states3`), os 62 atalhos resolvidos
por `tools/solve_shortcuts.py` foram tocados no MAME (variação de ±4 quadros por
golpe) e **59 de 62** puderam ser comparados — A43, A44 e A63 seguem sem
savestate (Rugal, Shingo, Omega Rugal). Em 45 o contador não quebrou. Em **20 o
arcade fechou o combo com o mesmo número de quedas do port (±2)**; os outros 39
ainda não reproduzem (1–2 hits ou contador quebrado) e precisam de busca de
entradas no próprio MAME. O A21 é caso à parte: o arcade fecha 10 hits com o
contador em 16, e o port faz 16. "Quedas" = vezes que a vida baixou; o contador
do arcade (`0x1084B0`) é maior porque alguns hits tiram 0 de vida (aula do A11:
RUSH 18 HITS).

| ID | Arcade: quedas / contador / dano→200 | Port antes (11/12) | Port agora (13/12) |
| --- | --- | --- | --- |
| A01 Kyo | 7 / 7 / 97 | 3 / 93 | 7 / 96 |
| A02 Kyo | 6 / 6 / 97 | – | 6 / 98 |
| A03 Benimaru | 6 / 6 / 68 | 6 / 67 | 6 / 67 |
| A07 Joe | 13 / 18 / 83 | 12 / 91 | 12 / 91 |
| A11 Yuri | 16 / 22 / 78 | 7 / 84 | 17 / 83 |
| A12 Yuri | 16 / 23 / 89 | 6 / 85 | 16 / 84 |
| A14 Leona | 3 / 3 / 43 | – | 4 / 110 |
| A16 Ralf | 16 / 22 / 89 | 16 / 83 | 16 / 83 |
| A18 Kensou | 7 / 7 / 78 | 6 / 112 | 6 / 80 |
| A19 Kensou | 12 / 18 / 85 | 6 / 82 | 8 / 56 |
| A25 Mai | 7 / 7 / 89 | 3 / 74 | 7 / 85 |
| A26 King | 4 / 4 / 89 | 2 / 88 | 4 / 87 |
| A29 Choi | 14 / 21 / 64 | 30 / 69 | 16 / 67 |
| A30 Yashiro | 3 / 3 / 74 | 4 / 68 | 4 / 68 |
| A39 Takuma | 11 / 17 / 85 | 13 / 109 | 13 / 109 |
| A40 Takuma | 10 / 16 / 87 | 12 / 111 | 12 / 111 |
| A41 Heavy D! | 9 / 9 / 68 | 10 / 71 | 10 / 71 |
| A49 Ralf | 16 / 22 / 89 | 16 / 85 | 16 / 85 |
| A50 Kensou | 12 / 18 / 85 | 6 / 82 | 8 / 56 |
| A57 Choi | 14 / 21 / 78 | 29 / 74 | 15 / 72 |

O que foi corrigido (12/12/2026):

- **Kyo, Mushiki (85/86, também Nests/Ash):** o arcade tem pilar (helper
  3205), três clones (helpers 3220) e o golpe final. Sem helpers no port, o
  corpo carrega os 5 contatos: caixas dos helpers coladas nos próprios
  elementos, re-arme por tempo dentro do AnimElem 11 e por elemento no 21.
  `super_lock_time_rearm` faz a SuperLock converter re-arme por tempo em
  elemento, para o último contato ainda derrubar. A divisão desigual do
  arcade (pilar 21, clones 5) virou 5 contatos iguais com o mesmo total.
- **Yuri, Hien Hou'ou Kyaku (513):** a saída do loop é `time>70 &&
  AnimTime=0`; a TransTab não tem guarda de tempo e o port saía na primeira
  volta. Nova opção `air_unroll` desenrola o clipe até a duração do original.
- **Re-arme de HitDef com vários gatilhos (geral):** o gerador lia só o
  `trigger1` de cada HitDef; agora lê todos (`AnimElem = 9/11/13/15/17` da
  Mai, por exemplo). Mudou 97 estados de 34 lutadores. 16 golpes passaram a
  ter mais contatos com o mesmo dano por contato (Brian 87, Iori 88, Joe
  110/112, Krauser 109/110, Li Fen 111, Sakura 108–110, Ken 109/110, Billy
  64/66/105/107/108, Chun-Li 111, Mai 50, Chizuru 103, Chin 54, Kensou 54/55,
  CJ 86): `tools/probe_specials.py` mediu antes e depois e
  `calibration/super_lock_damage.json` recebeu fator de conservação do total.
- **King, Silent Flash (3300):** 3310/3320/3340 ganharam slots (114–116).
- **Kensou, Shinryuu Seiou Rekkyaku (2400):** cadeia 2405–2430 em 112–117;
  os projéteis inventados pela heurística saíram (`projs_drop`). Para caber
  no pool de bancos, a pose de derrota por tempo do Kensou passou a ser a de
  tontura (13 sprites a menos; 47 metas acima de 32 KB para 46 janelas
  tornavam o empacotamento impossível).
- **Chin, Gouran Enjin (85/86):** rajada de 15 contatos pequenos
  (`PTS_chin_char` em `mrkarate_combat.asm`) em vez dos 5 genéricos.
- **Choi, Hou'ou Kyaku:** o comando do arcade (J2) mandava os dois chutes
  para o 118 (MAX) a 1 barra. Agora chute fraco/forte = DM (3201→3210, 13
  HitAdd) e os dois chutes = MAX, como no resto do elenco. A56 (MAX) passou
  a usar os dois chutes e dá 31 hits, como na aula.
- **Custos:** Chris 55, Kensou 110, Lucky 86 e Mary 66 são DM de 1 barra no
  arcade e custavam 2–3; por isso a calibração os mirava no SDM (Kensou A18
  tirava 112).
- Dano recalibrado contra o arcade (`calibrate_arcade_super_damage.py`) para
  Kyo/Nests/Ash, Yuri, Mai, King, Kensou, Chin, Choi, Brian, Iori, Joe,
  Billy, Chizuru, Chris, Lucky, Mary e Takuma.

Ainda diferente do arcade:

- Kensou A19/A50: 8 contatos contra 12 (a rota do `solve_shortcuts.py` faz um
  a menos que a ajustada à mão em 12/12, que dava 9); a SuperLock prende a
  vítima no chão enquanto ele sobe, e alguns chutes passam por cima. Dano 56
  contra ~85.
- Mai A25: fechado na revisão de 13/12 — 7 de 7 hits e 85 de 89 de dano (era
  6/74 quando a ferramenta não alcançava o alvo).
- Chin A21: dano 83 contra 60 (inclui o C de 23); o super está no alvo (60
  contra 62 na calibração).
- Takuma A39/A40: o super está no alvo; o excesso vem dos normais antes dele.
- Choi: o dano por contato é `TargetLifeAdd` inteiro (−3); o MAX fica ~12%
  acima.
- Chin/Mai/Kensou/King/Kyo: dano por contato uniforme, enquanto o arcade
  varia de um contato para outro.
- 39 atalhos sem comparação válida: as entradas do port não executam o combo
  no arcade. Lista em `work/arcade_shortcuts/arcade_replay.json` (`continuous`
  falso ou menos de 3 hits).

### Vídeos e vídeo final (12/12/2026)

- Os nove vídeos voltaram para `melhorias_jogabilidade/`: as cinco aulas
  (`input-shortcuts`, `atalhos-combos` e `comandos-atalhos` 1–3), as três
  respostas a comentários (`_4`–`_6`) e o `kof98-death-combos.mp4`. As partes 4
  a 6 nunca tinham sido analisadas; o que elas acrescentam, com o veredito de
  cada dica, está na [seção 2.1](#21-o-que-as-partes-4-a-6-acrescentam).
- As partes 4 a 6 estão transcritas em `melhorias_jogabilidade/transcricoes/`
  (`.txt` e `.srt`), geradas por `tools/transcribe_lessons.py` com
  faster-whisper `medium` em português. É a transcrição que mostrou que a V01
  não vale no 98 — o cartão do comentário afirmava que valia.
- `tools/arcade_cuts.json` só tem os cortes de A58–A63 (parte 3). A01–A44 usam
  os tempos fixos do `tools/make_combo_video.py` e os death combos usam os
  tempos da tabela da seção 6. **A45–A57 agora saem dos takes do MAME**
  (`work/videos/arcade_takes/`): o montador procura o corte na aula e, quando
  não existe, usa o take gravado por `arcade_replay.py --record`. Teste de
  fumaça com A01 e A45 gerou o lado a lado com comando, hits e dano na legenda.
- `work/videos/death_combos_arcade_vs_port.mp4` foi montado com **20 dos 50**
  death combos. D08 tem roteiro e trecho e pode entrar; D14 e D36 falham no
  replay do port (não fecham KO contínuo) e precisam de correção antes.

### Catálogo e casos negativos (13/12/2026)

- **A64** (`yuri`, `2B 236236A_:S`): a dica V10, confirmada no vídeo e
  registrada no catálogo. É a regra universal — chute fraco agachado, duas
  meias-luas pra frente, soco fraco apertado e segurado — demonstrada com a
  Yuri. Ainda sem solução de replay em `work/arcade_shortcuts/A64.json`, então
  não entra no vídeo até ser resolvida.
- **N5:** `tools/test_shortcut_negative_headless.py` mede o caso negativo no
  port. Com o mesmo tempo e os mesmos golpes anteriores, a meia-lua completa
  entra no super (Joe 108, Robert 85, Mary 64) e o toque pra trás não entra em
  nenhum dos quatro tempos testados (fica em 6/6/21). É o portão que impede
  alguém de "consertar" a J1 aceitando direção extra.

### Infraestrutura recuperada (13/12/2026)

- **`work/neogeo/states2/kof98/`**: os 36 states foram gerados de novo em
  13/12 (serial, 6 min, todos `OK` no `state_audit2.json`). Rugal, Shingo e
  Omega Rugal continuam sem state, como antes.
- **`work/neogeo/charids.json`** tinha sumido junto com os states. Reconstruído
  e conferido no MAME: o valor lido em `$108282` **não** é a ordem do elenco, é
  a posição na grade do select — `cid = (linha*9 + coluna)*4` (Kyo 0, Terry 12,
  Ralf 40, Clark 44, Athena 48, Iori 108, Brian 140). O `gen_verify.py` recusava
  rodar sem esse arquivo.
- **`/tmp/opencode` virou diretório do root** e 25 ferramentas gravavam lá.
  Todas passaram a usar `/tmp/kof98lab`, incluindo os `.lua` de captura.
- **`work/videos/arcade_takes/`**: 59 takes AVI do lado arcade (3,5 GB),
  gravados com `arcade_replay.py --record` a partir dos states 2p. Cada take é
  a execução das entradas do port no MAME, então serve de lado esquerdo para
  qualquer caso — inclusive os que as aulas não cobrem.
- **`tools/solve_shortcuts.py`** (novo) refaz `work/arcade_shortcuts/<id>.json`,
  que também tinha sumido: procura tempo e distância (26/40/60/96 px) de cada
  atalho no `combo_solver` e grava no formato que `make_combo_video.py` e
  `compare_contacts.py` leem. Resultado da primeira passada: **62 de 64**.
  Ficaram de fora A56 (o MAX do Choi com os dois chutes) e A64 (a J8 ainda não
  existe no port). Os números batem com a tabela desta seção — A01 7/96,
  A11 17/83, A12 16/84, A21 16/83, A26 4/87, A29 16/67, A57 15/72.

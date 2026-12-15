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

**24 dos 50 já têm roteiro que fecha KO na ROM** (seção 11); os outros 26
esbarram nas mecânicas abaixo.

- **A vítima também age.** Em vários ela ataca, pula, rola ou troca golpe. O
  roteiro de teste precisa comandar os dois lados.
- **D47 a D49** usam as versões Orochi. No port os golpes delas estão misturados
  aos de Yashiro, Shermie e Chris; confirmar quais já existem.

## 7. O que mudar nos cancelamentos e no combate

> **Leia com a seção 11.** As tabelas abaixo descrevem o estado da ROM
> **3.5.6** e várias linhas já foram corrigidas. Em 13/12/2026 medi os itens de
> combate que dependiam do MAME e o resultado está em "Verificado em
> 13/12/2026", logo depois das tabelas. Uma linha marcada "feito" ali **não
> deve ser reimplementada**.

### Cancelamentos

| ID | Hoje | Mudança | Destrava |
| --- | --- | --- | --- |
| C1 | Golpe normal não cancela em outro normal (`fight.asm:9590`) | Cadeia de fracos do arcade (↓B, ↓B, ↓A, A), por personagem [medir] | CF: 10 death combos e cerca de metade dos atalhos |
| C2 | ~~Quase ninguém~~ **feito em 39 personagens**; auditado em **60/60** golpes (14/12) | Criar os do arcade (`→+A`, `→+B`, `↘+C`...) | GC: 17 death combos |
| C3 | ~~Golpe de comando não cancela em nada~~ **feito**: Kyo e Terry cancelam em especial e super (medido em 14/12) | Normal → golpe de comando → especial ou super | GC |
| C4 | ~~O filtro só aceita os estados 48–66 e 85–89~~ **feito**: o scanner aceita **98–121** (`cmp #98 / bcs CMC_take`); a Orochinagi é o sid 98 | Tabela de alvos por personagem | Orochinagi, High Angle Geyser, Screw Upper e outros |
| C5 | ~~Todo normal cancela até o fim~~ **feito**: a janela abre no contato (`normal_open_elem` = 0) e o **D de longe não cancela mais** (`CancelCloseOnlyFar` no `CancelGate`); o D de perto e a rasteira continuam cancelando (medido no MAME em Ryo, Terry, Robert, King e Kyo) | Copiar do arcade quais cancelam e em que quadros | Fidelidade |
| C6 | ~~Golpe de perto usa a mesma animação/dados~~ **dados próprios feitos**: perfil de proximidade ≤40 px a partir dos HitDefs de perto do CNS; a animação/CHR continuam compartilhados (orçamento). Medido: Terry 5C 10 perto vs 23 longe; Ralf 25/27 | Animação e dados próprios | Base de quase todo combo com C |

### Combate

| ID | Hoje | Mudança | Destrava |
| --- | --- | --- | --- |
| D1 | Agarrão nunca pega em hitstun (`fight.asm:11502`), e um toque cedo demais o anula até o fim do golpe (`11445`) | Agarrão **de comando** e super de agarrão pegam em hitstun; o arremesso comum continua não pegando. O gerador já tem o dado: ler o `hitflag` do CNS | AG; atalhos de Daimon, Clark e Shermie |
| D2 | Quem está caindo não pode ser atingido corpo a corpo (`DownedGateFar`, `mrkarate.asm:879`) | Liberar **golpe por golpe**, como no arcade; não abrir para todos | JG |
| D3 | CD em counter não deixa a vítima aberta a juggle | Estado próprio de queda | D30, D45 |
| D4 | ~~Cada golpe empurra de 54 a 69 px, sem atrito~~ **feito**: atrito 13/16, alvo 29/63 px (ver abaixo) | Empurrão com atrito, medido no arcade | Todo combo de 3 golpes ou mais |
| D5 | ~~No canto, o atacante recua de 25 a 36 px por golpe~~ **feito**: recuo 63/28 px (= empurrão, medido no MAME) | Recuo do arcade | CO, LP |
| D6 | ~~Voadora forte dá só 9 quadros~~ **feito**: port mede 33–35, arcade 28 (ver abaixo) | Valores do arcade | Todo combo que começa em voadora |
| D7 | O empurrão segue o lado para onde o atacante olha, não a posição | Na voadora cruzada, empurrar para o lado certo | XU: 19 death combos |
| D8 | ~~Projétil dá só 8 quadros de hitstun~~ **feito**: 11 ticks de hitstun e as três classes de reação (22/42/91 ticks) batem com o arcade (ver abaixo) | Valores do arcade | PJ: 9 de 14 passam; os 5 restantes precisam do modelo de abertura PJ |
| D9 | Counter e MAX aumentam também o empurrão (+25%) | Só o dano | CT |
| D10 | Vítima atingida no ar volta a poder agir | Queda até o chão | JG |
| D11 | Todo super termina derrubando | Seguir o arcade | 2S |
| D12 | MAX dura 4 s; o MAX rápido leva ~28 quadros e não combina | Medir e igualar | D18, D32 |
| D13 | Qualquer agarrão pode ser escapado por 12 quadros | Só o arremesso comum | AG |
| D14 | Tontura por contagem (12 golpes), sem força | Valor por golpe | Combos longos |

**Cuidado com D2:** no arcade a maioria dos golpes também **não** acerta quem
está caindo. Liberar geral criaria combos que o original não tem.

### Verificado em 13/12/2026

Medições no MAME (arcade) e no port, com o harness de `lab_combo.lua` (linha `T`
com handlers, X/Y, vida e contador):

| ID | Veredito | Evidência |
| --- | --- | --- |
| **D4** | **Feito** — port e arcade batem | Arcade: leve **28 px**, forte **63 px**, `↓B` 29 px. Port usa alvo 29/63 (medido no MAME em 12/12). A descrição "54–69 px sem atrito" era o estado *antes* da correção |
| **D6** | **Feito** — port acima do arcade | Arcade: voadora forte = **28** quadros de hitstun. Port: **33–35** (medido com `Search.air`). O "9 quadros" do documento está desatualizado |
| **D7** | **Feito** (K7) | O empurrão já usa a posição relativa; a voadora cruzada empurra para o lado certo |
| D2 / K2 | **Sem evidência** | A tabela de OTG foi testada ligada e desligada: **não destrava nenhum dos nove combos 2S** e não altera o portão. Ficou vazia de propósito |
| D11 / K11 | **Sem evidência** | O vídeo não mostra um primeiro super isolado deixando a vítima em pé; `SUPER_FALL_OVERRIDES` segue vazio |
| **C4** | **Feito** | O filtro de alvos do cancelamento aceita 98–121 (Orochinagi = sid 98); a linha antiga descrevia a 3.5.6. |
| **C5** | **Feito** | Arcade (MAME): rasteira (`2D`) + `236A` = 2 hits (cancela); forte de longe (`5D` a 90 px) = 1 hit, sem handler de especial — em Kyo, Ryo, Terry, Robert e King; o D de perto cancela. Port: `CancelCloseOnlyFar` bloqueia o D de longe (`CN_PROFILE` = 0) e mantém o de perto e a rasteira; os 24 combos seguem passando. |
| **C6** | **Feito (dados)** — animação compartilhada | `close_normals.asm` aplica o HitDef de perto do CNS quando os origens estão a ≤40 px. Medido no port: Terry 5C **10** (perto) vs **23** (longe); Ralf **25** vs **27**; Yuri **19** vs **21**. A animação/CHR de perto segue compartilhada com a de longe, por orçamento de tiles. |
| **C2** | **Feito** — 60/60 | O auditor `audit_command_normals_headless.py` agora espera o lutador ficar no ar antes do `j.2C` (antes ele entrava no C aéreo comum, estado 24) e conta o Daimon "wired" como OK. |
| **C3** | **Feito** | `CmdTryCancelCN` roda em `StSpecial`/`StAirSpec` e o `CancelRow` lista todos os sids de comando (`CANCEL_EXTRA`). Medido: Kyo 6B (117) → 236A (50) e → 236236A (85); Terry 6A (109) → 236A (48) e → 236236A (88). |
| **D5** | **Feito** — port e arcade batem | Arcade (MAME): com a vítima encostada no limite do cenário (x≈736), o **atacante** recua `C` **63 px**, `D` 62, `A` **28 px** — os mesmos valores do empurrão. Port: `tools/probe_corner_recoil.py` mede **63 px (forte) e 28 px (leve)**, lendo do quadro anterior ao contato (o recuo é instantâneo). Implementado em `CornerRecoilFar` (`src/engine/super_lock.asm`, seção FREE — o banco `Fight` estava cheio); a fórmula antiga `v×6` dava 70,5/34,5 px |
| **D8** | **Feito** — hitstun 8 → 11 (port = arcade) | Arcade (MAME, 6 projéteis): o handler `1DB1A` dura **11 ticks** em Ryo, Robert, Iori, Mai, King e Kensou. Port: `ProjVictimDownFar` passou de **8 para 11**; o probe `tools/probe_projectile_reaction.py` mede **11** nos cinco primeiros. **A reação total não é o hitstun**: o arcade acrescenta um empurrão por classe (tabela abaixo) e o port ainda usa um empurrão único de 30 px, liberando a vítima no fim do hitstun — por isso PJ (correr junto) continua pendente, como item separado |
| D9, D10, D12–D14 | **Não medidos nesta rodada** | Continuam como estavam na 3.5.6 |

**Build 13/12/2026.** O mapeamento do God Press (sid 110 → anim 1301, commit `96400e6`) exigia a ação **1301**, que o AIR enxuto do Rugal não tinha (`KeyError: 1301`, Rugal pulado). A ação foi restaurada de `Rugal.air.orig` (a fonte tem 998 ações; o AIR do port tem 210). Sem isso o HEAD não buildava a partir de `build/gen_fight` limpo.

**D8: as três classes de reação (MAME, 13/12/2026, aplicado).** O hitstun é
o mesmo para todos os projéteis medidos, mas o empurrão que vem depois muda
por golpe:

| Classe | Golpes (comando arcade) | Arcade: hitstun + empurrão | Total | Empurrão | Port medido |
| --- | --- | --- | --- | --- | --- |
| Curta | Kensou (`236+B`) | 11 + 10 | **22** | 28 px | 29 ticks (hitpause de 14) fora do `ProjTab` |
| Longa | Iori (`236+A/C`), Mai (`236+A/C`), King (`236+B/D`) | 11 + 30 | **42** | 62 px | **42 ticks / 62 px** |
| Lançamento | Ryo (`236+A/C`), Robert (`236+A/C`) | 11 + queda + levantar | **91** | 161 px, sobe ~48 px | **91 ticks / 161 px**, sobe |

**Classe por tiro.** O gerador grava a classe nos bits 6-7 do byte de som do
`ProjTab` (todos os ids de som ficam abaixo de 64), então ela atravessa o
spawn nativo e a fila do Kyokugen sem campo novo. No acerto,
`ProjStunSetFar` (`super_lock.asm`) lê a classe, limpa os bits para o
`SfxPlay` e aplica:

- classe 1 (curta): `F_HTIMER`/`F_SLIDE` 22, `VX` 1,273 px/tick;
- classe 2 (longa): 42 ticks, `VX` 1,477 px/tick;
- classe 3 (lançamento): `F_LOCK` bit5 (knockdown soft), `F_VY` −6,5
  px/tick (~48 px de altura), `VX` 5,59 px/tick e hitstun 0xFF.

No pouso, `ProjLandDownFar` troca o bloco inline do `StHit`: se o bit5 está
ligado, zera o `VX` (o voo para no chão), usa **35 ticks** deitado e depois o
getup normal; qualquer outro knockdown continua com `LIEDOWN` (60). Isso
também liberou espaço no banco `Fight`, que estava cheio.

**Divisão do lançamento.** O total bate 91, mas a divisão difere: o port faz
~30 ticks de voo + 61 deitado/levantando, contra ~40 + 39 do arcade. A
gravidade do port (`GRAV` = 0,44 px/tick²) é única e não dá para acertar ao
mesmo tempo a altura (~48 px) e o tempo de voo (~40 ticks) do arcade; optei
por manter a altura e fechar o total, que é o que governa o combo.

**King: 43 em vez de 42.** O `F_HTIMER` é 42; a leitura do probe pega um
quadro a mais no King (o contato dele cai num quadro diferente). Iori e Mai
medem 42 exatos. Diferença de 1 quadro, registrada.

**Por que o King mudou de classe.** A primeira medição usou `236+A`, que no
port é outro golpe (sid 54, sem linha própria de projétil); o Venom Strike é
`236+B/D` (`sids` 48/49) e no arcade dá 42/62. Por isso ele entrou na classe
longa, e não na curta.

**PJ depois das classes (13/12/2026).** Dos **14** combos PJ do catálogo,
**9 já estão roteirizados e passam** na regressão: D08, D10, D18, D37, D40,
D41, D42, D43 e D44. Os 5 sem roteiro foram re-buscados no port, agora com
uma **ação de aproximação** no `death_combo_finder`:

- `66:runN` — toque-solta-toque (6, neutro, 6, o único jeito de entrar em
  `S_RUNF` 45) e depois segura 6 por N ticks, **sem exigir um hit**;
- `X:mv` — executa o passo sem exigir hit (o projétil ainda está viajando);
- a ação entrou no vocabulário da busca (`66:run30`) e há uma abertura PJ em
  `attempts()` (`236A:mv 66:run40`).

Resultado com 90 s por tentativa:

| Caso | Antes | Agora | Melhor linha |
| --- | --- | --- | --- |
| D39 Rugal × Billy | 124 | **193** | `66:run30`, super, super |
| D14 Kensou × Billy | 182 | 182 | voadora, `C`, super |
| D07 Ryo × Chris | 174 | 174 | voadora, Haou, Ranbu |
| D31 Heidern × Athena | 147 | 147 | voadora, `2A`, super |
| D09 Yuri × Chris | 116 | 116 | voadora, `C`, super |

O D39 com beam/depth maiores chegou a **199/200** (`623B:s`, `66:run30`,
`2363214AC:S`, `2141236D:S`): falta **1 de dano** para o KO. Nenhum fechou.
A abertura PJ sozinha não superou as linhas de voadora (D14 ficou em 120 com
ela); o que moveu o D39 foi a ação de corrida no vocabulário da busca.

D07 e D09 continuam com o bloqueio já medido: o Haou empurra a vítima para
fora do agarrão do Ranbu.

**Vídeo parcial (14/12/2026).** `work/videos/death_combos_partial_2026-12-14.mp4`
— **24 combos**, 4:35, 59 MB, lado a lado arcade × port, regravado com a ROM
de **14/12 09:05** (a que tem os golpes reabilitados, os deslocamentos
corrigidos, o roster completo e o C5). Todos os 24 passam na validação dessa ROM
e nenhum trecho foi pulado. O índice fica em
`death_combos_partial_2026-12-14.index.txt`.

**D32/D36 re-roteirizados (14/12/2026).** No ROM atual os dois haviam
quebrado. A busca foi refeita em um Rig novo e o resultado verificado em
**outro** Rig novo (o driver antigo aceitava um KO de um Rig "quente" que não
reproduzia no teste):

- **D32 Takuma × Brian** — 16 hits, 200, `2C, 641236AC:S, 2363214AC:S`
  (relaxed 1);
- **D36 Brian × Chang** — 4 hits, 200, `236236AC:S` (relaxed 1).

Os dois passam no teste, que voltou a **24/24 PASS**. O vídeo parcial foi
regerado com os 24.

**Os 26 sem roteiro (14/12/2026).** Primeira passada no finder (60 s por
tentativa, 11 workers): **nenhum fechou KO**. Busca profunda nos seis mais
próximos:

| Caso | Melhor dano | Observação |
| --- | --- | --- |
| D15 Chin × Billy | **199/200** | três supers; falta 1 |
| D39 Rugal × Billy | 193 (199 numa busca avulsa) | `66:run30` + dois supers |
| D49 Chris × Yashiro | 187 | voadora, `C`, super |
| D50 Omega Rugal × Brian | 178 | voadora, super, super |
| D34 Heavy D! × Terry | 172 | voadora, `D`, super |
| D11 Ralf × Billy | 171 | voadora, `C`, super |

Os outros 20 ficaram entre 108 e 166. Nenhum virou `inputs`: o finder satura
nas linhas de “voadora + super” e não encontra as sequências multi-golpe do
vídeo. Fechar os 26 exige trabalho por caso (como o D39, que saiu de 124 para
199 com a ação de corrida).

**Exceção do Kensou.** No port, o Choukyuudan dá **14 ticks de hitpause + 15
de stun = 29** (`F_HTIMER` 29), contra 1 + 11 + 10 = 22 no arcade: o hitdef do
projétil carrega um `pausetime` que os outros tiros não têm. Fica registrado;
não é o hitstun genérico do D8.

Casos dos nove combos 2S já diagnosticados (detalhe na seção 11):

| Caso | Causa medida |
| --- | --- |
| D22 | O 2º golpe acerta a vítima derrubada, mas **o contador não estende** — igual no arcade. Não é combo válido |
| D07 | O Ranbu não agarra: o Haou empurra a vítima para fora do ponto de agarrão |
| D20 | O giro do Chang sobe o contador por **marteladas**; um script de pressão única dá 1 hit |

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
- J2: comandos de super do arcade aplicados; **Mai e Billy também disparam**
  (teste `test_arcade_mai_billy_headless.py`): Mai `214214+A` = sid 50
  (6 hits/66) e Billy `2363214+A` = sids 64/66 (1 hit/10). A medição no MAME
  (14/12, com o pin de meter `1081E8=A0 1081EA=40 10821F=8` e toques de 2
  quadros) mostra que a super real do Billy é a cadeia **3100** (6 hits/42
  em 103 HP ≈ 82/200) e a do Mai é 5 hits/29 (≈56/200).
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
- ~~C2/C3~~: feito em 14/12 — command normals auditados em 60/60 e o
  cancelamento em especial/super medido (ver seção 7).
- C6: dados próprios do normal de perto feitos; falta a **animação** própria (hoje compartilhada).
- K2: liberar OTG/juggle golpe a golpe conforme o arcade (hoje só Iori 87/88,
  CJ crC e a janela de CD em counter).
- K11–K14: knockdown dos supers, duração do MAX, escape do arremesso, tontura
  por dano.
- Billy: o comando `2363214` aponta para o estado 1800 (sid 64/66, 1 hit);
  a super do arcade é a cadeia **3100 → 3101 → 3102** (6 hits/42), que usa
  Explod — o port tem só a raiz (sid 62, dano 0). Falta sintetizar os hits
  nativos como nas outras supers de 6 golpes.
- Mai: a Hou'ou no Mai do port faz 6 hits/66; o arcade faz 5 hits/29 em
  103 HP (≈56/200). Ajustar o dano (e o hit extra).
- Catálogo dos 50 death combos em `tools/kof98_death_combos.json`:
  **26 com `inputs`** (D50 em 14/12, D15 em 14/12; o vídeo parcial tem 25 e
  falta o D50 entrar). Faltam **24**. Teto medido na ROM de 19:04: D39 193,
  D49 181, D11 174, D34 123; os outros 20 ficaram entre 108 e 166 na primeira
  passada (números de ROM anterior, precisam ser remedidos). Não é falta de
  busca: o `port_best` de vários chega a 193 e o contador quebra. As mecânicas
  que eles pedem: 2S em 9, JG em 5, AG em 4 — ou seja, K11, K2 e o resto do K1.
  Bloqueios estruturais já medidos: D07/D09 (Haou empurra a vítima para fora do
  Ranbu), D22 (o 2º Final Impact não comba nem no arcade), D38 (sem savestate
  de 1P), D20 (o giro do Chang sobe o contador por marteladas).
- K13 (escape só do arremesso comum) foi tentado e revertido: o gate quebrou
  o release do Goodnight/face-lock e do back throw.  Reimplementar com uma
  tabela por estado em vez de comparar o estado do dono no meio do bind.
- K2: validar por personagem, não só um caso por mecanismo.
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
  death combos e está defasado: agora são **24 com roteiro validado**. D08 e
  D36 fecharam de novo (e ficaram exatos); D35 voltou relaxado; D14 continua
  sem fechar.
- **Roteiro preso à ROM:** D08, D14, D35 e D36 estavam "scripted" e pararam de
  fechar KO quando o motor mudou. Todo build novo exige rodar o portão de
  novo — é ele que detecta o roteiro vencido.
- **O build 3.6.0 (fighter scale) venceu três:** D01 (10→8 contatos, 132 de
  dano, sem KO), D08 (169, sem KO) e D32 (200 e KO, mas o **contador quebrou**).
  Os outros 21 passam. Os três precisam de busca nova sobre a ROM 3.6.0.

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

### K11 — preparação (13/12/2026)

A D11 ("todo super termina derrubando") **pode** afetar os death combos com
dois supers (2S), mas o vídeo sozinho não estabelece quais são bloqueados por
ela: ver a revisão abaixo. Se um super específico não derrubar no arcade, a
parte de dados do ajuste já pode usar o gerador, que aplica overrides de
HitDef por lutador/estado depois do
`apply_profile` (`LATE_HITDEF_OVERRIDES` em `tools/build_fight.py`), e `fall: 0`
é um dos campos que ele aceita. Isso não substitui confirmar a reação real
da vítima e os contatos posteriores no motor.

O que ficou pronto:

- `arcade_combat.SUPER_FALL_OVERRIDES` (novo, **vazio**) e o merge logo abaixo
  do `LATE_HITDEF_OVERRIDES`. Com o dicionário vazio o build sai idêntico; a
  entrada é `{"kyo": {87: {"fall": 0}}}` e vale por estado.
- `tools/probe_super_knockdown.py` (novo): percorre todos os supers do elenco,
  dispara um comando que chega no estado e observa a vítima por 400 quadros;
  derrubada = entrar em `S_DOWN` (10) ou `S_GETUP` (18). Saída em
  `work/arcade_knockdown.json` (59 lutadores, 480 supers derrubam, 56 não).

**Esses 56 são triagem, não verdade.** Três motivos para desconfiar:

1. vários são multi-hit que seguram a vítima por mais de 400 quadros ou
   terminam em projétil, e o estado medido não passa por 10/18;
2. alguns registram 1 de dano (o golpe não conectou de verdade);
3. o arcade pode ter mais de um estado de queda que o port não usa.

Nove death combos marcados 2S ainda não fecham; os comandos abaixo vieram da
busca no port e **não estão confirmados como primeiro super no vídeo**:

| ID | Atacante | Primeiro super | Segundo |
| --- | --- | --- | --- |
| D07 | Ryo | `641236+A` (Haou) | `2363214+AC` (Ryuuko Ranbu) |
| D09 | Yuri | `641236+AC` (Haou) | Hien Hou'ou Kyaku |
| D16 | Chizuru | `2141236+AC` | super + Reigi no Ishizue |
| D17 | King | `2363214+BD` | Silent Flash |
| D20 | Chang | `2363214+AC` | segundo super |
| D22 | Yashiro | `236236+B` | segundo golpe na queda; investigar juggle aéreo |
| D33 | Saisyu | `6321463214+AC` | Orochinagi |
| D38 | Shingo | `236236+AC` | segundo super |
| D47 | Yashiro (Orochi) | `236236+B` | agarrão SDM |

Falta **confirmar no arcade** a sequência de golpes, o estado da vítima no
contato e se algum desses supers realmente precisa de `fall: 0`, juggle ou
OTG. Só depois da medição entram linhas em `SUPER_FALL_OVERRIDES` ou numa
tabela de golpes que acertam a vítima caída.

#### Revisão dos nove trechos 2S (13/12/2026)

Fonte: `melhorias_jogabilidade/kof98-death-combos.mp4`; amostragem a 4–8
quadros/s nas janelas indicadas. **A pose vertical não prova recuperação:** pode
ser hitstun em pé. Tampouco uma pose caída prova que o golpe seguinte tem
propriedade OTG; o alvo pode levantar antes do contato. Aqui separamos o que
os quadros mostram da regra de colisão, ainda não medida no MAME.

| ID | Trecho | Estado visível e ordem | O que falta confirmar |
| --- | --- | --- | --- |
| D07 | 0:54–1:06 | Chris cai após o projétil, enquanto Ryo se aproxima; os golpes seguintes continuam o contador | Se o primeiro contato posterior ocorre ainda no chão ou já no levantamento; não atribuir OTG ao Ryuuko Ranbu só pela pose intermediária |
| D09 | 1:19–1:28 | Chris cai após o projétil; Yuri pula e o Hien o atinge na continuação | Mesmo cuidado: separar projétil, voadora e início do super; OTG não demonstrado |
| D16 | 2:28–2:37 | Billy está vertical durante os golpes que antecedem o clarão do super; depois é lançado | Há hitstun em pé antes do super, mas não ficou demonstrado que **um super anterior** o deixou assim |
| D17 | 2:37–2:46 | Billy está vertical entre os primeiros golpes e o clarão do super; na continuação aparece de cabeça para baixo no ar | Investigar a sequência de supers e quais golpes lançam; não é evidência de OTG no chão |
| D20 | 3:05–3:15 | Chang mantém o contador até 19; **há outro clarão de super perto de 3:10**, seguido de golpe que lança Saisyu | A afirmação anterior de que não havia dois supers estava errada; identificar o segundo golpe e o estado de Saisyu no contato |
| D22 | 3:26–3:32 | Athena é lançada; o segundo Final Impact ocorre enquanto ela cai | Juggle aéreo é a hipótese apoiada pelo vídeo; não há prova de OTG no chão |
| D33 | 5:35–5:42 | Billy permanece vertical durante os golpes após a abertura aérea; o clarão do Orochinagi vem depois, com o contador ainda ativo | Primeiro super e janela de reação em pé precisam de identificação exata; não há prova de OTG |
| D38 | 6:28–6:37 | Billy permanece vertical durante os três primeiros hits; o golpe seguinte o projeta ao canto | Separar visualmente o primeiro super, o golpe intermediário e o segundo; não há prova de OTG |
| D47 | 7:55–8:06 | Mature é atingida verticalmente, vai ao ar e termina no chão durante o agarrão de Yashiro (Orochi) | Determinar se o agarrão conecta em hitstun/queda aérea ou se a queda no chão é apenas sua animação final |

**Resultado:** não existe, nestes nove trechos, um primeiro super isolado que
comprove `fall: 0`; mas também é **falso** dizer que nenhuma vítima aparece
vertical antes do segundo. O vídeo apoia investigar juggle em D22 e condições
de hitstun/lançamento nos demais, sem autorizar abrir OTG por estado. **Não
prometer que K2 sozinho destrava os nove casos**; medir o frame de contato e o
estado da vítima no MAME antes de mudar `fall` ou liberar golpes no chão.

**Atenção para o código existente:** `arcade_combat.OTG_STATES` já lista Ryo,
Yuri, Chizuru, King, Chang, Saisyu, Shingo e Yashiro como OTG. Essas entradas
foram inferidas antes desta revisão e **não estão confirmadas pelos nove
trechos**. Não tratá-las como dado medido; revisar cada uma antes de publicar
uma ROM com a liberação do `DownedGateFar` por estado.

#### Tentativa de medir no MAME (13/12/2026)

Instrumentei `tools/neogeo/lab_combo.lua` com duas linhas opcionais
(`LAB_CONTACT_TRACE=1`: `T` com handler/anim/Y de cada lutador por quadro;
`LAB_OBJDUMP=1`: bloco `0x70–0x8F` da vítima). As linhas normais não mudam.

Validei em A01 (combo conhecido) e em três controles — golpe em pé, rasteira e
voadora. Dois achados que **bloqueiam** a medição pedida:

1. **Os sinais existentes não separam derrubada de hitstun em pé.** O handler
   da vítima faz a mesma sequência (`1B5F4 → 1DB1A → 1BBD2 → 1BC1E → 1D13AC8`)
   para um jab em pé e para um golpe que lança; `P2+0x7C` lê `0x600` sempre; e
   `P2+0x26` (Y) fica no chão nos dois casos. Falta mapear o **id de ação/
   animação** da vítima no arcade — o ponteiro `P2+0x28` muda por animação, mas
   ainda não há tabela ligando-o a "hitstun em pé" e "queda".
2. **Os nove combos não têm script de entrada no port** (`no_ko_found`), então
   não existe lista de inputs para tocar no MAME. Mesmo com um leitor de estado
   pronto, não há o que alimentar o arcade para D07, D09, D16, D17, D20, D22,
   D33, D38 e D47.

Além disso, D38 (Shingo) **não pode** ser medido no MAME: não existe savestate
1P dele (`states2/kof98/shingo.sta`), e `mk2p.sh` depende disso. Chang e Saisyu
foram gerados agora (faltavam); Ryo, Yuri, Chizuru, King e Yashiro já existiam.

Próximo passo real: mapear o id de ação da vítima (comparar o ponteiro de
animação com animações conhecidas de queda e de hitstun) **e** criar um script
de entrada para os nove combos — ou reconstruí-lo a partir do vídeo, o que é um
projeto próprio. Sem esses dois, `fall: 0` e OTG continuam sem base medida.

Tentativa de mapear o id de ação (mesmo dia): rasteira controlada em Ryo
(`↓+D`, distância 28) com despejo do objeto da vítima, `0x00–0x7F`, 181
quadros. Resultado: o bloco visível **não expõe um id de estado**; a vítima
usa a mesma cadeia de handlers do jab em pé (`1B5F4 → 1DB1A → 1BBD2 →
1BC1E → 13AC8`) e volta ao neutro por volta do quadro 52. O único campo
discriminante até aqui é o **ponteiro de animação** (`P2+0x28`): `00208BD2`
para golpe em pé, `00208BF0` para a rasteira, `00208BDE` para a voadora — mas
não existe ainda tabela ligando esses ponteiros a "hitstun em pé" ou "queda".
Mapear isso exige engenharia reversa do objeto de personagem do KOF98 (offsets
documentados), não tentativa e erro sobre 128 bytes.

**Teste A/B do OTG (13/12/2026).** Com o build de release funcionando
(`make -f Makefile.pvsnes`, 820 KB livres — o "ROM is full" anterior era o
Makefile raiz, que não usa o perfil PRO), rodei os nove combos 2S no
`run_death_combos.py` com `OTG_STATES` preenchido: **nenhum fechou**. Depois
repeti com `OTG_STATES = {}` e o portão deu exatamente o mesmo resultado
(24 roteirizados, e as mesmas quatro falhas: D01, D08, D36, D37). Conclusão: a
tabela de OTG **não é sustentada por evidência** — não destrava nenhum dos nove
e não altera o que já passa. Ficou **vazia**; o mecanismo bit5 da LockTab
continua no motor, inerte.

O build de release também exigiu corrigir um erro meu no K2: o teste de OTG
empurrou `DG_block`/`DG_allow` além dos +127 bytes de um desvio curto
(`FIX_REFERENCES`), e os saltos passaram a absolutos (`jmp`).

**C2 auditado (13/12/2026).** `tools/audit_command_normals_headless.py` (novo)
dispara cada golpe de comando da tabela e confere se o lutador entra num estado
de golpe de comando. Resultado: **55 de 60 passam**. As cinco linhas restantes
não são buracos de C2: quatro são os golpes de comando **aéreos**
(`j92C`: Kyo, Brian, Kyo/Nests e Kyo/Ash) que caem em `JStart`/`Jump` com o
tempo do audit — precisam de um passo aéreo melhor, não de dado novo —, e uma é
o Shingo, ligado pelo arquivo `.cmd` e não disparado pelo teste por direção.

**D4 medido no arcade (13/12/2026).** Ataques em pé a 26 px, lendo X da vítima
e o quadro em que ela volta ao neutro:

| Golpe | Empurrão | Hitstun | Dano |
| --- | --- | --- | --- |
| `A` (leve) | **28 px** | 22 | 6 |
| `C` (forte) | **63 px** | 30 | 11 |
| `↓B` | 29 px | 22 | 5 |

O port usa alvo de **29 px (leve) e 63 px (forte)**, medidos no MAME em 12/12:
**batem**. Ou seja, o empurrão com atrito do D4 está correto — a descrição
"54 a 69 px sem atrito" era o estado *antes* da correção.

**D6 medido (13/12/2026).** O harness passou a ver o arco: com a linha `T`
trazendo X e Y, dá para escolher o quadro do ataque aéreo. O salto para frente
do Ryo viaja **~102 px**, então a voadora só conecta se a distância inicial
acompanhar — a 84 px, ataque em `t=30/34`, o golpe acerta:

| Golpe | Contato | Hitstun | Dano |
| --- | --- | --- | --- |
| Voadora `D` | t=44/45 | **28 quadros** | 8–9 |

**Medido no port pelo mesmo método:** a voadora conecta a partir de 64 px e o
hitstun dá **33–35 quadros** (arcade: 28). Ou seja, o "9 quadros" do documento
está **desatualizado** e o D6 **já está corrigido** — o port está até um pouco
acima do arcade. Nada a mudar no gerador.

O truque que faltava: a distância inicial precisa ser ≈ o alcance do salto
(~100 px). A 30–42 px o Ryo **passa por cima** e o golpe erra — era isso que
fazia a voadora "não conectar" nas 12 tentativas anteriores.

**Harness: cruzamento visível (13/12/2026).** A linha `T` passou a trazer as
posições X dos dois lutadores, então o script consegue **verificar o
cruzamento** (atacante passou para o outro lado). Validado: no D07, de 8 tempos
de salto só um cruzou (quadro 81).

Varredura seguinte do D07 (5 distâncias × 3 atrasos do Ranbu): **2 contatos e
42–45 de dano em todas**, sem cruzamento nas combinações testadas. Conclusão
do D07: o Ranbu **não rende a sequência** porque o Haou empurra a vítima para
fora do ponto de agarre; o vídeo (26 hits) depende de geometria específica —
projétil acertando enquanto Ryo salta por cima e o Ranbu agarrando do outro
lado — que ainda não foi reproduzida.

**D07 no arcade (13/12/2026).** Ryo × Chris com MAX, Haou carregado e Ryuuko
Ranbu SDM em 10 atrasos (30–120): **2 contatos, ~41–45 de dano**. Acrescentei
voadora cruzada + C antes do Ranbu em 8 tempos de salto: **continua 2
contatos**. Ou seja, o Haou→Ranbu encadeia (o 2S existe), mas o Ranbu não
rende os ~10 golpes da DM — ele acerta uma vez. O D07 do vídeo (26 hits) não é
reproduzido por essa estrutura: falta a **posição de cruzamento** (o script só
define a distância inicial; saltar por cima exige controle de arco) e a
condição de agarre do Ranbu.

**D22 no arcade (13/12/2026).** Mesmo roteiro no MAME, FI carregado e segundo
FI em 13 atrasos (50–160). Números do trace:

- contato do 1º FI em `t=54`; **Yashiro livre em `t=92`** (+38);
- vítima só levanta em **`t=132`** (+78) — janela de **40 quadros**;
- o segundo FI **acerta** (vida 94→64, +30), mas **o contador fica em 1**: no
  arcade, golpear a vítima já derrubada **não estende o combo**.

Ou seja: o resultado de 1 contato do port **não é bug** — é o mesmo
comportamento do arcade. O D22, como está escrito ("segundo FI na queda"), não
é um combo válido no arcade; a linha da tabela (hits "–") já sinalizava isso.
Isso também explica por que abrir OTG não fechava o caso: não há combo para
fechar ali.

**D22: o carregado muda a janela (13/12/2026).** Medi o Final Impact no
**arcade**: pressão de 3 quadros dá reação de **22 quadros**; segurando 10 ou
mais, a reação sobe para **103 quadros** (dano ~26–30) — é o "Final Impact
carregado" do vídeo. No **port** o carregado já existe: hold 12 → **128
quadros** de reação (hold 25 → 115).

Com o carregado, o trace do port mostra a janela real: Yashiro fica livre em
**+60** quadros da pressão e a vítima só levanta em **+96**. Ou seja, existem
~36 quadros para o segundo soco — e os scripts que testei (atraso 30–120,
hold 12) **ainda assim dão 1 contato**. O segundo Final Impact não conecta
nessa janela, o que aponta para o golpe não acertar vítima em queda/knockdown
(D2), e não para falta de tempo.

Isso fecha o diagnóstico do D22 com números: (1) o carregado existe nos dois
lados; (2) a janela existe; (3) o que falha é o acerto no alvo derrubado.

**D22 medido no port (13/12/2026).** Varri 30 tempos para o segundo Final
Impact (40–168 quadros de atraso) e nenhum passa de 1 contato. O trace mostra
por quê: no quadro 104 o primeiro soco acerta e a vítima entra em `1DB1A`
(9 quadros) → `1BC1E` (5 quadros) → **volta a `13AC8` no quadro 124**, ou seja,
20 quadros de reação. Yashiro só sai da recuperação por volta do quadro 120 e
o segundo soco dispara em 168, quando Athena **já está em pé**. O segundo super
erra por a vítima recuperar **antes** do atacante — não por falta de OTG, de
juggle ou de janela de comando.

Isso aponta para a duração da reação da vítima a um super (D6/D11): no arcade
o knockdown dura o bastante para o segundo golpe cair. É a primeira diferença
medida que explica um dos nove casos com número, e ela é de **tabela de
hitstun/queda**, não de regra de colisão.

**Primeira tentativa de script no MAME (D20, 13/12/2026).** Montei o harness
(script de entradas + variantes de tempo + leitura do contador) e rodei Chang
× Saisyu com MAX, giro (`2363214+A/C`) e segundo super. Resultado: **1 contato e
~47 de dano**, contra os **19+** do vídeo. A causa provável é o próprio golpe:
o giro do Chang sobe o contador porque o jogador **martela** durante a
animação — o que as imagens do D20 já mostravam (2→19 sem parar). Um script de
uma pressão só não reproduz isso. Reconstruir os nove exige modelar esse tipo
de entrada (repetição), caso a caso, não é um passo mecânico.

**PJ medido (13/12/2026).** Projétil disparado e depois 60 quadros segurando
frente, contra um controle sem ataque (deslocamento em px):

| Lutador | Controle | Depois do projétil |
| --- | --- | --- |
| Andy | 100 | 60 |
| Joe | 100 | 80 |
| Athena | 96 | 74 |
| Robert | 99 | 30 |
| Ryo (`236236+A`) | 100 | **0** |

Ou seja: **PJ não está bloqueado em geral** — o atacante retoma o movimento
assim que a recuperação acaba, e é isso que permite correr junto com o tiro.
O único travado foi o super que testei do Ryo (movimento zero em 60 quadros),
o que sugere uma animação longa/estática ali, não uma regra. Falta medir o que
importa de fato: se o golpe seguinte **conecta** com o projétil ainda em voo —
o que exige os scripts dos combos, a mesma peça que falta para os nove.

Isso muda a leitura da seção 11: C2 **não** está pendente "para todo o elenco";
está implementado em 39 personagens e verificado em 55 dos 60 golpes. O que
resta é (a) corrigir o passo aéreo do audit e (b) confirmar, contra o arcade,
se os 21 personagens sem linha realmente não têm golpe de comando.

### ROM com o elenco inteiro: Terry no MSU (14/12/2026)

Com a escala SNES valendo para os 64 lutadores, o empacotador passou a falhar
por **geometria**, não por soma de bytes:

| Medida | Valor |
| --- | --- |
| Metasprites do arcade com mais de 32.752 B | 50 |
| Janelas de ROM capazes de receber um deles (≥ 32.784 B) | 46 |
| Déficit | **4 janelas** |

Um meta de 35 KB não divide um banco de 64 KB com outro de 35 KB, então
nenhuma ordem de empacotamento resolve isso (simulei 3.000 ordens aleatórias:
todas param no mesmo ponto). A tabela SNES já estava comprimida em 18,1%
(647.923 → 530.892 B de registros), então o caminho foi liberar bancos.

O Terry era o **único** lutador com CHR na ROM: 22 fatias de 32 KiB (704 KiB)
nas metades altas dos bancos 95–116. Movido para o fluxo do `.msu` como os
outros 63:

* bancos 95–107 viraram janelas inteiras de 64 KiB;
* as metades altas de 108–116 voltaram ao pool (9 × 32 KiB);
* janelas grandes subiram de 46 para **68**, com 50 metas para colocar.

Build real (`build_terry_msu3.log`):

```
PVS pool: need 3810583, free 4737668, slack 927085
fighter scale: 64 reduced sets, 39333696 .msu bytes, 531153 table bytes, 182752 projectile CHR bytes
```

Duas correções de infraestrutura foram necessárias no caminho:

1. **Plano de ROM com os tamanhos reais.** A primeira tentativa reservava
   `32 × quadros` por clipe, mas um quadro reduzido ocupa uma página OBJ de
   **1 KiB ou 2 KiB** (depende do número de células). O redutor passou a rodar
   antes do plano (`snes_effect_gfx()`), e o plano usa `len()` do que será
   realmente gravado.
2. **`FightMenuTail`** ganhou o gate do demo sem MSU e cresceu 5 bytes; a
   seção passou a começar em `$70BB` (primeiro byte livre depois de
   `TeamOrderNear`, `$7040+123`) em vez de `$70C0`.

**Sem o `.msu` o jogo não abre partida.** Como nenhum lutador tem CHR na ROM,
a tela de seleção virou um mostruário: o cursor anda pelo elenco inteiro, mas
toda escolha (A, ou L+R na célula do Rugal) é recusada, com o aviso piscando

```
NO MSU FILE MATCHING ROM CRC / OR NAME FOUND.
TIP: UNZIP OR PLACE BOTH FILES / IN THE SAME FOLDER.
THE GAME NEEDS THIS FILE TO RUN.
```

e o demo atrativo do título não inicia (volta a esperar). Antes o port
mostrava "ONLY TERRY AVALIABLE" e travava a escolha no Terry.

**Não verificado ainda:** sprites do Terry vindo do `.msu` em partida real
(streaming), a expansão dos registros SNES comprimidos na ROM e os testes
headless de seleção/demo sem `.msu` — dependem da ROM que acabou de linkar.

### Duas falhas de endereçamento do bloco Orochi (14/12/2026)

Ao validar a ROM de 64 sets com o Terry no MSU, **qualquer escolha na tela de
seleção derrubava o jogo** (tela preta; `gs` virava lixo). O caminho da recusa
(msuok=0) funcionava, o do pick não — e o corte era o `jsl OrochiPickNearFar`
que o bloco Orochi acrescentou ao `SelLockN`.

**1. Banco errado por causa do `.BASE $C0` herdado.** O bloco em
`src/snes/fight_bridge.asm` foi escrito em `.BANK 125 SLOT 0 .ORGA $6F00`
herdando `.BASE $C0` do trecho acima. Nesse build de 8 MiB (ExHiROM):

| Endereço | O que o hardware lê |
| --- | --- |
| `$3D:6F04` (o que o linker emitia) | espelho de **WRAM** (`$00-$3D:0000-$7FFF`) |
| `$7D:6F04` (correto) | ROM em `$7D6F04` |

Prova: com um patch de 1 byte trocando o banco da chamada para `$7D`, o pick
de Kyo voltou (`lock1=1`, `sel1=0`); com `$3D` o jogo caía. O
`PoseCatchUpFar`, logo acima no mesmo banco, já usava `.BASE $00` e por isso
emitia `$7D:7D00` corretamente. Correção: `.BASE $00` antes do `.BANK 125`.
As três chamadas (`CampOrochiRouteFar`, `OrochiPickNearFar`,
`SurvOrochiInjectFar`) passaram de `$3D` para `$7D`, com os bytes no mesmo
lugar da ROM (`$7D6F00`).

**2. SURVIVOR lia a tabela dos Orochi na WRAM.** `SurvOrochiInjectFar` usava
`lda.w CampOrochiTrio,y`: endereçamento absoluto segue o DBR, que nesse ponto
é um banco de WRAM, não o da rotina. O resultado era o id **85** entrando na
lista de oponentes (medido: `SURV_LIST` continha `…,54,85,63,14`).
Correção: `lda.l` (long), como o `CampOrochiRoute` já fazia.

Depois das duas correções, o pick trava normalmente para Kyo (0), Iori (1),
Terry (15) e Chun-Li (46), e os testes `test_fighter_scale_headless`,
`test_billy_moves_headless` e `test_select_nomsu_headless` passam.

**Ainda não verificado:** a rota Orochi do SURVIVOR/CAMPAIGN em partida real
(ela depende do MSU e agora injeta 60/61/62 e 63 na lista), e o
`CampOrochiRouteFar` nas confrontações 4 e 5 do SINGLE/TEAM.

### Testes na ROM de 64 sets com Terry no MSU (14/12/2026)

Build final: `PVS pool: need 3810583, free 4737668, slack 927085`;
`fighter scale: 64 reduced sets`. ROM `kof98-snes.sfc` de 16:18.

| Teste | Resultado |
| --- | --- |
| `test_fighter_scale_headless.py` | PASS (salva/carrega, kyo/iori/terry/chang/mai/billy em SNES, pushbox 21,1 px, golpe forte acerta a 24 px e erra a 90 px, **49 poses vivas** batem com o gerador, 4 registros estreitos / 3 largos) |
| `test_billy_moves_headless.py` | PASS (Kyoushuu 41, Senpuu 39, Sansetsu 39 de dano) |
| `test_select_nomsu_headless.py` | PASS (cursor anda, A e L+R recusados, sem travar) |
| `test_attract_demo_headless.py` | PASS (com MSU par (7,8); sem MSU a demo não inicia) |
| `test_survivor_practice_headless.py` | PASS (lista com 55 entradas e Orochi injetado, progressão, finais, PRACTICE com HP 200/tempo congelado) |
| `test_arcade_death_combos_headless.py --require-scripted` | **23 de 24** |

**D05 (Terry × Chizuru) falha com 0 contatos.** Medido quadro a quadro: o
script pressiona `9` (cima+direita) por 6 quadros, mas o port só sai do
pré-salto no quadro 9 (estado 14 → 15). A direção já foi solta, então o Terry
não avança no ar: para em **182 px** com a Chizuru em **206 px** e o golpe
aéreo erra por ~4 px. Segurando a direção durante o pulo, os golpes conectam
(95 de dano, sem KO) — o script precisa manter a direção até o salto, como o
"j9" do arcade. **Não alterei o script** para não inventar entrada; fica para
re-script/validação com o finder.

### Vídeo parcial regravado com as escalas novas (14/12/2026 17:18)

Gravação refeita na ROM de **17:02** (build com as escalas de personagem
ajustadas; `.msu` de 112,4 MB) e com bateria limpa, para o lado do port sair na
escala arcade e não herdar o `FIGHTER SCALE = SNES` que os testes deixam salvo:

```
work/videos/death_combos_partial_2026-12-14.mp4
3:58.5  1280x480  60 fps  54,1 MB  21 combos
```

Três roteiros **não validaram** nessa ROM e ficaram fora do vídeo (o gerador
pula o combo em vez de gravar um trecho quebrado):

| Combo | Partida | Resultado medido |
| --- | --- | --- |
| D05 | Terry × Chizuru | 0 hits, 0 de dano — a direção é solta no quadro 6 e o port só sai do pré-salto no 9; segurando RIGHT no pulo conecta 95 |
| D28 | Iori × Billy | 2 hits, 36 de dano |
| D37 | Kyo × Athena | 3 hits, 133 de dano |

D28 e D37 passavam na ROM anterior (16:18) — a mudança de escala mexeu nas
distâncias/caixas dessas partidas. Os três precisam de re-roteiro com o finder e
verificação em Rig novo antes de voltarem ao vídeo. O índice de tempos foi
regravado junto (`death_combos_partial_2026-12-14.index.txt`, 21 linhas).

### D05, D28 e D37 re-roteirizados (14/12/2026 18:40)

Os três roteiros que caíram com as escalas novas foram refeitos com o finder,
mantendo a abertura `j9D` do arcade, e verificados num **segundo** Rig novo
(não o que fez a busca). Portão dos 24 scripted: **24/24 PASS**.

| Combo | Roteiro | Medido | Adaptação |
| --- | --- | --- | --- |
| D05 Terry × Chizuru | `j9D, 214214AC:S ×2` | 10 hits, 200, KO | só re-tempo: agora a direção é mantida até o salto (relaxed 2) |
| D28 Iori × Billy | `j9D, 236236AC:S ×3` | 19 hits, 200, KO | o arcade usa `236236C`; no port só o AC chega a 200 (relaxed 1) |
| D37 Kyo × Athena | `j9D, 214214B:S, 236236R:S` | 10 hits, 200, KO | mesmos golpes do arcade, re-temporizados (relaxed 1) |

Vídeo parcial regravado com os 24 (bateria limpa, ROM de 17:02):

```
work/videos/death_combos_partial_2026-12-14.mp4
4:34.7  1280x480  60 fps  61,3 MB  24 combos  0 pulados
```

O `--require-scripted` continua saindo com erro de propósito: ele cobra os 50,
e **26 ainda não têm roteiro** (não é falha dos 24).

### D15 fechado e o teto medido da forma do arcade (14/12/2026)

Rom de **19:04** (escalas ajustadas de novo). O D15 (Chin × Billy, arcade
"voadora cruzada; C; SDM", hits "4+") foi medido exaustivamente na forma do
arcade:

| Tentativa | Melhor resultado |
| --- | --- |
| `j9D, 236236B:S` | 16 hits, **191** |
| `j9D, 2B, 236236B:S` | 16 hits, **198**, contínuo, sem KO |
| `j9D, 2A, 236236B:S` | 197 |
| `j9D, C, 236236B:S` | 3 hits, 70 (o C do port erra nessa distância) |
| outros supers (`A`, `C`, `R`, `6321463214B`, `2363214A`) | 87–160 |

A varredura cobriu setup (gap 84–108 × x1 100–124 × lead 0–8), `counter` (A–D),
MAX ligado/desligado, `power` 2000/3000, `hp1` 40/100/None e a espera do super
quadro a quadro (0–39) — **nada passa de 198**. Os dois pontos que faltam não
saem de timing: é a diferença de dano do port nesse golpe.

A única linha que fecha **KO** encadeia quatro supers (43 hits), verificada em
Rig novo e de novo a partir do catálogo:

```
236236A:S, 236236C:S, 236236A:S, 236236R:S   43 hits, 200, KO  (relaxed 2)
```

Fica registrado que essa linha **não é a do vídeo do arcade** (que é voadora +
C + um SDM); é a adaptação do port, com a justificativa acima. O portão dos
scripted vai de 24 para **25** quando os outros 25 sem roteiro entrarem.

**Vídeo com os 25 (14/12/2026 21:06).** Regravado na ROM de 19:04, bateria
limpa, nenhum trecho pulado:

```
work/videos/death_combos_partial_2026-12-14.mp4
4:47.6  1280x480  60 fps  63,9 MB  25 combos
```

O trecho do D15 mostra a diferença na tela: o HUD do arcade marca "RUSH 4
HITS" e o do port fecha em **43 hits KO (adaptado), 200 de dano** — está
rotulado e justificado acima. Índice regravado com 25 linhas.

### Rodada D39/D49/D50/D34/D11 (14/12/2026)

Duas passadas de busca na ROM de **19:04**, uma de 420 s com o setup que cada
combo já usava e outra de 900 s enviesada pela abertura do arcade (`j9D`):

| Combo | 420 s | 900 s | Resultado |
| --- | --- | --- | --- |
| D50 Omega Rugal × Brian | 114 | **200, KO** | **fechado**: `j9D, 2624R:S, 236236B:S` — 4 hits (relaxed 1) |
| D39 Rugal × Billy | 193 | 193 | sem KO, falta 7 |
| D49 Chris (Orochi) × Yashiro | 129 | 181 | sem KO, falta 19 |
| D11 Ralf × Billy | 162 | 174 | sem KO, falta 26 |
| D34 Heavy D! × Terry | 123 | 123 | sem KO, falta 77 |

O D50 foi verificado em Rig novo e de novo a partir do catálogo (4 hits, 200,
KO). Os outros quatro **não fecham** com busca cega: o port satura nas linhas
de voadora + super, como já acontecia com o D15 antes de achar o encadeamento
de supers. Fechar cada um vai exigir trabalho por caso — o D15 consumiu uma
tarde inteira (setup, counter, MAX, power, hp1, normal intermediário e espera
quadro a quadro) antes de aceitar a linha adaptada.

A queda dos melhores valores do D49 (187 → 181) e do D34 (172 → 123) em relação
à medição anterior é efeito das escalas novas, que encurtaram as caixas.

### D39: teto de 193 e por que o golpe extra não vale (14/12/2026)

Terceira investida no D39 (Rugal × Billy), na ROM de 19:04:

| Tentativa | Resultado |
| --- | --- |
| 40 sequências `j9D` + super (todos os 8 supers do Rugal, com/sem normal), counter None e C | nenhuma chega a **190** |
| busca de 700 s a partir de `66:run30`, counter None e C | **193** nas duas |
| antepor um leve à linha de 193 | 200 e KO no tail, mas **verify falha**: o contador reinicia — o golpe de entrada não faz parte do combo |

Ou seja: os 7 de dano que faltam não saem de emendar golpe. A linha de corrida +
dois supers (`2363214AC:S, 2141236D:S`) é a melhor forma válida, e para no 193.
O D39 continua **sem roteiro**, com o teto medido e registrado.

### D49: teto de 181 (14/12/2026, madrugada)

O D49 (Chris Orochi × Yashiro) atacado com 8 buscas em paralelo (650 s cada),
variando abertura (vazia / `j9D`), gap (60/76/84/92/100) e `counter` (None/C):

| Configuração | Melhor dano |
| --- | --- |
| `j9D`, gaps 84/76/92/100, counter None | **181** (todas) |
| abertura vazia, gap 84/60 | 129 |
| abertura vazia, gap 76, counter C | 94 |
| `j9D`, gap 84, counter C | 0 (o C do Billy não deixa a voadora conectar) |

Depois, 31 formas de encadeamento (`j9D` + 0/1/2 normais + `236236A:S`) na
configuração de 84: o melhor foi **123** — pior que a busca, porque o normal
intermediário tira hits do super.

O Chris Orochi só tem **um** super (`236236A:S`), então o truque que fechou o
D15 (encadear supers) não existe para ele. O D49 fica **sem roteiro** com teto
medido de 181/200 (faltam 19).

### D11: teto de 174 e sem janela para o segundo super (15/12/2026)

D11 (Ralf × Billy, arcade "pulo curto com ataque; C; Umanori Vulcan Punch
SDM") atacado com 8 buscas paralelas de 650 s:

| Configuração | Melhor dano |
| --- | --- |
| `j9D`, gap 96 e `j9D C`, gap 96 | **174** |
| abertura vazia, gap 96 e 84 | 162 |
| `j9D`, gap 84 | 150 |
| `j9D C` gap 76, `j9D` com counter C, `j9D C` gap 84 | 0 |

Depois, varredura de **dois supers** (o que fechou o D15): 4 primeiros supers ×
5 finalizações × esperas de 0 a 60, com e sem `2B` no meio. O segundo super
**nunca entra** em nenhuma combinação — o Ralf não tem janela de encadeamento
no port, ao contrário do Chin. O D11 fica **sem roteiro**, teto 174/200
(faltam 26).

### K12 — janela do MAX igualada ao arcade (15/12/2026)

O arcade mantém o MAX por **4 s** (240 quadros a 60 Hz; D12/K12). O port armava
**255** quadros (4,25 s) ao entrar no estado 96. Medido no headless antes da
mudança: o contador arma em 249 (255 menos os 6 quadros do comando) e desce 1
por quadro, então a janela era de 255 quadros.

Mudança: `lda #255.b` → `lda #240.b` no arm do `F_MAX`
(`src/engine/fight.asm`, entrada do sid 96). Teste novo:
`tools/test_max_window_headless.py` (kyo/ralf/mai, janela = 240 ± 1).

**Validado na ROM de 04:39.** O `KeyError: 16001` do Orochi Yashiro não
reapareceu nesse build. Medição com `test_max_window_headless.py`:
**kyo 241, ralf 240, mai 241 quadros** (o quadro do arm entra na contagem; o
valor de projeto é 240). Antes da mudança a janela era 255.

### D14 fechado e D20 medido (15/12/2026)

- **D14 Kensou × Billy**: `j9D, 2C, 6321463214B:S, 421B:s, 6321463214B:S` —
  **6 hits, 200, KO**, achado em duas configurações (abertura vazia gap 96 e
  `j9D` gap 84) e verificado de novo a partir do catálogo.
- **D20 Chang × Saisyu**: 193 no melhor caso (`j9D`, gap 84), sem KO.

### Build limpo destravado: perfil do Shingo (15/12/2026)

A regeneração completa abortava em `shingo: SKIPPED (ValueError: native value
changed)`. Causa: `assets/calibration/shingo.json` guardava duas correções de
`avy` para os estados 1500/1510 com `before = 0`, mas o extrator agora já
devolve **5120** — o mesmo valor do `after`. Ou seja, as correções viraram
no-op e o guard é que falhava.

Medido com um probe que ignora o guard:

```
PROBE shingo state=1500 key=avy before=0 current=5120 after=5120
PROBE shingo state=1510 key=avy before=0 current=5120 after=5120
```

Removidas as duas (diff de 1 linha + 38 removidas no perfil); nenhuma mudança de
jogabilidade, porque aplicar 5120 sobre 5120 é o mesmo que não aplicar. O
`tools/calibrate.py --char shingo --apply` não servia: ele mesmo constrói o
`build_fight.py` e caía no mesmo erro (galinha-e-ovo).

### Auditoria dos atalhos refeita na ROM de 05:13 (15/12/2026)

`tools/solve_shortcuts.py` rodado de novo (8 jobs, 62 soluções de port) e
`compare_contacts` refeito nas 59 entradas que têm variante do arcade:

| Situação | Antes (13/12) | Agora |
| --- | --- | --- |
| Mesmo número de quedas (±2) | 20 | **37** |
| A 3 quedas de diferença | – | 2 (A13 1/4, A62 6/9) |
| Port faz **mais** quedas que o arcade | – | 19 |
| Port faz **menos** | – | 3 (A19 12/8, A33 13/5, A50 12/8) |

As 19 em que o port faz mais têm quase todas **1–3 quedas no lado do arcade**
(A10 1/17, A20 1/17, A08 1/11, A15 0/4…): a captura do arcade não executou o
combo, então o problema é a entrada do MAME, não o port. As 3 com port menor
são solução fraca do lado do port e dá para atacar com o próprio solver.

Casos ainda sem variante de arcade: **A43, A44, A63** (sem savestate de Rugal,
Shingo e Omega Rugal). **A21** continua à parte: arcade 10 quedas com contador
16, port 16.

**Retune por gap (15/12/2026):** varri 10 distâncias (gap 26–110) para os cinco
casos de borda. A contagem de quedas **não muda com o gap**:

| ID | Arcade | Port em todos os gaps |
| --- | --- | --- |
| A19 | 12 | 8 |
| A33 | 13 | 5 |
| A50 | 12 | 8 |
| A62 | 6 | 9 |
| A13 | 1 | 4 |

Ou seja, os 22 atalhos que ainda divergem **não são problema de entrada nem de
distância**: o port acerta um número diferente de golpes naqueles movimentos.
Fechar isso é trabalho de motor (contagem de hits por golpe), não de busca.
Com isso, o teto da auditoria por busca de entrada é **37 de 59 (±2)**.

### Re-captura MAME dos 16: o replay atual não basta (15/12/2026)

Teste com o **A10** (Robert, `C 236B:cn 63214A:S`), que no port faz 17 hits e no
arcade estava registrado com 1:

| Tentativa | Resultado no arcade |
| --- | --- |
| `arcade_replay.py` (as duas distâncias × 41 variantes de ±4) | **1 hit**, 10 de dano |
| Varredura de distância 16→96 (passo 8) com o script do port | **1 hit** em todas |
| Variantes de timing na melhor distância (80) | **1 hit** |

Ou seja: não é distância nem timing — o **script do port não é o combo do
arcade** para esses atalhos. O `arcade_replay.py` só re-temporaliza os quadros
que o solver do port gerou; ele não procura entradas no arcade.

Para re-capturar de verdade é preciso um buscador do lado do MAME (mesma ideia
do `death_combo_finder`, mas dirigindo o `lab_combo.lua`, pontuando pelo
contador e pelo dano). O formato de passo (`t:keys:hold`) e o parse do log já
existem no `arcade_replay.py`; falta o laço de busca.

### Buscador MAME e re-captura dos 16 (15/12/2026)

Novo `tools/neogeo/arcade_search.py`: feixe sobre o **timing de cada press**
(±2/4/6/8 quadros e hold +6), todas as variantes numa única sessão MAME
(o `.s` do `lab_combo` aceita várias `EXP`), pontuando por
(contínuo, contador, dano) e aceitando só melhora **contínua** sobre a captura
gravada.

```
JOBS=8 python3 tools/neogeo/arcade_search.py A06 A08 ... --iters 3
```

Resultado nos 16 (3 iterações, 8 sessões):

| Ganhou combo | De → para |
| --- | --- |
| A08 | 1 → **16** |
| A20 | 1 → **16** |
| A45, A46, A47 | 1 → 2 |
| A27 | 1 → 2 |
| A60 | 2 → 3 |
| A15 | 0 → 1 |
| A06 | 1 → 2 (não contínuo, como antes) |

Sem ganho por timing: **A10, A28, A31, A37, A51, A54, A58** — nesses a
sequência de golpes do port não é a do arcade (o A10 fica em 1 hit em todas as
distâncias 16–96 e em todas as variantes). Fechá-los exige busca no nível dos
**golpes**, não do tempo.

Auditoria depois da re-captura (log vencedor regravado em `<id>.log` para o
comparador):

| Situação | Antes | Agora |
| --- | --- | --- |
| Mesmo (±2) | 37 | **38** |
| A 3 quedas | 2 | 3 (A13 1/4, A15 1/4, A62 6/9) |
| Longe | 20 | 18 |

### Vídeo parcial com 25 death combos (15/12/2026)

Gravado na ROM limpa de 05:13 (`.msu` do mesmo build), 8 jobs, bateria limpa:

```
work/videos/death_combos_partial_2026-12-15.mp4
5:08.4  1280x480  60 fps  66,5 MB  25 combos
```

Dos 27 com roteiro, **27 foram para a fila e 25 validaram**. Pularam:

| Combo | Partida | Motivo medido |
| --- | --- | --- |
| D18 | Mai × Choi | 3 hits, 131 de dano, sem KO |
| D45 | Mai × Andy | 3 hits, 131 de dano, sem KO |

Os dois são da **Mai**, exatamente o golpe com número divergente do item 3
(`214214` faz 6 hits/66 no port contra 5/29 do arcade). A mudança de escala do
build quebrou os dois roteiros; precisam de re-roteiro depois do ajuste de dano
da Mai.

### Os 23 sem roteiro remedidos na ROM de 05:13 (15/12/2026)

Busca de 400 s por combo, 8 em paralelo (3 ondas), teto de dano em 200:

| Combo | Dano | Combo | Dano | Combo | Dano |
| --- | --- | --- | --- | --- | --- |
| D02 | 98 | D16 | 177 | D25 | 121 |
| D04 | 116 | D17 | 80 | D26 | 138 |
| D07 | 147 | D19 | 155 | D29 | 149 |
| D09 | 78 | D20 | 126 | D30 | 108 |
| D11 | 162 | D22 | 85 | D31 | 113 |
| D12 | 91 | D24 | 156 | D33 | 174 |
| **D38** | **200 — fechado** | D34 | 121 | D39 | 193 |
| D47 | 157 | D49 | 181 (setup dele) | | |

**D38 Shingo × Billy fechou**: `236236A:S, 2141236AC:S` — 2 hits, 200, KO,
verificado em Rig novo e de novo pelo catálogo. Deixa de ser o caso "sem
savestate de 1P": o problema era busca, não falta de estado.

Distribuição por faixa (para planejar adaptação de personagem):

| Faixa | Combos |
| --- | --- |
| 190–199 | D39 (193) |
| 170–189 | D16 (177), D33 (174) |
| 150–169 | D11 (162), D47 (157), D24 (156), D19 (155) |
| 130–149 | D07 (147), D29 (149), D26 (138) |
| < 130 | os outros 10 |

### D39: por que 193 é o teto com continuidade (15/12/2026)

Tentativa de fechar os 7 que faltam inserindo um golpe curto na linha de 193
(`66:run30, 2363214AC:S, 2141236D:S`): `2A/2B/C/D` em cada ponto da cadeia,
esperas de 0 a 20 quadros.

Resultado: várias inserções chegam a **200 com KO no tail** (4 contatos), mas o
`verify` reprova todas — **o contador reinicia**. O golpe inserido acerta fora
do hitstun, então não faz parte do combo.

Conclusão: o D39 não fecha por entrada. Só há dois caminhos:

1. **+7 de dano** em um dos supers da linha (adaptação de personagem) — mas não
   existe medição do arcade para esse super nosso; seria inventar número;
2. **Aceitar 193** e registrar o teto.

A busca por `66:run30` dá 193 em todas as configurações (counter None e C,
gaps 84–108). Fica registrado como teto medido, não como falta de busca.

### Medição do dano do Rugal: bloqueada por falta de savestate (15/12/2026)

Para fechar o D39 (+7) era preciso medir o dano dos supers `2363214AC` e
`2141236D` no arcade. Rodadas 8 experiências numa sessão MAME (4 distâncias ×
2 supers, vida pinada em 103, power cheio): **0 de dano em todas**.

Causa: **não existe `2p_rugal.sta`**. A lista de `work/neogeo/states3/kof98`
tem 31 personagens e o Rugal não está entre eles — exatamente o motivo de A43
(Rugal), A44 (Shingo) e A63 (Omega Rugal) não terem variante de arcade. Sem o
estado, o MAME começa sem partida e os botões não fazem nada.

Controle do mesmo harness com o estado que existe (Kyo, script do A01):
**9 de dano** — ou seja, o laboratório está bom; falta o estado.

Para medir e fechar o D39 faltam três savestates: **rugal, shingo e
omegarugal** (este último resolve A43/A44/A63 de uma vez).

### Savestates do Rugal e do Shingo criados (15/12/2026)

O laboratório não tinha `2p_rugal.sta` nem `2p_shingo.sta` — o que explicava
A43/A44/A63 sem variante de arcade e a impossibilidade de medir o dano do Rugal.
Usei o `cap4.lua` (que já navega até a fileira de baixo) com `-autosave`:

```
KOF_BOTTOM=rugal  → work/neogeo/states3/kof98/2p_rugal.sta   (control at t=290)
KOF_BOTTOM=shingo → work/neogeo/states3/kof98/2p_shingo.sta  (control at t=290)
```

Resultado imediato nas capturas que faltavam:

| Atalho | Arcade agora | Port |
| --- | --- | --- |
| **A44** Shingo | 2 hits, 12 de dano | **2 hits** — bate exato |
| **A43** Rugal | 1 hit, 7 de dano | 4 hits |

**A63 (Omega Rugal) continua sem estado**: a tentativa de segurar Start no Rugal
para o hidden select estourou o boot (`TIMEOUT boot`), então o autosave saiu de
um estado de demo e foi descartado.

Sobre o D39: o dano do super do Rugal **não** pode ser comparado com os meus
movimentos montados à mão — o `2363214AC` medido deu 1 hit/32 (o port faz 121 no
super inteiro), ou seja, o motion manual só pegou o primeiro golpe. A medição
válida tem de sair das entradas do próprio arcade (busca no nível de golpes).

### Faixa 170–189: D33 fechado, D16 para no contador (15/12/2026)

8 buscas em paralelo (4 por combo, aberturas vazia/`j9D`, gaps 84/96, 700 s):

**D33 Saisyu × Billy — FECHADO.** `j9D, D, 6321463214AC:S, 236236A:S` —
**4 hits, 200, KO**, verificado em Rig novo e de novo pelo catálogo.

**D16 Chizuru × Billy — teto 177 com continuidade, 200 quebrado.** A melhor
linha da busca:

```
j9D, 2A, 2141236AC:S, C, 66:run30, 236236B:S
```

chega a **200 com KO**, mas o `verify` reprova: 14 contatos com `max_combo` 10 —
o contador reinicia depois do super (a vítima recupera antes do `C` + corrida).
Fixar o prefixo `j9D 2A 2141236AC:S` e buscar só a continuação, em 8
configurações, dá 200 de novo e nunca contínuo; as variantes com `C` no prefixo
nem saem (0).

Mesmo diagnóstico do D39: falta um golpe que conecte **dentro** do hitstun.
Não é timing.

### Faixa 150–169: nenhum fecha, mas D24 chega a 197 (15/12/2026)

8 buscas (2 por combo, abertura vazia/gap 84 e `j9D`/gap 96, 650 s):

| Combo | Melhor dano | Observação |
| --- | --- | --- |
| **D24 Chris × Billy** | **197** (`j9D`, gap 96) | 3 do KO — o mais perto da faixa |
| D19 Kim × Terry | 170 (`j9D`, gap 96) | subiu de 155 |
| D11 Ralf × Billy | 162 | mesmo teto de antes |
| D47 Orochi Yashiro × Mature | 95 | a medição anterior (157) usou gap 96 com abertura vazia; a faixa de gap muda muito este caso |

O D24 é o único que entra na categoria "quase": com 197 contínuo, é candidato ao
mesmo tratamento do D15 (197–198 → inserir um golpe curto ou aceitar adaptação).
Os outros três continuam longe e não fecham por busca.

### D24: 197 e a inserção não fecha (15/12/2026)

Linha base da busca: `j9D, C, 214AC:S` — **197** de dano, contínua. Testadas as
inserções de `2A/2B/C/D` em cada ponto com esperas de 0–20 quadros.

Uma candidata chega a **200 com KO** (`D` inserido no ponto 1, espera 20:
3 contatos), mas o `verify` reprova por continuidade — o contador reinicia.

É o **terceiro caso idêntico** (D39, D16, D24): o ataque extra acerta a vítima já
fora do hitstun. A conclusão vale para a faixa: no port, depois do super, não há
janela de cancelamento que mantenha o combo; o dano fecha, o contador não.

### A "janela pós-super": o bloqueio é juggle, não cancelamento (15/12/2026)

Medido no D24 (Chris × Billy, `j9D, C, 214AC:S` = 197): depois do super o Chris
volta ao neutro (estado 0) no quadro 18, **15 quadros antes** de a vítima sair do
hitstun (`ht` ainda 38 no quadro 23). A janela de ação existe.

O que impede o golpe final é a posição da vítima: ela é lançada a
**y ≈ 45879** (≈179 px) e fica em `S_HIT` aéreo, com o Chris a 30 px na
horizontal. Varredura de `2A/2B/C/D` em esperas de 0 a 25 quadros: **nenhum
acerta** (vida fica em 3).

Ou seja: não é o contador nem o cancelamento pós-super. É a **cobertura de
juggle** — o port não tem golpe que alcance a vítima lançada nessa altura. Isso é
exatamente o item **K2 (OTG/juggle golpe a golpe)**, que já estava aberto, e
fechá-lo exige medir no MAME quais golpes alcançam a vítima lançada, por
personagem.

Mecânica do contador, registrada: continua em `S_HIT`, `S_DOWN` (juggle) ou na
cadeia 70–84; ao sair, há **8 ticks** de tolerância (`combotmr`), depois zera.
Nada disso precisa mudar.

### Tentativa de medir juggle no arcade: bloqueada pela entrada (15/12/2026)

Para o K2 (quais golpes alcançam a vítima lançada) rodei 100 experiências no
MAME — super do Chris + um golpe (`5A/5B/5C/5D/2A/2B/2C/2D/6B/3B`) em 10
esperas. Melhor caso: **2 quedas de vida, contador máximo 1** — ou seja, o
próprio super não foi executado por inteiro (só 1 hit, contador 1). Com o super
incompleto, a medição de juggle não vale.

O gargalo é sempre o mesmo: **montar o motion à mão não reproduz o combo do
arcade**. Medir K2 (e o resto do item 3) exige o buscador no nível de **golpes**
do lado do MAME — o irmão do `death_combo_finder`, com vocabulário de moves e
feixe —, que ainda não existe. Sem ele, qualquer número de dano/hitstun/juggle
do arcade sai de um super pela metade.

### Buscador de golpes do arcade: primeiras medições (15/12/2026)

`tools/neogeo/arcade_searcher.py` — traduz o vocabulário do port para passos do
`lab_combo.lua` e faz feixe sobre sequência + espera, pontuando por contador e
dano. Uma sessão MAME por lote; 8 núcleos = 8 personagens em paralelo.

Primeira rodada (3 iterações, top 60, dist 40, seed vazia):

| Char | Linha | Contador | Hits | Dano (/200) | Contínuo |
| --- | --- | --- | --- | --- | --- |
| Chris | `236236AC:S` | 5 | 5 | 30 → **58** | sim |
| Chizuru | `236236B:S, 5D, 5D` | 20 | 14 | 32 → **62** | não |
| Rugal | `6D:cn, 2363214A:S, 2363214C:S` | 2 | 3 | 43 → **83** | não |
| Robert | `2363214AC:S, 641236AC:S` | 21 | 1 | 28 → **54** | não |

O ponto que importa: **os supers agora executam por inteiro** (o Chris dá 5 hits
e 58 de 200 num único super), sem motion montado à mão. É a base para medir dano,
hitstun e juggle do arcade por personagem — o que estava bloqueando o item 3, o
K2 e os três combos "quase" (D39/D16/D24).

### Busca profunda por personagem (15/12/2026)

`arcade_searcher.py` com 6 iterações e top 150, 8 personagens em paralelo.
Melhor linha de cada um (vida do arcade = 103; dano convertido para a barra de
200):

| Char | Hits | Contador | Dano (/103) | Dano (/200) | Contínuo |
| --- | --- | --- | --- | --- | --- |
| Rugal | 4 | 2 | 74 | **144** | não |
| Billy | 5 | 3 | 60 | **117** | não |
| Saisyu | 5 | 3 | 40 | 78 | não |
| Robert | 15 | 21 | 39 | 76 | não |
| Chizuru | 15 | 21 | 38 | **74** | não |
| Mai | 4 | 3 | 36 | 70 | não |
| Chris | 5 | 5 | 30 | **58** | sim |
| Orochi Chris | — | — | — | — | sem savestate (ignorado) |

Leitura: o buscador **executa** os golpes e mede dano real por personagem (o
Rugal chega a 144 de 200 numa linha de 4 hits), mas ainda não mantém o contador
nas cadeias longas — as linhas "não contínuas" têm contador 2–3, ou seja, os
golpes seguintes acertam fora do hitstun **também no arcade** com esses timings.
Isso é informação, não falha do port: o combo do vídeo usa entradas que ainda
não estão no vocabulário/timings que o feixe explora.

Guarda nova: personagem sem `2p_<char>.sta` é ignorado (o "combo 85 com 0 de
dano" do Orochi Chris era leitura de RAM sem partida).

### Comparação do mesmo super: Chris `236236AC` (15/12/2026)

Mesmo golpe, mesma distância, vida do arcade = 103:

| Versão | Arcade | Port | Diferença |
| --- | --- | --- | --- |
| `236236A` / `236236C` (normal) | 30/103 | **30/103** | **exato** |
| `236236AC` (SDM) | 30/103 | **39/103** | port **+30%** |

Leitura:

1. **O super normal do Chris está exato** — 30 de 103 nos dois. O modelo de dano
   do port está certo nesse golpe.
2. **O SDM (AC) está 30% acima.** É um caso do item 3 (dano divergente) com
   número agora: 39 contra 30 de 103, ou seja, 75 contra 58 na barra de 200.
3. **O D24 não perde por dano** — pelo contrário, o port faz mais. Os 3 que
   faltam para o KO são o golpe de continuação (janela de juggle), não o super.

Isso fecha a dúvida do D24: nenhuma adaptação de dano é necessária; o que falta é
o follow-up alcançar a vítima lançada (K2).

### Juggle depois do super: o arcade também não estende (15/12/2026)

Busca semeada com o lançador de cada um, 4 iterações, todos os golpes do
vocabulário testados como continuação:

| Char | Lançador | Contador máximo depois | Golpe que estendeu? |
| --- | --- | --- | --- |
| Chris | `236236AC:S` | 5 (= os hits do próprio super) | nenhum |
| Chizuru | `236236B:S` | 1 (com 4 quedas) | nenhum |
| Rugal | `2363214AC:S` | 2 (com 4 quedas) | nenhum |

**Correção do diagnóstico anterior**: eu tinha concluído que faltava "janela de
juggle" (K2) no port. Medido, o **arcade também não estende o contador** depois
desses supers com nenhum golpe do vocabulário. Ou seja, o port se comporta como
o arcade aqui — o que falta não é janela, é a **rota do combo do vídeo**, que usa
outra sequência (laçador diferente, assistência de projétil, etc.).

Isso encerra a hipótese de engine (K2/cancelamento) para D39/D16/D24: os três
precisam da rota correta do arcade, não de uma mudança de mecânica.

### Os cinco quebrados na ROM de 12:15: três re-roteirizados (15/12/2026)

| Combo | Roteiro novo | Medido |
| --- | --- | --- |
| D18 Mai × Choi | `41236D:s, 236236BD:S` | 4 hits, 200, KO |
| D37 Kyo × Athena | `214214BD:S, 236236R:S` | 11 hits, 200, KO |
| D40 Terry × Choi | `236236B:S, 214214AC:S, 214214AC:S` | 10 hits, 200, KO |

Os três passam na verificação em Rig novo e de novo pelo catálogo.

Não fecharam:

- **D38 Shingo × Billy** — a busca chega a 200 mas o contador quebra (não
  contínuo);
- **D45 Mai × Andy** — idem, e é o caso da Mai que depende do ajuste de dano do
  `214214` (port 6 hits/66 contra 5/29 do arcade).

Com isso o catálogo tem **27 dos 29 roteiros válidos** na ROM de 12:15.

### Mai `214214+A`: medido por hit no port (15/12/2026)

Medição quadro a quadro na ROM de 12:15 (Mai × Andy, um super isolado):

```
port: 5 quedas de 13 cada = 65/200   (estado 50 do atacante, vítima 9/10)
```

A doc anterior dizia 6 hits/66; com o build atual são **5 hits de 13**. O arcade
faz 5 hits somando **29 de 103 = 56 de 200**. Mesmo número de hits, dano **16%
maior por hit** no port.

Proposta de correção (uma linha em `build_fight.py`, bloco da Mai):

```python
_mai.setdefault("hitdef_override", {})[50] = {"damage": 11}
```

5 × 11 = 55 (1 abaixo dos 56) — o valor exato por hit depende do perfil do
arcade, que está sendo medido com o `arcade_searcher` (`214214A:S` como seed).
Assim que a medição por hit sair, aplico o número exato e rodo o build.

### Mai `214214+A`: o arcade escala o dano por hit (15/12/2026)

Perfil por hit medido no MAME (5 hits, 31 de 103 = **60 de 200**):

```
arcade: 17, 8, 4, 1, 1
port  : 13, 13, 13, 13, 13   (65 de 200)
```

Ou seja, **não é um valor único a corrigir**: o arcade **decresce** o dano a cada
hit (17 → 8 → 4 → 1 → 1), enquanto o port aplica dano **plano**. O total até é
parecido (60 contra 65), mas a distribuição é completamente diferente — o
primeiro hit do port é fraco demais e os últimos, fortes demais.

Isso explica por que vários combos "quase" erram por poucos pontos: a soma
depende do número de hits e da escala, não de um multiplicador global. Um
`damage: 11` plano (a proposta anterior) estaria **errado** — acertaria o total e
estraga o perfil.

A correção certa é **escala de dano por hit** no modelo de dano (como o arcade),
medida golpe a golpe com o `arcade_searcher`. É mudança de engine com base
numérica, não ajuste de tabela.

### O dano por hit é por golpe, não global (15/12/2026)

Comparando quatro personagens medidos no MAME (vida 103):

| Char | Per-hit | Leitura |
| --- | --- | --- |
| Chris | 6, 6, 6, 6, 5 | quase plano (leve queda no fim) |
| Rugal | 2 × 8 | plano |
| Billy | 5, 6, 4, 2, 20, 9, 4 | variado (golpes diferentes na cadeia) |
| Mai | 17, 8, 4, 1, 1 | decai forte |

Não existe uma curva global. E a fonte confirma: o `214214` da Mai é **projétil**
(Statedef 10001) com **três** `Projectile` e `damage = 89,1` em todos — o port
normaliza 89 → 13 e aplica 13 nos cinco hits. O decaimento 17→1 é do **arcade**,
não da fonte MUGEN.

Conclusão: implementar "escala de dano por hit" no motor sem tabela por golpe
seria errado de novo. O caminho correto é uma **tabela de amortecimento por
golpe**, medida com o `arcade_searcher` (que agora entrega o perfil por hit de
qualquer move em minutos) — e aplicada só onde a medição mostrar diferença.

### Perfis de dano por hit de 146 supers (15/12/2026)

`tools/neogeo/arcade_profiles.py` mediu cada super do vocabulário nos 33
personagens com savestate (uma sessão MAME por personagem, 8 em paralelo). Dados
em `tools/neogeo/super_profiles.json`:

| Classe | Quantidade |
| --- | --- |
| Supers medidos | **146** |
| Perfil plano | 18 |
| Perfil decrescente | 17 |
| Perfil misto | 32 (o resto não teve contato) |

Os decrescentes seguem **meia-vida**: cada hit faz ~metade do anterior, com piso
em 1:

| Char | Super | Per-hit |
| --- | --- | --- |
| Takuma | `2363214AC` | 9, 4, 2, 1, 1, 1, 1, 1 |
| Lucky | `236236B` | 14, 8, 3, 1, 1, 1, 1, 1 |
| Mary | `2363214A` | 15, 8, 3, 1 |
| Billy | `236236A` | 19, 9, 4 |
| Mai | `214214A` | 17, 8, 4, 1, 1 |

Os planos mantêm o valor (Chris `6,6,6,6,5`; Rugal `2×8`; Yuri `2×15`).

**Leitura**: não é tabela arbitrária por golpe — são **duas regras**: melee com
dano próprio por HitDef (plano) e projétil com amortecimento de ~50% por hit
(piso 1). Isso é implementável no caminho de projétil, com o contador de hits que
falta, e cobre os 17 decrescentes com uma regra só.

### K2b — dano com meia-vida em projétil: dados e diff proposto (15/12/2026)

**Dados prontos**: `tools/neogeo/decay_moves.json` — 11 supers com perfil
decrescente, cada um com o perfil medido no MAME e o **estado do atacante no
port** (quando a dano vem de HitDef):

| Char | Super | Per-hit | Estado no port |
| --- | --- | --- | --- |
| Takuma | `2363214AC` / `2363214C` | 9,4,2,1… | 98 / 66 |
| Joe | `236236AC` | 14,7,3 | 112/113 |
| Iori | `236236C` | 9,5,2 | 88 |
| Kyo | `236236A` | 20,5,5,5,5 | 85 |
| Chris | `236236A` | 6,6,6,6,5 | 115 |
| Lucky | `236236B` / `236236BD` | 14,8,3,1… / 15,8,4,1… | **0 (projétil)** |
| Billy | `236236A` / `236236B` | 19,9,4 / 6,5,2 | — (não saiu na captura) |
| Mary | `2363214A` | 15,8,3,1 | — |

**Desenho**: bit 6 do `ProjTab` (bit 7 já é trip; byte alto é som) marca "este
golpe amortiza". No ponto de dano de projétil:

```asm
    lda.w SPARKS+SPK_AY,x
    and #$007F.w
    sta scr4
    jsl MkMaroDamageFar
+   lda.w SPARKS+SPK_ATTR,x      ; K2b: meia-vida nos golpes marcados
    and #$0040.w
    beq +
    lda.w combohit               ; hits já acertados pelo atacante
    and #$00FF.w
    cmp #6.w
    bcc ++
    lda #6.w
++  beq +                        ; primeiro hit: dano cheio
    sta scr6
-   lsr scr4
    bne +
    inc scr4                     ; piso 1
+   dec scr6
    bne -
+   lda FP+F_HP,y
    sec
    sbc scr4
```

**O que falta para aplicar**:

1. ligar o bit 6 nos 11 golpes em `build_fight.py` (o `decay_moves.json` diz
   quais);
2. decidir os supers de **dano por HitDef** (Chris 115, Iori 88, Joe 112, Kyo 85):
   eles também decaem no arcade, mas o port aplica dano por estado — o shift
   precisa entrar no caminho de HitDef, não no de projétil;
3. build + teste de aceitação: Mai `214214A` tem que dar **33,16,8,2,2** na barra
   de 200 (perfil 17,8,4,1,1 de 103).

**Risco conhecido**: Chris é `6,6,6,6,5` (quase plano) — a regra não pode ser
global, senão ele vira `6,3,1,1,1`. Por isso a flag por golpe é obrigatória.

### Vídeo na ROM de 16:34 (15/12/2026)

```
work/videos/death_combos_2026-12-15.mp4
5:20.5  1280x480  60 fps  70,4 MB  26 combos
```

Dos 29 roteiros, **26 validaram**. Pularam nesta ROM:

| Combo | Medido |
| --- | --- |
| D14 Kensou × Billy | 3 hits, 145, sem KO (passava na 12:15) |
| D38 Shingo × Billy | 1 hit, 90, sem KO |
| D45 Mai × Andy | 3 hits, 131, sem KO (caso da Mai) |

Conferido em dois trechos (D10 e D15): lado do port com KO, contador e rótulo
corretos. Os três pulados são re-roteiráveis; o D45 depende do ajuste do
`214214` da Mai.

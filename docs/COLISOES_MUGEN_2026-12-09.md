# Colisões fiéis ao MUGEN (2026-12-09)

## O que o MUGEN faz

Fonte: documentação do Elecbyte (`air.html`, `tutorial2.html`,
`tutorial4.html`) e o guia da comunidade (MUGEN Guild, tutorial de collision
boxes).

- `Clsn1` é a **hitbox** de ataque e `Clsn2` é a **hurtbox**.
- Um golpe acerta quando **qualquer** retângulo `Clsn1` se sobrepõe a
  **qualquer** retângulo `Clsn2` do adversário. Os retângulos de um mesmo
  frame **não** são fundidos: o vazio entre dois deles continua vazio.
- Cada elemento de animação pode declarar seu próprio conjunto. Sem
  declaração, vale `Clsn1Default`/`Clsn2Default`; declarar o tipo com `0`
  desliga as caixas daquele elemento.
- As coordenadas são relativas ao eixo do personagem (x = 0 no centro,
  y = 0 nos pés, y negativo para cima), em inteiros, e são espelhadas
  quando o personagem vira.
- A caixa de empurrão (pushbox) é separada: vem de `[Size]`/`Width`, não
  de `Clsn1`/`Clsn2`.

## O que o port fazia

`tools/build_fight.py` reduzia cada frame a **um** retângulo de ataque e
**um** de defesa, unindo todos os retângulos do AIR. O runtime testava
apenas esse par (`HitOne`/`MakeBox`), com coordenadas em **byte assinado**.

Consequências:

- **Alcance fantasma**: dois punhos separados, ou os nove segmentos do
  bastão do Billy (anim 1790), viravam um retângulo único que cobria o
  vazio entre eles.
- **Corte em 127 px**: caixas de super/tela cheia (ex.: Chizuru 4700,
  Omega Rugal 1357, Chang 3510) e sentinelas `-9999` eram truncadas para
  `[-128, 127]`, encolhendo hitboxes e hurtboxes.
- **Compensações globais**: para o golpe de ponto morto não falhar, o
  runtime alargava *toda* caixa de ataque até o eixo (`x = 0`) e garantia
  20 px de alcance. Em frames com várias caixas isso reconstruía a união
  que se queria evitar.

## O que mudou

- O AIR mantém o **conjunto autorado** por elemento. Retângulos duplicados
  e retângulos contidos em outro são removidos (redução exata para o teste
  de sobreposição), mas nada é unido.
- Registros de caixa viraram `contagem` + N retângulos. Cada retângulo tem um
  byte de formato: `0` = quatro bytes assinados (compacto), `1` = quatro
  words assinados de 16 bits. Assim as caixas grandes e sentinelas como
  `-9999` chegam intactas, sem o clamp antigo, e o caso comum (coordenadas
  dentro de ±127) continua compacto para caber na janela de 16 KiB por
  personagem.
- `HitOne` percorre **todos os pares** `Clsn1 × Clsn2` (`HitBoxTest`); `MakeBox`
  recebe o índice da caixa (`HO_BSEL`) e devolve um retângulo de cada vez.
- A geometria (`HitBoxTest`, `BoxUnion`, `MakeBox`/`BoxDecode`, `MinReachBox`)
  saiu da seção `Fight` (banco 50, que chegou ao teto de 32 KiB) para
  `src/engine/hit_box_far.asm`, no banco 119 junto do SuperLock, chamada por
  `jsl`.
- O descarte rápido compara as uniões **em coordenadas de tela**
  (`UnionScreen`: espelha x quando o lutador olha para a esquerda, soma o X
  em pixels e pendura y em `GROUND_Y - Y`, igual ao `MakeBox`). Comparar as
  uniões relativas ao eixo de cada lutador fazia todo golpe de perto e todo
  agarrão falhar. A união do atacante é antes alargada (`UnionWidenAtk`)
  para cobrir o que o `MakeBox`/`MinReachBox` podem acrescentar (eixo, 20 px
  à frente, corpo inteiro no blowback aéreo), então o descarte nunca recusa
  um par que acertaria.
- As comparações assinadas usam `SEC`/`SBC`: `CMP` não atualiza o flag V e
  o `BVC` seguinte lia um valor velho.
- A compensação de ponto morto (esticar até o eixo, piso de 20 px) agora
  só vale quando o frame tem **uma** caixa de ataque, preservando o
  comportamento antigo dos jabs sem recriar a união em golpes multi-caixa.
- O `AnimTab` continua com 8 bytes por frame: o id de caixa segue em um
  byte. Como o MUGEN pode ter mais de 255 conjuntos distintos por
  personagem, os ids vão para os conjuntos **mais usados**; variantes raras
  são dobradas no conjunto mais próximo (ataques são poucos e ficam
  exatos). O build imprime quantos conjuntos foram dobrados.

## Desempenho

O pior frame medido no AIR tem 9 caixas de ataque e 9 de defesa (Omega
Rugal 1034), o que custaria 81 construções de retângulo por tique. Para
evitar isso, `HitOne` calcula antes a **união** de cada conjunto
(`BoxUnion`) e sai cedo quando as duas uniões não se tocam — o caso comum
de whiff custa O(n+m) leituras. Só quando as uniões se sobrepõem o laço de
pares roda, e para no primeiro par que acerta.

## Limites conhecidos

- A pushbox continua fixa em 24 px (`BODY_SEP`) para todos; ainda não lê
  `[Size]`/`Width` por personagem.
- Prioridade de golpe (`priority`), `HitDef` por elemento e `NotHitBy` são
  tratados pelo estado, não pela geometria.
- Projéteis usam tabelas próprias (`ProjTab`), não `Clsn1`/`Clsn2`.

## Validação

- `python3 tools/build_fight.py` — gera os novos registros; imprime
  dobramentos, se houver.
- `python3 -m unittest tools.tests.test_air_boxes` — confere que o bastão
  do Billy mantém várias caixas e que coordenadas fora de `[-128,127]`
  sobrevivem.
- `tools/test_close_hits_headless.py` — garante que os jabs de ponto morto
  continuam acertando.

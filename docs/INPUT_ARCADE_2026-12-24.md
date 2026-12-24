# Entrada de comandos no estilo do arcade

A leitura de especiais, supers e MAX passou a seguir o port de Kyo e Iori
(`kof98_64/kof98_snes_port`, `read_input` e `motions`). Cada movimento é
acompanhado a cada mudança de direção; antes, ele era reconstruído de trás
para a frente a partir das últimas 16 entradas do direcional.

- Motor: `src/engine/input_motion.asm`
- Tabelas: `tools/input_motions.py`, usado por `tools/build_fight.py`
- `src/engine/cmd_match.asm` ficou só com corrida, recuo e golpes de apertar
  repetido. `cmd_simple.asm` foi removido.

## Regras

| Regra | Valor |
|---|---|
| Tempo entre uma direção e a próxima | 16 quadros (28 em comandos só aéreos) |
| Botão depois da última direção | até 14 quadros |
| Direcional solto antes do botão | até 7 quadros |
| Botão adiantado guardado | 8 quadros (16 durante um cancelamento) |
| Dois botões | até 2 quadros de diferença |
| Carga | 40 quadros |

- A contagem para no hitstop (`CB_CLK`), então dá para fazer o comando durante
  o impacto.
- A primeira direção vale até ser solta, por mais tempo que tenha ficado
  apertada.
- Vence o movimento completado por último. Se dois terminam juntos, vence o
  super que a barra paga; depois, o movimento mais longo.
- Sair da última direção de propósito (qcf, trás + C) dá o golpe normal.
- Um botão apertado no meio de um super dá 12 quadros a mais ao próximo passo.
  É isso que permite os atalhos de `tools/arcade_shortcuts.py`.
- Um especial consome o movimento usado; um super apaga tudo.
- Com outro botão de ataque preso, especiais e supers não saem.
- A corrida e o recuo exigem dois toques limpos. Antes, rolar 2-3-6 sem botão
  já fazia correr.
- Frente ou trás + botão pede a direção exata no chão: 3+B é o B agachado, não
  o 6+B. No ar, a diagonal vale. Os arremessos não mudaram.
- Na carga, 3 não conta como frente: soltar a defesa agachada não dá golpe.
- Terry, King, Duck King, Andy, Kim, Billy e Brian aceitam também a forma
  rolada por baixo (2141236 ou 2363214) dos comandos 2-4-6 e 2-6-4.

## Limites

- Golpes normais não ficam guardados: valem no quadro em que são apertados.
- Arremesso com dois botões e CD ainda pedem os dois no mesmo quadro.

## Memória

`$5A20-$5A4F` (P2 em `+$40`) guarda o progresso dos 16 movimentos possíveis, e
`$5AA0-$5AAD` (P2 em `+$40`) o botão à espera. `$5AB0-$5ABF` e `$5AF0-$5AFB`
são rascunho. O código fica no banco 117, em `$E000`.

O gerador precisa rodar de novo antes da próxima ROM: o formato das tabelas
`Mot` mudou.

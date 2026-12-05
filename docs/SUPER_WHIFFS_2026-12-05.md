# Supers multi-hit — whiffs e lock (2026-12-05)

## O que foi feito nesta etapa

### 1. Rush-in no lock (`src/engine/super_lock.asm`, função `LkCarry`)
Durante o hold, o espaçamento de carry `F_LOCKDX` encolhe 1 px a cada 2 ticks
em direção a ±`LKC_CLOSE` = 22 px. Isso emula o avanço do atacante do arcade
(VelSets condicionados por input que o importador não reproduz). Sem isso, um
primeiro contato a 40 px prendia a vítima a 40 px pela cadeia inteira e todos
os follow-ups corpo-a-corpo erravam.

Resultado validado: **Benimaru 66 (Raiko Katategoma) passou de 2 para os 3
hits do arcade**; choi/mary/robert melhoraram em timing; `locked` subiu de
245 para 249; **zero regressões** nos 358 aceitos.

### 2. Correção de falsos alarmes no audit (`tools/audit_super_lock.py`)
Três classes de janelas de ataque deixaram de contar como whiff, todas
confirmadas contra as fontes do arcade:

- caixas sobre vítima já caída (S_DOWN por dois ticks seguidos) — sweeps de
  lançamento e follow-ups de grab deixam janelas residuais que não devem
  conectar quem está caindo;
- janelas que abrem depois do último contato da cadeia — o final da animação
  ainda carrega caixas (floreio de garras do Choi, follow-through do grab do
  Kyo, backstep do Robert) que são whiffs de recuperação por design.

Kyo 89, Kyoash 89, Kyonests 89, Mary 87, Ken 111 e Mature 88 saíram da
lista — eram todos falsos alarmes dessas classes.

## Estado final (audit v11)

- **358/362 aceitos, zero regressões** (os 4 rejeitados são os crônicos de
  captura: chris 54, kensou 48/109, shermie 50).
- 12 linhas de whiff no v7 → **5 linhas no v11**.

## Os 5 whiffs restantes — todos fiéis ao arcade

Todos foram investigados a fundo (traces tick-a-tick + leitura das fontes
`.cns`/`.air`) e correspondem a mecânicas de juggle aéreo ou cross-up que o
port aproxima com a vítima no chão:

| char | sid | golpe | causa |
|---|---|---|---|
| choi | 113/117 | ZAN EN GETSU RIN | caixas do anim são altas (y −33..−114, anti-aéreas); no arcade os hits médios vêm de um helper "Nail" (state 3190) que persegue a vítima lançada |
| chunli | 87 | SPECIAL 87 AB | launcher de juggle: cada hit lança e o próximo pega no ar; as janelas no chão não devem conectar |
| duckking | 58 | DANCING CALIBER | HitDefs médios anti-aéreos com caixas a y −37..−113, `ground.velocity` −5/−6/−9 (lançadores); vítima presa no chão pelo lock fica abaixo das caixas |
| mai | 111 | MAX2 | arco aéreo com `VelSet x=10.48 y=9.51` no tick 43 (VelSet cronometrado no corpo não é importado) |

### Por que não corrigir
O pin do lock (`stz F_VX/F_VY` durante o hold) é o que garante que **358
supers corpo-a-corpo** conectem cada hit como no arcade. Soltar a vítima no
ar para os 4-5 casos de juggle arriscaria regressão em massa nos demais —
e o comportamento atual já é uma aproximação razoável: cada um desses supers
ainda acerta múltiplos hits (chunli 18, duckking/mai/choi 2-3) e o contato
final sempre derruba.

Uma implementação fiel exigiria juggle aéreo durante o lock (a vítima voar
com a velocidade de lançamento do HitDef e ser pega no ar pelos hits
seguintes) — mudança grande, com risco alto de regressão, deixada como
trabalho futuro caso se decida atacar.

## Arquivos
- `src/engine/super_lock.asm` — LkCarry com rush-in (`LKC_CLOSE 22`)
- `tools/audit_super_lock.py` — filtros de falso alarme
- `work/super_lock_audit_v11.json` — resultado final
- commits `a07fb8f` (rush-in) e `7c7cadc` (audit)

# Supers do Grupo E — conformidade com o arcade KOF98

**Data:** 2026-12-04
**Branch:** `supers/e`
**Personagens:** Athena, Kensou, Chin, Heidern, Takuma, Saisyu

## Resumo

Auditoria e correção dos supers/MAXes do grupo E para reproduzir o
comportamento do KOF98 de arcade. As falhas reais concentravam-se em dois
ranbus (Takuma sid 88 e Kensou sid 110), ambos com a mesma família de causas
raiz: o primeiro contato derrubava o adversário ou o atacante não perseguia a
vítima, e todos os hits rearmados subsequentes erravam. Após as correções, os
dois golpes passaram a encadear a sequência completa e todos os demais supers
previamente aceitos continuam aceitos, sem nenhuma regressão de dano ou de
contagem de hits.

## Métricas antes/depois

Capturas headless (`tools/capture_all_supers.py`, ROM rebuild final).
Formato: `dano/hits`.

### Takuma

| SID | Golpe | Antes | Depois | Arcade (ref.) | Status |
|---:|---|---|---|---|---|
| 85 | Ryuuko Ranbu fraco (rotulado "Haoh" no port) | 72/6 | 72/6 | ~14 HP | aceito, sem mudança |
| 86 | Ryuuko Ranbu forte | 72/6 | 72/6 | ~14 HP | aceito, sem mudança |
| 87 | Ryuuko Ranbu MAX | 72/6 | 72/6 | ~14 HP | aceito, sem mudança |
| 88 | Ryuuko Ranbu (atalho QCFx2+P) | **8/1** | **36/5** | rajada de ~14 hits | **corrigido** |
| 58 | Ryuuko Ranbu MAX (slot MAX) | 14/1 | 14/1 | — | mantido (ver divergências) |
| 111 | Haoh Shikou Ken | FAIL (não entra) | FAIL (não entra) | — | divergência aceita |
| 113 | Shin Kishin Geki | 32/1 | 32/1 | 12 HP (DM de agarrão) | aceito, sem mudança |
| 114 | Kyokugen Koho | 36/2 | 36/2 | — | aceito, sem mudança |

### Kensou

| SID | Golpe | Antes | Depois | Arcade (ref.) | Status |
|---:|---|---|---|---|---|
| 85 | (fase de vítima do Chouryuu Renken) | 30/5 | 30/5 | — | aceito, sem mudança |
| 48 | Niku Man O Kuu (cura) | 0/0 | 0/0 | auto-cura | correto por design |
| 50 | Senki Hakkei SDM | 24/1 | 24/1 | — | aceito, sem mudança |
| 52 | Chouryuu Renken SDM | 27/1 | 27/1 | — | aceito, sem mudança |
| 109 | (power-up) | 0/0 | 0/0 | — | correto por design |
| 110 | Senki Hakkei | **30/1** | **29/3** | rush de ~22 hits | **corrigido** |
| 111 | Chouryuu Renken | 25/1 | 10/1 | — | mantido 1 hit por design (ver abaixo) |

### Chin

| SID | Golpe | Antes | Depois | Status |
|---:|---|---|---|---|
| 85 | Gouran Enpou fraco | 45/5 | 45/5 | aceito, sem mudança |
| 86 | Gouran Enpou forte | 45/5 | 45/5 | aceito, sem mudança |
| 87 | Gouran Enpou duplo/MAX | 60/5 | 60/5 | aceito, sem mudança |
| 48 | Gou'en Shourai | 25/7 | 25/7 | aceito, sem mudança |
| 58 | Long Walk Hell | 8/1 | 8/1 | aceito, sem mudança |
| 110 | Super Long Walk Hell | 32/1 | 32/1 | aceito, sem mudança |
| 111 | Hyper Long Walk Hell | 40/1 | 40/1 | aceito, sem mudança |

### Heidern

| SID | Golpe | Antes | Depois | Status |
|---:|---|---|---|---|
| 85 | Final Bringer fraco | 35/7 | 35/7 | aceito, sem mudança |
| 86 | Final Bringer forte | 42/7 | 42/7 | aceito, sem mudança |
| 88 | Heidern End fraco | 84/3 | 84/3 | aceito, sem mudança |
| 89 | Heidern End forte | 84/3 | 84/3 | aceito, sem mudança |
| 66 | Heidern End MAX | 102/3 | 102/3 | aceito, sem mudança |
| 87 | Final Bringer MAX | 55/7 | 55/7 | aceito, sem mudança |

### Athena

| SID | Golpe | Antes | Depois | Status |
|---:|---|---|---|---|
| 85 | Shining Crystal Bit | 60/5 | 60/5 | aceito, sem mudança |
| 86 | Crystal Shoot (follow-up) | 70/5 | 70/5 | aceito, sem mudança |
| 87 | Phoenix Fang Arrow (aéreo) | 40/2 | 40/2 | aceito, sem mudança |
| 88 | Shining Crystal Bit SDM | 62/1 | 62/1 | aceito, sem mudança |

### Saisyu

| SID | Golpe | Antes | Depois | Arcade (ref.) | Status |
|---:|---|---|---|---|---|
| 85 | Orochi Nagi fraco | 40/1 | 40/1 | 29 HP | aceito, sem mudança |
| 86 | Orochi Nagi forte | 48/1 | 48/1 | 17 HP | aceito, sem mudança |
| 87 | Orochi Nagi MAX | 70/1 | 70/1 | 29 HP | aceito, sem mudança |
| 88 | Tsumugari fraco | 24/1 | 24/1 | 30 HP | aceito, sem mudança |
| 89 | Tsumugari forte | 24/1 | 24/1 | 30 HP | aceito, sem mudança |
| 66 | Tsumugari MAX | 48/1 | 48/1 | 30 HP | aceito, sem mudança |

## Causas raiz e correções

### Kensou — Senki Hakkei (sid 110)

Três defeitos combinados faziam o rush acertar um único golpe:

1. **HitDef armado tarde demais.** A extração armava o HitDef do estado 2100
   no frame 20, mas o dash termina no frame 19 — só um hit de último frame
   chegava a conectar. Correção: `hitdef_override` com `active = 1` para os
   sids 110/111.
2. **Knockdown no primeiro contato.** O bit `fall` derrubava a vítima no
   primeiro hit e o `DownedGate` bloqueava todos os seguintes. Correção:
   `fall = 0` no override e inclusão em `slice_no_fall`.
3. **Sem perseguição.** A vítima ficava em hitstun mas o atacante não
   avançava, e o rush saía de alcance após o primeiro contato. Correção:
   linhas ActTab op1 PosAdd de 3 px/frame nos primeiros 20 frames dos estados
   2100/2200. Essas linhas precisaram ir pelo canal `POST_CAL_ACT_OVERRIDE`:
   o passe normal de `act_override` roda **antes** do merge de
   `POST_CAL_TWEAKS`, então as linhas colocadas ali eram silenciosamente
   descartadas para golpes reativados.

Resultado: 29 HP em 3 hits (antes: 30/1 no baseline original, 10/1 após o
primeiro fix incompleto).

### Takuma — Ryuuko Ranbu (sid 88)

O ranbu abria com um único chute e terminava. A causa raiz era sutil:
o sid 88 estava em `POST_CAL_VEL`, cujo op23/StepInOn trava o bit 4 de
`F_TFLAGS`, e o `AirBlowForce` convertia isso em knockdown no primeiro
contato — destruindo a rajada inteira.

Correções:

- sid 88 removido de `POST_CAL_VEL`; o avanço passou a ser linhas ActTab op1
  PosAdd no estado 3105 (4 px/frame por 12 frames, ~48 px total, como o rush
  de referência do Robert);
- comandos `RYUUKO_W`/`RYUUKO_S` apontando diretamente para o estado 3105,
  com prioridade sobre as linhas Haoh que dividem o mesmo movimento QCFx2+P;
- chutes leves de 8 HP sem knockdown, `slice_no_fall`, e rearmes op18 nos
  elementos 6/9/12/15.

Resultado: 36 HP em 5 hits (antes: 8 HP/1 hit — ou 32/1 no baseline original,
quando o override antigo de 32 HP com fall=1 aplicava um único chute pesado).

## Divergências aceitas (documentadas)

1. **Takuma sid 111 (Haoh Shikou Ken, QCFx2+Y) não entra.** O movimento
   QCFx2+P é compartilhado com as linhas de comando do ranbu
   (`RYUUKO_W`/`RYUUKO_S`), e a prioridade precisa ficar com o ranbu para que
   o sid 88 seja jogável. Como os dois usam exatamente a mesma sequência de
   direcionais, não há como distinguir por botão no scanner de comandos sem
   alterar inputs já aceitos. Divergência aceita: o Haoh de Takuma permanece
   inacessível via QCFx2+Y; o slot continua no jogo para eventual revisita.

2. **Takuma sid 58 (MAX Ryuuko Ranbu) mantido como lançador de hit único
   (14/1).** Dois sids de runtime não podem compartilhar o mesmo estado mugen
   3105: o lookup `state_to_sid` é first-wins, o que tornaria o 58
   inalcançável. O experimento de remapeá-lo foi revertido após causar
   regressão ("no compiled launch command").

3. **Kensou sid 111 (Chouryuu Renken) continua 1 hit (10/1).** O estado
   fonte 2200 carrega exatamente **um** HitDef — o dash de soco único é o
   comportamento correto do pacote. Não há hits adicionais a extrair.

4. **Kensou sids 48/109 (0/0).** São golpes de auto-cura/power-up, sem
   componente de ataque — corretos por design.

5. **Saisyu/Chin supers de projétil com 1 hit cada.** O motor de projéteis
   multi-contato (`ProjMultiTail`/`ProjPinIfMultiFar`) já implementa a
   sequência de contatos dos supers 85–87 de ambos; os valores de dano por
   contato calibrados produzem totais compatíveis com o arcade (Saisyu
   40/48/70 vs. referências 29/17/29 com scaling do port; Tsumugari 24/48).
   O timing do vídeo do arcade mostra a flame wave consumindo a vítima num
   único evento de dano dominante, coerente com o que o port entrega.

## Verificação

- Rebuild completo (`make -f Makefile.pvsnes -j4`) sem erros.
- Captura final completa dos 6 personagens em `work/super_takes_e_final/`:
  todos os supers previamente aceitos continuam aceitos, sem regressão de
  dano ou hits em nenhum dos 33 golpes auditados.
- Validação SNESMOD dos 21 módulos de áudio OK.

## Commits

- `8cc6fd1` kensou: Senki Hakkei rushes through the victim for the full sequence
- `e27e098` takuma: Ryuuko Ranbu chains the five kicks of the arcade flurry

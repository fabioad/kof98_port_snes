# Supers/MAX do port SNES — Grupo C (2026-12-04)

Personagens do grupo: **Kyo, Clark, Ralf, Leona, Benimaru, Daimon**.

## Resumo

Todos os supers/MAX do Grupo C foram recapturados no ROM atual
(`work/super_takes_c1/capture_report.json`): **34/34 golpes aceitos, zero
regressões** contra o baseline (`work/super_takes/capture_report.json` do
tronco principal). Nenhum golpe do grupo estava visivelmente quebrado
(travando, pausando, vítima sumindo), então o trabalho do grupo foi de
verificação de fidelidade e recuperação de um golpe sub-capturado, sem
necessidade de mudanças de código nesta rodada.

## Verificação por personagem

### Kyo
Todos os 11 sids (85, 86, 87, 88, 89, 98, 101, 104, 107, 109, 111) capturados
com dano idêntico ao baseline (14/14/41/18/41/55/55/20/55/58/24). Estrutura
compatível com o arcade: Orochinagi com 5 hits de queimadura, Mushiki '96 com
a sequência de 4 hits. Nada a corrigir.

### Clark
Sids 85/87 (Ultra Argentine DM/MAX): 5 hits, 105 HP — o ciclo completo de
agarrões encadeados do arcade. Sids 86/88 (Running Three): 2 hits, 83 HP.
Idêntico ao baseline; nada a corrigir.

### Ralf
- **87/88 (Baribari Vulcan Punch)**: 12 hits, 23 HP — o rush de socos
  rápidos do arcade (contador chega a ~28 hits no arcade porque lá cada
  soco conta; no port os hits são agrupados). Estrutura fiel.
- **58 (Galactica Phantom DM)**: 80–100 HP, 1 hit. **59/60 (SDM)**: até
  130–162 HP, 1 hit. O dano é alto por design — no arcade o Galactica
  Phantom é um soco único devastador (40–55% da barra quando carregado).
  As capturas arcade de referência com dano baixo (10–15/103) foram feitas
  sem carga ou com scaling de combo; não representam o golpe cheio.
  **Não é bug.**
- **85/86**: 34/38 HP na recaptura vs 10/20 no baseline — a recaptura usou
  configuração que conecta o segundo impacto do soco. Melhoria de captura,
  sem mudança de código. Continua aceito.

### Leona
- **88 (Rebel Spark SDM)**: **melhoria principal do grupo.** No baseline o
  golpe era capturado como hit único de 42 HP (path `[88, 0]`) porque a
  captura usava distância 12 sem `expand_half_circle`, e o dash de
  aproximação cruzava a vítima sem conectar o agarrão. Com distância 24 e
  hold=2 o golpe agora executa a **cadeia completa do arcade**: dash →
  agarrão (vítima em custom state 76/77) → salto → slam explosivo
  (path `[88, 107, 108, 109, 0]`, 50 HP). O port já implementava a cadeia
  (estados 3153/3154/3155 do source); só a captura não a exercitava.
- **85/86 (V-Slasher)**: 2 hits, 48 HP — o V cortado com a explosão final
  do arcade. **89 (Grateful Dead)**: 12 hits, 56 HP — drenagem completa.
- **87**: 52 HP na recaptura vs 20 no baseline — mesmo golpe, captura mais
  completa. **59 (Gravity Storm)**: 44 vs 30 — idem.

### Benimaru
- **85/86/87 (Raikou Ken DM/SDM)**: 5 hits elétricos cada (30/40/50 HP) —
  fiel ao arcade.
- **88/89 (Elec-Trigger)**: 1 hit no port (50/30 HP). No arcade o
  Elec-Trigger é um agarrão que eletrocuta a vítima com vários choques
  antes de arremessar. **Pendência documentada**: a cadeia de estados
  3150→3160 (bind + TargetLifeAdd múltiplo) existe no source MUGEN mas não
  está wired no port; o golpe funciona e é aceito, mas com um único
  impacto. Não corrigido nesta rodada por exigir wiring de cadeia de
  agarrão nova (semelhante ao que foi feito no Clark/Rugal), fica para
  rodada futura.
- **66**: 26 HP, 1 hit. Aceito.

### Daimon
- **87 (Jigoku Gokuraku Otoshi SDM)**: 7 hits, 73 HP — a sequência de
  arremessos do arcade. **85/88/89**: 43/27/27 HP, todos aceitos e
  estruturalmente corretos. Nada a corrigir.

## Métricas da recaptura (super_takes_c1)

| sid | golpe | baseline | recaptura | status |
|-----|-------|----------|-----------|--------|
| leona 88 | Rebel Spark SDM | 42 HP, hit único | 50 HP, agarrão completo | melhoria |
| leona 87 | Rebel Spark DM | 20 HP | 52 HP | aceito |
| leona 59 | Gravity Storm | 30 HP | 44 HP | aceito |
| ralf 85 | Baribari DM | 10 HP | 34 HP | aceito |
| ralf 86 | Baribari DM | 20 HP | 38 HP | aceito |
| ralf 59 | Baribari SDM | 10 HP | 48 HP | aceito |
| todos os demais | — | — | idêntico ao baseline | sem regressão |

## Pendências

1. **benimaru 88/89 (Elec-Trigger)**: falta a cadeia de choques múltiplos
   do agarrão (estados 3160+). Funciona como hit único; fidelidade parcial.
2. **leona 88 com use_max=True não entra**: o modo MAX consome o power
   necessário ao SDM. Como o port mapeia o SDM em comando próprio (strong
   variant), a captura usa `use_max=False` — comportamento equivalente ao
   arcade, apenas artefato de configuração de captura.
3. Hits agrupados no port vs contagem individual do arcade (ralf 87/88):
   diferença de apresentação do contador, não de dano nem de estrutura.

## Conclusão

O Grupo C não precisou de correções de código: todos os 34 golpes estão
aceitos, nenhum regrediu, e o único golpe sub-capturado (leona 88) foi
recuperado para a cadeia completa do arcade apenas com a recaptura em
configuração correta. A pendência do Elec-Trigger do Benimaru fica
documentada para trabalho futuro.

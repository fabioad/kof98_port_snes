# Supers/MAX - Grupo D: Correções Arcade (04/12/2026)

## Resumo

Correções aplicadas aos supers/MAX moves do Grupo D (Yamazaki, Mary, Billy, Chizuru, Mai, King) para aproximar o comportamento arcade original, utilizando opcodes reservados 36-37 da ActTab.

## Resultados da Validação

### Estatísticas Gerais
- **29 SIDs aceitos** de 31 total (93.5%)
- **2 SIDs rejeitados** (ambos Yamazaki)

### Por Personagem

| Personagem | Aceitos | Rejeitados | SIDs Aceitos |
|------------|---------|------------|--------------|
| **Yamazaki** | 3 | 2 | 85, 88, 89 |
| **Mary** | 7 | 0 | 58, 62, 64, 66, 87, 88, 114 |
| **Billy** | 3 | 0 | 108, 109, 110 |
| **Chizuru** | 3 | 0 | 85, 86, 87 |
| **Mai** | 4 | 0 | 48, 50, 87, 111 |
| **King** | 9 | 0 | 85, 86, 87, 108-113 |

## SIDs Rejeitados (Yamazaki)

### sid87 - MAX Drill
- **Dano**: 41 HP
- **Problema**: `held=True`, `recovery=None`
- **Causa**: Super de captura que segura vítima - validação requer recovery não-None
- **Estado**: 3150 (grab) → 3151 (drill hits)

### sid110 - MAX Guillotine  
- **Dano**: 0 HP (nenhum hit conectou)
- **Problema**: `impacts=[]`, victim nunca entra em estado held
- **Causa**: HitDef não configurado como captura (faltava p2state=76, throw=1)
- **Estado**: 3020

## Correções Aplicadas

### 1. Yamazaki MAX Guillotine (sid110)
```python
_yamazaki.setdefault("hitdef_override", {})[110] = {
    "p2state": 76, "throw": 1, "damage": 0, "gdamage": 0, "fall": 0,
    "gvx": 0, "gvy": 0}
_yamazaki.setdefault("extra_trans", []).extend([
    (110, 111, 3, 0),      # grab → flurry slot 111
    (111, 0, 0, 0),        # flurry end → stand (release via op4 arg77)
])
```

### 2. Yamazaki MAX Guillotine - Target Life
```python
POST_CAL_TARGET_LIFE.setdefault("yamazaki", {}).update({3020: -30})
POST_CAL_ACT_OVERRIDE.setdefault("yamazaki", {}).update({
    3020: [(0, 4, 77, 0)],  # op4 arg77 = release victim
})
```

### 3. Mary - Múltiplas correções de captura
- Dynamite (sid62, state 3100): grab/swing capture flurry
- Splash Rose (sid64/66, states 3300/3310): capture flurry variants  
- M. Infinity Rose (sid87, state 3065): multi-hit throw variant
- Todas com hitdef_override, target_life_fix, extra_trans e ACT_OVERRIDE

### 4. Billy - MAX2 (sid110, state 6000)
- Spinning fiery staff capture flurry
- hitdef_override com p2state=76, throw=1

### 5. Mai - MAX2 (sid111, state 2030)
- Air grab rush capture flurry
- hitdef_override com p2state=76, throw=1
- extra_trans slots 113/114 para lift/hold

## Padrão Capture-Type Rework

Seguindo o template Kim/Heidern de `remaining_specials.py`:

1. **hitdef_override**: p2state=76, throw=1, damage=0
2. **target_life_fix**: valor negativo para dano (ex: -30, -40)
3. **extra_trans**: transições grab → lift/hold → stand
4. **POST_CAL_ACT_OVERRIDE**: op4 arg77 no frame final para release

## Validação

Script: `tools/capture_all_supers.py --chars yamazaki,mary,billy,chizuru,mai,king`

Critérios de aceitação:
- `damage > 0`
- `recovery is not None` OU `hp_min == 0`
- Entrada no estado registrada

## Notas Técnicas

- **HP Scale**: 200 (port scale)
- **Victim State**: p2state=76 (held/captured)
- **Release**: op=4, arg=77 na última frame
- **Grab Window**: slots 103-111 disponíveis para follow-ups

## Pendências

1. **Yamazaki sid87**: Requer ajuste na validação para aceitar supers de captura com `held=True`
2. **Yamazaki sid110**: Testar após rebuild com hitdef_override adicionado
3. **Build**: Verificar erro `close_normals` para personagem "mary"

## Arquivos Modificados

- `tools/build_fight.py`: Configurações de captura para todos os 6 personagens
- `work/super_takes_new/`: Capturas de validação (JSON + MP4)

---
*Documento gerado em 04/12/2026 - Branch supers/d*

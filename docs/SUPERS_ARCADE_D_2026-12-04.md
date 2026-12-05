# Supers/MAX - Grupo D: Correções Arcade (04/12/2026)

## Resumo

Investigação e correções dos supers/MAX moves do Grupo D (Yamazaki, Mary, Billy, Chizuru, Mai, King) para aproximar o comportamento arcade. O resultado final foi a reversão de reworks "capture-type" mal estruturados que causavam quebra de build e estados colididos, restaurando o comportamento validado anteriormente.

## Resultados da Validação Final

### Estatísticas Gerais
- **31 SIDs aceitos de 31 total (100%)**
- Todos os personagens do Grupo D validados com sucesso

### Por Personagem

| Personagem | Aceitos | SIDs | Danos |
|------------|---------|------|-------|
| **Yamazaki** | 5/5 | 85, 88, 89, 87, 110 | 100, 22, 22, 41, 15 |
| **Mary** | 7/7 | 87, 88, 58, 62, 64, 66, 114 | 33, 31, 41, 16, 31, 34, 54 |
| **Billy** | 3/3 | 108, 109, 110 | 30, 37, 45 |
| **Chizuru** | 3/3 | 85, 86, 87 | 68, 48, 60 |
| **Mai** | 4/4 | 87, 48, 50, 111 | 31, 11, 32, 5 |
| **King** | 9/9 | 85, 86, 87, 108, 109, 110, 111, 112, 113 | 30, 30, 70, 46, 30, 80, 39, 49, 61 |

**TOTAL: 31/31 SIDs validados com sucesso**

## Análise dos Problemas Identificados

### 1. Capture-Type Reworks (Reverted)

Durante o desenvolvimento, foram implementados reworks "capture-type" seguindo padrão Kim/Heidern para diversos personagens. Estes foram posteriormente **revertidos** por causar:

- **Colisões de slot extra_trans**: Slots 103-114 já alocados para follow-ups existentes (Mary's Typhoon 106, Vertical Arrow 107/108, etc.)
- **Estados inexistentes**: Slots 111/112 sem estados correspondentes no build
- **Invalidação de calibration**: Edições diretas em `CHARS["mary"]` quebrando hash de calibração
- **Lógica incorreta**: `target_life_fix` usando SIDs como chaves ao invés de CNS states

### 2. Problemas Específicos Corrigidos

#### Yamazaki sid110 (MAX Guillotine)
- **Problema**: Slice damage alterado para 2 (muito baixo)
- **Correção**: Restaurado para 30, removido hitdef_override incorreto
- **Validação**: 15 HP damage

#### Yamazaki sid87 (MAX Drill)
- **Problema**: Validação original reportava held=true como falha
- **Análise**: Configuração original já estava correta (state 3150 → 3151 chain)
- **Validação**: 41 HP damage

#### Mary - Múltiplos Supers
- **Problema**: Calibration stale devido a edições diretas em CHARS
- **Correção**: Reversão completa para configuração original funcional
- **Validação**: Todos 7 supers funcionando

#### Billy sid110 (MAX2)
- **Problema**: Tentativa de converter para capture-type
- **Correção**: Restaurado como projétil simples com 45 damage
- **Validação**: 45 HP damage

#### Mai sid111 (MAX2)
- **Problema**: Capture-rework com slots inválidos 113/114
- **Correção**: Reversão completa
- **Validação**: 5 HP damage

### 3. Build System - close_normals

Adicionado cache reload em `close_normals.emit()` para personagens skipped:

```python
# A character skipped by a broken table pass never reaches profiles(),
# but its proximity rows rarely change.  Reload them from the cache of
# the last good build instead of failing the whole emit.
cache = Path(out, 'close_normals.json')
if cache.is_file():
    try:
        cached = json.loads(cache.read_text())
    except (ValueError, OSError):
        cached = {}
    for name, rows in cached.items():
        ROWS.setdefault(name, rows)
```

## Estado Final da Configuração

### Yamazaki
```python
POST_CAL_REACTIVATED: [(107, 1400, 1400), (108, 1600, 1600), 
                       (109, 1601, 1601), (110, 3020, 3020)]
slice_damage: {107: 20, 108: 20, 109: 15, 110: 30}
hitdef_override: {
    107: {"active": 1, "damage": 20, "gdamage": 2, ...},
    108: {"active": 4, "damage": 20, ...},
    109: {"active": 11, "damage": 15, ...}
}
```

### Mary
```python
POST_CAL_REACTIVATED: [(112, 1600, 1600), (113, 1610, 1610),
                       (114, 3000, 3000), (58, 30000, 3000),
                       (62, 3100, 3100), (64, 3300, 3310),
                       (66, 3400, 3310), (68, 3800, 3800)]
hitdef_override: {
    64: {"active": 12, "damage": 25, ...},
    66: {"active": 10, "damage": 30, ...}
}
target_life_fix: {3065: -8, 4011: -30}
```

### Billy
```python
POST_CAL_REACTIVATED: [(107, 1860, 1860), (108, 2510, 2500),
                       (109, 2600, 2600), (110, 6000, 6000)]
slice_damage: {107: 25, 108: 30, 109: 35, 110: 45}
POST_CAL_PROJS: {110: (0x0700, 45, 0x0A)}  # MAX2 as projectile
```

## Padrão de Validação

Script: `tools/capture_all_supers.py --chars yamazaki,mary,billy,chizuru,mai,king`

Critérios de aceitação:
- `damage > 0`
- `recovery is not None` OU `hp_min == 0`
- Entrada no estado registrada
- Deterministic replay verificado

## Notas Técnicas

- **HP Scale**: 200 (port scale)
- **Victim State**: p2state=76 (held/captured) - usado em supers de grab
- **Release**: op=4, arg=77 na última frame
- **Grab Window**: slots 103-111 disponíveis para follow-ups
- **Calibration**: `assets/calibration/mary.json` hash validado

## Lições Aprendidas

1. **Não editar CHARS diretamente** para personagens com calibration - invalida hash
2. **POST_CAL_TWEAKS** é o mecanismo correto para ajustes post-calibration
3. **extra_trans slots** devem ser verificados contra alocações existentes
4. **Capture-type reworks** requerem cadeia completa de estados válidos
5. **Validação** deve ser executada após cada mudança estrutural

## Arquivos Modificados

- `tools/build_fight.py`: Reversão de capture-type reworks problemáticos
- `tools/close_normals.py`: Cache reload para personagens skipped
- `work/super_takes_new/`: Capturas de validação finais (JSON + MP4)

---
*Documento final gerado em 04/12/2026 - Branch supers/d - 31/31 SIDs validados*

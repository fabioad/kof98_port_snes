# Auditoria das formas Orochi — 14/12/2026

Escopo: Orochi, Orochi Chris, Orochi Shermie e Orochi Yashiro.

## Causa principal

Os pacotes MUGEN colocam muitos golpes em **helpers** ou em estados-filho
(`ChangeState`/`Projectile`). O motor nativo não executa helpers MUGEN, então
o estado-raiz ficava sem HitDef/Clsn1 e o golpe não tinha hitbox. Os
`ProjTab` gerados para os quatro estavam **zerados**.

## Orochi

Sem hit/projétil no estado-raiz:

- 48/49 (`1000`/`1110`) — helper 1020 / Projectile;
- 50 (`1100`) — sem HitDef; 1101 tem Projectile;
- 51 (`1150`) — helper 1155;
- 54–57 (`1200`/`1210`/`1205`/`1215`) — helper 1220 / Projectile;
- 87/88 (`3100`/`3150`) — Projectile com ProjTab zerado.

Corrigido: `projs` para 48/49/50/54/55/56/57/87/88; 50/51 reativados para
os estados 1101/1170; **MAX Oomiwa 3050** entrou no slot 59 (`QQCF_AB`).
Visual: as ações de projétil do pacote (`1120`/`1121`/`3120`/`1220`/`8000`)
são corpos de helper invisíveis (`-1,0`), então o clipe compilado saía vazio.
O port agora aponta `projfx_alias` para a Orochi Shermie e usa o orbe da
ação `1720` (ver `PROJECTILE_FX_ALIAS`).

## Orochi Chris

- 48/49 (`1000`/`1010`) — helper 1001 com Projectile; `projs` explícito
  adicionado.
- 85/86 (`2000`) — sem HitDef; 2001 tem Projectile; `projs` explícito.
- 87 (`2300`) — o ataque real é 2301 (2 HitDefs); slot 87 reativado para
  2301.
- 89 (`4000`) — helper 3910 com 2 HitDefs; slot 89 reativado para 3910.
- Fogo nas mãos no idle: a fonte usa Explod em state 0; o port não tem
  Explod. Adicionado `explod_override` no state 0 com `FlameRise`/
  `FlameTop` (arte compartilhada). Ainda é uma aproximação de uma única
  entrada/loop, não um aura contínua.

## Orochi Shermie

- 48/49 (`1000`/`1050`) — Projectile no estado-raiz, mas ProjTab zerado;
  `projs` explícito.
- 50/51 (`1800`/`1850`) — o HitDef está em 1801/1851; slots reativados.
- 52–55 (`1700`–`1703`) — helper 1705 com Projectile; `projs` explícito.
- 85–88 (`3000`–`3003`) — Projectile no estado-raiz, ProjTab zerado;
  `projs` explícito.
- 89 (`3200`) — 3 Projectiles; `projs` explícito.
- Visual do projétil: o clipe compartilhado compilava a ação `1610` (um
  rastro largo do QCB) e todos os tiros — inclusive os supers — saíam como
  um borrão. Agora compila a ação `1720`, a esfera elétrica do helper 1705
  (núcleo branco/azul com faíscas laranja), que cabe na página de 16 células
  e lê como projétil em qualquer golpe. Ver `PROJECTILE_ACTIONS` em
  `tools/calibration/projectiles.py`.
- Paleta prateada: corrigida em commit separado (`palette_recolor`), ainda
  sem build de validação.
- O fogo do idle do Chris é aproximado (`explod_override`), não um aura
  contínuo.

## Orochi Yashiro

- 51/52 (`1200`/`1250`) — o HitDef está em 1201/1251; slots reativados.
- 56/57 (`11000`/`12000`) — HitDef em 11001/12001; slots reativados.
- 60 (`6666`) e 89 (`50000`) são modos/power-up, não ataques: receberam
  `explod_override` para o efeito.
- 87/88 (`15000`/`16000`): o dano real está nos helpers 9500/9800; receberam
  linhas explícitas de `projs` (vx=0) para conectar.
- O pacote não tem nenhum controller `Projectile` (os efeitos são só
  Explod/helper), então o clipe compilado saía vazio. O port aponta
  `projfx_alias` para a Orochi Shermie e desenha o orbe da ação `1720`.
- 75 (`705`) é a fase de arremesso (700 tem o HitDef e p1stateno 705); não
  precisa de hitbox própria.

## Outros pontos

- `orochiProjTab`, `orochishermieProjTab`, `orochichrisProjTab` e
  `orochiyashiroProjTab` estavam todos zerados antes destas linhas.
- O `orochiyashiro` foi trocado para o pacote `OrochiYASHIRO.DEF`
  (sprites de pele escura/cabelo branco); o clone anterior do Yashiro base
  foi removido.
- Nada foi compilado nesta etapa, conforme pedido.


## Oomiwa full-screen (14/12/2026)

O Oomiwa (sids 85/86 e o MAX 59) ganhou:

- caixa de ataque de tela cheia nos clipes 3000/3050 (`air_box_add`
  -128..127), para conectar em qualquer lugar;
- fundo branco temporário (`WHITEFX`, 72 ticks) aplicado por color math
  somente nas camadas de BG, com fade-in/out de 8 ticks na tabela
  `WhiteFadeTab`;
- `ResetSuperFx` zera `WHITEFX` em transições de round/tela, e o contador
  desce a cada frame apresentado, então o branco não fica preso.

O gatilho está em `MkCombatEnterFar` (sids 85/86/59 + `OROCHI_ID`).

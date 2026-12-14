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

Corrigido nesta auditoria: linhas explícitas de `projs` para 48/49/54/55/
56/57/87/88. Ainda pendente: 50/51 (precisam de HitDef/Projétil do filho) e
o **MAX Oomiwa 3050**, que não tem slot no elenco atual.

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
- Paleta prateada: corrigida em commit separado (`palette_recolor`), ainda
  sem build de validação.

## Orochi Yashiro

- 51/52 (`1200`/`1250`) — o HitDef está em 1201/1251; slots reativados.
- 56/57 (`11000`/`12000`) — HitDef em 11001/12001; slots reativados.
- 60 (`6666`), 75 (`705`), 87/88 (`15000`/`16000`) e 89 (`50000`) ainda
  não têm HitDef/Projétil no estado-raiz; alguns são apenas efeito/pose.
  87/88 usam helper 15001/16001; precisa de um estudo à parte.

## Outros pontos

- `orochiProjTab`, `orochishermieProjTab`, `orochichrisProjTab` e
  `orochiyashiroProjTab` estavam todos zerados antes destas linhas.
- O `orochiyashiro` foi trocado para o pacote `OrochiYASHIRO.DEF`
  (sprites de pele escura/cabelo branco); o clone anterior do Yashiro base
  foi removido.
- Nada foi compilado nesta etapa, conforme pedido.

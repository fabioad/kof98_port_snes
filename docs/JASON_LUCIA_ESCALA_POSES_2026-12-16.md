# Jason e Lucia: poses pequenas normalizadas para o tamanho do stand (16/12/2026)

## Sintoma

Stand, andar e as poses de chão estavam no tamanho certo, mas vários outros
movimentos trocavam para um lutador visivelmente menor. Os casos mais
espertos eram os chutes em pé (Jason `230`/`240`, Lucia `230`/`240`), o CD
(`250`), a guarda, o taunt, a `1000` (Point Blank / Bang Bang), a `1400`
(Dulce Trampa) e a `1410` (Dulce Trampa attack). Em alguns clipes a troca
acontecia **dentro do próprio clipe**: o primeiro/último quadro do chute era
menor e os quadros do golpe eram grandes, então o personagem "pulsava".

## Causa

É a própria arte importada. Os canvases do SFF guardam o tamanho de cada
pose, e várias poses já vinham desenhadas numa escala de personagem menor
dentro do canvas. Altura do conteúdo (px, sem padding), com o stand em 105:

| Personagem | Animação | Altura | % do stand |
| --- | --- | --- | --- |
| Jason | `230` s.LK | 92 | 88% |
| Jason | `240` s.HK | 92 | 88% |
| Jason | `250` CD | 95 | 90% |
| Jason | `760` charge | 91 | 87% |
| Lucia | `1400` Dulce Trampa | 91 | 87% |
| Lucia | `1410` Dulce Trampa attack | 91 | 87% |
| Lucia | `160` taunt | 96 | 91% |

O redraw de 09/12 (Nano Banana 2.1) manteve o canvas de cada quadro, então
essa diferença de escala veio junto. O stand, o andar e as poses de chão
ficaram em 100%, o que fazia os outros movimentos parecerem encolhidos.

## Correção

Novo passe `match_pose_scale` em `tools/build_fight.py`, ligado por
personagem em `pose_scale_match`:

```python
for _ps_c in ("jason", "lucia"):
    if _ps_c in CHARS and not os.environ.get("KOF_NO_POSE_SCALE"):
        CHARS[_ps_c]["pose_scale_match"] = True
```

O passe mede a caixa do conteúdo opaco de cada quadro. Se o quadro:

- está entre **86% e 99,5%** da altura do stand (ou seja, é uma pose em pé,
  só desenhada menor), e
- não é mais largo que alto (`w/h <= 0.92`, o que descarta corrida e poses
  muito inclinadas),

então o quadro inteiro é reamostrado por **um único fator X/Y**, com
vizinho-mais-próximo. É escala uniforme: nada é esticado nem achatado, e os
índices de paleta continuam válidos (a cor não muda). O ganho é limitado a
**1,16x**. O `ay` é recalculado pela linha do conteúdo para o pé continuar
exatamente no mesmo ponto do eixo; o `ax` escala junto, então o corpo cresce
em torno do eixo e o pé não afunda nem flutua.

Só há **aumento**: quadros que já estão no tamanho do stand ou maiores (por
exemplo o chute com a perna erguida, `111 px`) não são encolhidos.

### O que fica de fora

Poses cuja silhueta é menor porque o corpo está dobrado, não porque a arte
foi desenhada pequena:

- agachar e as transições (`10`, `11`, `12`, `400`, `410`, `430`, `440`);
- guarda baixa e guarda aérea (`121`, `131`, `141`, `151`, `122`, `132`);
- pulo, queda e pouso (`40`..`47`, `600`..`640`, `255`, `1105`);
- rolamento e esquiva (`700`, `710`, `720`);
- corrida e backstep (`100`, `105`);
- arremessos e grabs, inclusive os follow-ups com a vítima presa (`800`,
  `810`, `1200`, `1300`, `1310`, `3110`, `3160`);
- poses de dano/knockdown (`5xxx`, filtradas por número de ação);
- o stand (`0`) e o andar (`20`/`21`), que já estavam aprovados.

Um sprite usado por qualquer clipe ignorado fica travado, mesmo que outro
clipe permitido o reutilize. É o caso do grupo `21` do Lucia: o intro `190`
usa os mesmos quadros do andar, e sem essa trava o andar aprovado voltaria a
ser escalado.

## Quadros ajustados

O log do build lista os quadros. Resumo por ação (fatores observados):

| Personagem | Ações | Fator |
| --- | --- | --- |
| Jason | `200`, `210` | 1,03–1,06 |
| Jason | `230`, `240` | 1,01–1,14 |
| Jason | `250` | 1,04–1,15 |
| Jason | `130`, `132`, `150`, `152` | 1,05–1,06 |
| Jason | `1000`, `1100`, `3000`, `3050`, `181`, `191`, `760` | 1,02–1,15 |
| Lucia | `200`, `210`, `230`, `240` | 1,01–1,13 |
| Lucia | `130`, `150`, `160` | 1,09 |
| Lucia | `1000`, `3000`, `3050`, `191` | 1,01–1,12 |
| Lucia | `1400`, `1410` | 1,06–1,15 |
| Lucia | `250` | 1,07–1,09 |

Total: **114 quadros do Jason** e **85 da Lucia**. O passe roda para as duas
escalas (arcade e o set reduzido do `OPTIONS > FIGHTER SCALE = SNES`), porque
atua antes do empacotamento de CHR.

## Observações

- Caixas de colisão, dano, velocidade e tempos de animação não mudam. Só o
  desenho fica maior; os quadros continuam com o mesmo número e a mesma
  duração.
- `KOF_NO_POSE_SCALE=1` desliga o passe para comparar builds.
- O build completo (reduzido para 0,878 no set SNES) continua dentro do
  orçamento: `41090336` bytes de `.msu`, `552774` bytes de tabelas.
- Validação visual feita fora do ROM comparando cada quadro com a silhueta
  do stand: `230,0` e `240,0` do Jason (54x92 → 62x105) e `1400,0` do Lucia
  (38x91 → 44x105) passam a bater com a altura do stand, sem esticar.

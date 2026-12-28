# Projéteis de SNK vs. Capcom: SVC Chaos (Neo Geo)

Ryu, Ken e Chun-Li, extraídos da ROM `svc.zip`. Os programas e os gráficos
foram decifrados pelo MAME; os sprites, as animações e as paletas foram lidos
das tabelas da ROM.

| Pasta | Golpe | Comando | Clipes | Código |
|---|---|---|---|---|
| `ryu/` | Hadouken | 236+A/C | `hadouken`, `hadouken_impacto` | `hadouken.asm` |
| `ryu/` | Shakunetsu Hadouken | 41236+A/C | `shakunetsu_inicio`, `shakunetsu`, `shakunetsu_impacto` | `shakunetsu_hadouken.asm` |
| `ryu/` | Shinkuu Hadouken | 236236+A/C, barra | `shinkuu_hadouken`, `shinkuu_hadouken_final`, `shinkuu_hadouken_impacto` | `shinkuu_hadouken.asm` |
| `ryu/` | Shinkuu Tatsumaki (só poeira) | 214214+B, barra | `shinkuu_tatsumaki_poeira` | `shinkuu_tatsumaki_poeira.asm` |
| `ken/` | Hadouken | 236+A/C | `hadouken`, `hadouken_impacto` | `hadouken.asm` |
| `chunli/` | Kikouken | 41236+A/C | `kikouken_fraco`, `kikouken`, `kikouken_impacto` | `kikouken.asm` |
| `chunli/` | Kikoushou | 236236+A, barra | `kikoushou` | `kikoushou.asm` |

`motor.asm` tem o que é comum: criar o projétil, voo, acerto, choque e o
leitor de animação. O Hadouken de Ryu e o de Ken usam a mesma rotina de voo e a
mesma arte.

O port usa `hadouken`, `shinkuu_hadouken`, `kikouken` e `kikoushou`; ver
`docs/PROJETEIS_SVC_2026-12-28.md`. Os outros clipes ficam só como referência.

## Arquivos de cada pasta

- `<clipe>.png`: tira com os quadros lado a lado, PNG indexado na ordem da
  paleta do Neo Geo (índice 0 transparente). A arte aponta para a esquerda,
  como na ROM.
- `clips.json`: mesmo formato de `../arcade/clips.json`. `x`/`y` são relativos
  à origem do objeto; `sequence` é `[quadro, duração em 1/60 s]`. Aqui a
  origem é o próprio projétil, não o chão: some `surge_altura_px`.
- `dados.json`: velocidade, posição de saída, caixas, paleta e bytes da ROM.
- `animacao.txt`: as animações em texto.
- `*.asm`: código 68000 comentado.

## Formato da animação

Elementos de 6 bytes: `[duração-1] [$7E] [sprite, 2 bytes] [$7C] [$7D]`.
Primeiro byte negativo é comando: `FF` repete, `FE` fim, `FD` caixa, `FC` som,
`FB` desloca em X, `FA` cria objeto. É o mesmo leitor do KOF'98.

O bit 7 de `$7D` na animação do personagem é o sinal para soltar o projétil.

## Conferência

Cada clipe foi comparado com capturas do MAME, com o golpe feito por comando.
Todos os de voo bateram em 100% dos pixels e cores nos quadros livres. Três
não tiveram um quadro totalmente livre:

- `shinkuu_hadouken_final`: até 78%, com a faísca de acerto por cima;
- `shinkuu_hadouken_impacto`: até 99,6%;
- `shinkuu_tatsumaki_poeira`: até 70%, com a barra do HUD por cima.

Os nomes dos tipos de caixa (`ataque`, `projétil`) e dos campos nos `.asm`
vêm da engenharia reversa do KOF'98, que usa o mesmo motor; no SVC não foram
conferidos um a um.

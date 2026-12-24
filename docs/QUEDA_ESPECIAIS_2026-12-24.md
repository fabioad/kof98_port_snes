# Queda depois de um especial que termina no ar (24/12/2026)

## O problema

Quando a animação de um especial acabava antes de o lutador voltar ao chão, o
motor o punha em `S_STAND` em pleno ar: ele caía na pose de parado e com
controle total. Apertar um botão na descida do Koho do Ryo soltava um normal.
A varredura dos especiais de chão achou o mesmo em cerca de 30 lutadores
(Kyo, Iori, Terry, Joe, Kim, Shingo, Saisyu, Robert, Ryu, Ken, Yuri...).

## No motor

`AnimTick` chama `SpecialFallFar` (`src/engine/super_lock.asm`) quando a
animação acaba e o próximo estado seria `S_STAND`. Nos especiais (48-69),
supers (85-89) e continuações (103-121), com o corpo no ar:

- a última pose fica na tela até o pouso;
- nenhum comando é aceito, nem cancelamento em super;
- o golpe não acerta mais (`DownedGateFar`), e a invencibilidade acaba;
- a queda é vertical, com a gravidade normal, como já era;
- no chão entra `S_LAND`, a recuperação curta de pouso.

`AP_FALL` marca essa queda e é limpo por `EnterState`. `StLand` agora prende o
corpo ao chão: a regra de pouso de um golpe do Brian disparava 8 px acima e
devolvia o controle ali.

A duração da recuperação no pouso é a que o port já tinha; não foi medida
golpe a golpe no arcade.

Teste: `tools/test_special_fall_headless.py`.

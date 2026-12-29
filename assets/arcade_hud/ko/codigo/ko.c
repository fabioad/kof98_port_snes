/* C do Ghidra para as rotinas de ko; na dúvida, vale o .asm. */
/* $031B3A */
void ko_peca_some(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  
  o->vel_x = *(int *)&o->field_0xc6 + o->vel_x;
  *(short *)&o->field_0x24 = *(short *)&o->vel_x + *(short *)&o->field_0x24;
  uVar1 = o->acao_e;
  uVar5 = (ushort)o;
  if (o->cont_flags == 0) {
    if ((short)uVar1 < *(short *)&o->field_0x24) {
LAB_00031860:
      anim_step(o,p,in);
      if ((bRam0010a787 & 0x40) == 0) {
        uVar1 = o->camada;
        uVar4 = (uVar1 & 0xff8) >> 2;
        while( true ) {
          uVar2 = *(ushort *)((short)uVar4 + 0x10a86c);
          if (uVar2 == 0) break;
          if (uVar1 <= *(ushort *)(uVar2 + 0x10002c)) {
            if (uVar4 <= uRam0010e4d6) {
              uRam0010e4d6 = uVar4;
            }
            *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
            uVar5 = uVar2;
          }
          uVar4 = uVar4 + 2;
        }
        if (uVar4 <= uRam0010e4d6) {
          uRam0010e4d6 = uVar4;
        }
        *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
        sRam0010ae6e = sRam0010ae6e + 1;
        sRam0010e4d2 = sRam0010e4d2 + 1;
        return;
      }
      return;
    }
  }
  else if (*(short *)&o->field_0x24 < (short)uVar1) goto LAB_00031860;
  *(ushort *)&o->field_0x24 = uVar1;
  pbVar3 = &o->pai->cont_flags;
  *pbVar3 = *pbVar3 + 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(ushort *)(sRam0010a780 + 0x10a700) = uVar5;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $031D10 */
void ko_acha_objeto(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $031D50 */
void ko_diretor_pisca_fundo(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_b - 1;
  o->acao_b = uVar1;
  if (-1 < (short)uVar1) {
    ko_diretor_inicio(o,p,in);
    return;
  }
  o->acao_b = 2;
  o->field_0xcf = o->field_0xcf ^ 1;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0x4f00;
  if (o->field_0xcf != '\0') {
    ko_diretor_inicio(o,p,in);
    return;
  }
  uRam0010d936 = 0xffff;
  if (o->cont_flags == 0) {
    return;
  }
  o->rotina = ko_diretor_escolhe;
  ko_diretor_escolhe(o,p,in);
  return;
}

/* $031D7A */
void ko_diretor_inicio(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags == 0) {
    return;
  }
  o->rotina = ko_diretor_escolhe;
  ko_diretor_escolhe(o,p,in);
  return;
}

/* $031D8A */
void ko_diretor_escolhe(Obj *o,Param *p,Entrada *in)

{
  short extraout_D0w;
  short extraout_D0w_00;
  char extraout_D0b;
  
  lutador_controlado_pela_cpu(o,p,in);
  if ((extraout_D0w == 0) &&
     (((ko_acha_objeto(o,p,in), extraout_D0w_00 == 0 ||
       (comum_quem_venceu(o,p,in), extraout_D0b != '\x02')) && (cRam0010a849 != '\a')))) {
    o->rotina = ko_diretor_fim;
    ko_diretor_fim(o,p,in);
    return;
  }
  o->rotina = ko_diretor_locutor;
  ko_diretor_locutor(o,p,in);
  return;
}

/* $031DC2 */
void ko_diretor_locutor(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (o->cont_flags == 0) {
    return;
  }
  pOVar1 = spawn_object(o,p,in,paletas_ciclo_inicio,0x3500);
  pOVar1->pai = o;
  pOVar1->acao_b = 1;
  pOVar1->acao_e = 0xe90;
  pOVar1->timer_c4 = 0x77;
  *(u16 *)&pOVar1->field_0xc6 = 0;
  *(u16 *)&pOVar1->field_0xc8 = 0xe98;
  o->rotina = ko_diretor_espera_queda;
  ko_diretor_espera_queda(o,p,in);
  return;
}

/* $031E04 */
void ko_diretor_espera_queda(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 2) {
    return;
  }
  play_sound(o,p,in,0x4a7);
  o->rotina = ko_diretor_espera_parado;
  ko_diretor_espera_parado(o,p,in);
  return;
}

/* $031E1C */
void ko_diretor_espera_parado(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 3) {
    return;
  }
  if ((bRam0010a83e & 0x40) != 0) {
    o->field_0xce = 0;
    perfect_cria(o,p,in);
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = ko_diretor_chama_winner;
  ko_diretor_chama_winner(o,p,in);
  return;
}

/* $031E40 */
void ko_diretor_chama_winner(Obj *o,Param *p,Entrada *in)

{
  char extraout_D0b;
  Obj *pOVar1;
  
  if (o->cont_flags < 0xf) {
    return;
  }
  ko_zera_estado_dos_lutadores(o,p,in);
  comum_quem_venceu(o,p,in);
  if (extraout_D0b != '\x02') {
    pOVar1 = spawn_object(o,p,in,winner_cria,0x3500);
    pOVar1->pai = o;
    o->rotina = ko_diretor_parado;
    ko_diretor_parado(o,p,in);
    return;
  }
  o->pai->cont_flags = 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $031E70 */
void ko_diretor_parado(Obj *o,Param *p,Entrada *in)

{
  ko_pular_com_botao(o,p,in);
  if (o->cont_flags < 0x10) {
    return;
  }
  o->pai->cont_flags = 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $031E74 */
void ko_diretor_fim(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 0x10) {
    return;
  }
  o->pai->cont_flags = 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $031E8C */
void ko_pular_com_botao(Obj *o,Param *p,Entrada *in)

{
  if ((bRam0010da83 & 0x10) != 0) {
    o->cont_flags = 0xff;
    bRam0010a840 = bRam0010a840 | 4;
  }
  return;
}

/* $031EA2 */
void ko_zera_estado_dos_lutadores(Obj *o,Param *p,Entrada *in)

{
  sRam00108250 = sRam00108238 + -1;
  sRam00108450 = sRam00108438 + -1;
  uRam0010824e = 0xffff;
  uRam0010844e = 0xffff;
  uRam00108256 = 0xffff;
  uRam00108456 = 0xffff;
  uRam00108200 = 0xffffffff;
  uRam00108400 = 0xffffffff;
  uRam0010820c = 0xffff;
  uRam0010840c = 0xffff;
  uRam0010ec40 = 0xff;
  uRam0010825d = 0;
  uRam0010845d = 0;
  uRam0010825e = 0;
  uRam0010845e = 0;
  if ((cRam001082d5 == '\0') && (bRam0010821f < 2)) {
    bRam0010821f = 0;
  }
  if ((cRam001084d5 == '\0') && (bRam0010841f < 2)) {
    bRam0010841f = 0;
  }
  uRam0010ecd6 = 0;
  bRam0010a83e = bRam0010a83e & 0x7f;
  return;
}

/* $031F30 */
void ko_esconde_cenario(Obj *o,Param *p,Entrada *in)

{
  bRam0010b144 = bRam0010b144 | 1;
  bRam0010b244 = bRam0010b244 | 1;
  bRam0010b344 = bRam0010b344 | 1;
  bRam0010b444 = bRam0010b444 | 1;
  bRam0010b544 = bRam0010b544 | 1;
  bRam0010b644 = bRam0010b644 | 1;
  bRam0010b744 = bRam0010b744 | 1;
  bRam0010b844 = bRam0010b844 | 1;
  bRam0010a788 = bRam0010a788 | 0x81;
  return;
}

/* $031FCC */
void ko_mostra_cenario(Obj *o,Param *p,Entrada *in)

{
  bRam0010b144 = bRam0010b144 & 0xfe;
  bRam0010b244 = bRam0010b244 & 0xfe;
  bRam0010b344 = bRam0010b344 & 0xfe;
  bRam0010b444 = bRam0010b444 & 0xfe;
  bRam0010b544 = bRam0010b544 & 0xfe;
  bRam0010b644 = bRam0010b644 & 0xfe;
  bRam0010b744 = bRam0010b744 & 0xfe;
  bRam0010b844 = bRam0010b844 & 0xfe;
  bRam0010a788 = bRam0010a788 & 0x7e;
  return;
}

/* $032004 */
void ko_zera_contadores_de_hits(Obj *o,Param *p,Entrada *in)

{
  bRam0010a83e = bRam0010a83e | 0x80;
  uRam001082cf = 0;
  uRam001084cf = 0;
  uRam001082b0 = 0;
  uRam001084b0 = 0;
  uRam001082ce = 0;
  uRam001084ce = 0;
  uRam001082d2 = 0;
  uRam001084d2 = 0;
  bRam001081e4 = bRam001081e4 & 0xdf;
  bRam001083e4 = bRam001083e4 & 0xdf;
  return;
}

/* $032038 */
void ko_fim_escurece_inicio(Obj *o,Param *p,Entrada *in)

{
  play_music(o,p,in,0xe);
  uRam0010a78e = 0xffff;
  bRam0010a788 = bRam0010a788 | 0x40;
  o->acao_a = 0x14;
  o->rotina = ko_fim_espera;
  ko_fim_espera(o,p,in);
  return;
}

/* $032060 */
void ko_fim_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_a = 0;
  o->pai->cont_flags = 2;
  o->acao_e = 0;
  o->rotina = ko_fim_escurece;
  ko_fim_escurece(o,p,in);
  return;
}

/* $032082 */
void ko_fim_escurece(Obj *o,Param *p,Entrada *in)

{
  o->acao_e = o->acao_e - 3;
  if ((short)o->acao_e < -0x3f) {
    o->acao_e = 0xffc1;
  }
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho_lista(o,p,in,(void *)0x10dc20);
  paletas_soma_brilho_lista(o,p,in,(void *)0x10e060);
  paletas_soma_brilho_lista(o,p,in,(void *)0x10dbba);
  paletas_soma_brilho_faixas(o,p,in,(void *)0x4d08);
  uRam0010d936 = 0x7fff;
  if (o->acao_e != 0xffc1) {
    return;
  }
  o->rotina = ko_fim_escuro;
  ko_fim_escuro(o,p,in);
  return;
}

/* $0320D2 */
void ko_fim_escuro(Obj *o,Param *p,Entrada *in)

{
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho_lista(o,p,in,(void *)0x10dbba);
  o->pai->cont_flags = 0x10;
  bRam0010a840 = bRam0010a840 | 4;
  bRam0010a841 = bRam0010a841 | 0x80;
  uRam0010d92e = 0;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $032256 */
void letreiro_encolhe_x(Obj *o,Param *p,Entrada *in)

{
  o->acao_e = o->acao_e - 0x20;
  o->field_0x2e = (char)o->acao_e;
  if ((short)o->acao_e < 0) {
    o->field_0x2e = 0;
    o->acao_e = 0;
  }
  return;
}

/* $032278 */
void ko_letreiro_cria(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  char extraout_D0b;
  Obj *pOVar2;
  
  o->rotina = ko_clarao;
  o->acao_b = 0;
  comum_quem_venceu(o,p,in);
  if (extraout_D0b == '\x02') {
    ko_clarao(o,p,in);
    return;
  }
  o->acao_b = 0x1e;
  if ((bRam0010a83f & 1) == 0) {
    ko_clarao(o,p,in);
    return;
  }
  o->acao_b = 0x1e;
  uVar1 = o->acao_b - 1;
  o->acao_b = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010a78e = 0;
  pOVar2 = spawn_object(o,p,in,ko_pisca_0,0x3500);
  pOVar2->pai = o;
  o->acao_a = 4;
  o->rotina = ko_espera;
  ko_espera(o,p,in);
  return;
}

/* $0322A2 */
void ko_clarao(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_b - 1;
  o->acao_b = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010a78e = 0;
  pOVar2 = spawn_object(o,p,in,ko_pisca_0,0x3500);
  pOVar2->pai = o;
  o->acao_a = 4;
  o->rotina = ko_espera;
  ko_espera(o,p,in);
  return;
}

/* $0322CE */
void ko_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_a = 4;
  o->rotina = ko_cria_cheio_e_contorno;
  ko_cria_cheio_e_contorno(o,p,in);
  return;
}

/* $0322E2 */
void ko_cria_cheio_e_contorno(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int extraout_A1;
  int extraout_A1_00;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  spawn_object(o,p,in,ko_peca_inicio,0x3500);
  letreiro_prepara_sprite(o,p,in);
  *(u16 *)(extraout_A1 + 0x72) = 0xbc;
  *(u16 *)(extraout_A1 + 0x24) = 0xa0;
  *(u16 *)(extraout_A1 + 0x26) = 0x58;
  *(u8 *)(extraout_A1 + 0xd1) = 0;
  *(byte *)(extraout_A1 + 0x3b) = *(byte *)(extraout_A1 + 0x3b) | 0x10;
  spawn_object(o,p,in,ko_peca_inicio,0x3500);
  letreiro_prepara_sprite(o,p,in);
  *(u16 *)(extraout_A1_00 + 0x72) = 0xbd;
  *(u16 *)(extraout_A1_00 + 0x24) = 0xa0;
  *(u16 *)(extraout_A1_00 + 0x26) = 0x58;
  *(u8 *)(extraout_A1_00 + 0xd1) = 1;
  *(byte *)(extraout_A1_00 + 0x3b) = *(byte *)(extraout_A1_00 + 0x3b) | 0x10;
  *(int *)(extraout_A1_00 + 0x88) = extraout_A1;
  *(int *)(extraout_A1 + 0x88) = extraout_A1_00;
  o->rotina = ko_sincronismo_0;
  ko_sincronismo_0(o,p,in);
  return;
}

/* $03235C */
void ko_sincronismo_0(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  if (o->cont_flags < 3) {
    return;
  }
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  o->rotina = ko_sincronismo_1;
  ko_sincronismo_1(o,p,in);
  return;
}

/* $032374 */
void ko_sincronismo_1(Obj *o,Param *p,Entrada *in)

{
  if (o->pai->cont_flags < 2) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = ko_sincronismo_2;
  ko_sincronismo_2(o,p,in);
  return;
}

/* $03238C */
void ko_sincronismo_2(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  if (o->cont_flags < 5) {
    return;
  }
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  o->rotina = ko_sincronismo_3;
  ko_sincronismo_3(o,p,in);
  return;
}

/* $0323A4 */
void ko_sincronismo_3(Obj *o,Param *p,Entrada *in)

{
  if (o->pai->cont_flags < 4) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = ko_fim;
  ko_fim(o,p,in);
  return;
}

/* $0323BC */
void ko_fim(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 0xd) {
    return;
  }
  o->pai->cont_flags = 0xf;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $0323D8 */
void ko_pisca_0(Obj *o,Param *p,Entrada *in)

{
  if (cRam001000dc == '\0') {
    ko_pisca_fim(o,p,in);
    return;
  }
  ko_esconde_cenario(o,p,in);
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  o->acao_a = 2;
  o->rotina = ko_pisca_1;
  ko_pisca_1(o,p,in);
  return;
}

/* $0323FA */
void ko_pisca_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0x7fff;
  o->acao_a = 2;
  o->rotina = ko_pisca_2;
  ko_pisca_2(o,p,in);
  return;
}

/* $03241A */
void ko_pisca_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  ko_mostra_cenario(o,p,in);
  o->rotina = ko_pisca_fim;
  return;
}

/* $03242E */
void ko_pisca_fim(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $032446 */
void ko_peca_inicio(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 4;
  o->rotina = ko_peca_branca;
  ko_peca_branca(o,p,in);
  return;
}

/* $032452 */
void ko_peca_branca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    *(u16 *)&o->field_0x2e = 0xa6a6;
    o->acao_a = 2;
    o->rotina = ko_peca_cor_0;
    ko_peca_cor_0(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar2 = o->camada;
  uVar4 = (ushort)o;
  uVar3 = (uVar2 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar2 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
      uVar4 = uVar1;
    }
    uVar3 = uVar3 + 2;
  }
  if (uVar3 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar3;
  }
  *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $03246C */
void ko_peca_cor_0(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    *(u16 *)&o->field_0x2e = 0xffff;
    o->acao_a = 10;
    o->rotina = ko_peca_cor_1;
    ko_peca_cor_1(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar2 = o->camada;
  uVar4 = (ushort)o;
  uVar3 = (uVar2 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar2 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
      uVar4 = uVar1;
    }
    uVar3 = uVar3 + 2;
  }
  if (uVar3 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar3;
  }
  *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $032486 */
void ko_peca_cor_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = ko_peca_cor_2;
    ko_peca_cor_2(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar3 = o->camada;
  uVar5 = (ushort)o;
  uVar4 = (uVar3 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar4 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar3 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar4 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar4;
      }
      *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
      uVar5 = uVar1;
    }
    uVar4 = uVar4 + 2;
  }
  if (uVar4 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar4;
  }
  *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $03249C */
void ko_peca_cor_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (3 < o->pai->cont_flags) {
    o->acao_a = 0x1e;
    o->rotina = ko_peca_segura;
    ko_peca_segura(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar1 = o->camada;
  uVar4 = (ushort)o;
  uVar3 = (uVar1 & 0xff8) >> 2;
  while( true ) {
    uVar2 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar2 == 0) break;
    if (uVar1 <= *(ushort *)(uVar2 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
      uVar4 = uVar2;
    }
    uVar3 = uVar3 + 2;
  }
  if (uVar3 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar3;
  }
  *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $0324B6 */
void ko_peca_segura(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = ko_peca_solta;
    ko_peca_solta(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar3 = o->camada;
  uVar5 = (ushort)o;
  uVar4 = (uVar3 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar4 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar3 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar4 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar4;
      }
      *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
      uVar5 = uVar1;
    }
    uVar4 = uVar4 + 2;
  }
  if (uVar4 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar4;
  }
  *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $0324CC */
void ko_peca_solta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (6 < o->pai->cont_flags) {
    o->acao_a = 0x1e;
    if ((bRam0010a83e & 0x40) != 0) {
      o->acao_a = 0x5a;
    }
    o->rotina = ko_peca_parada;
    ko_peca_parada(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar1 = o->camada;
  uVar4 = (ushort)o;
  uVar3 = (uVar1 & 0xff8) >> 2;
  while( true ) {
    uVar2 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar2 == 0) break;
    if (uVar1 <= *(ushort *)(uVar2 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
      uVar4 = uVar2;
    }
    uVar3 = uVar3 + 2;
  }
  if (uVar3 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar3;
  }
  *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $0324F4 */
void ko_peca_parada(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->rotina = ko_peca_sai_inicio;
    ko_peca_sai_inicio(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar2 = o->camada;
  uVar4 = (ushort)o;
  uVar3 = (uVar2 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar2 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
      uVar4 = uVar1;
    }
    uVar3 = uVar3 + 2;
  }
  if (uVar3 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar3;
  }
  *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $032502 */
void ko_peca_sai_inicio(Obj *o,Param *p,Entrada *in)

{
  o->acao_e = 0x9c;
  o->vel_x = 0x100000;
  *(u32 *)&o->field_0xc6 = 0xfffe0000;
  if (o->cont_flags != 0) {
    o->acao_e = 0x9c;
    o->vel_x = -0x100000;
    *(u32 *)&o->field_0xc6 = 0x20000;
  }
  o->rotina = ko_peca_clareia_0;
  ko_peca_clareia_0(o,p,in);
  return;
}

/* $03253A */
void ko_peca_clareia_0(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  short extraout_D0w;
  ushort uVar4;
  
  ko_peca_acelera_ate_alvo(o,p,in);
  if (extraout_D0w != 0) {
    o->field_0x3a = 0xfe;
    o->acao_a = 2;
    o->rotina = ko_peca_clareia_1;
    ko_peca_clareia_1(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar1 = o->camada;
  uVar4 = (ushort)o;
  uVar3 = (uVar1 & 0xff8) >> 2;
  while( true ) {
    uVar2 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar2 == 0) break;
    if (uVar1 <= *(ushort *)(uVar2 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
      uVar4 = uVar2;
    }
    uVar3 = uVar3 + 2;
  }
  if (uVar3 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar3;
  }
  *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $032556 */
void ko_peca_clareia_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->field_0x3a = 0xfd;
    o->acao_a = 2;
    o->rotina = ko_peca_vira_contorno;
    ko_peca_vira_contorno(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar2 = o->camada;
  uVar4 = (ushort)o;
  uVar3 = (uVar2 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar2 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
      uVar4 = uVar1;
    }
    uVar3 = uVar3 + 2;
  }
  if (uVar3 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar3;
  }
  *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $032570 */
void ko_peca_vira_contorno(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->field_0x3a = 0x77;
    o->acao = o->acao + 2;
    o->rotina = ko_peca_contorno;
    ko_peca_contorno(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar3 = o->camada;
  uVar5 = (ushort)o;
  uVar4 = (uVar3 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar4 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar3 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar4 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar4;
      }
      *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
      uVar5 = uVar1;
    }
    uVar4 = uVar4 + 2;
  }
  if (uVar4 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar4;
  }
  *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $032590 */
void ko_peca_contorno(Obj *o,Param *p,Entrada *in)

{
  o->acao_e = 0xffd0;
  o->vel_x = -0x100000;
  *(u32 *)&o->field_0xc6 = 0xfffe0000;
  if (o->cont_flags != 0) {
    o->acao_e = 0x16f;
    o->vel_x = 0x100000;
    *(u32 *)&o->field_0xc6 = 0x20000;
  }
  o->acao_a = 5;
  o->rotina = ko_peca_contorno_espera;
  ko_peca_contorno_espera(o,p,in);
  return;
}

/* $0325CE */
void ko_peca_contorno_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = ko_peca_contorno_sai;
    ko_peca_contorno_sai(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar3 = o->camada;
  uVar5 = (ushort)o;
  uVar4 = (uVar3 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar4 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar3 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar4 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar4;
      }
      *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
      uVar5 = uVar1;
    }
    uVar4 = uVar4 + 2;
  }
  if (uVar4 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar4;
  }
  *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $0325E4 */
void ko_peca_contorno_sai(Obj *o,Param *p,Entrada *in)

{
  short extraout_D1w;
  
  zoom_x_subtrai(o,p,in);
  if (extraout_D1w == 0) {
    ko_peca_some(o,p,in);
    return;
  }
  o->rotina = ko_peca_some;
  ko_peca_some(o,p,in);
  return;
}

/* $0325FC */
void ko_peca_acelera_ate_alvo(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  o->vel_x = *(int *)&o->field_0xc6 + o->vel_x;
  *(short *)&o->field_0x24 = *(short *)&o->vel_x + *(short *)&o->field_0x24;
  uVar1 = o->acao_e;
  if (o->cont_flags == 0) {
    if (*(short *)&o->field_0x24 < (short)uVar1) {
      return;
    }
  }
  else if ((short)uVar1 < *(short *)&o->field_0x24) {
    return;
  }
  *(ushort *)&o->field_0x24 = uVar1;
  return;
}

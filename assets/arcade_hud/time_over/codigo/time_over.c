/* C do Ghidra para as rotinas de time_over; na dúvida, vale o .asm. */
/* $031572 */
void time_over_sincronismo_0(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 4) {
    return;
  }
  o->acao_a = 10;
  o->rotina = time_over_sincronismo_1;
  time_over_sincronismo_1(o,p,in);
  return;
}

/* $031588 */
void time_over_sincronismo_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->field_0x3a = 0xfe;
  o->acao_a = 2;
  o->rotina = time_over_sincronismo_2;
  time_over_sincronismo_2(o,p,in);
  return;
}

/* $0315A2 */
void time_over_sincronismo_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->field_0x3a = 0xfd;
  o->acao_a = 2;
  o->rotina = time_over_sincronismo_3;
  time_over_sincronismo_3(o,p,in);
  return;
}

/* $0315BC */
void time_over_sincronismo_3(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->field_0x3a = 0xff;
  o->rotina = time_over_clarao;
  time_over_clarao(o,p,in);
  return;
}

/* $0315D0 */
void time_over_clarao(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (o->cont_flags < 6) {
    return;
  }
  pOVar1 = spawn_object(o,p,in,paletas_ciclo_inicio,0x3500);
  pOVar1->pai = o;
  pOVar1->acao_b = 1;
  pOVar1->acao_e = 0xe98;
  pOVar1->timer_c4 = 0x76;
  *(u16 *)&pOVar1->field_0xc6 = 0;
  *(u16 *)&pOVar1->field_0xc8 = 0xea0;
  o->rotina = time_over_locutor;
  time_over_locutor(o,p,in);
  return;
}

/* $031612 */
void time_over_locutor(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 7) {
    return;
  }
  o->acao_a = 0x1e;
  o->rotina = time_over_espera;
  time_over_espera(o,p,in);
  return;
}

/* $031628 */
void time_over_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = time_over_vencedor_ou_empate;
  time_over_vencedor_ou_empate(o,p,in);
  return;
}

/* $03163A */
void time_over_vencedor_ou_empate(Obj *o,Param *p,Entrada *in)

{
  char extraout_D0b;
  Obj *pOVar1;
  
  if (o->cont_flags < 10) {
    return;
  }
  comum_quem_venceu(o,p,in);
  if (extraout_D0b != '\x02') {
    bRam0010a841 = bRam0010a841 | 1;
    pOVar1 = spawn_object(o,p,in,winner_cria,0x3500);
    pOVar1->pai = o;
    *(Obj **)&o->field_0x88 = pOVar1;
    o->rotina = time_over_mostra_beat_by;
    time_over_mostra_beat_by(o,p,in);
    return;
  }
  o->acao_a = 0x3c;
  o->rotina = time_over_espera_3;
  time_over_espera_3(o,p,in);
  return;
}

/* $031672 */
void time_over_mostra_beat_by(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  u32 unaff_D2;
  
  ko_pular_com_botao(o,p,in);
  if (o->cont_flags < 0xb) {
    return;
  }
  if (cRam0010ecc6 != '\0') {
    uVar1 = (u16)((uint)unaff_D2 >> 0x10);
    fix_texto_grande(o,p,in,(void *)0x32cbc,CONCAT22(uVar1,0x7049));
    fix_texto_grande(o,p,in,(void *)0x32cbc,CONCAT22(uVar1,0x7329));
  }
  o->acao_a = 0x3c;
  o->rotina = time_over_espera_2;
  time_over_espera_2(o,p,in);
  return;
}

/* $0316AE */
void time_over_espera_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = time_over_fim;
  return;
}

/* $0316CA */
void time_over_espera_3(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    time_over_fim(o,p,in);
    return;
  }
  return;
}

/* $0316D2 */
void time_over_fim(Obj *o,Param *p,Entrada *in)

{
  o->pai->cont_flags = 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $03170A */
void time_over_peca_entra_zoom_y(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  
  zoom_y_soma(o,p,in);
  *(int *)&o->freio_x = *(int *)&o->field_0xc6 + *(int *)&o->freio_x;
  *(short *)&o->field_0x26 = o->freio_x + *(short *)&o->field_0x26;
  uVar1 = o->acao_e;
  if (o->cont_flags == 0) {
    if (*(short *)&o->field_0x26 < (short)uVar1) goto LAB_0000600e;
  }
  else if ((short)uVar1 < *(short *)&o->field_0x26) goto LAB_0000600e;
  *(ushort *)&o->field_0x26 = uVar1;
  o->field_0xce = 0;
  pbVar3 = &o->pai->cont_flags;
  *pbVar3 = *pbVar3 + 1;
  o->rotina = time_over_peca_aberta;
LAB_0000600e:
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) == 0) {
    uVar1 = o->camada;
    uVar5 = (ushort)o;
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

/* $03178C */
void time_over_peca_aberta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (1 < o->pai->cont_flags) {
    o->rotina = time_over_peca_abre_x;
    time_over_peca_abre_x(o,p,in);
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

/* $0317A0 */
void time_over_peca_abre_x(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  short sVar3;
  byte *pbVar4;
  ushort uVar5;
  ushort uVar6;
  int iVar7;
  
  zoom_y_soma(o,p,in);
  iVar7 = 0x31758;
  if (o->cont_flags != 0) {
    iVar7 = 0x31772;
  }
  sVar3 = *(short *)(iVar7 + (short)((ushort)(byte)o->field_0xce * 2));
  o->field_0xce = o->field_0xce + '\x01';
  if (sVar3 < 0) {
    o->field_0x2f = 0xff;
    pbVar4 = &o->pai->cont_flags;
    *pbVar4 = *pbVar4 + 1;
    o->rotina = time_over_peca_cheia;
  }
  else {
    *(short *)&o->field_0x26 = sVar3;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar1 = o->camada;
  uVar6 = (ushort)o;
  uVar5 = (uVar1 & 0xff8) >> 2;
  while( true ) {
    uVar2 = *(ushort *)((short)uVar5 + 0x10a86c);
    if (uVar2 == 0) break;
    if (uVar1 <= *(ushort *)(uVar2 + 0x10002c)) {
      if (uVar5 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar5;
      }
      *(ushort *)((short)uVar5 + 0x10a86c) = uVar6;
      uVar6 = uVar2;
    }
    uVar5 = uVar5 + 2;
  }
  if (uVar5 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar5;
  }
  *(ushort *)((short)uVar5 + 0x10a86c) = uVar6;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $0317EA */
void time_over_peca_cheia(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (3 < o->pai->cont_flags) {
    o->rotina = time_over_peca_ajusta;
    time_over_peca_ajusta(o,p,in);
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

/* $0317FE */
void time_over_peca_ajusta(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  ushort uVar2;
  ushort uVar3;
  byte *pbVar4;
  ushort uVar5;
  ushort uVar6;
  
  pOVar1 = o->pai;
  if (pOVar1->field_0x3a != '\0') {
    if (pOVar1->field_0x3a == -1) {
      o->field_0x3a = 0x76;
      pbVar4 = &o->pai->cont_flags;
      *pbVar4 = *pbVar4 + 1;
      o->rotina = time_over_peca_parada;
    }
    else {
      o->field_0x3a = pOVar1->field_0x3a;
    }
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar2 = o->camada;
  uVar6 = (ushort)o;
  uVar5 = (uVar2 & 0xff8) >> 2;
  while( true ) {
    uVar3 = *(ushort *)((short)uVar5 + 0x10a86c);
    if (uVar3 == 0) break;
    if (uVar2 <= *(ushort *)(uVar3 + 0x10002c)) {
      if (uVar5 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar5;
      }
      *(ushort *)((short)uVar5 + 0x10a86c) = uVar6;
      uVar6 = uVar3;
    }
    uVar5 = uVar5 + 2;
  }
  if (uVar5 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar5;
  }
  *(ushort *)((short)uVar5 + 0x10a86c) = uVar6;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $031832 */
void time_over_peca_parada(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (7 < o->pai->cont_flags) {
    o->rotina = time_over_peca_fecha;
    time_over_peca_fecha(o,p,in);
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

/* $031846 */
void time_over_peca_fecha(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  short extraout_D1w;
  
  zoom_x_subtrai(o,p,in);
  uVar5 = (ushort)o;
  if (extraout_D1w != 0) {
    pbVar3 = &o->pai->cont_flags;
    *pbVar3 = *pbVar3 + 1;
    sRam0010a780 = sRam0010a780 + 2;
    *(ushort *)(sRam0010a780 + 0x10a700) = uVar5;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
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

/* C do Ghidra para as rotinas de here_comes_challenger; na dúvida, vale o .asm. */
/* $08CB8E */
void challenger_cria(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  Obj *pOVar5;
  
  if ((char)o->quadro_flags < '\0') {
    uRam0010b176 = 0xff;
    pOVar5 = spawn_object(o,p,in,challenger_linha_desliza,0x7500);
    pOVar5->pai = o;
    *(u16 *)&pOVar5->field_0x2e = 0xff10;
    pOVar5->camada = 0x200;
    pOVar5->char_id = 0x28;
    pOVar5->acao = 0x15c;
    *(u16 *)&pOVar5->x = 0xa0;
    *(u16 *)&pOVar5->field_0x1c = 0x70;
    *(u16 *)&pOVar5->field_0xc6 = 0xa0;
    *(u16 *)&pOVar5->field_0xc8 = 0x4c;
    pOVar5->field_0x3a = 0x48;
    pOVar5->field_0xce = 0;
    *(u32 *)&pOVar5->freio_x = 0xffff8000;
    *(Obj **)&o->field_0x88 = pOVar5;
    pOVar5 = spawn_object(o,p,in,challenger_linha_desliza,0x7500);
    pOVar5->pai = o;
    *(u16 *)&pOVar5->field_0x2e = 0xff10;
    pOVar5->camada = 0x200;
    pOVar5->char_id = 0x28;
    pOVar5->acao = 0x15d;
    *(u16 *)&pOVar5->x = 0xa0;
    *(u16 *)&pOVar5->field_0x1c = 0x70;
    *(u16 *)&pOVar5->field_0xc6 = 0xa0;
    *(u16 *)&pOVar5->field_0xc8 = 0x93;
    pOVar5->field_0x3a = 0x48;
    pOVar5->field_0xce = 1;
    *(u32 *)&pOVar5->freio_x = 0x8000;
    *(Obj **)&o->field_0x8c = pOVar5;
    pOVar5 = spawn_object(o,p,in,challenger_fundo_escuro_inicio,0x7500);
    pOVar5->pai = o;
    o->quadro_flags = o->quadro_flags & 0x7f;
    o->acao = 0x14a;
    o->rotina = challenger_espera_anim;
    challenger_espera_anim(o,p,in);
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

/* $08CC72 */
void challenger_espera_anim(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if ((char)o->quadro_flags < '\0') {
    o->rotina = challenger_clareia_letras;
    challenger_clareia_letras(o,p,in);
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

/* $08CC80 */
void challenger_clareia_letras(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (sRam0010b0e2 != -1) {
    return;
  }
  cRam0010b185 = cRam0010b185 + '\x01';
  paletas_carrega_seguidas(o,p,in);
  pOVar1 = spawn_object(o,p,in,challenger_clarao_inicio,0x7500);
  pOVar1->pai = o;
  o->rotina = challenger_espera_linhas;
  challenger_espera_linhas(o,p,in);
  return;
}

/* $08CCB8 */
void challenger_espera_linhas(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xcf) == '\0') {
    return;
  }
  *(u8 *)(*(int *)&o->field_0x88 + 0xd1) = 1;
  *(u8 *)(*(int *)&o->field_0x8c + 0xd1) = 1;
  o->rotina = challenger_paleta_0;
  challenger_paleta_0(o,p,in);
  return;
}

/* $08CCDA */
void challenger_paleta_0(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 3) {
    return;
  }
  paletas_carrega_seguidas(o,p,in);
  o->acao_a = 2;
  o->rotina = challenger_paleta_1;
  challenger_paleta_1(o,p,in);
  return;
}

/* $08CD02 */
void challenger_paleta_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega_seguidas(o,p,in);
  o->acao_a = 2;
  o->rotina = challenger_paleta_2;
  challenger_paleta_2(o,p,in);
  return;
}

/* $08CD28 */
void challenger_paleta_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega_seguidas(o,p,in);
  o->rotina = challenger_espera_linhas_2;
  challenger_espera_linhas_2(o,p,in);
  return;
}

/* $08CD48 */
void challenger_espera_linhas_2(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 4) {
    return;
  }
  o->acao_a = 0x28;
  o->rotina = challenger_segura;
  challenger_segura(o,p,in);
  return;
}

/* $08CD5E */
void challenger_segura(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  ushort uVar2;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    return;
  }
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  o->rotina = challenger_solta;
  challenger_solta(o,p,in);
  return;
}

/* $08CD74 */
void challenger_solta(Obj *o,Param *p,Entrada *in)

{
  if (o->pai->cont_flags < 2) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = challenger_parado;
  challenger_parado(o,p,in);
  return;
}

/* $08CD8C */
void challenger_parado(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $08CD8E */
void challenger_fundo_escuro_inicio(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0xc6 = 0xffc0;
  uRam0010d92e = *(u16 *)&o->field_0xc6;
  paletas_soma_brilho(o,p,in,(void *)0x8d00a);
  o->rotina = challenger_fundo_volta;
  return;
}

/* $08CDAC */
void challenger_fundo_volta(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  short sVar2;
  
  sVar2 = *(short *)&o->field_0xc6 + 2;
  *(short *)&o->field_0xc6 = sVar2;
  if (sVar2 < 0) {
    uRam0010d92e = *(u16 *)&o->field_0xc6;
    paletas_soma_brilho(o,p,in,(void *)0x8d00a);
    return;
  }
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in,(void *)0x8d00a);
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $08CDE2 */
void challenger_clarao_inicio(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0xc6 = 0x40;
  uRam0010d92e = *(u16 *)&o->field_0xc6;
  paletas_soma_brilho(o,p,in,(void *)0x8d010);
  o->rotina = challenger_clarao_baixa;
  return;
}

/* $08CE00 */
void challenger_clarao_baixa(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  short sVar2;
  
  sVar2 = *(short *)&o->field_0xc6 + -2;
  *(short *)&o->field_0xc6 = sVar2;
  if (-1 < sVar2) {
    uRam0010d92e = *(u16 *)&o->field_0xc6;
    paletas_soma_brilho(o,p,in,(void *)0x8d010);
    return;
  }
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in,(void *)0x8d010);
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $08CE36 */
void challenger_linha_desliza(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  short sVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  short extraout_D1w;
  short extraout_D1w_00;
  
  *(int *)&o->field_0x1c = *(int *)&o->freio_x + *(int *)&o->field_0x1c;
  sVar2 = *(short *)&o->field_0xc8;
  if (o->field_0xce == '\0') {
    if (*(short *)&o->field_0x1c <= sVar2) {
LAB_0008ce5a:
      *(short *)&o->field_0x1c = sVar2;
      o->rotina = challenger_linha_chegou;
      challenger_linha_chegou(o,p,in);
      return;
    }
  }
  else if (sVar2 <= *(short *)&o->field_0x1c) goto LAB_0008ce5a;
  if ((o->field_0xd0 & 1) == 0) {
    o->field_0xcf = 0;
    zoom_y_soma(o,p,in);
    if (extraout_D1w == 0) goto LAB_0000600e;
  }
  else {
    o->field_0xcf = 0;
    zoom_y_subtrai(o,p,in);
    if (extraout_D1w_00 == 0) goto LAB_0000600e;
    o->lado = o->lado ^ 2;
    if ((o->lado & 2) == 0) {
      o->field_0xcf = o->field_0xcf + '\x01';
    }
  }
  o->field_0xd0 = o->field_0xd0 & 1 ^ 1;
LAB_0000600e:
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) == 0) {
    uVar1 = o->camada;
    uVar5 = (ushort)o;
    uVar4 = (uVar1 & 0xff8) >> 2;
    while( true ) {
      uVar3 = *(ushort *)((short)uVar4 + 0x10a86c);
      if (uVar3 == 0) break;
      if (uVar1 <= *(ushort *)(uVar3 + 0x10002c)) {
        if (uVar4 <= uRam0010e4d6) {
          uRam0010e4d6 = uVar4;
        }
        *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
        uVar5 = uVar3;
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

/* $08CE64 */
void challenger_linha_chegou(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  short extraout_D1w;
  short extraout_D1w_00;
  short extraout_D1w_01;
  
  if (o->cont_flags == 0) {
    if ((o->field_0xd0 & 1) == 0) {
      o->field_0xcf = 0;
      zoom_y_soma(o,p,in);
      if (extraout_D1w == 0) goto LAB_0000600e;
    }
    else {
      o->field_0xcf = 0;
      zoom_y_subtrai(o,p,in);
      if (extraout_D1w_00 == 0) goto LAB_0000600e;
      o->lado = o->lado ^ 2;
      if ((o->lado & 2) == 0) {
        o->field_0xcf = o->field_0xcf + '\x01';
      }
    }
    o->field_0xd0 = o->field_0xd0 & 1 ^ 1;
  }
  else {
    zoom_y_soma(o,p,in);
    if (extraout_D1w_01 != 0) {
      pbVar3 = &o->pai->cont_flags;
      *pbVar3 = *pbVar3 + 1;
      o->rotina = challenger_espera_sinal;
    }
  }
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

/* $08CEE8 */
void challenger_espera_sinal(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (4 < o->pai->cont_flags) {
    o->vel_x = 0x10000;
    if (o->field_0xce == '\0') {
      o->vel_x = -0x10000;
    }
    o->acao_a = 10;
    o->rotina = challenger_pausa;
    challenger_pausa(o,p,in);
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

/* $08CF18 */
void challenger_pausa(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->rotina = challenger_linha_sai;
    challenger_linha_sai(o,p,in);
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

/* $08CF26 */
void challenger_linha_sai(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  short extraout_D1w;
  
  *(int *)&o->field_0xca = o->vel_x + *(int *)&o->field_0xca;
  o->x = *(int *)&o->field_0xca + o->x;
  zoom_x_subtrai(o,p,in);
  uVar4 = (ushort)o;
  if (extraout_D1w != 0) {
    sRam0010a780 = sRam0010a780 + 2;
    *(ushort *)(sRam0010a780 + 0x10a700) = uVar4;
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

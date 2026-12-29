/* C do Ghidra para as rotinas de draw_game; na dúvida, vale o .asm. */
/* $031932 */
void draw_sincronismo_0(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 2) {
    return;
  }
  o->field_0x3a = 0xfe;
  o->acao_a = 2;
  o->rotina = draw_sincronismo_1;
  draw_sincronismo_1(o,p,in);
  return;
}

/* $03194E */
void draw_sincronismo_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->field_0x3a = 0xfd;
  o->acao_a = 2;
  o->rotina = draw_sincronismo_2;
  draw_sincronismo_2(o,p,in);
  return;
}

/* $031968 */
void draw_sincronismo_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->field_0x3a = 0xff;
  o->rotina = draw_clarao;
  draw_clarao(o,p,in);
  return;
}

/* $03197C */
void draw_clarao(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (o->cont_flags < 4) {
    return;
  }
  pOVar1 = spawn_object(o,p,in,paletas_ciclo_inicio,0x3500);
  pOVar1->pai = o;
  pOVar1->acao_b = 1;
  pOVar1->acao_e = 0xe98;
  pOVar1->timer_c4 = 0x76;
  *(u16 *)&pOVar1->field_0xc6 = 0;
  *(u16 *)&pOVar1->field_0xc8 = 0xea0;
  o->rotina = draw_locutor;
  draw_locutor(o,p,in);
  return;
}

/* $0319BE */
void draw_locutor(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 5) {
    return;
  }
  o->acao_a = 0x14;
  o->rotina = draw_espera;
  draw_espera(o,p,in);
  return;
}

/* $0319D4 */
void draw_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = draw_fim;
  draw_fim(o,p,in);
  return;
}

/* $0319E6 */
void draw_fim(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 10) {
    return;
  }
  o->pai->field_0xcf = 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $0319FE */
void draw_peca_entra(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  short extraout_D1w;
  
  zoom_x_soma(o,p,in);
  if (extraout_D1w != 0) {
    pbVar3 = &o->pai->cont_flags;
    *pbVar3 = *pbVar3 + 1;
    o->rotina = draw_peca_abre;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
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

/* $031A1E */
void draw_peca_abre(Obj *o,Param *p,Entrada *in)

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
      o->rotina = draw_peca_parada;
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

/* $031A88 */
void draw_peca_parada(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (5 < o->pai->cont_flags) {
    o->field_0xce = 0;
    o->rotina = draw_peca_fecha;
    draw_peca_fecha(o,p,in);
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

/* $031AA0 */
void draw_peca_fecha(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  short sVar3;
  byte *pbVar4;
  ushort uVar5;
  ushort uVar6;
  int iVar7;
  
  zoom_y_subtrai(o,p,in);
  iVar7 = 0x31a54;
  if (o->cont_flags != 0) {
    iVar7 = 0x31a6e;
  }
  sVar3 = *(short *)(iVar7 + (short)((ushort)(byte)o->field_0xce * 2));
  o->field_0xce = o->field_0xce + '\x01';
  if (sVar3 < 0) {
    pbVar4 = &o->pai->cont_flags;
    *pbVar4 = *pbVar4 + 1;
    o->rotina = draw_peca_fechada;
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

/* $031AE4 */
void draw_peca_fechada(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (7 < o->pai->cont_flags) {
    o->rotina = draw_peca_some;
    draw_peca_some(o,p,in);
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

/* $031AF8 */
void draw_peca_some(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  
  zoom_y_subtrai(o,p,in);
  *(int *)&o->freio_x = *(int *)&o->field_0xc6 + *(int *)&o->freio_x;
  *(short *)&o->field_0x26 = o->freio_x + *(short *)&o->field_0x26;
  uVar5 = (ushort)o;
  if (o->cont_flags == 0) {
    if ((short)o->acao_e < *(short *)&o->field_0x26) {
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
  else if (*(short *)&o->field_0x26 < (short)o->acao_e) goto LAB_00031860;
  pbVar3 = &o->pai->cont_flags;
  *pbVar3 = *pbVar3 + 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(ushort *)(sRam0010a780 + 0x10a700) = uVar5;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

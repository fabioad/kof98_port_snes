/* C do Ghidra para as rotinas de player_lost; na dúvida, vale o .asm. */
/* $032A74 */
void lost_escolhe_lado(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  u32 unaff_A2;
  
  acha_lutador_do_lado(o,p,in);
  *(u32 *)&o->field_0x88 = unaff_A2;
  if (sRam0010ecc0 == sRam0010ecbe) {
    if (cRam0010a7f2 == '\0') goto LAB_000034a8;
    sVar1 = 0;
    if (o->cpu != 0) {
      sVar1 = 1;
    }
  }
  else if (sRam0010ecc0 < sRam0010ecbe) {
    if (o->cpu == 0) goto LAB_000034a8;
    sVar1 = 1;
  }
  else {
    if (o->cpu != 0) goto LAB_000034a8;
    sVar1 = 0;
  }
  if (cRam0010ecd3 == '\0') {
    (**(code **)((short)(sVar1 * 4) + 0x32ad2))();
    return;
  }
LAB_000034a8:
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $032ADA */
void lost_p1_inicio(Obj *o,Param *p,Entrada *in)

{
  if ((-1 < *(char *)(*(int *)&o->field_0x88 + 0x170)) &&
     (*(byte *)(*(int *)&o->field_0x88 + 0x1e7) < 2)) {
    *(u32 *)&o->field_0x8c = 0x32c3c;
    if (cRam0010a7f2 == '\x03') {
      *(u32 *)&o->field_0x8c = 0x32c48;
    }
    o->rotina = lost_p1_linha_1;
    lost_p1_linha_1(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $032B0A */
void lost_p1_linha_1(Obj *o,Param *p,Entrada *in)

{
  void *a0;
  u32 unaff_D2;
  
  a0 = (void *)**(u32 **)&o->field_0x8c;
  *(u32 **)&o->field_0x8c = *(u32 **)&o->field_0x8c + 1;
  uRam0010e4fc = 0xc;
  fix_texto_grande(o,p,in,a0,CONCAT22((short)((uint)unaff_D2 >> 0x10),0x7049));
  uRam0010e4fc = 0xff;
  o->acao_a = 2;
  o->rotina = lost_p1_linha_2;
  lost_p1_linha_2(o,p,in);
  return;
}

/* $032B34 */
void lost_p1_linha_2(Obj *o,Param *p,Entrada *in)

{
  void *a0;
  ushort uVar1;
  u32 unaff_D2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  a0 = (void *)**(u32 **)&o->field_0x8c;
  *(u32 **)&o->field_0x8c = *(u32 **)&o->field_0x8c + 1;
  uRam0010e4fc = 0xc;
  fix_texto_grande(o,p,in,a0,CONCAT22((short)((uint)unaff_D2 >> 0x10),0x704c));
  uRam0010e4fc = 0xff;
  o->acao_a = 2;
  o->rotina = lost_p1_linha_3;
  lost_p1_linha_3(o,p,in);
  return;
}

/* $032B66 */
void lost_p1_linha_3(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u32 unaff_D2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  fix_texto_grande(o,p,in,(void *)**(u32 **)&o->field_0x8c,
                   CONCAT22((short)((uint)unaff_D2 >> 0x10),0x7051));
  uRam0010e4fc = 0xff;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $032B86 */
void lost_p2_inicio(Obj *o,Param *p,Entrada *in)

{
  if ((-1 < *(char *)(*(int *)&o->field_0x88 + 0x170)) &&
     (*(byte *)(*(int *)&o->field_0x88 + 0x1e7) < 2)) {
    *(u32 *)&o->field_0x8c = 0x32c3c;
    if (cRam0010a7f2 == '\x03') {
      *(u32 *)&o->field_0x8c = 0x32c54;
    }
    o->rotina = lost_p2_linha_1;
    lost_p2_linha_1(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $032BBA */
void lost_p2_linha_1(Obj *o,Param *p,Entrada *in)

{
  void *a0;
  u16 uVar1;
  u32 unaff_D2;
  uint d2;
  
  a0 = (void *)**(u32 **)&o->field_0x8c;
  *(u32 **)&o->field_0x8c = *(u32 **)&o->field_0x8c + 1;
  uVar1 = (u16)((uint)unaff_D2 >> 0x10);
  d2 = CONCAT22(uVar1,0x73c9);
  if (cRam0010a7f2 == '\x03') {
    d2 = CONCAT22(uVar1,0x7329);
  }
  uRam0010e4fc = 0xc;
  fix_texto_grande(o,p,in,a0,d2);
  uRam0010e4fc = 0xff;
  o->acao_a = 2;
  o->rotina = lost_p2_linha_2;
  lost_p2_linha_2(o,p,in);
  return;
}

/* $032BF0 */
void lost_p2_linha_2(Obj *o,Param *p,Entrada *in)

{
  void *a0;
  ushort uVar1;
  u32 unaff_D2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  a0 = (void *)**(u32 **)&o->field_0x8c;
  *(u32 **)&o->field_0x8c = *(u32 **)&o->field_0x8c + 1;
  uRam0010e4fc = 0xc;
  fix_texto_grande(o,p,in,a0,CONCAT22((short)((uint)unaff_D2 >> 0x10),0x738c));
  uRam0010e4fc = 0xff;
  o->acao_a = 2;
  o->rotina = lost_p2_linha_3;
  lost_p2_linha_3(o,p,in);
  return;
}

/* $032C22 */
void lost_p2_linha_3(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u32 unaff_D2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  fix_texto_grande(o,p,in,(void *)**(u32 **)&o->field_0x8c,
                   CONCAT22((short)((uint)unaff_D2 >> 0x10),0x7391));
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

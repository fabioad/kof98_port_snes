/* C do Ghidra para as rotinas de pontuacao; na dúvida, vale o .asm. */
/* $009858 */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void creditos_atualiza(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  short sVar2;
  byte *pbVar3;
  int extraout_A1;
  u16 *puVar4;
  
  if (DAT_0010fd82 != '\0') {
    if ((DAT_0010fd8f != '\x01') && (DAT_0010fd8f != '\x03')) {
      return;
    }
    pbVar3 = (byte *)0x10fe00;
    if (_DAT_0010fe80 == 0) {
      pbVar3 = (byte *)0xd00034;
    }
    if (cRam0010e6c4 != '\x01') goto LAB_000098aa;
  }
  creditos_desenha(o,p,in);
  pbVar3 = (byte *)(extraout_A1 + 1);
LAB_000098aa:
  iVar1 = 0x73bd0000;
  puVar4 = (u16 *)0x990e;
  if (*pbVar3 < 2) {
    puVar4 = (u16 *)0x9902;
  }
  sVar2 = 5;
  do {
    iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),*puVar4);
    Ram003c0000 = iVar1;
    iVar1 = iVar1 + 0x200000;
    sVar2 = sVar2 + -1;
    puVar4 = puVar4 + 1;
  } while (sVar2 != -1);
  iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),(*pbVar3 >> 4) + 0x3f0);
  Ram003c0000 = iVar1;
  Ram003c0000 = CONCAT22((short)((uint)(iVar1 + 0x200000) >> 0x10),(*pbVar3 & 0xf) + 0x3f0);
  return;
}

/* $0098B0 */
void creditos_desenha(Obj *o,Param *p,Entrada *in)

{
  int unaff_D2;
  int iVar1;
  short sVar2;
  byte *in_A1;
  u16 *puVar3;
  
  puVar3 = (u16 *)0x990e;
  if (*in_A1 < 2) {
    puVar3 = (u16 *)0x9902;
  }
  sVar2 = 5;
  do {
    iVar1 = CONCAT22((short)((uint)unaff_D2 >> 0x10),*puVar3);
    Ram003c0000 = iVar1;
    unaff_D2 = iVar1 + 0x200000;
    sVar2 = sVar2 + -1;
    puVar3 = puVar3 + 1;
  } while (sVar2 != -1);
  iVar1 = CONCAT22((short)((uint)unaff_D2 >> 0x10),(*in_A1 >> 4) + 0x3f0);
  Ram003c0000 = iVar1;
  Ram003c0000 = CONCAT22((short)((uint)(iVar1 + 0x200000) >> 0x10),(*in_A1 & 0xf) + 0x3f0);
  return;
}

/* $033F3C */
void pontuacao_atualiza(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  u32 unaff_D2;
  uint uVar3;
  void *a0;
  
  marcas_de_vitoria(o,p,in);
  uVar2 = (ushort)((uint)unaff_D2 >> 0x10);
  if (cRam0010a7f2 == '\x03') {
    uVar1 = *(ushort *)&o->field_0x10a;
    if (uVar1 == *(ushort *)&o->field_0x10c) {
      vida_barra(o,p,in);
      return;
    }
    *(ushort *)&o->field_0x10c = uVar1;
    if ((o->cpu & 1) == 0) {
      uVar3 = CONCAT22(uVar2,0x70a3);
      uRam0010e4fc = 2;
      if (uVar1 == 0) {
        fix_texto_com_posicao(o,p,in,(void *)0x34150,uVar3);
      }
      else {
        fix_texto_com_posicao(o,p,in,(void *)0x34161,uVar3);
        if ((uVar1 & 0xf00) != 0) {
          fix_numero(o,p,in,(uVar1 & 0xf00) >> 8,uVar3);
          uVar3 = uVar3 << 0x10 | (uint)uVar2;
        }
        fix_numero(o,p,in,(uVar1 & 0xf0) >> 4,uVar3);
        fix_numero(o,p,in,uVar1 & 0xf,uVar3 << 0x10 | uVar3 >> 0x10);
      }
    }
    else {
      uVar3 = CONCAT22(uVar2,0x72c3);
      uRam0010e4fc = 3;
      if (uVar1 == 0) {
        fix_texto_com_posicao(o,p,in,(void *)0x34150,uVar3);
      }
      else {
        fix_texto_com_posicao(o,p,in,(void *)0x34161,uVar3);
        if ((uVar1 & 0xf00) != 0) {
          fix_numero(o,p,in,(uVar1 & 0xf00) >> 8,uVar3);
          uVar3 = uVar3 << 0x10 | (uint)uVar2;
        }
        fix_numero(o,p,in,(uVar1 & 0xf0) >> 4,uVar3);
        fix_numero(o,p,in,uVar1 & 0xf,uVar3 << 0x10 | uVar3 >> 0x10);
      }
    }
    uRam0010e4fc = 0xff;
    vida_barra(o,p,in);
    return;
  }
  if (cRam0010a849 == '\a') {
    pontos_ou_challenger(o,p,in);
    vida_barra(o,p,in);
    return;
  }
  if (cRam0010a849 == '\x06') {
    vida_barra(o,p,in);
    return;
  }
  if (*(int *)&o->field_0xfc == *(int *)&o->field_0x100) {
    vida_barra(o,p,in);
    return;
  }
  *(int *)&o->field_0x100 = *(int *)&o->field_0xfc;
  if (-1 < (char)o->cpu) {
    if ((o->cpu & 1) == 0) {
      uRam0010e4fc = 2;
      fix_texto_com_posicao(o,p,in,(void *)0xb4dfa,CONCAT22(uVar2,0x70a3));
      uRam0010e4fc = 0xff;
    }
    else {
      uRam0010e4fc = 3;
      fix_texto_com_posicao(o,p,in,(void *)0xb4e0b,CONCAT22(uVar2,0x72e3));
      uRam0010e4fc = 0xff;
    }
  }
  a0 = (void *)0x7143;
  uRam0010e4fa = 0x2300;
  if ((o->cpu & 1) != 0) {
    a0 = (void *)0x7383;
    uRam0010e4fa = 0x3300;
  }
  if ((char)o->cpu < '\0') {
    vida_barra(o,p,in);
    return;
  }
  motor_006ec6(o,p,in,a0,(ushort)*(u32 *)&o->field_0x100);
  vida_barra(o,p,in);
  return;
}

/* $033FE8 */
void pontos_ou_challenger(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  uint unaff_D2;
  
  uVar1 = (u16)(unaff_D2 >> 0x10);
  if ((o->cpu & 1) == 0) {
    if (-1 < (char)o->cpu) {
      unaff_D2 = CONCAT22(uVar1,0x70a3);
      uRam0010e4fc = 2;
      fix_texto_com_posicao(o,p,in,(void *)0xb4e1c,unaff_D2);
    }
  }
  else if (-1 < (char)o->cpu) {
    unaff_D2 = CONCAT22(uVar1,0x72c3);
    uRam0010e4fc = 3;
    fix_texto_com_posicao(o,p,in,(void *)0xb4e2d,unaff_D2);
  }
  if (cRam0010ec3f != cRam0010ec40) {
    cRam0010ec40 = cRam0010ec3f;
    uVar1 = (u16)(unaff_D2 >> 0x10);
    if (cRam00108270 < '\0') {
      uRam0010e4fc = 2;
      fix_texto_com_posicao(o,p,in,(void *)0xb4e3e,CONCAT22(uVar1,0x70a3));
      pontos_numero(o,p,in);
    }
    else {
      uRam0010e4fc = 3;
      fix_texto_com_posicao(o,p,in,(void *)0xb4e4e,CONCAT22(uVar1,0x72e3));
      pontos_numero(o,p,in);
      uRam0010e4fc = 0xff;
    }
  }
  return;
}

/* $03407E */
void pontos_numero(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  uint unaff_D2;
  
  bVar1 = bRam0010ec40;
  fix_numero(o,p,in,(ushort)(bRam0010ec40 >> 4),unaff_D2);
  fix_numero(o,p,in,bVar1 & 0xf,unaff_D2 << 0x10 | unaff_D2 >> 0x10);
  return;
}

/* $034170 */
void marcas_de_vitoria(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  ushort uVar2;
  int iVar3;
  char *pcVar4;
  
  if ((bRam0010a849 & 1) != 0) {
    return;
  }
  if (bRam0010a849 != 6) {
    uVar1 = 0x7068;
    if ((o->cpu & 1) != 0) {
      uVar1 = 0x7468;
    }
    Ram003c0000 = CONCAT22(uVar1,0x13bc);
    Ram003c0000 = &UNK_00200010 + CONCAT22(uVar1,0x13bc);
    uVar2 = (ushort)bRam001000db;
    uVar1 = 0x70a8;
    if ((o->cpu & 1) != 0) {
      uVar1 = *(u16 *)((short)((ushort)bRam001000db * 2) + 0x34256);
    }
    iVar3 = CONCAT22(uVar1,0x13ac);
    do {
      Ram003c0000 = iVar3;
      iVar3 = iVar3 + 0x200000;
      uVar2 = uVar2 - 1;
    } while (uVar2 != 0xffff);
    iVar3 = 0x10a84a;
    uVar1 = 0x70a8;
    if ((o->cpu & 1) != 0) {
      iVar3 = 0x10a85b;
      uVar2 = (ushort)bRam0010a868;
      if (bRam0010a868 != 0) {
        if (5 < bRam0010a868) {
          uVar2 = 5;
        }
        uVar2 = uVar2 - 1;
      }
      uVar1 = *(u16 *)((short)(uVar2 * 2) + 0x34256);
    }
    uVar2 = (ushort)*(byte *)(iVar3 + 0xd);
    if (5 < *(byte *)(iVar3 + 0xd)) {
      uVar2 = 5;
    }
    pcVar4 = (char *)(*(short *)((short)(uVar2 * 2) + 0x34262) + 0x34262);
    iVar3 = (uint)CONCAT21(uVar1,*pcVar4) << 8;
    while( true ) {
      pcVar4 = pcVar4 + 1;
      iVar3 = CONCAT31((int3)((uint)iVar3 >> 8),*pcVar4);
      if (*pcVar4 == -1) break;
      Ram003c0000 = iVar3;
      iVar3 = iVar3 + 0x200000;
    }
    return;
  }
  return;
}

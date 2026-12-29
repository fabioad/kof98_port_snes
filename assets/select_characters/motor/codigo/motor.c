/* C do Ghidra para as rotinas de motor; na dúvida, vale o .asm. */
/* $001ACA */
void motor_001aca(Obj *o,Param *p,Entrada *in)

{
  bool bVar1;
  
  motor_001afa(o,p,in);
  bVar1 = false;
  motor_0a8682(o,p,in,2,0);
  if (bVar1) {
    return;
  }
  bVar1 = false;
  motor_0a8682(o,p,in,2,0x40);
  if (bVar1) {
    return;
  }
  uRam0010dba4 = 2;
  return;
}

/* $001AFA */
void motor_001afa(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  u16 extraout_D0u;
  u16 extraout_D0u_00;
  u32 in_D0;
  ushort uVar2;
  ushort *puVar3;
  bool bVar4;
  
  uVar1 = (u16)((uint)in_D0 >> 0x10);
  if ((bRam0010a7f2 & 3) == 3) {
    uVar2 = uRam0010daf8;
    if (0x98 < uRam0010daf8) {
      uVar2 = 0x99;
    }
    bVar4 = false;
    motor_0a8008(o,p,in,CONCAT22(uVar1,uVar2),0);
    if (bVar4) {
      return;
    }
    uVar2 = uRam0010dafa;
    if (0x98 < uRam0010dafa) {
      uVar2 = 0x99;
    }
    bVar4 = false;
    motor_0a8008(o,p,in,CONCAT22(extraout_D0u,uVar2),0x40);
    if (bVar4) {
      return;
    }
  }
  else {
    puVar3 = (ushort *)0x10daf8;
    if ((bRam0010a7f2 & 1) == 0) {
      puVar3 = (ushort *)0x10dafa;
    }
    uVar2 = *puVar3;
    if (0x98 < uVar2) {
      uVar2 = 0x99;
    }
    bVar4 = false;
    motor_0a8008(o,p,in,CONCAT22(uVar1,uVar2),0);
    if (bVar4) {
      return;
    }
    uVar2 = *puVar3;
    if (0x98 < uVar2) {
      uVar2 = 0x99;
    }
    bVar4 = false;
    motor_0a8008(o,p,in,CONCAT22(extraout_D0u_00,uVar2),0x40);
    if (bVar4) {
      return;
    }
  }
  return;
}

/* $001BC8 */
void motor_001bc8(Obj *o,Param *p,Entrada *in)

{
  ushort unaff_D2w;
  u8 uVar1;
  
  motor_0a859a(o,p,in,0);
  motor_0a85d8(o,p,in,0,unaff_D2w);
  motor_0a859a(o,p,in,0x40);
  uVar1 = 0;
  motor_0a85d8(o,p,in,0x40,unaff_D2w);
  motor_001afa(o,p,in);
  if ((bool)uVar1) {
    return;
  }
  uRam0010dba4 = 1;
  return;
}

/* $001CCC */
void motor_001ccc(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sVar1 = 1;
  do {
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  return;
}

/* $002098 */
void motor_002098(Obj *o,Param *p,Entrada *in)

{
  if (((bRam0010a849 == 6) || (bRam0010a849 == 7)) ||
     ((bRam0010a788 = bRam0010a788 & 0xfd, 5 < bRam0010a849 &&
      ((bRam0010a849 != 7 || ((bRam0010ebf2 & 1) != 0)))))) {
    bRam0010a788 = bRam0010a788 | 2;
  }
  else {
    bRam0010a786 = bRam0010a786 & 0xfe;
  }
  return;
}

/* $002CC8 */
void motor_002cc8(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = fix_posicao_para_vram(o,p,in,uRam0010db9a,uRam0010db9c);
  fix_escreve_texto(o,p,in,(void *)0xa95d2,CONCAT22((short)((uint)iVar1 >> 0x10),0x300),0x200000);
  iVar1 = fix_posicao_para_vram(o,p,in,uRam0010db9e,uRam0010dba0);
  fix_escreve_texto(o,p,in,(void *)0xa95d2,CONCAT22((short)((uint)iVar1 >> 0x10),0x300),0x200000);
  uRam0010db9c = uRam0010db9c + 1;
  uRam0010dba0 = uRam0010dba0 - 1;
  if (uRam0010db9c < 0xe) {
    iVar1 = fix_posicao_para_vram(o,p,in,uRam0010db9a,uRam0010db9c);
    fix_escreve_texto(o,p,in,(void *)0xa95d2,CONCAT22((short)((uint)iVar1 >> 0x10),0x300),0x200000);
    iVar1 = fix_posicao_para_vram(o,p,in,uRam0010db9e,uRam0010dba0);
    fix_escreve_texto(o,p,in,(void *)0xa95d2,CONCAT22((short)((uint)iVar1 >> 0x10),0x300),0x200000);
    uRam0010db9c = uRam0010db9c + 1;
    uRam0010dba0 = uRam0010dba0 - 1;
    if (uRam0010db9c < 0xe) {
      return;
    }
  }
  return;
}

/* $0033A8 */
int random(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  short in_D0w;
  
  sVar1 = Ram003c0006;
  sVar1 = sRam00100090 + ((ushort)(sVar1 + in_D0w) >> 3);
  sRam00100090 = sRam00100090 + 1;
  return (uint)(byte)(&UNK_00c04200)[(short)(sRam0010008e + sVar1 & 0xff)];
}

/* $0033D0 */
void limpa_objetos(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  short sVar2;
  short *psVar3;
  
  uRam00100100 = 0x33ce;
  uRam00100104 = 0x300;
  uRam00100106 = 0xffff;
  uRam00100300 = 0x33ce;
  uRam00100304 = 0xffff;
  uRam00100306 = 0x100;
  uRam00100308 = 0xffff;
  sVar1 = 0x7f00;
  sVar2 = 0x3d;
  psVar3 = (short *)0x10a700;
  do {
    *psVar3 = sVar1;
    sVar1 = sVar1 + -0x200;
    sVar2 = sVar2 + -1;
    psVar3 = psVar3 + 1;
  } while (sVar2 != -1);
  uRam0010a780 = 0x7a;
  bRam0010a78c = bRam0010a78c & 0x80;
  uRam0010a78d = 0;
  return;
}

/* $003434 */
Obj * spawn_object(Obj *o,Param *p,Entrada *in,void *a0,ushort d0)

{
  u16 *puVar1;
  u16 uVar2;
  short sVar3;
  u16 uVar4;
  u32 *puVar6;
  u32 *puVar7;
  int iVar8;
  Obj *pOVar9;
  int iVar5;
  
  if (-1 < sRam0010a780) {
    iVar8 = (int)*(short *)(sRam0010a780 + 0x10a700);
    pOVar9 = (Obj *)(iVar8 + 0x100000);
    sRam0010a780 = sRam0010a780 + -2;
    pOVar9->rotina = a0;
    *(ushort *)(iVar8 + 0x100008) = d0;
    iVar5 = 0x100100;
    do {
      puVar1 = (u16 *)(iVar5 + 4);
      uVar4 = (u16)((uint)iVar5 >> 0x10);
      iVar5 = CONCAT22(uVar4,*puVar1);
    } while (*(ushort *)(iVar5 + 8) <= d0);
    *(u16 *)(iVar8 + 0x100004) = *puVar1;
    *(u16 *)(iVar8 + 0x100006) = *(u16 *)(iVar5 + 6);
    uVar2 = *(u16 *)(iVar5 + 6);
    *(short *)(iVar5 + 6) = (short)pOVar9;
    *(short *)(CONCAT22(uVar4,uVar2) + 4) = (short)pOVar9;
    puVar6 = (u32 *)(iVar8 + 0x100010);
    sVar3 = 0x1e;
    do {
      *puVar6 = 0;
      puVar6[1] = 0;
      puVar7 = puVar6 + 3;
      puVar6[2] = 0;
      puVar6 = puVar6 + 4;
      *puVar7 = 0;
      sVar3 = sVar3 + -1;
    } while (sVar3 != -1);
    return pOVar9;
  }
  texto_8x8(o,p,in,(void *)0xa9642);
  do {
                    /* WARNING: Do nothing block with infinite loop */
  } while( true );
}

/* $0036A0 */
void add_signed(Obj *o,Param *p,Entrada *in,uint d0,ushort d1)

{
  if (d0 == 0) {
    return;
  }
  return;
}

/* $003998 */
void limpa_sprites(Obj *o,Param *p,Entrada *in)

{
  ushort extraout_D1u;
  u16 extraout_D1u_00;
  uint in_D1;
  u16 uVar1;
  u32 unaff_D2;
  
  uVar1 = (u16)((uint)unaff_D2 >> 0x10);
  motor_0039d4(o,p,in,0x17b,in_D1 & 0xffff0000,CONCAT22(uVar1,0x8200));
  motor_0039d4(o,p,in,0x5eff,(uint)extraout_D1u << 0x10,CONCAT22(uVar1,0x40));
  motor_0039d4(o,p,in,0x17b,CONCAT22(extraout_D1u_00,0xfff),CONCAT22(uVar1,0x8000));
  Ram003c0000 = 0x8400c800;
  return;
}

/* $0039D4 */
void motor_0039d4(Obj *o,Param *p,Entrada *in,ushort d0,uint d1,uint d2)

{
  int iVar1;
  
  iVar1 = CONCAT22((short)d2,(short)d1);
  do {
    Ram003c0000 = iVar1;
    iVar1 = iVar1 + 0x10000;
    d0 = d0 - 1;
  } while (d0 != 0xffff);
  return;
}

/* $00471E */
void motor_00471e(Obj *o,Param *p,Entrada *in,ushort d0)

{
  Ram003c0006 = *(u16 *)((short)(d0 << 3) + 0x47de);
  paletas_carrega_seguidas(o,p,in);
  return;
}

/* $004D50 */
void paletas_carrega_lista(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int iVar2;
  ushort *in_A0;
  ushort *puVar3;
  
  while( true ) {
    puVar3 = in_A0 + 1;
    uVar1 = *in_A0;
    if ((short)uVar1 < 0) break;
    in_A0 = in_A0 + 2;
    *puRam0010d926 = *puVar3;
    *puRam0010d926 = *puRam0010d926 & 0xff;
    iVar2 = (uint)uVar1 * 0x20;
    puRam0010d926[1] = *(ushort *)(&UNK_002d77f2 + iVar2);
    *(u32 *)(puRam0010d926 + 2) = *(u32 *)(&UNK_002d77f4 + iVar2);
    *(u32 *)(puRam0010d926 + 4) = *(u32 *)(&UNK_002d77f8 + iVar2);
    *(u32 *)(puRam0010d926 + 6) = *(u32 *)(&UNK_002d77fc + iVar2);
    *(u32 *)(puRam0010d926 + 8) = *(u32 *)(&UNK_002d7800 + iVar2);
    *(u32 *)(puRam0010d926 + 10) = *(u32 *)(&UNK_002d7804 + iVar2);
    puVar3 = puRam0010d926 + 0xe;
    *(u32 *)(puRam0010d926 + 0xc) = *(u32 *)(&UNK_002d7808 + iVar2);
    puRam0010d926 = puRam0010d926 + 0x10;
    *(u32 *)puVar3 = *(u32 *)(&UNK_002d780c + iVar2);
  }
  *puRam0010d926 = 0xffff;
  return;
}

/* $004D7E */
void motor_004d7e(Obj *o,Param *p,Entrada *in,void *a0,void *a1)

{
  ushort uVar1;
  int iVar2;
  ushort *puVar3;
  
  while( true ) {
    uVar1 = *(ushort *)a0;
    if ((short)uVar1 < 0) break;
    *puRam0010d926 = *(ushort *)a1;
    *puRam0010d926 = *puRam0010d926 & 0xff;
    iVar2 = (uint)uVar1 * 0x20;
    puRam0010d926[1] = *(ushort *)(&UNK_002d77f2 + iVar2);
    *(u32 *)(puRam0010d926 + 2) = *(u32 *)(&UNK_002d77f4 + iVar2);
    *(u32 *)(puRam0010d926 + 4) = *(u32 *)(&UNK_002d77f8 + iVar2);
    *(u32 *)(puRam0010d926 + 6) = *(u32 *)(&UNK_002d77fc + iVar2);
    *(u32 *)(puRam0010d926 + 8) = *(u32 *)(&UNK_002d7800 + iVar2);
    *(u32 *)(puRam0010d926 + 10) = *(u32 *)(&UNK_002d7804 + iVar2);
    puVar3 = puRam0010d926 + 0xe;
    *(u32 *)(puRam0010d926 + 0xc) = *(u32 *)(&UNK_002d7808 + iVar2);
    puRam0010d926 = puRam0010d926 + 0x10;
    *(u32 *)puVar3 = *(u32 *)(&UNK_002d780c + iVar2);
    a0 = (ushort *)((int)a0 + 2);
    a1 = (ushort *)((int)a1 + 2);
  }
  *puRam0010d926 = 0xffff;
  return;
}

/* $004DE0 */
void paletas_carrega_seguidas(Obj *o,Param *p,Entrada *in)

{
  ushort in_D1w;
  ushort unaff_D2w;
  short unaff_D3w;
  ushort *puVar1;
  undefined *puVar2;
  u32 *puVar3;
  
  puVar2 = &UNK_002d77f0 + (uint)in_D1w * 0x20;
  do {
    *puRam0010d926 = unaff_D2w & 0xff;
    unaff_D2w = (unaff_D2w & 0xff) + 1;
    puRam0010d926[1] = *(ushort *)(puVar2 + 2);
    *(u32 *)(puRam0010d926 + 2) = *(u32 *)(puVar2 + 4);
    *(u32 *)(puRam0010d926 + 4) = *(u32 *)(puVar2 + 8);
    *(u32 *)(puRam0010d926 + 6) = *(u32 *)(puVar2 + 0xc);
    *(u32 *)(puRam0010d926 + 8) = *(u32 *)(puVar2 + 0x10);
    *(u32 *)(puRam0010d926 + 10) = *(u32 *)(puVar2 + 0x14);
    puVar3 = (u32 *)(puVar2 + 0x1c);
    puVar1 = puRam0010d926 + 0xe;
    *(u32 *)(puRam0010d926 + 0xc) = *(u32 *)(puVar2 + 0x18);
    puVar2 = puVar2 + 0x20;
    puRam0010d926 = puRam0010d926 + 0x10;
    *(u32 *)puVar1 = *puVar3;
    unaff_D3w = unaff_D3w + -1;
  } while (unaff_D3w != -1);
  *puRam0010d926 = 0xffff;
  return;
}

/* $004FF4 */
void paletas_soma_brilho(Obj *o,Param *p,Entrada *in)

{
  short extraout_D0w;
  u16 extraout_D1w;
  ushort unaff_D2w;
  ushort uVar1;
  uint unaff_D4;
  ushort uVar2;
  short sVar3;
  ushort *in_A0;
  ushort *extraout_A0;
  ushort *puVar4;
  u16 *extraout_A1;
  ushort *puVar5;
  
  puVar4 = puRam0010d926;
  while( true ) {
    uVar1 = *in_A0;
    if ((short)uVar1 < 0) break;
    *puVar4 = in_A0[1];
    *puVar4 = *puVar4 & 0xff;
    sVar3 = 0xe;
    puVar5 = (ushort *)(&UNK_002d77f2 + (uint)uVar1 * 0x20);
    do {
      uVar1 = *puVar5;
      uVar2 = (ushort)CONCAT31((int3)(unaff_D4 >> 8),*(u8 *)puVar5);
      cor_para_rgb(o,p,in,uVar1,uVar2);
      unaff_D2w = unaff_D2w - extraout_D0w;
      if ((short)unaff_D2w < 0) {
        unaff_D2w = 0;
      }
      else if (0x1f < unaff_D2w) {
        unaff_D2w = 0x1f;
      }
      uVar1 = uVar1 - extraout_D0w;
      if ((short)uVar1 < 0) {
        uVar1 = 0;
      }
      else if (0x1f < uVar1) {
        uVar1 = 0x1f;
      }
      uVar2 = uVar2 - extraout_D0w;
      unaff_D4 = (uint)uVar2;
      if ((short)uVar2 < 0) {
        unaff_D4 = 0;
      }
      else if (0x1f < uVar2) {
        unaff_D4 = 0x1f;
      }
      motor_0050f6(o,p,in,unaff_D2w,uVar1,(ushort)unaff_D4);
      puVar4 = extraout_A1 + 1;
      *extraout_A1 = extraout_D1w;
      sVar3 = sVar3 + -1;
      in_A0 = extraout_A0;
      puVar5 = puVar5 + 1;
    } while (sVar3 != -1);
  }
  *puVar4 = 0xffff;
  puRam0010d926 = puVar4;
  return;
}

/* $005068 */
void cor_para_rgb(Obj *o,Param *p,Entrada *in,ushort d3,ushort d4)

{
  return;
}

/* $0050F6 */
void motor_0050f6(Obj *o,Param *p,Entrada *in,ushort d2,ushort d3,ushort d4)

{
  return;
}

/* $005494 */
void motor_005494(Obj *o,Param *p,Entrada *in,void *a0,void *a1)

{
  ushort uVar1;
  short extraout_D1w;
  ushort d2;
  ushort d3;
  ushort d4;
  short sVar2;
  byte *pbVar3;
  byte *extraout_A0;
  u8 *puVar4;
  u8 *extraout_A1;
  short *psVar5;
  short *psVar6;
  
  uRam0010d92c = 0;
  uRam0010d92a = 0;
  psVar5 = psRam0010d926;
  do {
    if (*(short *)a0 < 0) {
      *psVar5 = -1;
      psRam0010d926 = psVar5;
      return;
    }
    *psVar5 = *(short *)a0;
    pbVar3 = (byte *)((int)a0 + 3);
    puVar4 = (u8 *)((int)a1 + 3);
    sVar2 = 0xe;
    psVar6 = psVar5 + 1;
    do {
      d3 = (ushort)pbVar3[1];
      d4 = (ushort)pbVar3[2];
      uRam0010e4ac = CONCAT11(uRam0010e4ac._0_1_,*puVar4);
      uRam0010e4aa = CONCAT11(uRam0010e4aa._0_1_,puVar4[1]);
      uRam0010e4a8 = CONCAT11(uRam0010e4a8._0_1_,puVar4[2]);
      d2 = (ushort)*pbVar3;
      if (d2 != uRam0010e4ac) {
        if (uRam0010e4ac < d2) {
          uVar1 = d2 - sRam0010d934;
          d2 = uRam0010e4ac;
          if ((short)uRam0010e4ac <= (short)uVar1) goto LAB_000054e8;
        }
        else {
          uVar1 = sRam0010d934 + d2;
          d2 = uRam0010e4ac;
          if ((short)uVar1 <= (short)uRam0010e4ac) {
LAB_000054e8:
            uRam0010d92c = 1;
            d2 = uVar1;
          }
        }
      }
      if (d3 != uRam0010e4aa) {
        if (uRam0010e4aa < d3) {
          uVar1 = d3 - sRam0010d932;
          d3 = uRam0010e4aa;
          if ((short)uRam0010e4aa <= (short)uVar1) goto LAB_00005516;
        }
        else {
          uVar1 = sRam0010d932 + d3;
          d3 = uRam0010e4aa;
          if ((short)uVar1 <= (short)uRam0010e4aa) {
LAB_00005516:
            uRam0010d92c = 1;
            d3 = uVar1;
          }
        }
      }
      if (d4 != uRam0010e4a8) {
        if (uRam0010e4a8 < d4) {
          uVar1 = d4 - sRam0010d930;
          d4 = uRam0010e4a8;
          if ((short)uRam0010e4a8 <= (short)uVar1) goto LAB_00005544;
        }
        else {
          uVar1 = sRam0010d930 + d4;
          d4 = uRam0010e4a8;
          if ((short)uVar1 <= (short)uRam0010e4a8) {
LAB_00005544:
            uRam0010d92c = 1;
            d4 = uVar1;
          }
        }
      }
      motor_0050f6(o,p,in,d2,d3,d4);
      psVar5 = psVar6 + 1;
      *psVar6 = extraout_D1w;
      sVar2 = sVar2 + -1;
      pbVar3 = extraout_A0;
      a0 = extraout_A0;
      puVar4 = extraout_A1;
      a1 = extraout_A1;
      psVar6 = psVar5;
    } while (sVar2 != -1);
  } while( true );
}

/* $005714 */
/* WARNING: Type propagation algorithm not settling */


void paletas_transicao_prepara(Obj *o,Param *p,Entrada *in)

{
  ushort d3;
  ushort d3_00;
  u8 uVar1;
  int *piVar2;
  u8 unaff_D2b;
  u8 uVar3;
  ushort unaff_D4w;
  short sVar4;
  ushort *puVar5;
  ushort *extraout_A0;
  ushort *puVar6;
  ushort *extraout_A1;
  ushort *puVar7;
  Param *p_00;
  Entrada *pEVar8;
  
  puVar5 = *(ushort **)((int)&o->ant + 2);
  puVar6 = *(ushort **)&o->field_0xe;
  puVar7 = (ushort *)((int)&o->altura + 2);
  p_00 = (Param *)&o->field_0x112;
  while (-1 < (short)*puVar5) {
    pERam0010e4a0 = (Entrada *)(&UNK_002d77f2 + (uint)*puVar5 * 0x20);
    *puVar7 = puVar5[1];
    pERam0010e4a4 = (Entrada *)(&UNK_002d77f2 + (uint)*puVar6 * 0x20);
    *(u16 *)&p_00->andar_vel = *(u16 *)(&UNK_002d77f0 + (uint)*puVar6 * 0x20);
    puVar7 = (ushort *)((int)puVar7 + 3);
    p_00 = (Param *)((int)&p_00->andar_vel + 3);
    sVar4 = 0xe;
    do {
      uVar1 = pERam0010e4a0->dir;
      uVar3 = (u8)(unaff_D4w >> 8);
      pEVar8 = (Entrada *)&pERam0010e4a0->field_0x2;
      d3._0_1_ = pERam0010e4a0->dir;
      d3._1_1_ = pERam0010e4a0->botao;
      pERam0010e4a0 = pEVar8;
      cor_para_rgb(o,p_00,pEVar8,d3,CONCAT11(uVar3,uVar1));
      *(u8 *)puVar7 = unaff_D2b;
      puVar5 = puVar7 + 1;
      *(u8 *)((int)puVar7 + 1) = (u8)d3;
      puVar7 = (ushort *)((int)puVar7 + 3);
      *(u8 *)puVar5 = uVar1;
      uVar1 = pERam0010e4a4->dir;
      unaff_D4w = CONCAT11(uVar3,uVar1);
      pEVar8 = (Entrada *)&pERam0010e4a4->field_0x2;
      d3_00._0_1_ = pERam0010e4a4->dir;
      d3_00._1_1_ = pERam0010e4a4->botao;
      pERam0010e4a4 = pEVar8;
      cor_para_rgb(o,p_00,pEVar8,d3_00,unaff_D4w);
      *(u8 *)&p_00->andar_vel = unaff_D2b;
      piVar2 = &p_00->andar_vel;
      *(u8 *)((int)&p_00->andar_vel + 1) = (u8)d3_00;
      p_00 = (Param *)((int)&p_00->andar_vel + 3);
      *(u8 *)((int)piVar2 + 2) = uVar1;
      sVar4 = sVar4 + -1;
      puVar5 = extraout_A0;
      puVar6 = extraout_A1;
    } while (sVar4 != -1);
  }
  *puVar7 = 0xffff;
  *(u16 *)&p_00->andar_vel = 0xffff;
  return;
}

/* $005934 */
void paletas_transicao_soma(Obj *o,Param *p,Entrada *in,void *a0,void *a1)

{
  uRam0010d930 = *(u16 *)&o->field_0x12;
  uRam0010d932 = *(u16 *)&o->field_0x14;
  uRam0010d934 = *(u16 *)&o->field_0x16;
  motor_005494(o,p,in,a0,a1);
  *(short *)&o->field_0x12 = (short)o->x + *(short *)&o->field_0x12;
  *(short *)&o->field_0x14 = *(short *)&o->field_0x1c + *(short *)&o->field_0x14;
  *(short *)&o->field_0x16 = *(short *)&o->field_0x1e + *(short *)&o->field_0x16;
  return;
}

/* $005964 */
void paletas_transicao(Obj *o,Param *p,Entrada *in)

{
  paletas_transicao_prepara(o,p,in);
  *(u8 **)((int)&o->ant + 2) = (u8 *)((int)&o->altura + 2);
  *(u8 **)&o->field_0xe = &o->field_0x112;
  *(u16 *)&o->field_0x12 = 0;
  *(u16 *)&o->field_0x14 = 0;
  *(u16 *)&o->field_0x16 = 0;
  *(u8 *)&o->x = *(u8 *)&o->altura;
  o->rotina = paletas_transicao_passo;
  paletas_transicao_passo(o,p,in);
  return;
}

/* $00599C */
void paletas_transicao_passo(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  char cVar2;
  
  cVar2 = *(char *)&o->x;
  *(char *)&o->x = cVar2 + -1;
  if (cVar2 == '\0') {
    *(u8 *)&o->x = *(u8 *)&o->altura;
    paletas_transicao_soma(o,p,in,*(void **)((int)&o->ant + 2),*(void **)&o->field_0xe);
    if ((iRam0010d92a == 0) ||
       (pcVar1 = (char *)((int)&o->altura + 1), cVar2 = *pcVar1 + -1, *pcVar1 = cVar2, cVar2 < '\0')
       ) {
      bRam0010a78a = bRam0010a78a | 4;
      *(u8 *)&o->altura = 0xff;
      o->rotina = paletas_transicao_fim;
      return;
    }
  }
  return;
}

/* $0059D4 */
void paletas_transicao_fim(Obj *o,Param *p,Entrada *in)

{
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $005A74 */
void brilho_desce(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  char cVar2;
  
  uRam0010d92e = o->acao_c;
  paletas_soma_brilho(o,p,in);
  pcVar1 = (char *)((int)&o->acao_d + 1);
  cVar2 = *pcVar1;
  *pcVar1 = cVar2 + -1;
  if (cVar2 == '\0') {
    *(u8 *)((int)&o->acao_d + 1) = *(u8 *)&o->acao_d;
    o->acao_c = o->acao_c - o->acao_a;
    if ((short)o->acao_c < (short)o->acao_b) {
      bRam0010a78a = bRam0010a78a | 4;
      *(u8 *)&o->acao_d = 0xff;
      o->rotina = brilho_desce_fim;
      return;
    }
  }
  return;
}

/* $005AD6 */
void brilho_desce_fim(Obj *o,Param *p,Entrada *in)

{
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $005ADC */
void brilho_sobe(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  char cVar2;
  
  uRam0010d92e = o->acao_c;
  paletas_soma_brilho(o,p,in);
  pcVar1 = (char *)((int)&o->acao_d + 1);
  cVar2 = *pcVar1;
  *pcVar1 = cVar2 + -1;
  if (cVar2 == '\0') {
    *(u8 *)((int)&o->acao_d + 1) = *(u8 *)&o->acao_d;
    o->acao_c = o->acao_a + o->acao_c;
    if ((short)o->acao_b < (short)o->acao_c) {
      bRam0010a78a = bRam0010a78a | 4;
      *(u8 *)&o->acao_d = 0xff;
      o->rotina = brilho_sobe_fim;
      return;
    }
  }
  return;
}

/* $005B3E */
void brilho_sobe_fim(Obj *o,Param *p,Entrada *in)

{
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $005BA6 */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void anim_step(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte *extraout_A0;
  
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  if (o->char_id == *(ushort *)&o->field_0x76) {
    if (o->acao == o->acao_ant) {
      while( true ) {
        if ((char)o->quadro_flags < '\0') {
                    /* WARNING: Read-only address (ram,0x00200000) is written */
          return;
        }
        if (o->dur_resta != 0) break;
        o->anim_off = o->anim_off + 6;
        motor_005da2(o,p,in);
        bVar1 = *extraout_A0;
        if (-1 < (char)bVar1) {
          o->dur_resta = bVar1;
          o->quadro_efeito = extraout_A0[1];
          o->quadro_flags = extraout_A0[4];
          o->quadro_evento = extraout_A0[5];
          o->elemento = o->elemento + 1;
          do {
          } while (_DAT_00200000 != 1);
          *(int *)&o->field_0x28 =
               (int)(short)(*(short *)(extraout_A0 + 2) * 6) +
               *(int *)(&UNK_00200002 + (short)(o->char_id * 4));
          do {
            _DAT_002ffffe = 2;
          } while (_DAT_00200000 != 2);
          return;
        }
        (**(code **)((short)(((byte)-bVar1 - 1) * 4) + 0x5c28))();
      }
      if (o->retardo == 0) {
        o->dur_resta = o->dur_resta - 1;
        return;
      }
      o->retardo = o->retardo - 1;
      return;
    }
    o->acao_ant = o->acao;
  }
  *(ushort *)&o->field_0x76 = o->char_id;
  o->anim_off = 0;
  o->dur_resta = 0;
  o->quadro_flags = 0;
  o->quadro_evento = 0;
  o->elemento = 0;
  motor_005c0e(o,p,in);
  return;
}

/* $005C0E */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void motor_005c0e(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte *extraout_A0;
  
  while( true ) {
    motor_005da2(o,p,in);
    bVar1 = *extraout_A0;
    if (-1 < (char)bVar1) {
      o->dur_resta = bVar1;
      o->quadro_efeito = extraout_A0[1];
      o->quadro_flags = extraout_A0[4];
      o->quadro_evento = extraout_A0[5];
      o->elemento = o->elemento + 1;
      do {
      } while (_DAT_00200000 != 1);
      *(int *)&o->field_0x28 =
           (int)(short)(*(short *)(extraout_A0 + 2) * 6) +
           *(int *)(&UNK_00200002 + (short)(o->char_id * 4));
      do {
        _DAT_002ffffe = 2;
      } while (_DAT_00200000 != 2);
      return;
    }
    (**(code **)((short)(((byte)-bVar1 - 1) * 4) + 0x5c28))();
    if ((char)o->quadro_flags < '\0') break;
    if (o->dur_resta != 0) {
      if (o->retardo == 0) {
        o->dur_resta = o->dur_resta - 1;
        return;
      }
      o->retardo = o->retardo - 1;
      return;
    }
    o->anim_off = o->anim_off + 6;
  }
                    /* WARNING: Read-only address (ram,0x00200000) is written */
  return;
}

/* $005DA2 */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void motor_005da2(Obj *o,Param *p,Entrada *in)

{
  do {
  } while (_DAT_00200000 != 1);
  *(u32 *)&o->field_0x3c = *(u32 *)(&UNK_00240000 + (short)(o->char_id * 4));
  do {
    _DAT_002ffffe = 2;
  } while (_DAT_00200000 != 2);
  return;
}

/* $007026 */
void limpa_fix(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  short sVar2;
  short sVar3;
  short sVar4;
  
  sVar3 = 0x7002;
  sVar1 = 0x27;
  do {
    sVar2 = 0x1b;
    sVar4 = sVar3;
    do {
      Ram003c0000 = sVar4;
      Ram003c0002 = 0xf20;
      sVar4 = sVar4 + 1;
      sVar2 = sVar2 + -1;
    } while (sVar2 != -1);
    sVar3 = sVar3 + 0x20;
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  sVar3 = 0x7002;
  sVar1 = 0x1b;
  do {
    Ram003c0000 = sVar3;
    Ram003c0002 = 0x3de;
    sVar3 = sVar3 + 1;
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  sVar3 = 0x74e2;
  sVar1 = 0x1b;
  do {
    Ram003c0000 = sVar3;
    Ram003c0002 = 0x3de;
    sVar3 = sVar3 + 1;
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  sVar3 = 0x7000;
  sVar1 = 1;
  do {
    sVar2 = 0x27;
    sVar4 = sVar3;
    do {
      Ram003c0000 = sVar4;
      Ram003c0002 = 0x3de;
      sVar4 = sVar4 + 0x20;
      sVar2 = sVar2 + -1;
    } while (sVar2 != -1);
    sVar3 = sVar3 + 1;
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  sVar3 = 0x701e;
  sVar1 = 1;
  do {
    sVar2 = 0x27;
    sVar4 = sVar3;
    do {
      Ram003c0000 = sVar4;
      Ram003c0002 = 0x3de;
      sVar4 = sVar4 + 0x20;
      sVar2 = sVar2 + -1;
    } while (sVar2 != -1);
    sVar3 = sVar3 + 1;
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  uRam0010e4fc = 0xff;
  return;
}

/* $0070C0 */
void fix_escreve_texto(Obj *o,Param *p,Entrada *in,void *a0,uint d0,uint d1)

{
  int iVar1;
  
  while( true ) {
    iVar1 = CONCAT31((int3)(d0 >> 8),*(char *)a0);
    if (*(char *)a0 == -1) break;
    Ram003c0000 = iVar1;
    d0 = d1 + iVar1;
    a0 = (char *)((int)a0 + 1);
  }
  return;
}

/* $00716A */
void motor_00716a(Obj *o,Param *p,Entrada *in,ushort d1,uint d2)

{
  undefined3 uVar1;
  u32 in_D0;
  
  uVar1 = (undefined3)((uint)in_D0 >> 8);
  Ram003c0000 = CONCAT31(uVar1,*(u8 *)((short)((d1 & 0xf0) >> 4) + 0x718e));
  Ram003c0000 = d2 + CONCAT31(uVar1,*(u8 *)((short)(d1 & 0xf) + 0x718e));
  return;
}

/* $0071E8 */
int fix_posicao_para_vram(Obj *o,Param *p,Entrada *in,ushort d0,ushort d1)

{
  ushort in_D0u;
  
  return CONCAT22(in_D0u,d1 + d0 * 0x20 + 0x7002) << 0x10 | (uint)in_D0u;
}

/* $0072D8 */
void texto_8x8(Obj *o,Param *p,Entrada *in,void *a0)

{
  byte bVar1;
  short sVar2;
  byte *pbVar3;
  byte *a0_00;
  
  sRam0010e4f8 = *(short *)a0;
  if ((char)bRam0010e4fc < '\0') {
    pbVar3 = (byte *)((int)a0 + 3);
    uRam0010e4fa = (ushort)*(byte *)((int)a0 + 2) << 8;
  }
  else {
    pbVar3 = (byte *)((int)a0 + 3);
    uRam0010e4fa = (ushort)bRam0010e4fc << 0xc | (*(byte *)((int)a0 + 2) & 0xf) << 8;
  }
  do {
    sVar2 = sRam0010e4f8;
    while( true ) {
      a0_00 = pbVar3 + 1;
      bVar1 = *pbVar3;
      if ((bVar1 == 0xd) && (*a0_00 == 10)) break;
      if (bVar1 == 0xfe) {
        texto_8x8(o,p,in,a0_00);
        return;
      }
      if (bVar1 == 0xff) {
        sRam0010e4f8 = sRam0010e4f8 + 1;
        return;
      }
      Ram003c0000 = CONCAT22(sVar2,uRam0010e4fa | bVar1);
      sVar2 = sVar2 + 0x20;
      pbVar3 = a0_00;
    }
    pbVar3 = pbVar3 + 2;
    sRam0010e4f8 = sRam0010e4f8 + 1;
  } while( true );
}

/* $0072E4 */
void fix_texto_com_posicao(Obj *o,Param *p,Entrada *in,void *a0,uint d2)

{
  byte bVar1;
  byte *pbVar2;
  byte *a0_00;
  
  if ((char)bRam0010e4fc < '\0') {
    pbVar2 = (byte *)((int)a0 + 3);
    uRam0010e4fa = (ushort)*(byte *)((int)a0 + 2) << 8;
  }
  else {
    pbVar2 = (byte *)((int)a0 + 3);
    uRam0010e4fa = (ushort)bRam0010e4fc << 0xc | (*(byte *)((int)a0 + 2) & 0xf) << 8;
  }
  do {
    sRam0010e4f8 = (short)d2;
    while( true ) {
      a0_00 = pbVar2 + 1;
      bVar1 = *pbVar2;
      if ((bVar1 == 0xd) && (*a0_00 == 10)) break;
      if (bVar1 == 0xfe) {
        texto_8x8(o,p,in,a0_00);
        return;
      }
      if (bVar1 == 0xff) {
        sRam0010e4f8 = sRam0010e4f8 + 1;
        return;
      }
      Ram003c0000 = CONCAT22((short)d2,uRam0010e4fa | bVar1);
      d2 = (uint)(ushort)((short)d2 + 0x20);
      pbVar2 = a0_00;
    }
    pbVar2 = pbVar2 + 2;
    d2 = (uint)(ushort)(sRam0010e4f8 + 1);
  } while( true );
}

/* $007438 */
void texto_8x16(Obj *o,Param *p,Entrada *in,void *a0)

{
  byte bVar1;
  uint uVar2;
  short sVar3;
  short sVar5;
  int iVar4;
  byte *pbVar6;
  ushort uStack_2;
  
code_r0x00007438:
  sVar5 = *(short *)a0;
  if ((char)bRam0010e4fc < '\0') {
    pbVar6 = (byte *)((int)a0 + 3);
    uStack_2 = (ushort)(*(byte *)((int)a0 + 2) & 0xf0) << 8;
  }
  else {
    uStack_2 = (ushort)bRam0010e4fc << 0xc;
    pbVar6 = (byte *)((int)a0 + 3);
  }
  do {
    uRam0010e4fa = uStack_2;
    sVar3 = sVar5;
    while( true ) {
      a0 = pbVar6 + 1;
      bVar1 = *pbVar6;
      if ((bVar1 == 0xd) && (*(byte *)a0 == 10)) break;
      if (bVar1 == 0xfe) goto code_r0x00007438;
      if (bVar1 == 0xff) {
        sRam0010e4f8 = sVar5 + 2;
        return;
      }
      uVar2 = CONCAT22(sVar3,uStack_2 | bVar1) | 0x400;
      Ram003c0000 = uVar2;
      iVar4 = uVar2 + 0x10000;
      iVar4 = CONCAT22((short)((uint)iVar4 >> 0x10),(short)iVar4 + 0x100);
      Ram003c0000 = iVar4;
      iVar4 = iVar4 + 0x1f0000;
      iVar4 = CONCAT22((short)((uint)iVar4 >> 0x10),(short)iVar4 + 0x100);
      Ram003c0000 = iVar4;
      iVar4 = iVar4 + 0x10000;
      sVar3 = (short)((uint)iVar4 >> 0x10);
      Ram003c0000 = CONCAT22(sVar3,(short)iVar4 + 0x100);
      sVar3 = sVar3 + 0x1f;
      pbVar6 = a0;
    }
    pbVar6 = pbVar6 + 2;
    sVar5 = sVar5 + 2;
  } while( true );
}

/* $0075B8 */
void texto_8x16_so_cor(Obj *o,Param *p,Entrada *in,void *a0)

{
  byte bVar1;
  int iVar2;
  short sVar3;
  short sVar4;
  byte *pbVar5;
  ushort uStack_2;
  
code_r0x000075b8:
  sVar4 = *(short *)a0;
  if ((char)bRam0010e4fc < '\0') {
    pbVar5 = (byte *)((int)a0 + 3);
    uStack_2 = (ushort)*(byte *)((int)a0 + 2) << 8;
  }
  else {
    pbVar5 = (byte *)((int)a0 + 3);
    uStack_2 = (ushort)(*(byte *)((int)a0 + 2) & 0xf) << 8;
    uStack_2 = (ushort)bRam0010e4fc << 0xc | uStack_2;
  }
  do {
    uRam0010e4fa = uStack_2;
    sVar3 = sVar4;
    while( true ) {
      a0 = pbVar5 + 1;
      bVar1 = *pbVar5;
      if ((bVar1 == 0xd) && (*(byte *)a0 == 10)) break;
      if (bVar1 == 0xfe) goto code_r0x000075b8;
      if (bVar1 == 0xff) {
        sRam0010e4f8 = sVar4 + 2;
        return;
      }
      iVar2 = CONCAT22(sVar3,uStack_2 | bVar1);
      Ram003c0000 = iVar2;
      iVar2 = iVar2 + 0x10000;
      sVar3 = (short)((uint)iVar2 >> 0x10);
      Ram003c0000 = CONCAT22(sVar3,(short)iVar2 + 0x100);
      sVar3 = sVar3 + 0x1f;
      pbVar5 = a0;
    }
    pbVar5 = pbVar5 + 2;
    sVar4 = sVar4 + 2;
  } while( true );
}

/* $007A6E */
void play_music(Obj *o,Param *p,Entrada *in,ushort d0)

{
  if (d0 != uRam0010d93a) {
    uRam0010d93a = d0;
    play_sound(o,p,in,d0);
  }
  return;
}

/* $007A98 */
void play_sound(Obj *o,Param *p,Entrada *in,ushort d0)

{
  uRam0010d93c = *(u16 *)((short)(d0 * 2) + 0xa9bce);
  *(u16 *)((short)(ushort)bRam0010d938 + 0x10d940) = uRam0010d93c;
  bRam0010d938 = bRam0010d938 + 2;
  return;
}

/* $007AF8 */
void plano_cria(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  short in_D0w;
  short sVar2;
  u32 in_A0;
  u32 *puVar3;
  u32 *puVar4;
  u32 *puVar5;
  
  puVar3 = (u32 *)((short)(in_D0w << 8) + 0x10b0b4);
  sVar2 = 0xf;
  puVar4 = puVar3;
  do {
    *puVar4 = 0;
    puVar4[1] = 0;
    puVar5 = puVar4 + 3;
    puVar4[2] = 0;
    puVar4 = puVar4 + 4;
    *puVar5 = 0;
    sVar2 = sVar2 + -1;
  } while (sVar2 != -1);
  *puVar3 = in_A0;
  pbVar1 = (byte *)((short)(in_D0w << 8) + 0x10b144);
  *pbVar1 = *pbVar1 | 0x80;
  return;
}

/* $007B20 */
void plano_aloca(Obj *o,Param *p,Entrada *in,void *a0,ushort d0,ushort d1)

{
  u16 uVar1;
  ushort uVar2;
  short sVar3;
  
  o->char_id = d0;
  o->acao_ant = d1;
  uVar2 = d0 >> 6;
  *(ushort *)&o->field_0x76 = uVar2 + 0x8000;
  o->anim_off = uVar2 + 0x8200;
  o->acao = uVar2 + 0x8400;
  uVar1 = *(u16 *)a0;
  o->dur_resta = (char)((ushort)uVar1 >> 8);
  o->retardo = (char)uVar1;
  uVar1 = *(u16 *)((int)a0 + 2);
  o->quadro_flags = (char)((ushort)uVar1 >> 8);
  o->quadro_evento = (char)uVar1;
  sVar3 = *(short *)((int)a0 + 4) * 0x10;
  *(short *)&o->x = sVar3;
  *(short *)&o->field_0x8a = sVar3 + -0x10;
  *(short *)&o->field_0x88 = sVar3 + 0x150;
  sVar3 = *(short *)((int)a0 + 6) * 0x10;
  *(short *)&o->field_0x1c = sVar3;
  *(short *)&o->field_0x8c = sVar3 + -0x10;
  o->altura = 0;
  *(short *)&o->field_0x8e = sVar3 + 0x110;
  *(int *)&o->elemento = (int)a0 + 8;
  *(u16 *)&o->field_0x60 = 0x20;
  *(u16 *)&o->field_0x2e = 0xffff;
  o->est0 = 0;
  o->est1 = 0;
  o->est2 = 0;
  o->est3 = 0;
  o->est4 = 0;
  o->est5 = 0;
  *(u16 *)&o->field_0xe6 = 0;
  *(u32 *)&o->barra = 0;
  *(u32 *)&o->field_0xec = 0;
  *(u32 *)&o->field_0xf0 = 0;
  o->est_f4 = 0;
  o->est_f5 = 0;
  o->esquema = 0;
  *(u32 *)&o->field_0xf8 = 0;
  *(u32 *)&o->field_0xfc = 0;
  uRam0010ed48 = 0;
  return;
}

/* $007C58 */
void desliga_planos(Obj *o,Param *p,Entrada *in)

{
  bRam0010b144 = bRam0010b144 & 0x7f;
  bRam0010b244 = bRam0010b244 & 0x7f;
  bRam0010b344 = bRam0010b344 & 0x7f;
  bRam0010b444 = bRam0010b444 & 0x7f;
  bRam0010b544 = bRam0010b544 & 0x7f;
  bRam0010b644 = bRam0010b644 & 0x7f;
  bRam0010b744 = bRam0010b744 & 0x7f;
  bRam0010b844 = bRam0010b844 & 0x7f;
  return;
}

/* $007E34 */
void motor_007e34(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  byte bVar2;
  short extraout_D0u;
  ushort uVar3;
  ushort uVar4;
  short sVar5;
  uint uVar6;
  ushort uVar7;
  ushort uVar8;
  short sVar9;
  ushort *puVar10;
  ushort *puVar11;
  u16 *extraout_A1;
  u16 *puVar12;
  short *psVar13;
  int iVar14;
  ushort *puStack_4;
  
  cRam0010b8b6 = cRam0010b8b6 + '\x01';
  puVar12 = (u16 *)0x10e50a;
  sVar5 = *(short *)&o->x;
  uVar3 = -sVar5;
  sRam0010e50a = sVar5 * -0x80;
  uRam0010e54c = uVar3;
  if (o->field_0x2e == -1) {
    sVar9 = o->tremor << 7;
    uVar3 = sVar5 * -0x80;
    *puRam0010b8b8 = o->acao;
    uVar4 = o->acao_ant;
    puStack_4 = puRam0010b8b8 + 2;
    puRam0010b8b8[1] = uVar4;
    sVar5 = uVar4 - 1;
    puVar10 = puStack_4;
    do {
      puVar11 = puVar10 + 1;
      *puVar10 = uVar3;
      uVar3 = uVar3 + 0x800;
      puVar12[1] = uVar3;
      puVar12[0x22] = puVar12[0x21];
      puVar12[0x22] = puVar12[0x22] + 0x10;
      puVar12 = puVar12 + 1;
      sVar5 = sVar5 + -1;
      puVar10 = puVar11;
    } while (sVar5 != -1);
  }
  else {
    if ((o->caixa0[0] & 8) == 0) {
      add_signed(o,p,in,(uint)uVar3 << 0x10,*(ushort *)&o->field_0x2e & 0xff00);
      bVar2 = -o->field_0x2e - 1;
      uVar3 = (ushort)(bVar2 >> 3) + (ushort)(bVar2 >> 1) + extraout_D0u;
      puVar12 = extraout_A1;
    }
    sVar9 = o->tremor << 7;
    uVar3 = uVar3 << 7;
    *puRam0010b8b8 = o->acao;
    uVar4 = o->acao_ant;
    puStack_4 = puRam0010b8b8 + 2;
    puRam0010b8b8[1] = uVar4;
    iVar14 = 0x8070;
    sVar5 = uVar4 - 1;
    uVar7 = 0;
    uVar6 = 0;
    puVar10 = puStack_4;
    if ((o->caixa0[0] & 8) != 0) {
      iVar14 = 0x8090;
    }
    do {
      puVar11 = puVar10 + 1;
      *puVar10 = uVar3;
      iVar1 = (int)(short)uVar7;
      uVar7 = uVar7 + 1 & 0xf;
      uVar8 = (short)CONCAT31((int3)(uVar6 >> 8),o->caixa0[iVar1 + -0x50]) * 2;
      uVar6 = (uint)uVar8;
      uVar3 = *(short *)(iVar14 + (short)uVar8) + uVar3;
      puVar12[1] = *puVar12;
      puVar12[1] = puVar12[1] + 0x800;
      puVar12[0x22] = puVar12[0x21];
      puVar12[0x22] = puVar12[0x22] + 0x10;
      puVar12 = puVar12 + 1;
      sVar5 = sVar5 + -1;
      puVar10 = puVar11;
    } while (sVar5 != -1);
    if (((o->caixa0[0] & 0x20) == 0) && (uVar8 = (*(ushort *)&o->x & 0x1f0) >> 4, uVar8 != 0)) {
      sVar5 = uVar8 - 1;
      puVar10 = puStack_4;
      do {
        *puVar10 = uVar3;
        iVar1 = (int)(short)uVar7;
        uVar7 = uVar7 + 1 & 0xf;
        uVar8 = (short)CONCAT31((int3)(uVar6 >> 8),o->caixa0[iVar1 + -0x50]) * 2;
        uVar6 = (uint)uVar8;
        uVar3 = *(short *)(iVar14 + (short)uVar8) + uVar3;
        sVar5 = sVar5 + -1;
        puVar10 = puVar10 + 1;
      } while (sVar5 != -1);
    }
  }
  sVar5 = uVar4 - 1;
  do {
    *puStack_4 = sVar9 + *puStack_4;
    sVar5 = sVar5 + -1;
    puStack_4 = puStack_4 + 1;
  } while (sVar5 != -1);
  *puVar11 = o->anim_off;
  puVar10 = puVar11 + 2;
  puVar11[1] = uVar4;
  uVar3 = *(short *)&o->field_0x1c - *(short *)&o->altura;
  if (o->field_0x2f != 0xff) {
    bVar2 = -o->field_0x2f - 1;
    uVar3 = (ushort)(bVar2 >> 4) +
            (ushort)(bVar2 >> 1) +
            (ushort)bVar2 + (short)((uint)uVar3 * (uint)(byte)o->field_0x2f * 0x100 >> 0x10);
  }
  uVar3 = (sRam0010ed48 + *(short *)&o->field_0x6c + uVar3 + -0x10) * 0x80;
  if ((o->caixa0[0] & 0x20) != 0) {
    uVar7 = 0;
    if ((-1 < cRam0010a788) && ((o->caixa0[0] & 1) == 0)) {
      uVar7 = uVar3 | *(ushort *)&o->field_0x60;
    }
    if ((ushort)(o->tremor + uRam0010e54c + 0xf) < 0x14d) {
      *puVar10 = uVar7;
    }
    else {
      *puVar10 = uVar3;
    }
    sVar5 = uVar4 - 2;
    uVar4 = o->caixa0[0] & 0x40;
    puVar10 = puVar11 + 3;
    psVar13 = (short *)0x10e54e;
    do {
      while (puVar11 = puVar10, (ushort)((*psVar13 - o->tremor) + 0xfU) < 0x14d) {
        *puVar11 = uVar4 | uVar7;
        sVar5 = sVar5 + -1;
        puVar10 = puVar11 + 1;
        psVar13 = psVar13 + 1;
        if (sVar5 == -1) goto LAB_0000806a;
      }
      *puVar11 = uVar4 | uVar3;
      sVar5 = sVar5 + -1;
      puVar10 = puVar11 + 1;
      psVar13 = psVar13 + 1;
    } while (sVar5 != -1);
LAB_0000806a:
    puRam0010b8b8 = puVar11 + 1;
    return;
  }
  uVar7 = 0;
  if ((-1 < cRam0010a788) && ((o->caixa0[0] & 1) == 0)) {
    uVar7 = uVar3 | *(ushort *)&o->field_0x60;
  }
  if ((ushort)(sRam0010e50a + 0x780U) < 0xa601) {
    *puVar10 = uVar7;
  }
  else {
    *puVar10 = uVar3;
  }
  sVar5 = uVar4 - 2;
  uVar4 = o->caixa0[0] & 0x40;
  puVar10 = puVar11 + 3;
  psVar13 = (short *)0x10e50c;
  do {
    while (puVar11 = puVar10, (ushort)(*psVar13 + 0x780U) < 0xa601) {
      *puVar11 = uVar4 | uVar7;
      sVar5 = sVar5 + -1;
      puVar10 = puVar11 + 1;
      psVar13 = psVar13 + 1;
      if (sVar5 == -1) goto LAB_00008004;
    }
    *puVar11 = uVar4 | uVar3;
    sVar5 = sVar5 + -1;
    puVar10 = puVar11 + 1;
    psVar13 = psVar13 + 1;
  } while (sVar5 != -1);
LAB_00008004:
  puRam0010b8b8 = puVar11 + 1;
  return;
}

/* $008314 */
void motor_008314(Obj *o,Param *p,Entrada *in,void *a0)

{
  byte bVar1;
  byte bVar2;
  byte bVar3;
  short sVar4;
  ushort uVar5;
  ushort *puVar6;
  char *pcVar7;
  ushort uStack_2;
  
  if (*(short *)&o->field_0x2e == *(short *)(o->caixa3 + 1)) {
    return;
  }
  *(short *)(o->caixa3 + 1) = *(short *)&o->field_0x2e;
  cRam0010b8b7 = cRam0010b8b7 + '\x01';
  *puRam0010b8bc = *(u16 *)&o->field_0x76;
  uVar5 = o->acao_ant;
  puVar6 = puRam0010b8bc + 2;
  puRam0010b8bc[1] = uVar5;
  sVar4 = uVar5 - 1;
  if (*(short *)&o->field_0x2e != -1) {
    bVar1 = o->field_0x2f;
    bVar2 = o->field_0x2e;
    uVar5 = 0;
    pcVar7 = (char *)((short)((0xf - (bVar2 & 0xf)) * 0x20) + 0x6be2);
    do {
      bVar3 = (bVar2 >> 4) - *pcVar7;
      if ((short)((ushort)bVar3 << 8) < 0) {
        uStack_2 = 0;
        o->caixa0[(short)uVar5 + -0x50] = 0;
      }
      else {
        uStack_2 = (ushort)bVar3 << 8;
        o->caixa0[(short)uVar5 + -0x50] = bVar3;
      }
      uVar5 = uVar5 + 1 & 0xf;
      puRam0010b8bc = puVar6 + 1;
      *puVar6 = bVar1 | uStack_2;
      sVar4 = sVar4 + -1;
      puVar6 = puRam0010b8bc;
      pcVar7 = pcVar7 + 1;
    } while (sVar4 != -1);
    return;
  }
  do {
    puRam0010b8bc = puVar6 + 1;
    *puVar6 = 0xfff;
    sVar4 = sVar4 + -1;
    puVar6 = puRam0010b8bc;
  } while (sVar4 != -1);
  *(u32 *)&o->field_0x40 = 0xf0f0f0f;
  *(u32 *)&o->field_0x44 = 0xf0f0f0f;
  *(u32 *)&o->field_0x48 = 0xf0f0f0f;
  *(u32 *)&o->field_0x4c = 0xf0f0f0f;
  return;
}

/* $011988 */
void camada_inicio(Obj *o,Param *p,Entrada *in)

{
  u16 extraout_D0u;
  
  plano_aloca(o,p,in,(void *)0xb3cde,*(ushort *)&o->field_0xca,o->acao_c + 1);
  *(ushort *)&o->field_0x60 = o->acao_d;
  *(short *)&o->field_0x60 = *(short *)&o->field_0x60 + 1;
  *(ushort *)&o->x = o->acao_a;
  *(ushort *)&o->field_0x1c = o->acao_b;
  planos_apaga_tiles(o,p,in,CONCAT22(extraout_D0u,o->char_id),o->acao_c,0x1f);
  o->rotina = camada_monta;
  camada_monta(o,p,in);
  return;
}

/* $0119CE */
void camada_monta(Obj *o,Param *p,Entrada *in)

{
  o->pai = *(Obj **)&o->acao_e;
  if ((o->lado & 3) == 0) {
    cenario_envia_tiles(o,p,in,o->char_id,o->acao_d,o->acao_c);
    o->rotina = plano_cenario_anda;
    plano_cenario_anda(o,p,in);
    return;
  }
  (**(code **)((short)(((o->lado & 3) - 1) * 4) + 0x11a40))();
  o->rotina = plano_cenario_anda;
  plano_cenario_anda(o,p,in);
  return;
}

/* $0119F8 */
void plano_cenario_anda(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  bVar1 = bRam001085d0 & 4;
  bRam001085d0 = bRam001085d0 & 0xfb;
  if (bVar1 == 0) {
    motor_011a1a(o,p,in);
    return;
  }
  o->caixa0[0] = o->caixa0[0] | 1;
  o->rotina = motor_011a0e;
  motor_011a1a(o,p,in);
  return;
}

/* $011A0E */
void motor_011a0e(Obj *o,Param *p,Entrada *in)

{
  o->caixa0[0] = o->caixa0[0] & 0x7f;
  o->rotina = motor_011a1a;
  motor_011a1a(o,p,in);
  return;
}

/* $011A1A */
void motor_011a1a(Obj *o,Param *p,Entrada *in)

{
  void *in_A0;
  
  motor_008314(o,p,in,in_A0);
  motor_007e34(o,p,in);
  return;
}

/* $02732E */
void obj_mostra_sprite(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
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

/* $027338 */
void camada_cria(Obj *o,Param *p,Entrada *in,ushort d1,ushort d2,ushort d3,ushort d4,ushort d5,
                ushort d6)

{
  int extraout_A1;
  u32 unaff_A2;
  
  plano_cria(o,p,in);
  *(u32 *)(extraout_A1 + 0xc2) = unaff_A2;
  *(ushort *)(extraout_A1 + 0xd2) = d1;
  *(ushort *)(extraout_A1 + 0xd4) = d2;
  *(ushort *)(extraout_A1 + 0xd6) = d3;
  *(ushort *)(extraout_A1 + 0xd8) = d4;
  *(ushort *)(extraout_A1 + 0xca) = d5;
  return;
}

/* $027366 */
void obj_cria(Obj *o,Param *p,Entrada *in,void *a0)

{
  Obj *pOVar1;
  
  pOVar1 = spawn_object(o,p,in,a0,0x5000);
  pOVar1->char_id = 0x28;
  pOVar1->camada = 0x100;
  *(u16 *)&pOVar1->field_0x2e = 0xffff;
  pOVar1->pai = o;
  return;
}

/* $02736A */
void obj_cria_com_prioridade(Obj *o,Param *p,Entrada *in,void *a0,ushort d0)

{
  Obj *pOVar1;
  
  pOVar1 = spawn_object(o,p,in,a0,d0);
  pOVar1->char_id = 0x28;
  pOVar1->camada = 0x100;
  *(u16 *)&pOVar1->field_0x2e = 0xffff;
  pOVar1->pai = o;
  return;
}

/* $027A98 */
void estatistica_modo_7(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  u32 unaff_D2;
  void *pvVar3;
  uint uVar2;
  
  uVar1 = (u16)((uint)unaff_D2 >> 0x10);
  uVar2 = CONCAT22(uVar1,0x7055);
  if (o->cpu != 0) {
    uVar2 = CONCAT22(uVar1,0x7375);
  }
  fix_texto_com_posicao(o,p,in,(void *)0xb3cf4,uVar2);
  uVar1 = (u16)(uVar2 >> 0x10);
  uVar2 = CONCAT22(uVar1,0x70f6);
  if (o->cpu != 0) {
    uVar2 = CONCAT22(uVar1,0x7416);
  }
  pvVar3 = (void *)0xb3d19;
  if ((bRam0010ebf2 & 1) != 0) {
    pvVar3 = (void *)0xb3d23;
  }
  fix_texto_com_posicao(o,p,in,pvVar3,uVar2);
  uVar1 = (u16)(uVar2 >> 0x10);
  uVar2 = CONCAT22(uVar1,0x7156);
  if (o->cpu != 0) {
    uVar2 = CONCAT22(uVar1,0x7476);
  }
  pvVar3 = (void *)0xb3d14;
  if ((bRam0010ebf2 & 1) != 0) {
    pvVar3 = (void *)0xb3d1e;
  }
  fix_texto_com_posicao(o,p,in,pvVar3,uVar2);
  motor_027c18(o,p,in);
  motor_027b12(o,p,in);
  motor_027b72(o,p,in);
  motor_027bd4(o,p,in);
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $027B12 */
void motor_027b12(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  u32 unaff_D2;
  uint uVar2;
  
  uVar1 = (u16)((uint)unaff_D2 >> 0x10);
  uVar2 = CONCAT22(uVar1,0x7058);
  if (o->cpu != 0) {
    uVar2 = CONCAT22(uVar1,0x7378);
  }
  fix_texto_com_posicao(o,p,in,(void *)0xb3d04,uVar2);
  uVar1 = (u16)(uVar2 >> 0x10);
  uVar2 = CONCAT22(uVar1,0x70b9);
  uRam0010e4fc = 2;
  if (o->cpu != 0) {
    uVar2 = CONCAT22(uVar1,0x73d9);
    uRam0010e4fc = 3;
  }
  fix_texto_com_posicao
            (o,p,in,(void *)(*(short *)((short)((ushort)bRam0010009c * 2) + 0xb404e) + 0xb404c),
             uVar2);
  uRam0010e4fc = 0xff;
  return;
}

/* $027B72 */
void motor_027b72(Obj *o,Param *p,Entrada *in)

{
  uint uVar1;
  undefined3 uVar2;
  ushort uVar3;
  short sVar4;
  u8 *puVar5;
  
  uVar3 = 0x70fb;
  if (o->cpu != 0) {
    uVar3 = 0x741b;
  }
  sVar4 = 2;
  puVar5 = (u8 *)0x100098;
  do {
    uVar2 = 0x24;
    if (o->cpu != 0) {
      uVar2 = 0x34;
    }
    uVar1 = (uint)uVar3 << 0x10 | CONCAT31(uVar2,*puVar5);
    Ram003c0000 = uVar1;
    Ram003c0000 = uVar1 + 0x10100;
    Ram003c0000 = &UNK_00200200 + uVar1;
    Ram003c0000 = &UNK_00210300 + uVar1;
    uVar3 = uVar3 + 0x40;
    sVar4 = sVar4 + -1;
    puVar5 = puVar5 + 1;
  } while (sVar4 != -1);
  return;
}

/* $027BD4 */
void motor_027bd4(Obj *o,Param *p,Entrada *in)

{
  uint d2;
  
  d2 = 0x705b;
  if (o->cpu != 0) {
    d2 = 0x737b;
  }
  uRam0010e4fc = 2;
  if (o->cpu != 0) {
    uRam0010e4fc = 3;
  }
  fix_texto_com_posicao(o,p,in,*(void **)((short)((ushort)bRam0010009d << 2) + 0xb4d48),d2);
  uRam0010e4fc = 0xff;
  return;
}

/* $027C18 */
void motor_027c18(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  u16 uVar2;
  u32 unaff_D2;
  int iVar4;
  ushort uVar5;
  uint uVar3;
  
  uVar5 = 0;
  iVar4 = iRam00100094;
  while (-1 < iVar4 + -6000) {
    bVar1 = (char)uVar5 + 1;
    uVar5 = (ushort)bVar1;
    bcdAdjust(bVar1);
    iVar4 = iVar4 + -6000;
  }
  uVar2 = (u16)((uint)unaff_D2 >> 0x10);
  uVar3 = CONCAT22(uVar2,0x70b6);
  if (o->cpu != 0) {
    uVar3 = CONCAT22(uVar2,0x73d6);
  }
  motor_027c9c(o,p,in,uVar3,uVar5);
  uVar5 = 0;
  while (-1 < iVar4 + -100) {
    bVar1 = (char)uVar5 + 1;
    uVar5 = (ushort)bVar1;
    bcdAdjust(bVar1);
    iVar4 = iVar4 + -100;
  }
  uVar2 = (u16)(uVar3 >> 0x10);
  uVar3 = CONCAT22(uVar2,0x7116);
  if (o->cpu != 0) {
    uVar3 = CONCAT22(uVar2,0x7436);
  }
  motor_027c9c(o,p,in,uVar3,uVar5);
  uVar5 = 0;
  while (iVar4 = iVar4 + -1, -1 < iVar4) {
    bVar1 = (char)uVar5 + 1;
    uVar5 = (ushort)bVar1;
    bcdAdjust(bVar1);
  }
  uVar2 = (u16)(uVar3 >> 0x10);
  uVar3 = CONCAT22(uVar2,0x7176);
  if (o->cpu != 0) {
    uVar3 = CONCAT22(uVar2,0x7496);
  }
  motor_027c9c(o,p,in,uVar3,uVar5);
  return;
}

/* $027C9C */
void motor_027c9c(Obj *o,Param *p,Entrada *in,uint d2,ushort d7)

{
  motor_00716a(o,p,in,d7,0x200000);
  return;
}

/* $0296A4 */
void sorteia_ate(Obj *o,Param *p,Entrada *in)

{
  random(o,p,in);
  return;
}

/* $0296D6 */
void planos_apaga_tiles(Obj *o,Param *p,Entrada *in,uint d0,ushort d1,ushort d2)

{
  int iVar1;
  ushort uVar2;
  
  iVar1 = d0 << 0x10;
  uVar2 = d2;
  do {
    do {
      Ram003c0000 = iVar1;
      Ram003c0000 = iVar1 + 0x10000;
      iVar1 = iVar1 + 0x20000;
      uVar2 = uVar2 - 1;
    } while (uVar2 != 0xffff);
    d1 = d1 - 1;
    uVar2 = d2;
  } while (d1 != 0xffff);
  return;
}

/* $029ACE */
void motor_029ace(Obj *o,Param *p,Entrada *in)

{
  if ((bRam0010a849 & 2) == 0) {
    return;
  }
  bRam0010ebe7 = bRam0010ebe7 & 0xc0;
  return;
}

/* $029D48 */
void motor_029d48(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $029D4A */
void motor_029d4a(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  int iVar2;
  
  puVar1 = (u8 *)0x10a84a;
  iVar2 = 0x10a85b;
  if ((bRam0010ec35 & 1) == 0) {
    puVar1 = (u8 *)0x10a85b;
    iVar2 = 0x10a84a;
    o->cpu = 1;
  }
  *(u8 **)&o->field_0xc6 = puVar1;
  *(u8 *)(iVar2 + 3) = 3;
  puVar1[2] = 0;
  puVar1[0x10] = 0;
  bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 4) & 7);
  *puVar1 = 0;
  puVar1[3] = 0;
  puVar1[7] = 0;
  puVar1[8] = 0;
  puVar1[9] = 0;
  o->rotina = cpu_escolhe_time;
  cpu_escolhe_time(o,p,in);
  return;
}

/* $029F9E */
void paleta_do_lutador(Obj *o,Param *p,Entrada *in)

{
  lutador_versao_orochi(o,p,in);
  return;
}

/* $02D808 */
void tempo_desenha(Obj *o,Param *p,Entrada *in)

{
  byte in_D1b;
  
  tempo_desenha_digito(o,p,in);
  if (in_D1b >> 4 == 6) {
    tempo_ajuste_do_6(o,p,in);
  }
  if (in_D1b >> 4 == 7) {
    tempo_ajuste_do_7(o,p,in);
  }
  tempo_desenha_digito(o,p,in);
  if ((in_D1b & 0xf) == 6) {
    tempo_ajuste_do_6(o,p,in);
  }
  if ((in_D1b & 0xf) == 7) {
    tempo_ajuste_do_7(o,p,in);
  }
  return;
}

/* $02D880 */
void tempo_ajuste_do_6(Obj *o,Param *p,Entrada *in)

{
  u16 in_D0w;
  
  Ram003c0000 = CONCAT22(in_D0w,0xa698);
  return;
}

/* $02D88E */
void tempo_ajuste_do_7(Obj *o,Param *p,Entrada *in)

{
  u16 in_D0w;
  
  Ram003c0000 = CONCAT22(in_D0w,0xa699);
  return;
}

/* $02D89C */
void tempo_desenha_digito(Obj *o,Param *p,Entrada *in)

{
  int in_D0;
  int iVar1;
  char unaff_D4b;
  
  Ram003c0000 = in_D0;
  iVar1 = CONCAT22((short)((uint)(in_D0 + 0x200000) >> 0x10),(short)(in_D0 + 0x200000) + 1);
  Ram003c0000 = iVar1;
  iVar1 = iVar1 + 0x10000;
  iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + 0x10);
  if (unaff_D4b != '\x06') {
    Ram003c0000 = iVar1;
  }
  iVar1 = iVar1 + -0x200000;
  if (unaff_D4b != '\a') {
    Ram003c0000 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + -1);
  }
  return;
}

/* $02D914 */
void cenario_envia_tiles(Obj *o,Param *p,Entrada *in,ushort d0,ushort d2,ushort d4)

{
  Rotina **ppRVar1;
  ushort uVar2;
  Obj *pOVar3;
  
  pOVar3 = o->pai;
  Ram003c0004 = 1;
  do {
    Ram003c0000 = d0;
    uVar2 = d2;
    do {
      ppRVar1 = &pOVar3->rotina;
      Ram003c0002 = *(u16 *)&pOVar3->rotina;
      pOVar3 = (Obj *)&pOVar3->prox;
      Ram003c0002 = (*(ushort *)&o->field_0x30 & 0xff00) + *(short *)((int)ppRVar1 + 2);
      uVar2 = uVar2 - 1;
    } while (uVar2 != 0xffff);
    d0 = d0 + 0x40;
    d4 = d4 - 1;
  } while (d4 != 0xffff);
  return;
}

/* $02D948 */
void cenario_troca_tiles(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  short sVar2;
  short sVar3;
  u16 *puVar4;
  short *psVar5;
  
  sVar1 = 0x3ec0;
  sVar2 = 6;
  Ram003c0004 = 1;
  puVar4 = puRam0010b238;
  do {
    sVar3 = 4;
    Ram003c0000 = sVar1;
    do {
      psVar5 = puVar4 + 1;
      Ram003c0002 = *puVar4;
      puVar4 = puVar4 + 2;
      Ram003c0002 = (uRam0010b1e4 & 0xff00) + *psVar5;
      sVar3 = sVar3 + -1;
    } while (sVar3 != -1);
    sVar1 = sVar1 + 0x40;
    sVar2 = sVar2 + -1;
  } while (sVar2 != -1);
  return;
}

/* $02D984 */
void tela_zera_1(Obj *o,Param *p,Entrada *in)

{
  uRam0010b070 = 0x2840;
  uRam0010b072 = 0x3d80;
  uRam0010b074 = 0x55;
  uRam0010b07a = 0x1e40;
  uRam0010b07c = 0x20c0;
  uRam0010b07e = 10;
  uRam0010a789 = 3;
  uRam0010d930 = 0;
  uRam0010d932 = 0;
  uRam0010d934 = 0;
  motor_00471e(o,p,in,5);
  uRam001085c2 = 0;
  uRam001085c6 = 0;
  uRam001085ca = 0;
  uRam001085ce = 0;
  uRam001085d2 = 0;
  uRam001085d6 = 0;
  uRam0010b084 = 0;
  uRam0010b094 = 0;
  uRam0010b0a4 = 0xff00;
  uRam0010b0ac = 0xff00;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  return;
}

/* $02D9AA */
void tela_zera_2(Obj *o,Param *p,Entrada *in)

{
  uRam0010b070 = 0x3240;
  uRam0010b072 = 0x43c0;
  uRam0010b074 = 0x46;
  uRam0010b07a = 0x1e40;
  uRam0010b07c = 0x2340;
  uRam0010b07e = 0x14;
  uRam0010a789 = 3;
  uRam0010d930 = 0;
  uRam0010d932 = 0;
  uRam0010d934 = 0;
  motor_00471e(o,p,in,5);
  uRam001085c2 = 0;
  uRam001085c6 = 0;
  uRam001085ca = 0;
  uRam001085ce = 0;
  uRam001085d2 = 0;
  uRam001085d6 = 0;
  uRam0010b084 = 0;
  uRam0010b094 = 0;
  uRam0010b0a4 = 0xff00;
  uRam0010b0ac = 0xff00;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  return;
}

/* $02DA20 */
void times_vencidos_conta(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sVar1 = 0x1f;
  do {
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  return;
}

/* $02DA38 */
void lados_escolha_zera(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte extraout_D0b;
  byte bVar2;
  
  motor_001ccc(o,p,in);
  bVar1 = ~extraout_D0b;
  bVar2 = bVar1 << 2 | bVar1 >> 6;
  bRam0010ebe7 = (bVar2 << 2 | (bVar1 & 0x3f) >> 4) & bVar2 & bVar1 & bRam0010ebe7;
  return;
}

/* $02DA96 */
void cor_do_outro_lado(Obj *o,Param *p,Entrada *in)

{
  char cVar1;
  byte bVar2;
  byte bVar3;
  uint unaff_D3;
  uint uVar4;
  short sVar5;
  int in_A0;
  int in_A1;
  byte *pbVar6;
  
  uVar4 = 0;
  bVar3 = in->dir;
  cVar1 = *(char *)(in_A0 + 2);
  bVar2 = o->cpu;
  sVar5 = *(byte *)(in_A1 + 3) - 1;
  if (-1 < sVar5) {
    pbVar6 = (byte *)(in_A1 + 4);
    if ((bRam0010a849 & 1) == 0) {
      sVar5 = 0;
    }
    do {
      if (bVar3 == *pbVar6) {
        if ((bRam0010a7f2 & '\x01' << (bVar2 & 1 ^ 1)) != 0) {
          if (cVar1 == *(char *)(in_A1 + 2)) {
            if (((byte)(bVar3 - 0x15) < 3) && (bRam0010a7f2 != 3)) {
              if ((*(byte *)(in_A0 + 0x10) & '\x01' << (unaff_D3 & 7)) == 0) {
                if ((*(byte *)(in_A1 + 0x10) & '\x01' << (uVar4 & 7)) != 0) {
                  bVar3 = in->field_0x3;
                  goto LAB_0002db60;
                }
              }
              else if ((*(byte *)(in_A1 + 0x10) & '\x01' << (uVar4 & 7)) == 0) {
                bVar3 = in->field_0x3;
                goto LAB_0002db60;
              }
            }
            bVar3 = *(byte *)((short)(ushort)pbVar6[3] + 0x2db6e) ^ 1;
            goto LAB_0002db60;
          }
          break;
        }
        pbVar6[3] = *(byte *)((short)(ushort)(byte)in->field_0x3 + 0x2db6e) ^ 1;
      }
      uVar4 = (uint)(byte)((char)uVar4 + 1);
      sVar5 = sVar5 + -1;
      pbVar6 = pbVar6 + 1;
    } while (sVar5 != -1);
  }
  bVar3 = *(byte *)((short)(ushort)(byte)in->field_0x3 + 0x2db6e);
LAB_0002db60:
  if (*(char *)(in_A0 + 2) != '\0') {
    bVar3 = bVar3 + 2;
  }
  in->field_0x3 = bVar3;
  return;
}

/* $0332B0 */
void comum_conta_bits(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sVar1 = 0x1f;
  do {
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  return;
}

/* $0826AE */
void texto_apaga(Obj *o,Param *p,Entrada *in)

{
  u32 in_D0;
  uint uVar1;
  uint uVar2;
  short unaff_D2w;
  short unaff_D3w;
  short sVar3;
  
  uVar1 = CONCAT22((short)in_D0,(short)((uint)in_D0 >> 0x10)) | 800;
  sVar3 = unaff_D2w;
  uVar2 = uVar1;
  do {
    do {
      Ram003c0000 = uVar1;
      uVar1 = uVar1 + 0x200000;
      sVar3 = sVar3 + -1;
    } while (sVar3 != -1);
    uVar1 = uVar2 + 0x10000;
    unaff_D3w = unaff_D3w + -1;
    sVar3 = unaff_D2w;
    uVar2 = uVar1;
  } while (unaff_D3w != -1);
  return;
}

/* $0A8008 */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void motor_0a8008(Obj *o,Param *p,Entrada *in,uint d0,ushort d1)

{
  ushort uVar1;
  
  if ((_DAT_0010fe70 != (byte *)0x0) && ((*_DAT_0010fe70 & 1) == 0)) {
    if ((d0 & 0xf0) == 0) {
      uVar1 = d1 * 0x100 + 0x3f00;
    }
    else {
      uVar1 = (d1 << 8 | ((ushort)d0 & 0xf0) << 4) + 0x2000;
    }
    uVar1 = uVar1 | (byte)((byte)d1 | (byte)d0 & 0xf);
    motor_0a80d2(o,p,in,_DAT_0010fe70,CONCAT22(uVar1,0x8002) << 0x10 | (uint)uVar1);
  }
  return;
}

/* $0A80D2 */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void motor_0a80d2(Obj *o,Param *p,Entrada *in,void *a0,uint d0)

{
  byte bVar1;
  byte bVar2;
  byte *pbVar3;
  char cVar4;
  ushort uVar5;
  byte bVar7;
  ushort uVar6;
  
  pbVar3 = _DAT_0010fe70;
  cVar4 = _DAT_0010fe70[2] - _DAT_0010fe70[3];
  if (cVar4 < '\0') {
    cVar4 = -cVar4;
  }
  bVar7 = (byte)(d0 >> 0x10);
  if (bVar7 <= (byte)(_DAT_0010fe70[1] - cVar4)) {
    bVar1 = _DAT_0010fe70[1];
    uVar5 = (ushort)_DAT_0010fe70[2];
    uVar6 = (ushort)(byte)(bVar7 - 1);
    if ((int)d0 < 0) {
      while( true ) {
        pbVar3[(short)uVar5 + 0x38] = (byte)d0;
        bVar7 = bVar1 - 1 & (char)uVar5 + 1U;
        uVar5 = (ushort)bVar7;
        bVar2 = (char)uVar6 - 1;
        uVar6 = (ushort)bVar2;
        if ((char)bVar2 < '\0') break;
        d0 = d0 >> 8 & 0xff;
      }
    }
    else {
      do {
        pbVar3[(short)uVar5 + 0x38] = *(byte *)a0;
        bVar7 = bVar1 - 1 & (char)uVar5 + 1U;
        uVar5 = (ushort)bVar7;
        uVar6 = uVar6 - 1;
        a0 = (byte *)((int)a0 + 1);
      } while (uVar6 != 0xffff);
    }
    pbVar3[2] = bVar7;
    *pbVar3 = *pbVar3 | 0x80;
  }
  return;
}

/* $0A859A */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void motor_0a859a(Obj *o,Param *p,Entrada *in,ushort d1)

{
  byte bVar1;
  byte *pbVar2;
  short sVar3;
  
  pbVar2 = _DAT_0010fe70;
  if ((_DAT_0010fe70 != (byte *)0x0) && ((*_DAT_0010fe70 & 1) == 0)) {
    sVar3 = 0x10;
    if (d1 != 0) {
      sVar3 = 0x24;
    }
    bVar1 = _DAT_0010fe70[(short)(ushort)(d1 != 0) + 8];
    _DAT_0010fe70[(short)(ushort)(d1 != 0) + 8] = bVar1 & 0xfe;
    if ((bVar1 & 1) != 0) {
      pbVar2[sVar3] = pbVar2[sVar3] & 0xfc;
    }
  }
  return;
}

/* $0A85D8 */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void motor_0a85d8(Obj *o,Param *p,Entrada *in,ushort d1,ushort d2)

{
  byte *pbVar1;
  short sVar2;
  
  pbVar1 = _DAT_0010fe70;
  if ((_DAT_0010fe70 != (byte *)0x0) && ((*_DAT_0010fe70 & 1) == 0)) {
    sVar2 = 0x10;
    if (d1 != 0) {
      sVar2 = 0x24;
    }
    _DAT_0010fe70[sVar2] = _DAT_0010fe70[sVar2] & 0xfb;
    pbVar1[(short)(ushort)(d1 != 0) + 8] = pbVar1[(short)(ushort)(d1 != 0) + 8] & 0xfb;
  }
  return;
}

/* $0A8682 */
/* WARNING: Removing unreachable block (ram,0x000a86b2) */
/* WARNING: Removing unreachable block (ram,0x000a86be) */
/* WARNING: Removing unreachable block (ram,0x000a86cc) */
/* WARNING: Removing unreachable block (ram,0x000a86c6) */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void motor_0a8682(Obj *o,Param *p,Entrada *in,ushort d0,ushort d1)

{
  short sVar1;
  byte *pbVar2;
  
  if ((_DAT_0010fe70 != (byte *)0x0) && ((*_DAT_0010fe70 & 1) == 0)) {
    sVar1 = 0x10;
    if (d1 != 0) {
      sVar1 = 0x24;
    }
    pbVar2 = _DAT_0010fe70 + sVar1;
    _DAT_0010fe70[(short)(ushort)(d1 != 0) + 8] = _DAT_0010fe70[(short)(ushort)(d1 != 0) + 8] | 1;
    *pbVar2 = *pbVar2 & 0xfc;
    pbVar2[0xe] = 0;
    pbVar2[0xc] = (byte)d0;
    pbVar2[0xd] = *(byte *)((short)d0 + 0xa88fc);
  }
  return;
}

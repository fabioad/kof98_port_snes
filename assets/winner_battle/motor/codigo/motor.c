/* C do Ghidra para as rotinas de motor; na dúvida, vale o .asm. */
/* $001C00 */
void hud_001c00(Obj *o,Param *p,Entrada *in)

{
  u8 in_CF;
  bool bVar1;
  
  motor_001c34(o,p,in);
  if ((bool)in_CF) {
    return;
  }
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

/* $001C34 */
void motor_001c34(Obj *o,Param *p,Entrada *in)

{
  u16 extraout_D0u;
  u32 in_D0;
  ushort uVar2;
  uint uVar1;
  bool bVar3;
  
  uVar2 = uRam0010daf8;
  if (0x98 < uRam0010daf8) {
    uVar2 = 0x99;
  }
  uVar1 = CONCAT22((short)((uint)in_D0 >> 0x10),uVar2);
  if ((bRam0010ec35 & 1) != 0) {
    uVar1 = 0;
  }
  bVar3 = false;
  motor_0a8008(o,p,in,uVar1,0);
  if (bVar3) {
    return;
  }
  uVar2 = uRam0010dafa;
  if (0x98 < uRam0010dafa) {
    uVar2 = 0x99;
  }
  uVar1 = CONCAT22(extraout_D0u,uVar2);
  if ((bRam0010ec35 & 2) != 0) {
    uVar1 = 0;
  }
  bVar3 = false;
  motor_0a8008(o,p,in,uVar1,0x40);
  if (bVar3) {
    return;
  }
  return;
}

/* $001CAA */
void hud_001caa(Obj *o,Param *p,Entrada *in)

{
  ushort d1;
  bool bVar1;
  
  d1 = 0x40;
  if ((bRam0010ec35 & 2) != 0) {
    d1 = 0;
  }
  bVar1 = false;
  motor_0a861e(o,p,in,d1);
  if (bVar1) {
    return;
  }
  uRam0010dba4 = 2;
  return;
}

/* $001CE8 */
void motor_001ce8(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sVar1 = 1;
  do {
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  return;
}

/* $0021EE */
void motor_0021ee(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  bVar1 = DAT_00380000;
  if ((bVar1 & 0x30) == 0) {
    uRam0010dae6 = 0;
    return;
  }
  uRam0010dae6 = 0xff;
  return;
}

/* $002CC8 */
void cortina_fecha(Obj *o,Param *p,Entrada *in)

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

/* $002D84 */
void cortina_abre(Obj *o,Param *p,Entrada *in)

{
  u16 extraout_D0u;
  u16 extraout_D0u_00;
  u16 extraout_D0u_01;
  u32 in_D0;
  u16 extraout_D1u;
  u16 extraout_D1u_00;
  u16 extraout_D1u_01;
  u32 in_D1;
  
  fix_apaga_bloco(o,p,in,CONCAT22((short)((uint)in_D0 >> 0x10),uRam0010db9a),
                  CONCAT22((short)((uint)in_D1 >> 0x10),sRam0010db9c),0x25,0);
  fix_apaga_bloco(o,p,in,CONCAT22(extraout_D0u,uRam0010db9e),CONCAT22(extraout_D1u,uRam0010dba0),
                  0x25,0);
  sRam0010db9c = sRam0010db9c + -1;
  uRam0010dba0 = uRam0010dba0 + 1;
  if (uRam0010dba0 < 0x1c) {
    fix_apaga_bloco(o,p,in,CONCAT22(extraout_D0u_00,uRam0010db9a),
                    CONCAT22(extraout_D1u_00,sRam0010db9c),0x25,0);
    fix_apaga_bloco(o,p,in,CONCAT22(extraout_D0u_01,uRam0010db9e),
                    CONCAT22(extraout_D1u_01,uRam0010dba0),0x25,0);
    sRam0010db9c = sRam0010db9c + -1;
    uRam0010dba0 = uRam0010dba0 + 1;
    if (uRam0010dba0 < 0x1c) {
      return;
    }
  }
  return;
}

/* $00329E */
void motor_00329e(Obj *o,Param *p,Entrada *in,ushort d0)

{
  u16 in_D0u;
  
  if (CONCAT22(in_D0u,d0) < uRam00100038) {
    return;
  }
  return;
}

/* $0033A8 */
int sorteia(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  short in_D0w;
  
  sVar1 = Ram003c0006;
  sVar1 = sRam00100090 + ((ushort)(sVar1 + in_D0w) >> 3);
  sRam00100090 = sRam00100090 + 1;
  return (uint)(byte)(&UNK_00c04200)[(short)(sRam0010008e + sVar1 & 0xff)];
}

/* $0033CE */
void motor_0033ce(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $0033D0 */
void limpa_objetos(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  short sVar2;
  short *psVar3;
  
  pcRam00100100 = motor_0033ce;
  uRam00100104 = 0x300;
  uRam00100106 = 0xffff;
  pcRam00100300 = motor_0033ce;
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

/* $003576 */
void motor_003576(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sVar1 = 0x1e;
  do {
    *(u32 *)&o->field_0x10 = 0;
    *(u32 *)&o->field_0x14 = 0;
    o->x = 0;
    *(u32 *)&o->field_0x1c = 0;
    sVar1 = sVar1 + -1;
    o = (Obj *)&o->field_0x10;
  } while (sVar1 != -1);
  return;
}

/* $00358C */
void motor_00358c(Obj *o,Param *p,Entrada *in)

{
  motor_003576((Obj *)0x108100,p,in);
  pcRam00108100 = motor_0033ce;
  uRam00108110 = 0x504c4159;
  uRam00108114 = 0x45523149;
  uRam00108270 = 1;
  uRam001081b6 = 0x108300;
  uRam0010a7f6 = 0x10da88;
  motor_003576((Obj *)0x108300,p,in);
  pcRam00108300 = motor_0033ce;
  uRam00108310 = 0x504c4159;
  uRam00108314 = 0x45523249;
  uRam00108470 = 2;
  uRam001083b6 = 0x108100;
  uRam0010a7fa = 0x10daa0;
  return;
}

/* $0036A0 */
void add_signed(Obj *o,Param *p,Entrada *in,uint d0,ushort d1)

{
  if (d0 == 0) {
    return;
  }
  return;
}

/* $003918 */
void hud_003918(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte bVar2;
  short in_D0w;
  byte *in_A0;
  byte *in_A1;
  bool bVar3;
  
  bVar3 = false;
  do {
    in_A1 = in_A1 + -1;
    in_A0 = in_A0 + -1;
    bVar1 = *in_A0;
    bVar2 = *in_A1;
    *in_A1 = *in_A1 + *in_A0 + bVar3;
    bcdAdjust(*in_A1);
    in_D0w = in_D0w + -1;
    bVar3 = CARRY1(bVar2,CARRY1(bVar1,bVar3));
  } while (in_D0w != -1);
  return;
}

/* $003924 */
void hud_003924(Obj *o,Param *p,Entrada *in,void *a0,void *a1)

{
  byte bVar1;
  byte bVar3;
  short in_D0w;
  bool bVar6;
  byte bVar2;
  byte bVar4;
  byte bVar5;
  
  bVar6 = false;
  do {
    a1 = (void *)((int)a1 + -1);
    a0 = (void *)((int)a0 + -1);
    bVar3 = *(byte *)a1;
    bVar1 = *(byte *)a0;
    bVar4 = *(byte *)a1;
    bVar2 = *(byte *)a0;
    *(byte *)a1 = (*(byte *)a1 - *(byte *)a0) - bVar6;
    bVar5 = bcdAdjust(*(byte *)a1);
    *(byte *)a1 = bVar5;
    in_D0w = in_D0w + -1;
    bVar6 = bVar3 < bVar1 || bVar6 == true && bVar4 == bVar2;
  } while (in_D0w != -1);
  return;
}

/* $00471E */
void camada_carrega_paletas(Obj *o,Param *p,Entrada *in)

{
  short in_D0w;
  
  Ram003c0006 = *(u16 *)((short)(in_D0w << 3) + 0x47de);
  paletas_carrega(o,p,in);
  return;
}

/* $0048CE */
void motor_0048ce(Obj *o,Param *p,Entrada *in)

{
  paletas_carrega_com_desconto(o,p,in);
  return;
}

/* $00492C */
void motor_00492c(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  ushort uVar2;
  short sVar3;
  short sVar4;
  u16 *extraout_A1;
  u16 *extraout_A1_00;
  u16 *a1;
  ushort *puVar5;
  short *psVar6;
  
  sVar3 = 0xf;
  uVar2 = o->char_id;
  if (uVar2 == 0) {
    paleta_do_lutador_2(o,p,in);
    return;
  }
  if (o->ex == 0) {
    paleta_do_lutador_2(o,p,in);
    return;
  }
  if (uVar2 == 0x24) {
    sVar1 = *(short *)((short)((ushort)(byte)o->field_0xda * 2 + 0x148) + 0x4a1a);
    uVar2 = (byte)o->field_0x30 + 0x10;
    if ((o->cpu & 1) != 0) {
      sVar4 = 1;
      a1 = puRam0010d926;
      do {
        *(short *)((int)register0x0000003c + -4) = sVar4;
        *(short *)((int)register0x0000003c + -8) = sVar3;
        puVar5 = (ushort *)((int)register0x0000003c + -0xc);
        *puVar5 = uVar2;
        if ((sVar4 == 0) || (sVar3 != 8)) {
          *(u32 *)((int)register0x0000003c + -0x10) = 0x523e;
          paleta_desconta_rgb(o,p,in,a1,&UNK_002d77f0 + sVar1 * 0x20,uVar2);
          a1 = extraout_A1_00;
        }
        else {
          *(u32 *)((int)register0x0000003c + -0x10) = 0x5238;
          motor_005252(o,p,in,a1,&UNK_002d77f0 + sVar1 * 0x20,uVar2);
          a1 = extraout_A1;
        }
        psVar6 = (short *)((int)register0x0000003c + -10);
        sVar4 = *(short *)((int)register0x0000003c + -8);
        register0x0000003c = (BADSPACEBASE *)((int)register0x0000003c + -6);
        uVar2 = *puVar5 + 1;
        sVar3 = *psVar6 + -1;
      } while (sVar3 != -1);
      *a1 = 0xffff;
      puRam0010d926 = a1;
      return;
    }
    paletas_carrega_com_desconto(o,p,in);
    return;
  }
  if (((uVar2 != 0x15) && (uVar2 != 0x16)) && (uVar2 != 0x17)) {
    paleta_do_lutador_2(o,p,in);
    return;
  }
  paleta_do_lutador_2(o,p,in);
  return;
}

/* $004932 */
void paleta_do_lutador(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  short in_D0w;
  ushort d2;
  short unaff_D3w;
  ushort uVar2;
  u16 *extraout_A1;
  u16 *extraout_A1_00;
  u16 *a1;
  ushort *puVar3;
  short *psVar4;
  
  if (in_D0w == 0) {
    paleta_do_lutador_2(o,p,in);
    return;
  }
  if (o->ex == 0) {
    paleta_do_lutador_2(o,p,in);
    return;
  }
  if (in_D0w == 0x24) {
    sVar1 = *(short *)((short)((ushort)(byte)o->field_0xda * 2 + 0x148) + 0x4a1a);
    d2 = (byte)o->field_0x30 + 0x10;
    if ((o->cpu & 1) != 0) {
      uVar2 = (ushort)(unaff_D3w == 0xf);
      a1 = puRam0010d926;
      do {
        *(ushort *)((int)register0x0000003c + -4) = uVar2;
        *(short *)((int)register0x0000003c + -8) = unaff_D3w;
        puVar3 = (ushort *)((int)register0x0000003c + -0xc);
        *puVar3 = d2;
        if ((uVar2 == 0) || (unaff_D3w != 8)) {
          *(u32 *)((int)register0x0000003c + -0x10) = 0x523e;
          paleta_desconta_rgb(o,p,in,a1,&UNK_002d77f0 + sVar1 * 0x20,d2);
          a1 = extraout_A1_00;
        }
        else {
          *(u32 *)((int)register0x0000003c + -0x10) = 0x5238;
          motor_005252(o,p,in,a1,&UNK_002d77f0 + sVar1 * 0x20,d2);
          a1 = extraout_A1;
        }
        psVar4 = (short *)((int)register0x0000003c + -10);
        uVar2 = *(ushort *)((int)register0x0000003c + -8);
        register0x0000003c = (BADSPACEBASE *)((int)register0x0000003c + -6);
        d2 = *puVar3 + 1;
        unaff_D3w = *psVar4 + -1;
      } while (unaff_D3w != -1);
      *a1 = 0xffff;
      puRam0010d926 = a1;
      return;
    }
    paletas_carrega_com_desconto(o,p,in);
    return;
  }
  if (((in_D0w != 0x15) && (in_D0w != 0x16)) && (in_D0w != 0x17)) {
    paleta_do_lutador_2(o,p,in);
    return;
  }
  paleta_do_lutador_2(o,p,in);
  return;
}

/* $00495E */
void paleta_do_lutador_2(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  short in_D0w;
  ushort d2;
  short unaff_D3w;
  ushort uVar2;
  u16 *extraout_A1;
  u16 *extraout_A1_00;
  u16 *a1;
  ushort *puVar3;
  short *psVar4;
  
  sVar1 = *(short *)((short)((ushort)(byte)o->field_0xda * 2 + in_D0w * 8) + 0x4a1a);
  d2 = (byte)o->field_0x30 + 0x10;
  if ((o->cpu & 1) != 0) {
    uVar2 = (ushort)(unaff_D3w == 0xf);
    a1 = puRam0010d926;
    do {
      *(ushort *)((int)register0x0000003c + -4) = uVar2;
      *(short *)((int)register0x0000003c + -8) = unaff_D3w;
      puVar3 = (ushort *)((int)register0x0000003c + -0xc);
      *puVar3 = d2;
      if ((uVar2 == 0) || (unaff_D3w != 8)) {
        *(u32 *)((int)register0x0000003c + -0x10) = 0x523e;
        paleta_desconta_rgb(o,p,in,a1,&UNK_002d77f0 + sVar1 * 0x20,d2);
        a1 = extraout_A1_00;
      }
      else {
        *(u32 *)((int)register0x0000003c + -0x10) = 0x5238;
        motor_005252(o,p,in,a1,&UNK_002d77f0 + sVar1 * 0x20,d2);
        a1 = extraout_A1;
      }
      psVar4 = (short *)((int)register0x0000003c + -10);
      uVar2 = *(ushort *)((int)register0x0000003c + -8);
      register0x0000003c = (BADSPACEBASE *)((int)register0x0000003c + -6);
      d2 = *puVar3 + 1;
      unaff_D3w = *psVar4 + -1;
    } while (unaff_D3w != -1);
    *a1 = 0xffff;
    puRam0010d926 = a1;
    return;
  }
  paletas_carrega_com_desconto(o,p,in);
  return;
}

/* $004D7E */
void paletas_carrega_lista(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int iVar2;
  ushort *in_A0;
  ushort *in_A1;
  ushort *puVar3;
  
  while( true ) {
    uVar1 = *in_A0;
    if ((short)uVar1 < 0) break;
    *puRam0010d926 = *in_A1;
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
    in_A0 = in_A0 + 1;
    in_A1 = in_A1 + 1;
  }
  *puRam0010d926 = 0xffff;
  return;
}

/* $004DE0 */
void paletas_carrega(Obj *o,Param *p,Entrada *in)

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

/* $00518A */
void paletas_carrega_com_desconto(Obj *o,Param *p,Entrada *in)

{
  short in_D1w;
  ushort unaff_D2w;
  short unaff_D3w;
  u16 *a1;
  u16 *extraout_A1;
  ushort *puVar1;
  short *psVar2;
  
  a1 = puRam0010d926;
  do {
    *(short *)((int)register0x0000003c + -4) = unaff_D3w;
    puVar1 = (ushort *)((int)register0x0000003c + -8);
    *puVar1 = unaff_D2w;
    *(u32 *)((int)register0x0000003c + -0xc) = 0x51a2;
    paleta_desconta_rgb(o,p,in,a1,&UNK_002d77f0 + in_D1w * 0x20,unaff_D2w);
    psVar2 = (short *)((int)register0x0000003c + -6);
    register0x0000003c = (BADSPACEBASE *)((int)register0x0000003c + -4);
    unaff_D2w = *puVar1 + 1;
    unaff_D3w = *psVar2 + -1;
    a1 = extraout_A1;
  } while (unaff_D3w != -1);
  *extraout_A1 = 0xffff;
  puRam0010d926 = extraout_A1;
  return;
}

/* $0051B6 */
void paleta_desconta_rgb(Obj *o,Param *p,Entrada *in,void *a1,void *a2,ushort d2)

{
  u16 extraout_D1w;
  ushort uVar1;
  uint unaff_D4;
  ushort uVar2;
  short sVar3;
  u16 *extraout_A1;
  
  *(ushort *)a1 = d2;
  *(ushort *)a1 = *(ushort *)a1 & 0xff;
  sVar3 = 0xe;
  do {
    a2 = (void *)((int)a2 + 2);
    uVar1 = *(ushort *)a2;
    uVar2 = (ushort)CONCAT31((int3)(unaff_D4 >> 8),*(u8 *)a2);
    cor_para_rgb(o,p,in,uVar1,uVar2);
    d2 = d2 - sRam0010d934;
    if ((short)d2 < 0) {
      d2 = 0;
    }
    else if (0x1f < d2) {
      d2 = 0x1f;
    }
    uVar1 = uVar1 - sRam0010d932;
    if ((short)uVar1 < 0) {
      uVar1 = 0;
    }
    else if (0x1f < uVar1) {
      uVar1 = 0x1f;
    }
    uVar2 = uVar2 - sRam0010d930;
    unaff_D4 = (uint)uVar2;
    if ((short)uVar2 < 0) {
      unaff_D4 = 0;
    }
    else if (0x1f < uVar2) {
      unaff_D4 = 0x1f;
    }
    motor_0050f6(o,p,in,d2,uVar1,(ushort)unaff_D4);
    *extraout_A1 = extraout_D1w;
    sVar3 = sVar3 + -1;
  } while (sVar3 != -1);
  return;
}

/* $005252 */
void motor_005252(Obj *o,Param *p,Entrada *in,void *a1,void *a2,ushort d2)

{
  u16 extraout_D1w;
  ushort uVar1;
  uint unaff_D4;
  ushort uVar2;
  short sVar3;
  u16 *extraout_A1;
  
  *(ushort *)a1 = d2;
  *(ushort *)a1 = *(ushort *)a1 & 0xff;
  sVar3 = 0xe;
  do {
    a2 = (void *)((int)a2 + 2);
    uVar1 = *(ushort *)a2;
    uVar2 = (ushort)CONCAT31((int3)(unaff_D4 >> 8),*(u8 *)a2);
    cor_para_rgb(o,p,in,uVar1,uVar2);
    d2 = d2 - sRam0010d934;
    if ((short)d2 < 0) {
      d2 = 0;
    }
    else if (0x1f < d2) {
      d2 = 0x1f;
    }
    uVar1 = uVar1 - sRam0010d932;
    if ((short)uVar1 < 0) {
      uVar1 = 0;
    }
    else if (0x1f < uVar1) {
      uVar1 = 0x1f;
    }
    uVar2 = uVar2 - sRam0010d930;
    unaff_D4 = (uint)uVar2;
    if ((short)uVar2 < 0) {
      unaff_D4 = 0;
    }
    else if (0x1f < uVar2) {
      unaff_D4 = 0x1f;
    }
    motor_0050f6(o,p,in,d2,uVar1,(ushort)unaff_D4);
    if (sVar3 == 2) {
      *extraout_A1 = 0x4f00;
    }
    else {
      *extraout_A1 = extraout_D1w;
    }
    sVar3 = sVar3 + -1;
  } while (sVar3 != -1);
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

/* $006EC6 */
void motor_006ec6(Obj *o,Param *p,Entrada *in,void *a0,ushort d0)

{
  ushort in_D0u;
  ushort extraout_D0u;
  ushort uVar1;
  ushort uVar2;
  int iVar3;
  int extraout_A0;
  
  cRam0010e4fd = '\0';
  motor_006ee0(o,p,in,a0,in_D0u);
  if (cRam0010e4fd == '\0') {
    cRam0010e4fd = '\x02';
  }
  uVar1 = (extraout_D0u & 0xf0) >> 4;
  uVar2 = (extraout_D0u & 0xf00) >> 8;
  iVar3 = extraout_A0 << 0x10;
  if (cRam0010e4fd == '\x01') {
LAB_00006f52:
    iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),
                     uRam0010e4fa | *(byte *)((short)(extraout_D0u >> 0xc) + 0x7896));
  }
  else {
    iVar3 = CONCAT22((short)extraout_A0,800);
    if (extraout_D0u >> 0xc != 0) {
      cRam0010e4fd = '\x01';
      goto LAB_00006f52;
    }
  }
  Ram003c0000 = iVar3;
  iVar3 = iVar3 + 0x200000;
  if (cRam0010e4fd == '\x01') {
LAB_00006f84:
    iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),uRam0010e4fa | *(byte *)((short)uVar2 + 0x7896));
  }
  else {
    iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),800);
    if (uVar2 != 0) {
      cRam0010e4fd = '\x01';
      goto LAB_00006f84;
    }
  }
  Ram003c0000 = iVar3;
  iVar3 = iVar3 + 0x200000;
  if (cRam0010e4fd == '\0') {
    iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),800);
    if (uVar1 != 0) {
      cRam0010e4fd = '\x01';
      goto LAB_00006fb4;
    }
  }
  else {
LAB_00006fb4:
    iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),uRam0010e4fa | *(byte *)((short)uVar1 + 0x7896));
  }
  Ram003c0000 = iVar3;
  iVar3 = iVar3 + 0x200000;
  if (cRam0010e4fd == '\0') {
    iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),800);
    if ((extraout_D0u & 0xf) == 0) goto LAB_00006ff0;
    cRam0010e4fd = '\x01';
  }
  iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),
                   uRam0010e4fa | *(byte *)((short)(extraout_D0u & 0xf) + 0x7896));
LAB_00006ff0:
  Ram003c0000 = iVar3;
  return;
}

/* $006EE0 */
void motor_006ee0(Obj *o,Param *p,Entrada *in,void *a0,ushort d0)

{
  ushort uVar1;
  ushort uVar2;
  int iVar3;
  
  uVar1 = (d0 & 0xf0) >> 4;
  uVar2 = (d0 & 0xf00) >> 8;
  iVar3 = CONCAT22((short)a0,800);
  if (uVar2 != 0) {
    cRam0010e4fd = '\x01';
    iVar3 = CONCAT22((short)a0,uRam0010e4fa | *(byte *)((short)uVar2 + 0x7896));
  }
  Ram003c0000 = iVar3;
  iVar3 = iVar3 + 0x200000;
  if (cRam0010e4fd == '\0') {
    iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),800);
    if (uVar1 != 0) {
      cRam0010e4fd = '\x01';
      goto LAB_00006fb4;
    }
  }
  else {
LAB_00006fb4:
    iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),uRam0010e4fa | *(byte *)((short)uVar1 + 0x7896));
  }
  Ram003c0000 = iVar3;
  iVar3 = iVar3 + 0x200000;
  if (cRam0010e4fd == '\0') {
    iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),800);
    if ((d0 & 0xf) == 0) goto LAB_00006ff0;
    cRam0010e4fd = '\x01';
  }
  iVar3 = CONCAT22((short)((uint)iVar3 >> 0x10),uRam0010e4fa | *(byte *)((short)(d0 & 0xf) + 0x7896)
                  );
LAB_00006ff0:
  Ram003c0000 = iVar3;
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

/* $0071E8 */
int fix_posicao_para_vram(Obj *o,Param *p,Entrada *in,ushort d0,ushort d1)

{
  ushort in_D0u;
  
  return CONCAT22(in_D0u,d1 + d0 * 0x20 + 0x7002) << 0x10 | (uint)in_D0u;
}

/* $0071F4 */
void fix_apaga_bloco(Obj *o,Param *p,Entrada *in,uint d0,uint d1,ushort d2,ushort d3)

{
  int iVar1;
  int iVar2;
  int iVar3;
  ushort uVar4;
  
  iVar1 = fix_posicao_para_vram(o,p,in,(ushort)d0,(ushort)d1);
  iVar2 = CONCAT22((short)((uint)iVar1 >> 0x10),0xf20);
  iVar1 = 0;
  iVar3 = iVar2;
  uVar4 = d2;
  do {
    do {
      Ram003c0000 = iVar3;
      uVar4 = uVar4 - 1;
      iVar3 = iVar3 + 0x200000;
    } while (uVar4 != 0xffff);
    iVar1 = iVar1 + 0x10000;
    iVar3 = iVar1 + iVar2;
    d3 = d3 - 1;
    uVar4 = d2;
  } while (d3 != 0xffff);
  return;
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
void fix_texto_com_posicao(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  short unaff_D2w;
  short sVar2;
  int in_A0;
  byte *pbVar3;
  byte *a0;
  
  if ((char)bRam0010e4fc < '\0') {
    pbVar3 = (byte *)(in_A0 + 3);
    uRam0010e4fa = (ushort)*(byte *)(in_A0 + 2) << 8;
  }
  else {
    pbVar3 = (byte *)(in_A0 + 3);
    uRam0010e4fa = (ushort)bRam0010e4fc << 0xc | (*(byte *)(in_A0 + 2) & 0xf) << 8;
  }
  do {
    sVar2 = unaff_D2w;
    while( true ) {
      a0 = pbVar3 + 1;
      bVar1 = *pbVar3;
      if ((bVar1 == 0xd) && (*a0 == 10)) break;
      if (bVar1 == 0xfe) {
        sRam0010e4f8 = unaff_D2w;
        texto_8x8(o,p,in,a0);
        return;
      }
      if (bVar1 == 0xff) {
        sRam0010e4f8 = unaff_D2w + 1;
        return;
      }
      Ram003c0000 = CONCAT22(sVar2,uRam0010e4fa | bVar1);
      sVar2 = sVar2 + 0x20;
      pbVar3 = a0;
    }
    pbVar3 = pbVar3 + 2;
    unaff_D2w = unaff_D2w + 1;
  } while( true );
}

/* $007438 */
void texto_grande(Obj *o,Param *p,Entrada *in,void *a0)

{
  byte bVar1;
  uint uVar2;
  short sVar3;
  int iVar4;
  byte *pbVar5;
  byte *a0_00;
  
  sRam0010e4f8 = *(short *)a0;
  if ((char)bRam0010e4fc < '\0') {
    pbVar5 = (byte *)((int)a0 + 3);
    uRam0010e4fa = (*(byte *)((int)a0 + 2) & 0xf0) << 8;
  }
  else {
    uRam0010e4fa = (ushort)bRam0010e4fc << 0xc;
    pbVar5 = (byte *)((int)a0 + 3);
  }
  do {
    sVar3 = sRam0010e4f8;
    while( true ) {
      a0_00 = pbVar5 + 1;
      bVar1 = *pbVar5;
      if ((bVar1 == 0xd) && (*a0_00 == 10)) break;
      if (bVar1 == 0xfe) {
        texto_grande(o,p,in,a0_00);
        return;
      }
      if (bVar1 == 0xff) {
        sRam0010e4f8 = sRam0010e4f8 + 2;
        return;
      }
      uVar2 = CONCAT22(sVar3,uRam0010e4fa | bVar1) | 0x400;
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
      pbVar5 = a0_00;
    }
    pbVar5 = pbVar5 + 2;
    sRam0010e4f8 = sRam0010e4f8 + 2;
  } while( true );
}

/* $007444 */
void texto_grande_em(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  uint uVar2;
  short sVar3;
  short unaff_D2w;
  int iVar4;
  int in_A0;
  byte *pbVar5;
  byte *a0;
  
  if ((char)bRam0010e4fc < '\0') {
    pbVar5 = (byte *)(in_A0 + 3);
    uRam0010e4fa = (*(byte *)(in_A0 + 2) & 0xf0) << 8;
  }
  else {
    uRam0010e4fa = (ushort)bRam0010e4fc << 0xc;
    pbVar5 = (byte *)(in_A0 + 3);
  }
  do {
    sVar3 = unaff_D2w;
    while( true ) {
      a0 = pbVar5 + 1;
      bVar1 = *pbVar5;
      if ((bVar1 == 0xd) && (*a0 == 10)) break;
      if (bVar1 == 0xfe) {
        sRam0010e4f8 = unaff_D2w;
        texto_grande(o,p,in,a0);
        return;
      }
      if (bVar1 == 0xff) {
        sRam0010e4f8 = unaff_D2w + 2;
        return;
      }
      uVar2 = CONCAT22(sVar3,uRam0010e4fa | bVar1) | 0x400;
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
      pbVar5 = a0;
    }
    pbVar5 = pbVar5 + 2;
    unaff_D2w = unaff_D2w + 2;
  } while( true );
}

/* $0074E8 */
void texto_grande_letra(Obj *o,Param *p,Entrada *in)

{
  uint in_D0;
  int iVar1;
  
  if (-1 < (char)bRam0010e4fc) {
    in_D0 = CONCAT22((short)((in_D0 & 0xffff0fff) >> 0x10),
                     (ushort)(bRam0010e4fc & 0xf) << 0xc | (ushort)(in_D0 & 0xffff0fff));
  }
  Ram003c0000 = in_D0;
  iVar1 = CONCAT22((short)(in_D0 + 0x10000 >> 0x10),(short)(in_D0 + 0x10000) + 0x100);
  Ram003c0000 = iVar1;
  iVar1 = iVar1 + 0x1f0000;
  iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + 0x100);
  Ram003c0000 = iVar1;
  iVar1 = iVar1 + 0x10000;
  Ram003c0000 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + 0x100);
  return;
}

/* $007540 */
int fix_digito_2x4(Obj *o,Param *p,Entrada *in,uint d0)

{
  int iVar1;
  
  Ram003c0000 = d0;
  iVar1 = CONCAT22((short)(d0 + 0x10000 >> 0x10),(short)(d0 + 0x10000) + 0x10);
  Ram003c0000 = iVar1;
  iVar1 = iVar1 + 0x10000;
  iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + 0x10);
  Ram003c0000 = iVar1;
  iVar1 = iVar1 + 0x10000;
  iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + 0x10);
  Ram003c0000 = iVar1;
  iVar1 = iVar1 + 0x1d0000;
  iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + -0x2f);
  Ram003c0000 = iVar1;
  iVar1 = iVar1 + 0x10000;
  iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + 0x10);
  Ram003c0000 = iVar1;
  iVar1 = iVar1 + 0x10000;
  iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + 0x10);
  Ram003c0000 = iVar1;
  iVar1 = iVar1 + 0x10000;
  iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + 0x10);
  Ram003c0000 = iVar1;
  return iVar1;
}

/* $0075B8 */
void texto_8x16(Obj *o,Param *p,Entrada *in,void *a0)

{
  byte bVar1;
  int iVar2;
  short sVar3;
  byte *pbVar4;
  byte *a0_00;
  
  sRam0010e4f8 = *(short *)a0;
  if ((char)bRam0010e4fc < '\0') {
    pbVar4 = (byte *)((int)a0 + 3);
    uRam0010e4fa = (ushort)*(byte *)((int)a0 + 2) << 8;
  }
  else {
    pbVar4 = (byte *)((int)a0 + 3);
    uRam0010e4fa = (ushort)bRam0010e4fc << 0xc | (*(byte *)((int)a0 + 2) & 0xf) << 8;
  }
  do {
    sVar3 = sRam0010e4f8;
    while( true ) {
      a0_00 = pbVar4 + 1;
      bVar1 = *pbVar4;
      if ((bVar1 == 0xd) && (*a0_00 == 10)) break;
      if (bVar1 == 0xfe) {
        texto_8x16(o,p,in,a0_00);
        return;
      }
      if (bVar1 == 0xff) {
        sRam0010e4f8 = sRam0010e4f8 + 2;
        return;
      }
      iVar2 = CONCAT22(sVar3,uRam0010e4fa | bVar1);
      Ram003c0000 = iVar2;
      iVar2 = iVar2 + 0x10000;
      sVar3 = (short)((uint)iVar2 >> 0x10);
      Ram003c0000 = CONCAT22(sVar3,(short)iVar2 + 0x100);
      sVar3 = sVar3 + 0x1f;
      pbVar4 = a0_00;
    }
    pbVar4 = pbVar4 + 2;
    sRam0010e4f8 = sRam0010e4f8 + 2;
  } while( true );
}

/* $0075C4 */
void texto_8x16_em(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  int iVar2;
  short sVar3;
  short unaff_D2w;
  int in_A0;
  byte *pbVar4;
  byte *a0;
  
  if ((char)bRam0010e4fc < '\0') {
    pbVar4 = (byte *)(in_A0 + 3);
    uRam0010e4fa = (ushort)*(byte *)(in_A0 + 2) << 8;
  }
  else {
    pbVar4 = (byte *)(in_A0 + 3);
    uRam0010e4fa = (ushort)bRam0010e4fc << 0xc | (*(byte *)(in_A0 + 2) & 0xf) << 8;
  }
  do {
    sVar3 = unaff_D2w;
    while( true ) {
      a0 = pbVar4 + 1;
      bVar1 = *pbVar4;
      if ((bVar1 == 0xd) && (*a0 == 10)) break;
      if (bVar1 == 0xfe) {
        sRam0010e4f8 = unaff_D2w;
        texto_8x16(o,p,in,a0);
        return;
      }
      if (bVar1 == 0xff) {
        sRam0010e4f8 = unaff_D2w + 2;
        return;
      }
      iVar2 = CONCAT22(sVar3,uRam0010e4fa | bVar1);
      Ram003c0000 = iVar2;
      iVar2 = iVar2 + 0x10000;
      sVar3 = (short)((uint)iVar2 >> 0x10);
      Ram003c0000 = CONCAT22(sVar3,(short)iVar2 + 0x100);
      sVar3 = sVar3 + 0x1f;
      pbVar4 = a0;
    }
    pbVar4 = pbVar4 + 2;
    unaff_D2w = unaff_D2w + 2;
  } while( true );
}

/* $00764A */
void motor_00764a(Obj *o,Param *p,Entrada *in,uint d0)

{
  Ram003c0000 = d0;
  Ram003c0000 = CONCAT22((short)(d0 + 0x10000 >> 0x10),(short)(d0 + 0x10000) + 0x100);
  return;
}

/* $0076AC */
void fix_numero(Obj *o,Param *p,Entrada *in,ushort d1,uint d2)

{
  ushort uVar1;
  
  uVar1 = (ushort)bRam0010e4fc;
  if ((char)bRam0010e4fc < '\0') {
    uVar1 = 0;
  }
  Ram003c0000 = CONCAT31((int3)(CONCAT22((short)d2,uVar1 * 0x1000 + 0x300) >> 8),
                         *(u8 *)((short)(d1 & 0xf) + 0x7896));
  return;
}

/* $0076E0 */
void frase_escreve(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  short extraout_D0w;
  short extraout_D0w_00;
  short sVar2;
  
  if (cRam001000ce == '\0') {
    frase_escreve_japones(o,p,in);
    sVar2 = extraout_D0w_00;
  }
  else {
    frase_escreve_letras(o,p,in);
    sVar2 = extraout_D0w;
  }
  if (sVar2 != 0) {
    return;
  }
  uVar1 = Ram003c0006;
  if (((uVar1 & 8) != 0) && ((ushort)((ushort)bRam0010008f % 5) == 0)) {
    if (cRam001000ce == '\0') {
      frase_escreve_japones(o,p,in);
    }
    else {
      frase_escreve_letras(o,p,in);
    }
  }
  return;
}

/* $007726 */
void frase_escreve_japones(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  u16 uVar2;
  char cVar3;
  int iVar4;
  short sVar5;
  int *piVar6;
  int *extraout_A0;
  short *psVar7;
  short *psVar8;
  short *extraout_A1;
  
  cVar3 = o->field_0xc9;
  o->field_0xc9 = cVar3 + -1;
  if (cVar3 == '\0') {
    piVar6 = (int *)&DAT_003c0000;
    sVar5 = *(short *)&o->field_0xc6 + -1;
    psVar7 = *(short **)&o->acao_e;
    do {
      while( true ) {
        while( true ) {
          psVar8 = psVar7 + 1;
          sVar1 = *psVar7;
          iVar4 = CONCAT22(*(short *)&o->field_0xd0 + *(short *)&o->field_0xcc + o->char_id,sVar1);
          if (sVar1 == -1) {
            return;
          }
          psVar7 = psVar8;
          if (sVar1 != 0xd) break;
          *(short *)&o->field_0xcc = *(short *)&o->field_0xca << 6;
          *(short *)&o->field_0xd0 = *(short *)&o->field_0xd0 + 2;
        }
        if (sVar1 != -2) break;
        *(short *)&o->field_0xcc = *(short *)&o->field_0xca << 6;
        *(short *)&o->field_0xd0 = *(short *)&o->field_0xce * 2;
        motor_007abe(o,p,in);
        piVar6 = extraout_A0;
        psVar7 = extraout_A1;
      }
      uVar2 = *(u16 *)&o->field_0x30;
      *piVar6 = iVar4;
      *piVar6 = CONCAT22((short)((uint)(iVar4 + 0x10000) >> 0x10),uVar2);
      *(short *)&o->field_0xcc = *(short *)&o->field_0xcc + 0x40;
      sVar5 = sVar5 + -1;
    } while (sVar5 != -1);
    *(short **)&o->acao_e = psVar8;
    o->field_0xc9 = o->field_0xc8;
    if ((*psVar8 == -2) || (*psVar8 == -1)) {
      o->field_0xc9 = o->field_0xc8 << 4;
    }
  }
  return;
}

/* $0077D4 */
void frase_escreve_letras(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  char cVar2;
  u16 uVar3;
  int iVar4;
  u16 extraout_D1u;
  short sVar5;
  int *extraout_A0;
  byte *extraout_A1;
  byte *pbVar6;
  
  cVar2 = o->field_0xc9;
  o->field_0xc9 = cVar2 + -1;
  if (cVar2 == '\0') {
    sVar5 = *(short *)&o->field_0xc6 + -1;
    do {
      while( true ) {
        while( true ) {
          iVar4 = fix_posicao_para_vram(o,p,in,*(ushort *)&o->field_0xcc,*(ushort *)&o->field_0xd0);
          pbVar6 = extraout_A1 + 1;
          bVar1 = *extraout_A1;
          if (bVar1 == 0xff) {
            return;
          }
          if (bVar1 != 0xd) break;
          *(u16 *)&o->field_0xcc = *(u16 *)&o->field_0xca;
          *(short *)&o->field_0xd0 = *(short *)&o->field_0xd0 + 2;
        }
        uVar3 = (u16)((uint)iVar4 >> 0x10);
        if (bVar1 != 0xfe) break;
        fix_apaga_bloco(o,p,in,CONCAT22(uVar3,*(u16 *)&o->field_0xca),
                        CONCAT22(extraout_D1u,*(u16 *)&o->field_0xce),
                        (*(short *)&o->field_0xcc - *(short *)&o->field_0xca) + 1,
                        (*(short *)&o->field_0xd0 - *(short *)&o->field_0xce) + 1);
        *(u16 *)&o->field_0xcc = *(u16 *)&o->field_0xca;
        o->field_0xd0 = o->field_0xce;
        o->cont_flags = o->field_0xcf;
      }
      iVar4 = CONCAT22(uVar3,*(ushort *)&o->field_0x30 | (ushort)bVar1);
      *extraout_A0 = iVar4;
      *extraout_A0 = iVar4 + 0x10100;
      *(short *)&o->field_0xcc = *(short *)&o->field_0xcc + 1;
      sVar5 = sVar5 + -1;
    } while (sVar5 != -1);
    *(byte **)&o->acao_e = pbVar6;
    o->field_0xc9 = o->field_0xc8;
    if ((*pbVar6 == 0xfe) || (*pbVar6 == 0xff)) {
      o->field_0xc9 = o->field_0xc8 << 4;
    }
  }
  return;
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

/* $007ABE */
void motor_007abe(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  short sVar2;
  short sVar3;
  
  uVar1 = o->char_id;
  sVar2 = o->acao_ant - 1;
  Ram003c0004 = 1;
  do {
    Ram003c0000 = uVar1;
    sVar3 = 0x1f;
    do {
      Ram003c0002 = 0;
      Ram003c0002 = 0;
      sVar3 = sVar3 + -1;
    } while (sVar3 != -1);
    uVar1 = uVar1 + 0x40;
    sVar2 = sVar2 + -1;
  } while (sVar2 != -1);
  return;
}

/* $007AF8 */
void camada_cria(Obj *o,Param *p,Entrada *in)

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
void camada_reserva_sprites(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  ushort in_D0w;
  ushort uVar2;
  short sVar3;
  ushort in_D1w;
  u16 *in_A0;
  
  o->char_id = in_D0w;
  o->acao_ant = in_D1w;
  uVar2 = in_D0w >> 6;
  *(ushort *)&o->field_0x76 = uVar2 + 0x8000;
  o->anim_off = uVar2 + 0x8200;
  o->acao = uVar2 + 0x8400;
  uVar1 = *in_A0;
  o->dur_resta = (char)((ushort)uVar1 >> 8);
  o->retardo = (char)uVar1;
  uVar1 = in_A0[1];
  o->quadro_flags = (char)((ushort)uVar1 >> 8);
  o->quadro_evento = (char)uVar1;
  sVar3 = in_A0[2] * 0x10;
  *(short *)&o->x = sVar3;
  *(short *)&o->field_0x8a = sVar3 + -0x10;
  *(short *)&o->field_0x88 = sVar3 + 0x150;
  sVar3 = in_A0[3] * 0x10;
  *(short *)&o->field_0x1c = sVar3;
  *(short *)&o->field_0x8c = sVar3 + -0x10;
  o->altura = 0;
  *(short *)&o->field_0x8e = sVar3 + 0x110;
  *(u16 **)&o->elemento = in_A0 + 4;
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
void camada_posiciona(Obj *o,Param *p,Entrada *in)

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
void camada_zoom(Obj *o,Param *p,Entrada *in)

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

/* $0296D6 */
void camada_apaga_tiles(Obj *o,Param *p,Entrada *in)

{
  int in_D0;
  int iVar1;
  short in_D1w;
  short unaff_D2w;
  short sVar2;
  
  iVar1 = in_D0 << 0x10;
  sVar2 = unaff_D2w;
  do {
    do {
      Ram003c0000 = iVar1;
      Ram003c0000 = iVar1 + 0x10000;
      iVar1 = iVar1 + 0x20000;
      sVar2 = sVar2 + -1;
    } while (sVar2 != -1);
    in_D1w = in_D1w + -1;
    sVar2 = unaff_D2w;
  } while (in_D1w != -1);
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

/* $02D914 */
void camada_envia_tiles(Obj *o,Param *p,Entrada *in)

{
  Rotina **ppRVar1;
  short in_D0w;
  short unaff_D2w;
  short unaff_D4w;
  short sVar2;
  Obj *pOVar3;
  
  pOVar3 = o->pai;
  Ram003c0004 = 1;
  do {
    Ram003c0000 = in_D0w;
    sVar2 = unaff_D2w;
    do {
      ppRVar1 = &pOVar3->rotina;
      Ram003c0002 = *(u16 *)&pOVar3->rotina;
      pOVar3 = (Obj *)&pOVar3->prox;
      Ram003c0002 = (*(ushort *)&o->field_0x30 & 0xff00) + *(short *)((int)ppRVar1 + 2);
      sVar2 = sVar2 + -1;
    } while (sVar2 != -1);
    in_D0w = in_D0w + 0x40;
    unaff_D4w = unaff_D4w + -1;
  } while (unaff_D4w != -1);
  return;
}

/* $030628 */
void motor_030628(Obj *o,Param *p,Entrada *in)

{
  u16 unaff_D2w;
  
  if (cRam0010a83e < '\0') {
    return;
  }
  cRam0010a78b = cRam0010a78b + '\x01';
  relogio_desenha((Obj *)0x108500,p,in,CONCAT11((char)((ushort)unaff_D2w >> 8),uRam0010a83a));
  relogio_conta((Obj *)0x108500,p,in);
  hud_atualiza_p1_e_p2((Obj *)0x108500,p,in);
  nomes_troca((Obj *)0x108500,p,in);
  cRam0010a78b = cRam0010a78b + -1;
  return;
}

/* $030656 */
void relogio_conta(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte bVar2;
  u8 uVar3;
  char cVar4;
  
  if ((char)bRam0010a83d < '\0') {
    return;
  }
  if (((bRam0010a83d & 4) == 0) && ((bRam00100000 & 4) != 0)) {
    return;
  }
  cVar4 = cRam0010a83b == '\0';
  cRam0010a83b = cRam0010a83b + -1;
  if (cRam0010a83b != '\0') {
    return;
  }
  if (((bRam0010a83d & 4) != 0) && (cVar4 = bRam0010ecc8 < 5, bRam0010ecc8 != 5)) {
    play_sound(o,p,in,0x20);
  }
  uVar3 = bcdAdjust((cRam0010a83a + -1) - cVar4);
  if (-1 < cRam0010a83a) {
    cRam0010a83a = uVar3;
    cRam0010a83b = uRam0010a83c;
    if ((bRam0010a83d & 4) != 0) {
      cRam0010a83b = 1;
    }
    return;
  }
  bRam0010a840 = bRam0010a840 | 0x80;
  bRam0010a841 = bRam0010a841 | 3;
  bVar1 = bRam0010a83d | 0x80;
  cRam0010a83a = 0;
  bRam0010a786 = bRam0010a786 & 0xfd;
  if (sRam0010ecc2 == 0) {
    sRam0010ecc2 = 300;
  }
  bVar2 = bRam0010a83d & 4;
  bRam0010a83d = bVar1;
  if (bVar2 == 0) {
    play_sound(o,p,in,0x1b);
  }
  return;
}

/* $0306F0 */
void relogio_desenha(Obj *o,Param *p,Entrada *in,ushort d2)

{
  u16 uVar1;
  
  if (cRam0010ecca != '\0') {
    if (cRam0010eccf == '\0') {
      Ram003c0000 = 0x72448c4d;
      Ram003c0000 = 0x72458c5d;
    }
    if (cRam0010ecd0 == '\0') {
      Ram003c0000 = 0x72a46b4d;
      Ram003c0000 = 0x72a56b5d;
    }
    return;
  }
  if (cRam0010ecc8 != '\x05') {
    uVar1 = 0xe800;
    if (((bRam0010a83d & 4) == 0) && (bRam0010a83a < 0x11)) {
      if ((bRam0010008f & 3) == 0) {
        bRam0010a83d = bRam0010a83d ^ 2;
      }
      if ((bRam0010a83d & 2) != 0) {
        uVar1 = 0x800;
      }
    }
    fix_digito_2x4(o,p,in,CONCAT31((int3)(CONCAT22(0x7243,uVar1) >> 8),
                                   *(u8 *)((short)(d2 >> 4 & 0xf) + 0x307bc)));
    fix_digito_2x4(o,p,in,CONCAT31((int3)(CONCAT22(0x7283,uVar1) >> 8),
                                   *(u8 *)((short)(d2 & 0xf) + 0x307c6)));
    return;
  }
  uRam0010e4fc = 0xff;
  fix_texto_com_posicao(o,p,in);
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

/* $032F20 */
void motor_032f20(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  int iVar2;
  byte bVar3;
  ushort uVar4;
  uint extraout_D0;
  u8 *extraout_A0;
  byte *extraout_A0_00;
  byte *extraout_A0_01;
  byte *extraout_A1;
  byte *pbVar5;
  void *a1;
  void *a1_00;
  Obj *o_00;
  bool bVar6;
  
  if ((char)o->cpu < '\0') {
    if (bRam0010ec35 == 3) {
      return;
    }
    if (bRam0010a7eb != 0xc) {
      uRam0010ebf0 = uRam0010ebf0 | (ushort)(1 << (bRam0010a7ea & 0x1f));
    }
    if ((bRam0010a849 != 7) && (0xc < bRam0010a7eb)) {
      uRam00108500 = 0x87f18;
      return;
    }
    uRam0010a796 = uRam0010a796 | 1 << (bRam0010a7eb & 0x1f);
    comum_marca_bit(o,p,in,(void *)0x10ebe8,
                    (uint)*(byte *)(sRam000b4c4e + 0xb4c4e +
                                   (int)*(short *)(sRam000b4c4e + 0xb4c4e +
                                                  (int)(short)((ushort)bRam0010a7eb * 2))));
    comum_marca_bit(o,p,in,a1,(uint)*extraout_A0_00);
    comum_marca_bit(o,p,in,a1_00,(uint)*extraout_A0_01);
    bRam0010ebe6 = bRam0010ebe6 & 0x3f;
    if (((bRam0010a849 != 7) && (bRam0010a849 != 6)) && (bRam0010a849 != 8)) {
      conta_times_vencidos(o,p,in);
    }
  }
  else {
    if ((bRam0010a849 != 7) && ((bRam0010a849 & 2) != 0)) {
      motor_029ace(o,p,in);
      if (bRam0010a849 != 0xb) {
        uRam00108500 = 0x273a6;
        return;
      }
      goto LAB_00033132;
    }
    uVar4 = (ushort)(o->cpu & 1);
    puVar1 = &DAT_0010fdb6 + (short)uVar4;
    *puVar1 = 0;
    if (((DAT_0010fd8b != '\0') && (*puVar1 = 2, DAT_0010fd82 == '\0')) &&
       (*(char *)((short)uVar4 + 0x10a816) == '\0')) {
      *puVar1 = 3;
    }
    bRam0010ed1b = bRam0010a7f2;
    bRam0010a7f2 = bRam0010a7f2 & ~('\x01' << (o->cpu & 1));
    if ((char)o->oponente->cpu < '\0') {
      uRam0010a784 = 3;
      if (((bRam0010a849 != 7) || ((bRam0010ebf2 & 1) == 0)) &&
         (((DAT_0010fd82 != '\0' || (sRam0010a816 != 0)) && (DAT_0010fd8b != '\0')))) {
        comum_nada(o->oponente,p,in);
        uRam0010a790 = 0;
        uRam0010a791 = 0;
        uRam00108500 = 0x8a55c;
        return;
      }
      uRam00108500 = 0x8a4bc;
      return;
    }
    comum_lado_do_contador(o,p,in);
    *extraout_A0 = 0;
    bRam0010a818 = 0;
    uRam0010a819 = 0;
    uVar4 = (ushort)iRam0010daec;
    iVar2 = iRam0010daec;
    if ((o->cpu & 1) != 0) {
      uVar4 = (ushort)iRam0010daf0;
      iVar2 = iRam0010daf0;
    }
    bVar6 = iVar2 < 0;
    motor_00329e(o,p,in,uVar4);
    pbVar5 = extraout_A1;
    if (!bVar6) {
      bRam0010a818 = bRam0010a818 | '\x01' << ((byte)((o->cpu & 0x7f) + 3) & 7);
      motor_08b6ba(o,p,in);
      pbVar5 = (byte *)0x10a819;
    }
    uRam0010a81a = 6;
    if ((o->cpu & 1) != 0) {
      uRam0010a81a = 0x17;
    }
    uRam0010a81c = 1;
    bRam0010a826 = o->cpu;
    uRam0010a820 = 9;
    uRam0010a821 = 0x3c;
    pORam0010a822 = o;
    if (((DAT_0010fd8b != '\0') && (*pbVar5 = *pbVar5 | 1, DAT_0010fd82 == '\0')) &&
       (*(char *)((short)(ushort)(o->cpu & 0x7f) + 0x10a816) == '\0')) {
      *pbVar5 = *pbVar5 | 2;
    }
  }
  if (bRam0010a849 != 0xb) {
    o_00 = (Obj *)0x108100;
    if ((bRam0010ec35 & 1) == 0) {
      o_00 = (Obj *)0x108300;
    }
    bVar3 = o_00->cpu & 1;
    bRam0010ebe7 = bRam0010ebe7 & ~('\x01' << bVar3) & ~('\x01' << bVar3 + 2);
    if (pcRam00108536 != winner_entrada) {
      limpa_objetos(o_00,p,in);
      func_0x00c004c8();
      desliga_planos(o_00,p,in);
    }
    uRam00108500 = 0x274e0;
    return;
  }
LAB_00033132:
  uRam00108500 = 0x8a4bc;
  motor_001ce8(o,p,in);
  if ((extraout_D0 & 1) != 0) {
    DAT_0010fdb6 = 3;
  }
  if ((extraout_D0 & 2) != 0) {
    DAT_0010fdb7 = 3;
  }
  return;
}

/* $033162 */
void comum_lado_do_contador(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $033174 */
void comum_nada(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $033290 */
void comum_marca_bit(Obj *o,Param *p,Entrada *in,void *a1,uint d2)

{
  byte bVar1;
  
  bVar1 = (char)d2 - 0x20;
  if ((char)bVar1 < '\0') {
    *(uint *)a1 = *(uint *)a1 | 1 << (d2 & 0x1f);
  }
  else {
    *(uint *)((int)a1 + 4) = *(uint *)((int)a1 + 4) | 1 << (bVar1 & 0x1f);
  }
  return;
}

/* $0333DC */
void nomes_troca(Obj *o,Param *p,Entrada *in)

{
  if (uRam00108170 != uRam00108256) {
    uRam0010e4fc = 2;
    nome_do_lutador(o,p,in,uRam00108170);
    uRam0010e4fc = 0xff;
    uRam00108256 = uRam00108170;
  }
  if (uRam00108370 != uRam00108456) {
    uRam0010e4fc = 3;
    nome_do_lutador(o,p,in,uRam00108370);
    uRam0010e4fc = 0xff;
    uRam00108456 = uRam00108370;
  }
  return;
}

/* $033430 */
void nome_do_lutador(Obj *o,Param *p,Entrada *in,ushort d0)

{
  fix_texto_com_posicao(o,p,in);
  return;
}

/* $033444 */
void hud_atualiza_p1_e_p2(Obj *o,Param *p,Entrada *in)

{
  u16 uVar2;
  undefined *puVar1;
  short sVar3;
  byte extraout_D0b;
  ushort uVar5;
  int iVar4;
  u32 unaff_D2;
  uint uVar6;
  ushort uVar7;
  short sVar8;
  byte bVar9;
  u16 uVar10;
  byte bVar11;
  void *a0;
  char *pcVar12;
  u8 *puVar13;
  int iVar14;
  u8 *puVar15;
  byte *pbVar16;
  short *psVar17;
  ushort *puVar18;
  u16 *puVar19;
  short *psVar20;
  
  hud_atualiza_um_lado((Obj *)0x108100,p,in,(void *)0x10ecd1);
  if (cRam0010ecd2 == '\0') {
    if ((cRam001084ec != '\x02') || (cRam0010a849 == '\x06')) {
      if ((-1 < (char)bRam00108452) &&
         (bRam00108452 = bRam00108452 - 1, (int)((uint)bRam00108452 << 0x18) < 0)) {
        bRam00108453 = bRam00108453 & 0xef | 0x10;
      }
      iVar14 = 0x335f2;
      if (bRam001084d5 == 0) {
        iVar14 = 0x3360e;
      }
                    /* WARNING: Could not recover jumptable at 0x000334b4. Too many branches */
                    /* WARNING: Treating indirect jump as call */
      (**(code **)(iVar14 + (short)((ushort)bRam0010844d << 2)))();
      return;
    }
    if (sRam001083e8 != sRam0010844e) {
      sRam0010844e = sRam001083e8;
      power_painel_adv_ex((Obj *)0x108300,p,in);
      sVar8 = 10;
      if ((bRam00108470 & 1) == 0) {
        uVar2 = 0x703b;
        puVar15 = (u8 *)0x335c6;
        uVar10 = 0x6c00;
        if (bRam001084d5 != 0) {
          uVar10 = 0x6e00;
          puVar15 = (u8 *)0x335dc;
        }
      }
      else {
        uVar2 = 0x739b;
        puVar15 = (u8 *)0x335d1;
        uVar10 = 0x8c00;
        if (bRam001084d5 != 0) {
          puVar15 = (u8 *)0x335e7;
          uVar10 = 0x8e00;
        }
      }
      puVar1 = (undefined *)CONCAT22(uVar2,uVar10);
      do {
        iVar14 = CONCAT31((int3)((uint)puVar1 >> 8),*puVar15);
        Ram003c0000 = iVar14;
        Ram003c0000 = iVar14 + 0x10010;
        puVar1 = &UNK_00200010 + iVar14;
        sVar8 = sVar8 + -1;
        puVar15 = puVar15 + 1;
      } while (sVar8 != -1);
      if (bRam001084d5 == 0) {
        uVar2 = 0x717b;
        uVar10 = 0x58ac;
        if ((bRam00108470 & 1) != 0) {
          uVar2 = 0x739b;
          uVar10 = 0x58ad;
        }
        Ram003c0000 = CONCAT22(uVar2,uVar10);
        Ram003c0000 = CONCAT22(uVar2,uVar10) + 0x10010;
        uVar2 = 0x703b;
        uVar10 = 0x5cca;
        if ((bRam00108470 & 1) != 0) {
          uVar2 = 0x74bb;
          uVar10 = 0x5ce8;
        }
        iVar14 = CONCAT22(uVar2,uVar10);
        Ram003c0000 = iVar14;
        Ram003c0000 = iVar14 + 0x10010;
        Ram003c0000 = &UNK_00200001 + iVar14;
        Ram003c0000 = &UNK_00210011 + iVar14;
      }
    }
  }
  marcas_de_vitoria((Obj *)0x108300,p,in);
  uVar5 = uRam0010840a;
  if (cRam0010a7f2 == '\x03') {
    if (uRam0010840a != uRam0010840c) {
      uRam0010840c = uRam0010840a;
      uVar7 = (ushort)((uint)unaff_D2 >> 0x10);
      if ((bRam00108470 & 1) == 0) {
        uVar6 = CONCAT22(uVar7,0x70a3);
        uRam0010e4fc = 2;
        if (uRam0010840a == 0) {
          fix_texto_com_posicao((Obj *)0x108300,p,in);
        }
        else {
          fix_texto_com_posicao((Obj *)0x108300,p,in);
          if ((uVar5 & 0xf00) != 0) {
            fix_numero((Obj *)0x108300,p,in,(uVar5 & 0xf00) >> 8,uVar6);
            uVar6 = uVar6 << 0x10 | (uint)uVar7;
          }
          fix_numero((Obj *)0x108300,p,in,(uVar5 & 0xff) >> 4,uVar6);
          fix_numero((Obj *)0x108300,p,in,uVar5 & 0xf,uVar6 << 0x10 | uVar6 >> 0x10);
        }
      }
      else {
        uVar6 = CONCAT22(uVar7,0x72c3);
        uRam0010e4fc = 3;
        if (uRam0010840a == 0) {
          fix_texto_com_posicao((Obj *)0x108300,p,in);
        }
        else {
          fix_texto_com_posicao((Obj *)0x108300,p,in);
          if ((uVar5 & 0xf00) != 0) {
            fix_numero((Obj *)0x108300,p,in,(uVar5 & 0xf00) >> 8,uVar6);
            uVar6 = uVar6 << 0x10 | (uint)uVar7;
          }
          fix_numero((Obj *)0x108300,p,in,(uVar5 & 0xff) >> 4,uVar6);
          fix_numero((Obj *)0x108300,p,in,uVar5 & 0xf,uVar6 << 0x10 | uVar6 >> 0x10);
        }
      }
      uRam0010e4fc = 0xff;
    }
  }
  else if (cRam0010a849 == '\a') {
    pontos_ou_challenger((Obj *)0x108300,p,in);
  }
  else if ((cRam0010a849 != '\x06') && (iRam001083fc != iRam00108400)) {
    iRam00108400 = iRam001083fc;
    if (-1 < (char)bRam00108470) {
      if ((bRam00108470 & 1) == 0) {
        uRam0010e4fc = 2;
        fix_texto_com_posicao((Obj *)0x108300,p,in);
        uRam0010e4fc = 0xff;
      }
      else {
        uRam0010e4fc = 3;
        fix_texto_com_posicao((Obj *)0x108300,p,in);
        uRam0010e4fc = 0xff;
      }
    }
    a0 = (void *)0x7143;
    uRam0010e4fa = 0x2300;
    if ((bRam00108470 & 1) != 0) {
      a0 = (void *)0x7383;
      uRam0010e4fa = 0x3300;
    }
    if (-1 < (char)bRam00108470) {
      motor_006ec6((Obj *)0x108300,p,in,a0,(ushort)iRam00108400);
    }
  }
  iVar14 = 0xb6970;
  psVar17 = (short *)0x10ec42;
  if ((bRam00108470 & 1) != 0) {
    iVar14 = 0xb6f2e;
    psVar17 = (short *)0x10ec80;
  }
  if (((ushort)(uRam0010843a + sRam00108438) != sRam00108450) && (*psVar17 == 0)) {
    uVar5 = uRam0010843a + sRam00108438;
    if ((int)((uint)uVar5 << 0x10) < 0) {
      uVar5 = 0x68;
    }
    else if (0x67 < (short)uVar5) {
      uVar5 = 0x67;
    }
    pbVar16 = (byte *)((short)(uVar5 * 0xe) + iVar14);
    psVar17 = (short *)0x10ec46;
    psVar20 = (short *)0x10ec64;
    uVar5 = 0x70;
    if ((bRam00108470 & 1) != 0) {
      psVar17 = (short *)0x10ec82;
      psVar20 = (short *)0x10eca0;
      uVar5 = 0x90;
    }
    sVar8 = 0xc;
    uVar7 = (ushort)*pbVar16;
    if ((bRam001084d5 != 0) && (sRam00108438 < 0x11)) {
      uVar7 = uVar5 | uVar7 & 0xf;
    }
    sVar3 = uVar7 << 8;
    sRam00108450 = uRam0010843a + sRam00108438;
    do {
      pbVar16 = pbVar16 + 1;
      sVar3 = CONCAT11((char)((ushort)sVar3 >> 8),*pbVar16);
      *psVar17 = sVar3;
      sVar3 = sVar3 + 0x10;
      *psVar20 = sVar3;
      sVar8 = sVar8 + -1;
      psVar17 = psVar17 + 1;
      psVar20 = psVar20 + 1;
    } while (sVar8 != -1);
    if ((-1 < sRam00108438) && (sRam00108438 != 0)) {
      uVar5 = (ushort)(sRam00108438 - 1U) >> 3;
      psVar17 = (short *)0x10ec82;
      psVar20 = (short *)0x10eca0;
      pbVar16 = (byte *)0xb7588;
      bVar9 = 0x90;
      if ((bRam00108470 & 1) == 0) {
        sVar8 = (ushort)*(byte *)((short)uVar5 + 0x344e8) * 2;
        psVar17 = (short *)(sVar8 + 0x10ec46);
        psVar20 = (short *)(sVar8 + 0x10ec64);
        pbVar16 = *(byte **)((short)(uVar5 * 4) + 0xb74ec);
        bVar9 = 0x70;
      }
      uVar7 = (ushort)*pbVar16;
      if ((bRam001084d5 != 0) && (sRam00108438 < 0x11)) {
        uVar7 = (ushort)(bVar9 | *pbVar16 & 0xf);
      }
      sVar8 = uVar7 << 8;
      do {
        pbVar16 = pbVar16 + 1;
        sVar8 = CONCAT11((char)((ushort)sVar8 >> 8),*pbVar16);
        *psVar17 = sVar8;
        sVar8 = sVar8 + 0x10;
        *psVar20 = sVar8;
        uVar5 = uVar5 - 1;
        psVar17 = psVar17 + 1;
        psVar20 = psVar20 + 1;
      } while (uVar5 != 0xffff);
      if ((sRam00108438 != 0x67) && (-1 < sRam00108438)) {
        uVar5 = sRam00108438 + 1U & 7;
        if (uVar5 != 0) {
          sVar8 = uVar5 - 1;
          uVar5 = (ushort)(sRam00108438 + 1U) >> 3;
          sVar3 = (ushort)*(byte *)((short)uVar5 + 0x344f5) * 2;
          psVar17 = (short *)(sVar3 + 0x10ec82);
          psVar20 = (short *)(sVar3 + 0x10eca0);
          bVar9 = 0x8c;
          bVar11 = 0x90;
          if ((bRam00108470 & 1) == 0) {
            sVar3 = (ushort)*(byte *)((short)uVar5 + 0x344e8) * 2;
            psVar17 = (short *)(sVar3 + 0x10ec46);
            psVar20 = (short *)(sVar3 + 0x10ec64);
            bVar9 = 0x6b;
            bVar11 = 0x70;
          }
          uVar7 = (ushort)*(byte *)(sVar8 + 0x34502);
          uVar5 = uRam0010843a;
          if ((short)uVar7 < (short)uRam0010843a) {
            uVar5 = uVar7;
          }
          if ((bRam001084d5 != 0) && (sRam00108438 < 0x11)) {
            bVar9 = bVar11 | bVar9 & 0xf;
          }
          sVar8 = CONCAT11(bVar9,*(u8 *)
                                  ((int)(short)uVar5 + *(int *)((short)(sVar8 * 4) + 0x3450a)));
          *psVar17 = sVar8;
          *psVar20 = sVar8 + 0x10;
        }
      }
    }
    puVar18 = (ushort *)0x10ec9c;
    psVar17 = (short *)0x10ecba;
    uVar5 = 0x8c4d;
    uVar7 = 0x9000;
    if ((bRam00108470 & 1) == 0) {
      puVar18 = (ushort *)0x10ec44;
      psVar17 = (short *)0x10ec62;
      uVar5 = 0x6b4d;
      uVar7 = 0x7000;
    }
    if ((bRam001084d5 != 0) && (sRam00108438 < 0x11)) {
      uVar5 = uVar7 | uVar5 & 0xfff;
    }
    *puVar18 = uVar5;
    *psVar17 = uVar5 + 0x10;
    p = (Param *)0x10eccf;
    puVar19 = (u16 *)0x10ec42;
    if ((bRam00108470 & 1) != 0) {
      puVar19 = (u16 *)0x10ec80;
      p = (Param *)0x10ecd0;
    }
    *puVar19 = 0;
    if (*(char *)&p->andar_vel == '\0') {
      *puVar19 = 0xffff;
    }
  }
  if ((*(char *)((short)(bRam00108470 & 0x7f) + 0x10ecd1) == '\0') &&
     (((cRam0010a849 == '\x06' || (cRam001084ec != '\x02')) && (bRam001084d5 == 0)))) {
    bVar9 = bRam001084e3;
    if (-1 < (char)bRam0010845d) {
      power_estoque_vazio((Obj *)0x108300,p,in);
      bRam0010845d = bRam0010845d | 0x80;
      bVar9 = extraout_D0b;
      if (extraout_D0b == 0) {
        bRam0010845e = 0;
      }
    }
    if ((bRam0010845d & 0x20) == 0) {
      if (bRam0010845e == bVar9) goto LAB_0003480c;
      if (bRam0010845e < bVar9) {
        bRam0010845d = bRam0010845d & 0xbf;
      }
      else {
        bRam0010845e = bRam0010845e - 1;
        bRam0010845d = bRam0010845d | 0x40;
      }
      bRam0010845c = 0;
      bRam0010845d = bRam0010845d | 0x20;
    }
    if ((bRam0010845d & 0x20) != 0) {
      iVar14 = 0x345d8;
      if ((bRam0010845d & 0x40) != 0) {
        iVar14 = 0x34600;
      }
      (**(code **)(iVar14 + (short)((ushort)bRam0010845c << 2)))();
    }
  }
LAB_0003480c:
  if (bRam001084d5 == 0) {
    return;
  }
  if (cRam001084ec == '\x02') {
    return;
  }
  pcVar12 = (char *)0x10ecd1;
  if ((bRam00108470 & 1) != 0) {
    pcVar12 = (char *)0x10ecd2;
  }
  if (*pcVar12 != '\0') {
    return;
  }
                    /* WARNING (jumptable): Sanity check requires truncation of jumptable */
                    /* WARNING: Could not find normalized switch variable to match jumptable */
  switch(cRam0010841f) {
  default:
    bRam0010841c = bRam0010841c - 1;
    if ((int)((uint)bRam0010841c << 0x18) < 0) {
      cRam0010841f = cRam0010841f + '\x01';
      bRam0010841c = 2;
    }
    uVar5 = (ushort)(byte)(cRam001084e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    sVar8 = uVar5 * 4;
    iVar14 = 0x34b74;
    if ((bRam00108470 & 3) != 0) {
      iVar14 = 0x34ba4;
    }
    break;
  case '\x02':
  case '\x0e':
    bRam0010841c = bRam0010841c - 1;
    if ((int)((uint)bRam0010841c << 0x18) < 0) {
      cRam0010841f = cRam0010841f + '\x01';
      bRam0010841c = 2;
    }
    uVar5 = (ushort)(byte)(cRam001084e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    iVar14 = 0x34b7c;
    if ((bRam00108470 & 3) != 0) {
      iVar14 = 0x34bac;
    }
    puVar15 = *(u8 **)
               (*(int *)(iVar14 + (short)((bRam001084d5 & 1) * 4)) + (int)(short)(uVar5 * 4));
    uVar10 = 0x7038;
    uVar2 = 0xf400;
    if ((bRam00108470 & 3) != 0) {
      uVar10 = 0x73f8;
      uVar2 = 0xf500;
    }
    goto LAB_00034ae0;
  case '\x03':
  case '\f':
    bRam0010841c = bRam0010841c - 1;
    if ((int)((uint)bRam0010841c << 0x18) < 0) {
      cRam0010841f = cRam0010841f + '\x01';
      bRam0010841c = 2;
    }
    uVar5 = (ushort)(byte)(cRam001084e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    sVar8 = uVar5 * 4;
    iVar14 = 0x34b84;
    if ((bRam00108470 & 3) != 0) {
      iVar14 = 0x34bb4;
    }
    break;
  case '\x04':
  case '\v':
    bRam0010841c = bRam0010841c - 1;
    if ((int)((uint)bRam0010841c << 0x18) < 0) {
      cRam0010841f = cRam0010841f + '\x01';
      bRam0010841c = 2;
    }
    uVar5 = (ushort)(byte)(cRam001084e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    sVar8 = uVar5 * 4;
    iVar14 = 0x34b8c;
    if ((bRam00108470 & 3) != 0) {
      iVar14 = 0x34bbc;
    }
    break;
  case '\x05':
  case '\n':
    bRam0010841c = bRam0010841c - 1;
    if ((int)((uint)bRam0010841c << 0x18) < 0) {
      cRam0010841f = cRam0010841f + '\x01';
      bRam0010841c = 2;
    }
    uVar5 = (ushort)(byte)(cRam001084e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    sVar8 = uVar5 * 4;
    iVar14 = 0x34b94;
    if ((bRam00108470 & 3) != 0) {
      iVar14 = 0x34bc4;
    }
    break;
  case '\x06':
  case '\t':
    bRam0010841c = bRam0010841c - 1;
    if ((int)((uint)bRam0010841c << 0x18) < 0) {
      cRam0010841f = cRam0010841f + '\x01';
      bRam0010841c = 2;
    }
    uVar5 = (ushort)(byte)(cRam001084e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    sVar8 = uVar5 * 4;
    iVar14 = 0x34b9c;
    if ((bRam00108470 & 3) != 0) {
      iVar14 = 0x34bcc;
    }
    break;
  case '\a':
    bRam0010841d = 2;
    cRam0010841f = cRam0010841f + '\x01';
    return;
  case '\b':
    if (bRam0010841d < 3) {
      return;
    }
    cRam0010841f = cRam0010841f + '\x01';
    return;
  case '\x0f':
    cRam0010841f = '\0';
    bRam0010841d = 0;
  case '\0':
    uRam0010841e = 0xff;
    power_painel_adv_ex((Obj *)0x108300,p,in);
    if (bRam0010841d == 0) {
      return;
    }
    cRam0010841f = cRam0010841f + '\x01';
    bRam0010841c = 2;
    return;
  }
  puVar15 = *(u8 **)(*(int *)(iVar14 + (short)((bRam001084d5 & 1) * 4)) + (int)sVar8);
  uVar10 = 0x7038;
  uVar2 = 0xd400;
  if ((bRam00108470 & 3) != 0) {
    uVar10 = 0x73f8;
    uVar2 = 0xd500;
  }
LAB_00034ae0:
  iVar14 = CONCAT22(uVar10,uVar2);
  sVar8 = 2;
  do {
    sVar3 = 7;
    puVar13 = puVar15 + 1;
    do {
      puVar15 = puVar13 + 1;
      iVar4 = CONCAT31((int3)((uint)iVar14 >> 8),*puVar13);
      Ram003c0000 = iVar4;
      iVar14 = iVar4 + 0x200000;
      sVar3 = sVar3 + -1;
      puVar13 = puVar15;
    } while (sVar3 != -1);
    iVar14 = iVar4 + -0xdf0000;
    sVar8 = sVar8 + -1;
  } while (sVar8 != -1);
  return;
}

/* $033464 */
void hud_atualiza_um_lado(Obj *o,Param *p,Entrada *in,void *a1)

{
  u16 uVar2;
  undefined *puVar1;
  short sVar3;
  byte extraout_D0b;
  ushort uVar5;
  int iVar4;
  u32 unaff_D2;
  uint uVar6;
  ushort uVar7;
  short sVar8;
  byte bVar9;
  u16 uVar10;
  byte bVar11;
  void *a0;
  char *pcVar12;
  u8 *puVar13;
  int iVar14;
  u8 *puVar15;
  byte *pbVar16;
  short *psVar17;
  ushort *puVar18;
  u16 *puVar19;
  short *psVar20;
  
  if (*(char *)a1 == '\0') {
    if ((o->est_1ec != 2) || (cRam0010a849 == '\x06')) {
      if ((-1 < (char)o->field_0x152) &&
         (bVar9 = o->field_0x152 - 1, o->field_0x152 = bVar9, (int)((uint)bVar9 << 0x18) < 0)) {
        o->field_0x153 = o->field_0x153 & 0xef;
        o->field_0x153 = o->field_0x153 | 0x10;
      }
      iVar14 = 0x335f2;
      if (o->modo_extra == 0) {
        iVar14 = 0x3360e;
      }
                    /* WARNING: Could not recover jumptable at 0x000334b4. Too many branches */
                    /* WARNING: Treating indirect jump as call */
      (**(code **)(iVar14 + (short)((ushort)(byte)o->field_0x14d << 2)))();
      return;
    }
    if (o->barra != *(ushort *)&o->field_0x14e) {
      *(ushort *)&o->field_0x14e = o->barra;
      power_painel_adv_ex(o,p,in);
      sVar8 = 10;
      if ((o->cpu & 1) == 0) {
        uVar2 = 0x703b;
        puVar15 = (u8 *)0x335c6;
        uVar10 = 0x6c00;
        if (o->modo_extra != 0) {
          uVar10 = 0x6e00;
          puVar15 = (u8 *)0x335dc;
        }
      }
      else {
        uVar2 = 0x739b;
        puVar15 = (u8 *)0x335d1;
        uVar10 = 0x8c00;
        if (o->modo_extra != 0) {
          puVar15 = (u8 *)0x335e7;
          uVar10 = 0x8e00;
        }
      }
      puVar1 = (undefined *)CONCAT22(uVar2,uVar10);
      do {
        iVar14 = CONCAT31((int3)((uint)puVar1 >> 8),*puVar15);
        Ram003c0000 = iVar14;
        Ram003c0000 = iVar14 + 0x10010;
        puVar1 = &UNK_00200010 + iVar14;
        sVar8 = sVar8 + -1;
        puVar15 = puVar15 + 1;
      } while (sVar8 != -1);
      if (o->modo_extra == 0) {
        uVar2 = 0x717b;
        uVar10 = 0x58ac;
        if ((o->cpu & 1) != 0) {
          uVar2 = 0x739b;
          uVar10 = 0x58ad;
        }
        Ram003c0000 = CONCAT22(uVar2,uVar10);
        Ram003c0000 = CONCAT22(uVar2,uVar10) + 0x10010;
        uVar2 = 0x703b;
        uVar10 = 0x5cca;
        if ((o->cpu & 1) != 0) {
          uVar2 = 0x74bb;
          uVar10 = 0x5ce8;
        }
        iVar14 = CONCAT22(uVar2,uVar10);
        Ram003c0000 = iVar14;
        Ram003c0000 = iVar14 + 0x10010;
        Ram003c0000 = &UNK_00200001 + iVar14;
        Ram003c0000 = &UNK_00210011 + iVar14;
      }
    }
  }
  marcas_de_vitoria(o,p,in);
  if (cRam0010a7f2 == '\x03') {
    uVar5 = *(ushort *)&o->field_0x10a;
    if (uVar5 != *(ushort *)&o->field_0x10c) {
      *(ushort *)&o->field_0x10c = uVar5;
      uVar7 = (ushort)((uint)unaff_D2 >> 0x10);
      if ((o->cpu & 1) == 0) {
        uVar6 = CONCAT22(uVar7,0x70a3);
        uRam0010e4fc = 2;
        if (uVar5 == 0) {
          fix_texto_com_posicao(o,p,in);
        }
        else {
          fix_texto_com_posicao(o,p,in);
          if ((uVar5 & 0xf00) != 0) {
            fix_numero(o,p,in,(uVar5 & 0xf00) >> 8,uVar6);
            uVar6 = uVar6 << 0x10 | (uint)uVar7;
          }
          fix_numero(o,p,in,(uVar5 & 0xff) >> 4,uVar6);
          fix_numero(o,p,in,uVar5 & 0xf,uVar6 << 0x10 | uVar6 >> 0x10);
        }
      }
      else {
        uVar6 = CONCAT22(uVar7,0x72c3);
        uRam0010e4fc = 3;
        if (uVar5 == 0) {
          fix_texto_com_posicao(o,p,in);
        }
        else {
          fix_texto_com_posicao(o,p,in);
          if ((uVar5 & 0xf00) != 0) {
            fix_numero(o,p,in,(uVar5 & 0xf00) >> 8,uVar6);
            uVar6 = uVar6 << 0x10 | (uint)uVar7;
          }
          fix_numero(o,p,in,(uVar5 & 0xff) >> 4,uVar6);
          fix_numero(o,p,in,uVar5 & 0xf,uVar6 << 0x10 | uVar6 >> 0x10);
        }
      }
      uRam0010e4fc = 0xff;
    }
  }
  else if (cRam0010a849 == '\a') {
    pontos_ou_challenger(o,p,in);
  }
  else if ((cRam0010a849 != '\x06') && (*(int *)&o->field_0xfc != *(int *)&o->field_0x100)) {
    *(int *)&o->field_0x100 = *(int *)&o->field_0xfc;
    if (-1 < (char)o->cpu) {
      if ((o->cpu & 1) == 0) {
        uRam0010e4fc = 2;
        fix_texto_com_posicao(o,p,in);
        uRam0010e4fc = 0xff;
      }
      else {
        uRam0010e4fc = 3;
        fix_texto_com_posicao(o,p,in);
        uRam0010e4fc = 0xff;
      }
    }
    a0 = (void *)0x7143;
    uRam0010e4fa = 0x2300;
    if ((o->cpu & 1) != 0) {
      a0 = (void *)0x7383;
      uRam0010e4fa = 0x3300;
    }
    if (-1 < (char)o->cpu) {
      motor_006ec6(o,p,in,a0,(ushort)*(u32 *)&o->field_0x100);
    }
  }
  iVar14 = 0xb6970;
  psVar17 = (short *)0x10ec42;
  if ((o->cpu & 1) != 0) {
    iVar14 = 0xb6f2e;
    psVar17 = (short *)0x10ec80;
  }
  sVar8 = o->dano + o->vida;
  if ((sVar8 != *(short *)&o->field_0x150) && (*psVar17 == 0)) {
    *(short *)&o->field_0x150 = sVar8;
    uVar5 = o->dano + o->vida;
    if ((int)((uint)uVar5 << 0x10) < 0) {
      uVar5 = 0x68;
    }
    else if (0x67 < (short)uVar5) {
      uVar5 = 0x67;
    }
    pbVar16 = (byte *)((short)(uVar5 * 0xe) + iVar14);
    psVar17 = (short *)0x10ec46;
    psVar20 = (short *)0x10ec64;
    uVar5 = 0x70;
    if ((o->cpu & 1) != 0) {
      psVar17 = (short *)0x10ec82;
      psVar20 = (short *)0x10eca0;
      uVar5 = 0x90;
    }
    sVar8 = 0xc;
    uVar7 = (ushort)*pbVar16;
    if ((o->modo_extra != 0) && ((short)o->vida < 0x11)) {
      uVar7 = uVar5 | uVar7 & 0xf;
    }
    sVar3 = uVar7 << 8;
    do {
      pbVar16 = pbVar16 + 1;
      sVar3 = CONCAT11((char)((ushort)sVar3 >> 8),*pbVar16);
      *psVar17 = sVar3;
      sVar3 = sVar3 + 0x10;
      *psVar20 = sVar3;
      sVar8 = sVar8 + -1;
      psVar17 = psVar17 + 1;
      psVar20 = psVar20 + 1;
    } while (sVar8 != -1);
    uVar5 = o->vida;
    if ((-1 < (short)uVar5) && (uVar5 != 0)) {
      uVar5 = (ushort)(uVar5 - 1) >> 3;
      psVar17 = (short *)0x10ec82;
      psVar20 = (short *)0x10eca0;
      pbVar16 = (byte *)0xb7588;
      bVar9 = 0x90;
      if ((o->cpu & 1) == 0) {
        sVar8 = (ushort)*(byte *)((short)uVar5 + 0x344e8) * 2;
        psVar17 = (short *)(sVar8 + 0x10ec46);
        psVar20 = (short *)(sVar8 + 0x10ec64);
        pbVar16 = *(byte **)((short)(uVar5 * 4) + 0xb74ec);
        bVar9 = 0x70;
      }
      uVar7 = (ushort)*pbVar16;
      if ((o->modo_extra != 0) && ((short)o->vida < 0x11)) {
        uVar7 = (ushort)(bVar9 | *pbVar16 & 0xf);
      }
      sVar8 = uVar7 << 8;
      do {
        pbVar16 = pbVar16 + 1;
        sVar8 = CONCAT11((char)((ushort)sVar8 >> 8),*pbVar16);
        *psVar17 = sVar8;
        sVar8 = sVar8 + 0x10;
        *psVar20 = sVar8;
        uVar5 = uVar5 - 1;
        psVar17 = psVar17 + 1;
        psVar20 = psVar20 + 1;
      } while (uVar5 != 0xffff);
      if ((o->vida != 0x67) && (-1 < (short)o->vida)) {
        uVar5 = o->vida + 1;
        uVar7 = uVar5 & 7;
        if (uVar7 != 0) {
          sVar8 = uVar7 - 1;
          uVar5 = uVar5 >> 3;
          sVar3 = (ushort)*(byte *)((short)uVar5 + 0x344f5) * 2;
          psVar17 = (short *)(sVar3 + 0x10ec82);
          psVar20 = (short *)(sVar3 + 0x10eca0);
          bVar9 = 0x8c;
          bVar11 = 0x90;
          if ((o->cpu & 1) == 0) {
            sVar3 = (ushort)*(byte *)((short)uVar5 + 0x344e8) * 2;
            psVar17 = (short *)(sVar3 + 0x10ec46);
            psVar20 = (short *)(sVar3 + 0x10ec64);
            bVar9 = 0x6b;
            bVar11 = 0x70;
          }
          uVar7 = (ushort)*(byte *)(sVar8 + 0x34502);
          uVar5 = o->dano;
          if ((short)uVar7 < (short)o->dano) {
            uVar5 = uVar7;
          }
          if ((o->modo_extra != 0) && ((short)o->vida < 0x11)) {
            bVar9 = bVar11 | bVar9 & 0xf;
          }
          sVar8 = CONCAT11(bVar9,*(u8 *)
                                  ((int)(short)uVar5 + *(int *)((short)(sVar8 * 4) + 0x3450a)));
          *psVar17 = sVar8;
          *psVar20 = sVar8 + 0x10;
        }
      }
    }
    puVar18 = (ushort *)0x10ec9c;
    psVar17 = (short *)0x10ecba;
    uVar5 = 0x8c4d;
    uVar7 = 0x9000;
    if ((o->cpu & 1) == 0) {
      puVar18 = (ushort *)0x10ec44;
      psVar17 = (short *)0x10ec62;
      uVar5 = 0x6b4d;
      uVar7 = 0x7000;
    }
    if ((o->modo_extra != 0) && ((short)o->vida < 0x11)) {
      uVar5 = uVar7 | uVar5 & 0xfff;
    }
    *puVar18 = uVar5;
    *psVar17 = uVar5 + 0x10;
    p = (Param *)0x10eccf;
    puVar19 = (u16 *)0x10ec42;
    if ((o->cpu & 1) != 0) {
      puVar19 = (u16 *)0x10ec80;
      p = (Param *)0x10ecd0;
    }
    *puVar19 = 0;
    if (*(char *)&p->andar_vel == '\0') {
      *puVar19 = 0xffff;
    }
  }
  if ((*(char *)((short)(o->cpu & 0x7f) + 0x10ecd1) == '\0') &&
     (((cRam0010a849 == '\x06' || (o->est_1ec != 2)) && (o->modo_extra == 0)))) {
    bVar9 = o->estoque;
    if (-1 < (char)o->field_0x15d) {
      power_estoque_vazio(o,p,in);
      o->field_0x15d = o->field_0x15d | 0x80;
      bVar9 = extraout_D0b;
      if (extraout_D0b == 0) {
        o->field_0x15e = 0;
      }
    }
    if ((o->field_0x15d & 0x20) == 0) {
      if (o->field_0x15e == bVar9) goto LAB_0003480c;
      if ((byte)o->field_0x15e < bVar9) {
        o->field_0x15d = o->field_0x15d & 0xbf;
      }
      else {
        o->field_0x15e = o->field_0x15e + -1;
        o->field_0x15d = o->field_0x15d | 0x40;
      }
      o->field_0x15c = 0;
      o->field_0x15d = o->field_0x15d | 0x20;
    }
    if ((o->field_0x15d & 0x20) != 0) {
      iVar14 = 0x345d8;
      if ((o->field_0x15d & 0x40) != 0) {
        iVar14 = 0x34600;
      }
      (**(code **)(iVar14 + (short)((ushort)(byte)o->field_0x15c << 2)))();
    }
  }
LAB_0003480c:
  if (o->modo_extra == 0) {
    return;
  }
  if (o->est_1ec == 2) {
    return;
  }
  pcVar12 = (char *)0x10ecd1;
  if ((o->cpu & 1) != 0) {
    pcVar12 = (char *)0x10ecd2;
  }
  if (*pcVar12 != '\0') {
    return;
  }
                    /* WARNING (jumptable): Sanity check requires truncation of jumptable */
                    /* WARNING: Could not find normalized switch variable to match jumptable */
  switch(o->field_0x11f) {
  default:
    bVar9 = o->field_0x11c - 1;
    o->field_0x11c = bVar9;
    if ((int)((uint)bVar9 << 0x18) < 0) {
      o->field_0x11f = o->field_0x11f + '\x01';
      o->field_0x11c = 2;
    }
    bVar9 = o->cpu & 3;
    uVar5 = (ushort)(byte)(o->field_0x1e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    sVar8 = uVar5 * 4;
    iVar14 = 0x34b74;
    if (bVar9 != 0) {
      iVar14 = 0x34ba4;
    }
    break;
  case 2:
  case 0xe:
    bVar9 = o->field_0x11c - 1;
    o->field_0x11c = bVar9;
    if ((int)((uint)bVar9 << 0x18) < 0) {
      o->field_0x11f = o->field_0x11f + '\x01';
      o->field_0x11c = 2;
    }
    bVar9 = o->cpu & 3;
    uVar5 = (ushort)(byte)(o->field_0x1e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    iVar14 = 0x34b7c;
    if (bVar9 != 0) {
      iVar14 = 0x34bac;
    }
    puVar15 = *(u8 **)
               (*(int *)(iVar14 + (short)((o->modo_extra & 1) * 4)) + (int)(short)(uVar5 * 4));
    uVar10 = 0x7038;
    uVar2 = 0xf400;
    if (bVar9 != 0) {
      uVar10 = 0x73f8;
      uVar2 = 0xf500;
    }
    goto LAB_00034ae0;
  case 3:
  case 0xc:
    bVar9 = o->field_0x11c - 1;
    o->field_0x11c = bVar9;
    if ((int)((uint)bVar9 << 0x18) < 0) {
      o->field_0x11f = o->field_0x11f + '\x01';
      o->field_0x11c = 2;
    }
    bVar9 = o->cpu & 3;
    uVar5 = (ushort)(byte)(o->field_0x1e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    sVar8 = uVar5 * 4;
    iVar14 = 0x34b84;
    if (bVar9 != 0) {
      iVar14 = 0x34bb4;
    }
    break;
  case 4:
  case 0xb:
    bVar9 = o->field_0x11c - 1;
    o->field_0x11c = bVar9;
    if ((int)((uint)bVar9 << 0x18) < 0) {
      o->field_0x11f = o->field_0x11f + '\x01';
      o->field_0x11c = 2;
    }
    bVar9 = o->cpu & 3;
    uVar5 = (ushort)(byte)(o->field_0x1e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    sVar8 = uVar5 * 4;
    iVar14 = 0x34b8c;
    if (bVar9 != 0) {
      iVar14 = 0x34bbc;
    }
    break;
  case 5:
  case 10:
    bVar9 = o->field_0x11c - 1;
    o->field_0x11c = bVar9;
    if ((int)((uint)bVar9 << 0x18) < 0) {
      o->field_0x11f = o->field_0x11f + '\x01';
      o->field_0x11c = 2;
    }
    bVar9 = o->cpu & 3;
    uVar5 = (ushort)(byte)(o->field_0x1e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    sVar8 = uVar5 * 4;
    iVar14 = 0x34b94;
    if (bVar9 != 0) {
      iVar14 = 0x34bc4;
    }
    break;
  case 6:
  case 9:
    bVar9 = o->field_0x11c - 1;
    o->field_0x11c = bVar9;
    if ((int)((uint)bVar9 << 0x18) < 0) {
      o->field_0x11f = o->field_0x11f + '\x01';
      o->field_0x11c = 2;
    }
    bVar9 = o->cpu & 3;
    uVar5 = (ushort)(byte)(o->field_0x1e7 + 1);
    if (cRam0010ecc6 == '\0') {
      uVar5 = 0;
    }
    sVar8 = uVar5 * 4;
    iVar14 = 0x34b9c;
    if (bVar9 != 0) {
      iVar14 = 0x34bcc;
    }
    break;
  case 7:
    o->field_0x11d = 2;
    o->field_0x11f = o->field_0x11f + '\x01';
    return;
  case 8:
    if ((byte)o->field_0x11d < 3) {
      return;
    }
    o->field_0x11f = o->field_0x11f + '\x01';
    return;
  case 0xf:
    o->field_0x11f = 0;
    o->field_0x11d = 0;
  case 0:
    o->field_0x11e = 0xff;
    power_painel_adv_ex(o,p,in);
    if (o->field_0x11d == '\0') {
      return;
    }
    o->field_0x11f = o->field_0x11f + '\x01';
    o->field_0x11c = 2;
    return;
  }
  puVar15 = *(u8 **)(*(int *)(iVar14 + (short)((o->modo_extra & 1) * 4)) + (int)sVar8);
  uVar10 = 0x7038;
  uVar2 = 0xd400;
  if (bVar9 != 0) {
    uVar10 = 0x73f8;
    uVar2 = 0xd500;
  }
LAB_00034ae0:
  iVar14 = CONCAT22(uVar10,uVar2);
  sVar8 = 2;
  do {
    sVar3 = 7;
    puVar13 = puVar15 + 1;
    do {
      puVar15 = puVar13 + 1;
      iVar4 = CONCAT31((int3)((uint)iVar14 >> 8),*puVar13);
      Ram003c0000 = iVar4;
      iVar14 = iVar4 + 0x200000;
      sVar3 = sVar3 + -1;
      puVar13 = puVar15;
    } while (sVar3 != -1);
    iVar14 = iVar4 + -0xdf0000;
    sVar8 = sVar8 + -1;
  } while (sVar8 != -1);
  return;
}

/* $033FE8 */
void pontos_ou_challenger(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  u32 unaff_D2;
  
  uVar1 = (u16)((uint)unaff_D2 >> 0x10);
  if ((o->cpu & 1) == 0) {
    if (-1 < (char)o->cpu) {
      uRam0010e4fc = 2;
      fix_texto_com_posicao(o,p,in);
    }
  }
  else if (-1 < (char)o->cpu) {
    uRam0010e4fc = 3;
    fix_texto_com_posicao(o,p,in);
  }
  if (cRam0010ec3f != cRam0010ec40) {
    cRam0010ec40 = cRam0010ec3f;
    if (cRam00108270 < '\0') {
      uRam0010e4fc = 2;
      fix_texto_com_posicao(o,p,in);
      pontos_numero(o,p,in,CONCAT22(uVar1,0x71c3));
    }
    else {
      uRam0010e4fc = 3;
      fix_texto_com_posicao(o,p,in);
      pontos_numero(o,p,in,CONCAT22(uVar1,0x7423));
      uRam0010e4fc = 0xff;
    }
  }
  return;
}

/* $03407E */
void pontos_numero(Obj *o,Param *p,Entrada *in,uint d2)

{
  byte bVar1;
  
  bVar1 = bRam0010ec40;
  fix_numero(o,p,in,(ushort)(bRam0010ec40 >> 4),d2);
  fix_numero(o,p,in,bVar1 & 0xf,d2 << 0x10 | d2 >> 0x10);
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

/* $0347AE */
void power_estoque_vazio(Obj *o,Param *p,Entrada *in)

{
  uint uVar1;
  undefined *puVar2;
  ushort uVar3;
  int iVar4;
  short *psVar5;
  
  uVar3 = 0;
  if (cRam0010ecc6 != '\0') {
    uVar3 = (ushort)(byte)(o->field_0x1e7 + 1);
  }
  iVar4 = 0xb75ba;
  uVar1 = 0x717b;
  if ((o->cpu & 1) != 0) {
    uVar1 = (uint)*(ushort *)((short)(uVar3 * 2) + 0x347a6);
    iVar4 = 0xb75ca;
  }
  puVar2 = (undefined *)(uVar1 << 0x10);
  psVar5 = *(short **)(iVar4 + (short)(uVar3 * 4));
  while( true ) {
    iVar4 = CONCAT22((short)((uint)puVar2 >> 0x10),*psVar5);
    if (*psVar5 == -1) break;
    Ram003c0000 = iVar4;
    Ram003c0000 = iVar4 + 0x10010;
    puVar2 = &UNK_00200010 + iVar4;
    psVar5 = psVar5 + 1;
  }
  return;
}

/* $034A86 */
void power_painel_adv_ex(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  ushort uVar2;
  u16 uVar3;
  u16 uVar5;
  int iVar4;
  short sVar6;
  short sVar7;
  int iVar8;
  u8 *puVar9;
  u8 *puVar10;
  
  bVar1 = o->cpu & 3;
  uVar2 = (ushort)(byte)(o->field_0x1e7 + 1);
  if (cRam0010ecc6 == '\0') {
    uVar2 = 0;
  }
  iVar8 = 0x34b64;
  if (bVar1 != 0) {
    iVar8 = 0x34b6c;
  }
  puVar9 = *(u8 **)
            (*(int *)(iVar8 + (short)((o->modo_extra & 1) * 4)) + (int)(short)(uVar2 * 4));
  uVar5 = 0x7038;
  uVar3 = 0xd400;
  if (bVar1 != 0) {
    uVar5 = 0x73f8;
    uVar3 = 0xd500;
  }
  iVar8 = CONCAT22(uVar5,uVar3);
  sVar6 = 2;
  do {
    sVar7 = 7;
    puVar10 = puVar9 + 1;
    do {
      puVar9 = puVar10 + 1;
      iVar4 = CONCAT31((int3)((uint)iVar8 >> 8),*puVar10);
      Ram003c0000 = iVar4;
      iVar8 = iVar4 + 0x200000;
      sVar7 = sVar7 + -1;
      puVar10 = puVar9;
    } while (sVar7 != -1);
    iVar8 = iVar4 + -0xdf0000;
    sVar6 = sVar6 + -1;
  } while (sVar6 != -1);
  return;
}

/* $08B6BA */
void motor_08b6ba(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  int iVar2;
  int iVar3;
  
  iVar2 = 0x10db50;
  iVar3 = 0x10a84a;
  if ((o->cpu & 1) != 0) {
    iVar2 = 0x10db70;
    iVar3 = 0x10a85b;
  }
  *(u8 *)(iVar2 + 0x1a) = *(u8 *)(iVar3 + 4);
  *(u8 *)(iVar2 + 0x1b) = 0xff;
  *(u8 *)(iVar2 + 0x1c) = 0xff;
  bVar1 = 0;
  if (*(char *)(iVar3 + 7) != '\0') {
    bVar1 = 2;
  }
  if (*(char *)(iVar3 + 8) != '\0') {
    bVar1 = bVar1 | 4;
  }
  if (*(char *)(iVar3 + 9) != '\0') {
    bVar1 = bVar1 | 8;
  }
  *(byte *)(iVar2 + 0x1d) = bVar1 | *(byte *)(iVar2 + 0x1d);
  if ((bRam0010a849 & 1) != 0) {
    *(u8 *)(iVar2 + 0x1b) = *(u8 *)(iVar3 + 5);
    *(u8 *)(iVar2 + 0x1c) = *(u8 *)(iVar3 + 6);
  }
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

/* $0A8070 */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void motor_0a8070(Obj *o,Param *p,Entrada *in,void *a0,uint d0)

{
  if ((_DAT_0010fe70 != (Obj *)0x0) && (((uint)_DAT_0010fe70->rotina & 0x1000000) == 0)) {
    motor_0a80d2(_DAT_0010fe70,p,in,a0,d0 & 0xffff | 0x80010000);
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

/* $0A861E */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void motor_0a861e(Obj *o,Param *p,Entrada *in,ushort d1)

{
  byte *pbVar1;
  undefined3 uVar2;
  short sVar3;
  int extraout_A0;
  bool bVar4;
  uint d0;
  
  if ((_DAT_0010fe70 != (byte *)0x0) && ((*_DAT_0010fe70 & 1) == 0)) {
    sVar3 = 0x10;
    uVar2 = (undefined3)((uint)_DAT_0010fe70 >> 8);
    d0 = CONCAT31(uVar2,0x93);
    if (d1 != 0) {
      sVar3 = 0x24;
      d0 = CONCAT31(uVar2,0x9b);
    }
    bVar4 = false;
    motor_0a8070(o,p,in,_DAT_0010fe70,d0);
    if (!bVar4) {
      *(u8 *)(extraout_A0 + 0xf + (int)sVar3) = DAT_000a8902;
      pbVar1 = (byte *)(extraout_A0 + 8 + (int)(short)(ushort)(d1 != 0));
      *pbVar1 = *pbVar1 | 4;
    }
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

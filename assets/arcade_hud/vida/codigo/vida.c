/* C do Ghidra para as rotinas de vida; na dúvida, vale o .asm. */
/* $00AEAC */
void vida_envia_buffers(Obj *o,Param *p,Entrada *in)

{
  if (sRam0010ec42 != 0) {
    vida_envia_uma_barra(o,p,in);
    sRam0010ec42 = 0;
  }
  if (sRam0010ec80 != 0) {
    vida_envia_uma_barra(o,p,in);
    sRam0010ec80 = 0;
  }
  return;
}

/* $00AEE6 */
void vida_envia_uma_barra(Obj *o,Param *p,Entrada *in)

{
  u32 in_D0;
  int iVar1;
  u16 *in_A0;
  u16 *in_A1;
  
  iVar1 = CONCAT22((short)((uint)in_D0 >> 0x10),*in_A0);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),*in_A1);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[1]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[1]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[2]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[2]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[3]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[3]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[4]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[4]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[5]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[5]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[6]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[6]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[7]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[7]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[8]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[8]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[9]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[9]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[10]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[10]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[0xb]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[0xb]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[0xc]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[0xc]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT22((short)((uint)(iVar1 + 0x1f0000) >> 0x10),in_A0[0xd]);
  Ram003c0000 = iVar1;
  Ram003c0000 = CONCAT22((short)((uint)(iVar1 + 0x10000) >> 0x10),in_A1[0xd]);
  return;
}

/* $034294 */
void vida_barra(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  ushort uVar2;
  ushort uVar3;
  short sVar4;
  byte bVar5;
  byte bVar6;
  int iVar7;
  byte *pbVar8;
  short *psVar9;
  ushort *puVar10;
  u16 *puVar11;
  short *psVar12;
  Param *p_00;
  
  iVar7 = 0xb6970;
  psVar9 = (short *)0x10ec42;
  if ((o->cpu & 1) != 0) {
    iVar7 = 0xb6f2e;
    psVar9 = (short *)0x10ec80;
  }
  sVar4 = o->dano + o->vida;
  if (sVar4 == *(short *)&o->field_0x150) {
    power_estoque(o,p,in);
    return;
  }
  if (*psVar9 != 0) {
    power_estoque(o,p,in);
    return;
  }
  *(short *)&o->field_0x150 = sVar4;
  sVar4 = o->dano + o->vida;
  if (sVar4 < 0) {
    sVar4 = 0x68;
  }
  else if (0x67 < sVar4) {
    sVar4 = 0x67;
  }
  pbVar8 = (byte *)((short)(sVar4 * 0xe) + iVar7);
  psVar9 = (short *)0x10ec46;
  psVar12 = (short *)0x10ec64;
  uVar2 = 0x70;
  if ((o->cpu & 1) != 0) {
    psVar9 = (short *)0x10ec82;
    psVar12 = (short *)0x10eca0;
    uVar2 = 0x90;
  }
  sVar4 = 0xc;
  uVar3 = (ushort)*pbVar8;
  if ((o->modo_extra != 0) && ((short)o->vida < 0x11)) {
    uVar3 = uVar2 | uVar3 & 0xf;
  }
  sVar1 = uVar3 << 8;
  do {
    pbVar8 = pbVar8 + 1;
    sVar1 = CONCAT11((char)((ushort)sVar1 >> 8),*pbVar8);
    *psVar9 = sVar1;
    sVar1 = sVar1 + 0x10;
    *psVar12 = sVar1;
    sVar4 = sVar4 + -1;
    psVar9 = psVar9 + 1;
    psVar12 = psVar12 + 1;
  } while (sVar4 != -1);
  uVar2 = o->vida;
  if ((-1 < (short)uVar2) && (uVar2 != 0)) {
    uVar2 = (ushort)(uVar2 - 1) >> 3;
    psVar9 = (short *)0x10ec82;
    psVar12 = (short *)0x10eca0;
    pbVar8 = (byte *)0xb7588;
    bVar5 = 0x90;
    if ((o->cpu & 1) == 0) {
      sVar4 = (ushort)*(byte *)((short)uVar2 + 0x344e8) * 2;
      psVar9 = (short *)(sVar4 + 0x10ec46);
      psVar12 = (short *)(sVar4 + 0x10ec64);
      pbVar8 = *(byte **)((short)(uVar2 * 4) + 0xb74ec);
      bVar5 = 0x70;
    }
    uVar3 = (ushort)*pbVar8;
    if ((o->modo_extra != 0) && ((short)o->vida < 0x11)) {
      uVar3 = (ushort)(bVar5 | *pbVar8 & 0xf);
    }
    sVar4 = uVar3 << 8;
    do {
      pbVar8 = pbVar8 + 1;
      sVar4 = CONCAT11((char)((ushort)sVar4 >> 8),*pbVar8);
      *psVar9 = sVar4;
      sVar4 = sVar4 + 0x10;
      *psVar12 = sVar4;
      uVar2 = uVar2 - 1;
      psVar9 = psVar9 + 1;
      psVar12 = psVar12 + 1;
    } while (uVar2 != 0xffff);
    if ((o->vida != 0x67) && (-1 < (short)o->vida)) {
      uVar2 = o->vida + 1;
      uVar3 = uVar2 & 7;
      if (uVar3 != 0) {
        sVar4 = uVar3 - 1;
        uVar2 = uVar2 >> 3;
        sVar1 = (ushort)*(byte *)((short)uVar2 + 0x344f5) * 2;
        psVar9 = (short *)(sVar1 + 0x10ec82);
        psVar12 = (short *)(sVar1 + 0x10eca0);
        bVar5 = 0x8c;
        bVar6 = 0x90;
        if ((o->cpu & 1) == 0) {
          sVar1 = (ushort)*(byte *)((short)uVar2 + 0x344e8) * 2;
          psVar9 = (short *)(sVar1 + 0x10ec46);
          psVar12 = (short *)(sVar1 + 0x10ec64);
          bVar5 = 0x6b;
          bVar6 = 0x70;
        }
        uVar3 = (ushort)*(byte *)(sVar4 + 0x34502);
        uVar2 = o->dano;
        if ((short)uVar3 < (short)o->dano) {
          uVar2 = uVar3;
        }
        if ((o->modo_extra != 0) && ((short)o->vida < 0x11)) {
          bVar5 = bVar6 | bVar5 & 0xf;
        }
        sVar4 = CONCAT11(bVar5,*(u8 *)
                                ((int)(short)uVar2 + *(int *)((short)(sVar4 * 4) + 0x3450a)));
        *psVar9 = sVar4;
        *psVar12 = sVar4 + 0x10;
      }
    }
  }
  puVar10 = (ushort *)0x10ec9c;
  psVar9 = (short *)0x10ecba;
  uVar2 = 0x8c4d;
  uVar3 = 0x9000;
  if ((o->cpu & 1) == 0) {
    puVar10 = (ushort *)0x10ec44;
    psVar9 = (short *)0x10ec62;
    uVar2 = 0x6b4d;
    uVar3 = 0x7000;
  }
  if ((o->modo_extra != 0) && ((short)o->vida < 0x11)) {
    uVar2 = uVar3 | uVar2 & 0xfff;
  }
  *puVar10 = uVar2;
  *psVar9 = uVar2 + 0x10;
  p_00 = (Param *)0x10eccf;
  puVar11 = (u16 *)0x10ec42;
  if ((o->cpu & 1) != 0) {
    puVar11 = (u16 *)0x10ec80;
    p_00 = (Param *)0x10ecd0;
  }
  *puVar11 = 0;
  if (*(char *)&p_00->andar_vel == '\0') {
    *puVar11 = 0xffff;
    power_estoque(o,p_00,in);
    return;
  }
  power_estoque(o,p_00,in);
  return;
}

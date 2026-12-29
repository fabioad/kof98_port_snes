/* C do Ghidra para as rotinas de power; na dúvida, vale o .asm. */
/* $033444 */
void hud_atualiza_p1_e_p2(Obj *o,Param *p,Entrada *in)

{
  u16 uVar2;
  undefined *puVar1;
  short sVar3;
  u16 uVar4;
  int iVar5;
  u8 *puVar6;
  
  hud_atualiza_um_lado((Obj *)0x108100,p,in);
  if (cRam0010ecd2 != '\0') {
    pontuacao_atualiza((Obj *)0x108300,p,in);
    return;
  }
  if ((cRam001084ec != '\x02') || (cRam0010a849 == '\x06')) {
    if ((-1 < (char)bRam00108452) &&
       (bRam00108452 = bRam00108452 - 1, (int)((uint)bRam00108452 << 0x18) < 0)) {
      bRam00108453 = bRam00108453 & 0xef | 0x10;
    }
    iVar5 = 0x335f2;
    if (cRam001084d5 == '\0') {
      iVar5 = 0x3360e;
    }
    (**(code **)(iVar5 + (short)((ushort)bRam0010844d << 2)))();
    return;
  }
  if (sRam001083e8 == sRam0010844e) {
    pontuacao_atualiza((Obj *)0x108300,p,in);
    return;
  }
  sRam0010844e = sRam001083e8;
  power_painel_adv_ex((Obj *)0x108300,p,in);
  sVar3 = 10;
  if ((bRam00108470 & 1) == 0) {
    uVar2 = 0x703b;
    puVar6 = (u8 *)0x335c6;
    uVar4 = 0x6c00;
    if (cRam001084d5 != '\0') {
      uVar4 = 0x6e00;
      puVar6 = (u8 *)0x335dc;
    }
  }
  else {
    uVar2 = 0x739b;
    puVar6 = (u8 *)0x335d1;
    uVar4 = 0x8c00;
    if (cRam001084d5 != '\0') {
      puVar6 = (u8 *)0x335e7;
      uVar4 = 0x8e00;
    }
  }
  puVar1 = (undefined *)CONCAT22(uVar2,uVar4);
  do {
    iVar5 = CONCAT31((int3)((uint)puVar1 >> 8),*puVar6);
    Ram003c0000 = iVar5;
    Ram003c0000 = iVar5 + 0x10010;
    puVar1 = &UNK_00200010 + iVar5;
    sVar3 = sVar3 + -1;
    puVar6 = puVar6 + 1;
  } while (sVar3 != -1);
  if (cRam001084d5 == '\0') {
    uVar2 = 0x717b;
    uVar4 = 0x58ac;
    if ((bRam00108470 & 1) != 0) {
      uVar2 = 0x739b;
      uVar4 = 0x58ad;
    }
    Ram003c0000 = CONCAT22(uVar2,uVar4);
    Ram003c0000 = CONCAT22(uVar2,uVar4) + 0x10010;
    uVar2 = 0x703b;
    uVar4 = 0x5cca;
    if ((bRam00108470 & 1) != 0) {
      uVar2 = 0x74bb;
      uVar4 = 0x5ce8;
    }
    iVar5 = CONCAT22(uVar2,uVar4);
    Ram003c0000 = iVar5;
    Ram003c0000 = iVar5 + 0x10010;
    Ram003c0000 = &UNK_00200001 + iVar5;
    Ram003c0000 = &UNK_00210011 + iVar5;
    pontuacao_atualiza((Obj *)0x108300,p,in);
    return;
  }
  pontuacao_atualiza((Obj *)0x108300,p,in);
  return;
}

/* $033464 */
void hud_atualiza_um_lado(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  u16 uVar3;
  undefined *puVar2;
  short sVar4;
  u16 uVar5;
  char *in_A1;
  int iVar6;
  u8 *puVar7;
  
  if (*in_A1 != '\0') {
    pontuacao_atualiza(o,p,in);
    return;
  }
  if ((o->est_1ec != 2) || (cRam0010a849 == '\x06')) {
    if ((-1 < (char)o->field_0x152) &&
       (bVar1 = o->field_0x152 - 1, o->field_0x152 = bVar1, (int)((uint)bVar1 << 0x18) < 0)) {
      o->field_0x153 = o->field_0x153 & 0xef;
      o->field_0x153 = o->field_0x153 | 0x10;
    }
    iVar6 = 0x335f2;
    if (o->modo_extra == 0) {
      iVar6 = 0x3360e;
    }
    (**(code **)(iVar6 + (short)((ushort)(byte)o->field_0x14d << 2)))();
    return;
  }
  if (o->barra == *(ushort *)&o->field_0x14e) {
    pontuacao_atualiza(o,p,in);
    return;
  }
  *(ushort *)&o->field_0x14e = o->barra;
  power_painel_adv_ex(o,p,in);
  sVar4 = 10;
  if ((o->cpu & 1) == 0) {
    uVar3 = 0x703b;
    puVar7 = (u8 *)0x335c6;
    uVar5 = 0x6c00;
    if (o->modo_extra != 0) {
      uVar5 = 0x6e00;
      puVar7 = (u8 *)0x335dc;
    }
  }
  else {
    uVar3 = 0x739b;
    puVar7 = (u8 *)0x335d1;
    uVar5 = 0x8c00;
    if (o->modo_extra != 0) {
      puVar7 = (u8 *)0x335e7;
      uVar5 = 0x8e00;
    }
  }
  puVar2 = (undefined *)CONCAT22(uVar3,uVar5);
  do {
    iVar6 = CONCAT31((int3)((uint)puVar2 >> 8),*puVar7);
    Ram003c0000 = iVar6;
    Ram003c0000 = iVar6 + 0x10010;
    puVar2 = &UNK_00200010 + iVar6;
    sVar4 = sVar4 + -1;
    puVar7 = puVar7 + 1;
  } while (sVar4 != -1);
  if (o->modo_extra == 0) {
    uVar3 = 0x717b;
    uVar5 = 0x58ac;
    if ((o->cpu & 1) != 0) {
      uVar3 = 0x739b;
      uVar5 = 0x58ad;
    }
    Ram003c0000 = CONCAT22(uVar3,uVar5);
    Ram003c0000 = CONCAT22(uVar3,uVar5) + 0x10010;
    uVar3 = 0x703b;
    uVar5 = 0x5cca;
    if ((o->cpu & 1) != 0) {
      uVar3 = 0x74bb;
      uVar5 = 0x5ce8;
    }
    iVar6 = CONCAT22(uVar3,uVar5);
    Ram003c0000 = iVar6;
    Ram003c0000 = iVar6 + 0x10010;
    Ram003c0000 = &UNK_00200001 + iVar6;
    Ram003c0000 = &UNK_00210011 + iVar6;
    pontuacao_atualiza(o,p,in);
    return;
  }
  pontuacao_atualiza(o,p,in);
  return;
}

/* $033622 */
void power_adv_0_carga(Obj *o,Param *p,Entrada *in)

{
  power_limpa_linha_de_cima(o,p,in);
  if (o->barra == *(ushort *)&o->field_0x14e) {
    o->field_0x14d = 4;
  }
  else {
    *(ushort *)&o->field_0x14e = o->barra;
  }
  power_barra_desenha(o,p,in);
  if ((o->field_0x15f & 0xf) < o->estoque) {
    o->field_0x14d = 1;
    o->field_0x153 = o->field_0x153 & 0xef;
    o->field_0x152 = 1;
  }
  o->field_0x15f = o->field_0x15f & 0xf0;
  o->field_0x15f = o->estoque & 0xf | o->field_0x15f;
  (**(code **)((short)((ushort)(byte)o->field_0x11f << 2) + 0x336f2))();
  return;
}

/* $03367A */
void power_adv_1_estoque_subiu(Obj *o,Param *p,Entrada *in)

{
  power_limpa_linha_de_cima(o,p,in);
  if ((o->field_0x153 & 0x10) != 0) {
    o->field_0x14d = o->field_0x14d + '\x01';
    o->field_0x153 = o->field_0x153 | 0x40;
    o->field_0x153 = o->field_0x153 & 0xef;
    o->field_0x152 = 1;
  }
  (**(code **)((short)((ushort)(byte)o->field_0x11f << 2) + 0x336f2))();
  return;
}

/* $0336A2 */
void power_adv_2_espera(Obj *o,Param *p,Entrada *in)

{
  power_limpa_linha_de_cima(o,p,in);
  if ((o->field_0x153 & 0x10) != 0) {
    o->field_0x153 = o->field_0x153 & 0xaf;
    o->field_0x14d = o->field_0x14d + '\x01';
    o->field_0x154 = 0;
    *(u16 *)&o->field_0x14e = 0xffff;
  }
  (**(code **)((short)((ushort)(byte)o->field_0x11f << 2) + 0x336f2))();
  return;
}

/* $0336C8 */
void power_adv_4_parada(Obj *o,Param *p,Entrada *in)

{
  if (o->barra != *(ushort *)&o->field_0x14e) {
    o->field_0x14d = 0;
    power_adv_0_carga(o,p,in);
    return;
  }
  (**(code **)((short)((ushort)(byte)o->field_0x11f << 2) + 0x336f2))();
  return;
}

/* $03373A */
void power_painel_0_desenha(Obj *o,Param *p,Entrada *in)

{
  power_painel_adv_ex(o,p,in);
  o->field_0x11f = o->field_0x11f + '\x01';
  o->field_0x154 = 0;
  pontuacao_atualiza(o,p,in);
  return;
}

/* $03374A */
void power_painel_1_espera_max(Obj *o,Param *p,Entrada *in)

{
  if ((o->est0 & 0x10) == 0) {
    pontuacao_atualiza(o,p,in);
    return;
  }
  o->field_0x11f = o->field_0x11f + '\x01';
  o->field_0x11c = 2;
  o->field_0x154 = 0;
  pontuacao_atualiza(o,p,in);
  return;
}

/* $033814 */
void power_extra_moldura(Obj *o,Param *p,Entrada *in)

{
  u16 uVar2;
  int iVar1;
  char unaff_D5b;
  char *pcVar4;
  u16 uVar3;
  
  uVar2 = 0x7059;
  if (unaff_D5b != '\0') {
    uVar2 = 0x7359;
  }
  uVar3 = 0x5800;
  if ((bRam0010008f & 4) == 0) {
    uVar3 = 0xf800;
  }
  iVar1 = CONCAT22(uVar2,uVar3);
  pcVar4 = (char *)0x33852;
  while( true ) {
    iVar1 = CONCAT31((int3)((uint)iVar1 >> 8),*pcVar4);
    if (*pcVar4 == -1) break;
    Ram003c0000 = iVar1;
    iVar1 = iVar1 + 0x200000;
    pcVar4 = pcVar4 + 1;
  }
  return;
}

/* $03397C */
void power_extra_0_carga(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  bool bVar2;
  
  bVar2 = false;
  if ((o->acao == 0x42) || (o->acao == 0x43)) {
    o->field_0x11e = 0;
    bVar2 = true;
  }
  power_limpa_linha_de_cima(o,p,in);
  uVar1 = o->barra;
  if (bVar2) {
    if (uVar1 == *(ushort *)&o->field_0x14e) {
      o->field_0x153 = o->field_0x153 & 0xf0;
      o->field_0x153 = (byte)(uVar1 >> 9) & 7 | o->field_0x153;
      o->field_0x154 = 0;
      goto LAB_000339d6;
    }
  }
  else if (uVar1 == *(ushort *)&o->field_0x14e) {
    o->field_0x14d = 6;
    goto LAB_000339d6;
  }
  *(ushort *)&o->field_0x14e = uVar1;
LAB_000339d6:
  power_barra_desenha(o,p,in);
  o->field_0x154 = o->field_0x154 + '\x01';
  if ((o->est0 & 0x10) != 0) {
    o->field_0x14d = 1;
    o->field_0x154 = 0;
    o->field_0x153 = o->field_0x153 & 0xf0;
    o->field_0x153 = (short)o->vida < 0x11 | o->field_0x153;
    o->field_0x11d = 1;
    power_extra_1_abre_maximum(o,p,in);
    return;
  }
  pontuacao_atualiza(o,p,in);
  return;
}

/* $033A14 */
void power_limpa_linha_de_cima(Obj *o,Param *p,Entrada *in)

{
  char cVar1;
  int iVar2;
  undefined *puVar3;
  undefined *puVar4;
  u16 uVar5;
  uint uVar6;
  ushort uVar7;
  char unaff_D5b;
  short unaff_D6w;
  short sVar8;
  char *pcVar9;
  
  if (o->modo_extra != 0) {
    uVar5 = 0x703a;
    if (unaff_D5b != '\0') {
      uVar5 = 0x735a;
    }
    iVar2 = CONCAT22(uVar5,800);
    sVar8 = 0xc;
    do {
      Ram003c0000 = iVar2;
      iVar2 = iVar2 + 0x200000;
      sVar8 = sVar8 + -1;
    } while (sVar8 != -1);
  }
  if (unaff_D5b == '\0') {
    pcVar9 = (char *)0xb51f7;
    uVar5 = 0x703b;
    sVar8 = 9;
    uVar7 = 0x6c00;
    if (o->modo_extra != 0) {
      uVar7 = 0x6e00;
      pcVar9 = *(char **)((short)((ushort)(byte)o->field_0x1e7 << 2) + 0xb51d2);
      sVar8 = 0xc;
    }
  }
  else {
    uVar5 = 0x73bb;
    sVar8 = 9;
    pcVar9 = (char *)0xb5221;
    uVar7 = 0x8c00;
    if (o->modo_extra != 0) {
      pcVar9 = *(char **)((short)((ushort)(byte)o->field_0x1e7 << 2) + 0xb51de);
      uVar7 = 0x8e00;
      uVar5 = 0x735b;
      sVar8 = 0xc;
    }
  }
  if ((o->field_0x153 & 0x40) != 0) {
    uVar7 = uVar7 & 0xfff | 0xf000;
  }
  puVar3 = (undefined *)CONCAT22(uVar5,uVar7);
  puVar4 = puVar3;
  if (unaff_D6w != 0) {
    if (unaff_D5b == '\0') {
      puVar3 = (undefined *)CONCAT22(uVar5,uVar7 + 0x1000);
      puVar4 = puVar3;
    }
    else {
      puVar3 = (undefined *)CONCAT22(uVar5,uVar7 + 0x1000);
      puVar4 = puVar3;
    }
  }
  do {
    uVar5 = (u16)((uint)puVar3 >> 0x10);
    cVar1 = *pcVar9;
    uVar6 = CONCAT31((int3)(CONCAT22(uVar5,(short)puVar4) >> 8),cVar1);
    if ((o->modo_extra == 0) &&
       ((((cVar1 == -0x36 || (cVar1 == -0x35)) || (cVar1 == -0x18)) || (cVar1 == -0x17)))) {
      uVar6 = CONCAT22(uVar5,(short)uVar6) & 0xffff0fff | 0x5000;
    }
    Ram003c0000 = uVar6;
    Ram003c0000 = uVar6 + 0x10010;
    puVar3 = &UNK_00200010 + uVar6;
    sVar8 = sVar8 + -1;
    pcVar9 = pcVar9 + 1;
  } while (sVar8 != -1);
  return;
}

/* $033B20 */
void power_barra_desenha(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  undefined3 uVar2;
  ushort in_D0w;
  ushort uVar5;
  int iVar3;
  short sVar7;
  short sVar8;
  char cVar9;
  char unaff_D5b;
  short unaff_D6w;
  int in_A0;
  int in_A1;
  byte *pbVar10;
  byte *pbVar11;
  u32 uVar4;
  short sVar6;
  
  pbVar10 = (byte *)((short)((in_D0w >> 9) * 0xb) + in_A1);
  sVar8 = *(short *)(in_A0 + 10);
  sVar7 = 7;
  pbVar11 = pbVar10 + 1;
  if (o->modo_extra == 0) {
    uVar5 = (ushort)(*pbVar10 & 0xf0 | 0xc);
    if (unaff_D5b != '\0') {
      pbVar11 = pbVar10 + 3;
    }
  }
  else {
    if (unaff_D5b != '\0') {
      sVar8 = sVar8 + -0x40;
    }
    sVar7 = 9;
    if (o->field_0x1e7 != '\0') {
      sVar7 = 7;
      if (unaff_D5b != '\0') {
        sVar8 = sVar8 + 0x40;
        pbVar11 = pbVar10 + 3;
      }
      if ((1 < (byte)o->field_0x1e7) && (sVar7 = 5, unaff_D5b != '\0')) {
        sVar8 = sVar8 + 0x40;
        pbVar11 = pbVar11 + 2;
      }
    }
    uVar5 = (ushort)(*pbVar10 & 0xf0 | 0xe);
  }
  sVar6 = uVar5 * 0x100;
  iVar3 = CONCAT22(sVar8,sVar6);
  if (unaff_D6w != 0) {
    if (unaff_D5b == '\0') {
      iVar3 = CONCAT22(sVar8,sVar6 + 0x1000);
    }
    else {
      iVar3 = CONCAT22(sVar8,sVar6 + 0x1000);
    }
  }
  do {
    bVar1 = *pbVar11;
    uVar2 = (undefined3)((uint)iVar3 >> 8);
    uVar4 = CONCAT31(uVar2,bVar1);
    if ((unaff_D6w != 0) && (bVar1 != 0xa7)) {
      if (bVar1 == 0x87) {
        cVar9 = '\0';
        if (unaff_D5b != '\0') {
          cVar9 = ' ';
        }
        uVar4 = CONCAT31(uVar2,cVar9 + (o->field_0x154 + o->field_0x153 & 7) + 0x88);
      }
      else {
        uVar4 = CONCAT31(uVar2,bVar1 + 0x40);
      }
    }
    Ram003c0000 = uVar4;
    iVar3 = CONCAT31((int3)((uint)uVar4 >> 8),(char)uVar4 + '\x10');
    Ram003c0002 = (short)iVar3;
    iVar3 = iVar3 + 0x200000;
    sVar7 = sVar7 + -1;
    pbVar11 = pbVar11 + 1;
  } while (sVar7 != -1);
  return;
}

/* $033BF0 */
void power_maximum_pisca(Obj *o,Param *p,Entrada *in)

{
  u16 uVar2;
  int iVar1;
  short sVar3;
  u16 uVar4;
  char unaff_D5b;
  short sVar5;
  u8 *puVar6;
  int iVar7;
  u8 *puVar8;
  
  iVar7 = 0xb5036;
  uVar2 = 0x703a;
  uVar4 = 0x7900;
  if ((o->field_0x153 & 0x40) != 0) {
    uVar4 = 0xf900;
  }
  if (unaff_D5b != '\0') {
    iVar7 = 0xb503e;
    uVar2 = 0x735a;
    uVar4 = 0x9a00;
    if ((o->field_0x153 & 0x40) != 0) {
      uVar4 = 64000;
    }
  }
  puVar8 = *(u8 **)(iVar7 + (short)(((byte)o->field_0x153 & 0xf) * 4));
  iVar7 = CONCAT22(uVar2,uVar4);
  sVar5 = 2;
  do {
    sVar3 = 0xc;
    iVar1 = iVar7;
    puVar6 = puVar8;
    do {
      iVar1 = CONCAT31((int3)((uint)iVar1 >> 8),*puVar6);
      Ram003c0000 = iVar1;
      iVar1 = iVar1 + 0x200000;
      sVar3 = sVar3 + -1;
      puVar6 = puVar6 + 1;
    } while (sVar3 != -1);
    iVar7 = iVar7 + 0x10000;
    puVar8 = puVar8 + 0xd;
    sVar5 = sVar5 + -1;
  } while (sVar5 != -1);
  return;
}

/* $033C6C */
void power_time_rotulo(Obj *o,Param *p,Entrada *in)

{
  u16 uVar2;
  int iVar1;
  short sVar3;
  u16 uVar4;
  char unaff_D5b;
  u8 *puVar5;
  u32 *puVar6;
  
  puVar6 = (u32 *)0xb5056;
  uVar2 = 0x703a;
  uVar4 = 0x5b00;
  if (unaff_D5b != '\0') {
    puVar6 = (u32 *)0xb505a;
    uVar2 = 0x735a;
    uVar4 = 0x5c00;
  }
  iVar1 = CONCAT22(uVar2,uVar4);
  sVar3 = 0xc;
  puVar5 = (u8 *)*puVar6;
  do {
    iVar1 = CONCAT31((int3)((uint)iVar1 >> 8),*puVar5);
    Ram003c0000 = iVar1;
    iVar1 = iVar1 + 0x200000;
    sVar3 = sVar3 + -1;
    puVar5 = puVar5 + 1;
  } while (sVar3 != -1);
  return;
}

/* $033CB0 */
void power_extra_1_abre_maximum(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  u16 uVar2;
  int iVar3;
  ushort uVar4;
  ushort uVar5;
  u16 uVar6;
  char unaff_D5b;
  short sVar7;
  u8 *puVar8;
  int iVar9;
  u8 *puVar10;
  
  if (1 < (byte)o->field_0x11d) {
    bVar1 = o->field_0x154;
    uVar5 = (ushort)bVar1;
    iVar9 = 0xb5036;
    uVar2 = 0x703a;
    uVar4 = (ushort)*(byte *)((short)(ushort)bVar1 + 0xb500a);
    uVar6 = 0x7900;
    if (unaff_D5b != '\0') {
      iVar9 = 0xb503e;
      uVar2 = *(u16 *)((short)((ushort)bVar1 * 2) + 0xb501c);
      uVar4 = 0;
      uVar6 = 0x9a00;
    }
    puVar8 = (u8 *)
             (*(int *)(iVar9 + (short)(((byte)o->field_0x153 & 0xf) * 4)) + (int)(short)uVar4);
    iVar9 = CONCAT22(uVar2,uVar6);
    sVar7 = 2;
    iVar3 = iVar9;
    puVar10 = puVar8;
    do {
      do {
        iVar9 = CONCAT31((int3)((uint)iVar9 >> 8),*puVar8);
        Ram003c0000 = iVar9;
        iVar9 = iVar9 + 0x200000;
        uVar5 = uVar5 - 1;
        puVar8 = puVar8 + 1;
      } while (uVar5 != 0xffff);
      uVar5 = (ushort)(byte)o->field_0x154;
      iVar9 = iVar3 + 0x10000;
      puVar8 = puVar10 + 0xd;
      sVar7 = sVar7 + -1;
      iVar3 = iVar9;
      puVar10 = puVar8;
    } while (sVar7 != -1);
    o->field_0x154 = o->field_0x154 + '\x01';
    if (0xc < (byte)o->field_0x154) {
      o->field_0x14d = 2;
      o->field_0x154 = 2;
    }
  }
  pontuacao_atualiza(o,p,in);
  return;
}

/* $033D60 */
void power_extra_2_pisca(Obj *o,Param *p,Entrada *in)

{
  char cVar1;
  
  power_maximum_pisca(o,p,in);
  cVar1 = o->field_0x154 + -1;
  o->field_0x154 = cVar1;
  if (-1 < cVar1) {
    pontuacao_atualiza(o,p,in);
    return;
  }
  o->field_0x14d = 3;
  o->field_0x153 = o->field_0x153 | 0x40;
  o->field_0x154 = 1;
  pontuacao_atualiza(o,p,in);
  return;
}

/* $033D82 */
void power_extra_3_pisca_fim(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  power_maximum_pisca(o,p,in);
  bVar1 = o->field_0x154;
  o->field_0x154 = o->field_0x154 & 0xf0;
  if (-1 < (char)((bVar1 & 0xf) - 1)) {
    pontuacao_atualiza(o,p,in);
    return;
  }
  o->field_0x153 = o->field_0x153 & 0xbf;
  o->field_0x14d = 4;
  o->field_0x154 = 0;
  pontuacao_atualiza(o,p,in);
  return;
}

/* $033DB0 */
void power_extra_4_tempo(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  undefined *puVar2;
  u16 uVar3;
  ushort uVar4;
  char unaff_D5b;
  short sVar5;
  int iVar6;
  u8 *puVar7;
  
  if (o->field_0xea != '\0') {
    power_maximum_pisca(o,p,in);
    uVar1 = (byte)o->field_0x153 & 0xf;
    uVar3 = *(u16 *)((short)(uVar1 * 2) + 0xb5018);
    uVar4 = uVar1;
    if ((char)uVar1 != '\0') {
      uVar4 = uVar1 + 1;
    }
    iVar6 = 0xb56e2;
    if (unaff_D5b != '\0') {
      iVar6 = 0xb56ea;
      uVar3 = 0x737b;
      if ((char)uVar1 != '\0') {
        uVar3 = 0x737a;
      }
    }
    puVar7 = (u8 *)
             ((int)(short)((ushort)(byte)o->field_0xea * (uVar4 + 9)) +
             *(int *)(iVar6 + (short)(uVar1 * 4)));
    puVar2 = (undefined *)((uint)CONCAT21(uVar3,*puVar7) << 8);
    sVar5 = uVar4 + 7;
    do {
      puVar7 = puVar7 + 1;
      iVar6 = CONCAT31((int3)((uint)puVar2 >> 8),*puVar7);
      Ram003c0000 = iVar6;
      if ((o->field_0x153 & 0xf) == 0) {
        puVar2 = (undefined *)(iVar6 + 0x200000);
      }
      else {
        Ram003c0000 = iVar6 + 0x10010;
        puVar2 = &UNK_00200010 + iVar6;
      }
      sVar5 = sVar5 + -1;
    } while (sVar5 != -1);
    pontuacao_atualiza(o,p,in);
    return;
  }
  o->field_0x14d = 5;
  o->field_0x154 = 0xc;
  power_extra_5_fecha_maximum(o,p,in);
  return;
}

/* $033E5E */
void power_extra_5_fecha_maximum(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  u16 uVar2;
  int iVar3;
  ushort uVar4;
  ushort uVar5;
  u16 uVar6;
  char unaff_D5b;
  short sVar7;
  u8 *puVar8;
  int iVar9;
  u8 *puVar10;
  
  power_limpa_linha_de_cima(o,p,in);
  if (-1 < (char)o->field_0x154) {
    bVar1 = o->field_0x154;
    uVar5 = (ushort)bVar1;
    iVar9 = 0xb5046;
    uVar2 = 0x703a;
    uVar4 = (ushort)*(byte *)((short)(ushort)bVar1 + 0xb500a);
    uVar6 = 0x7900;
    if (unaff_D5b != '\0') {
      iVar9 = 0xb504e;
      uVar2 = *(u16 *)((short)((ushort)bVar1 * 2) + 0xb501c);
      uVar4 = 0;
      uVar6 = 0x9a00;
    }
    puVar8 = (u8 *)
             (*(int *)(iVar9 + (short)(((byte)o->field_0x153 & 0xf) * 4)) + (int)(short)uVar4);
    iVar9 = CONCAT22(uVar2,uVar6);
    sVar7 = 2;
    iVar3 = iVar9;
    puVar10 = puVar8;
    do {
      do {
        iVar9 = CONCAT31((int3)((uint)iVar9 >> 8),*puVar8);
        Ram003c0000 = iVar9;
        iVar9 = iVar9 + 0x200000;
        uVar5 = uVar5 - 1;
        puVar8 = puVar8 + 1;
      } while (uVar5 != 0xffff);
      uVar5 = (ushort)(byte)o->field_0x154;
      iVar9 = iVar3 + 0x10000;
      puVar8 = puVar10 + 0xd;
      sVar7 = sVar7 + -1;
      iVar3 = iVar9;
      puVar10 = puVar8;
    } while (sVar7 != -1);
    o->field_0x154 = o->field_0x154 + -1;
    if (-1 < (char)o->field_0x154) {
      pontuacao_atualiza(o,p,in);
      return;
    }
  }
  if ((o->est0 & 0x10) == 0) {
    o->field_0x14d = 0;
    o->field_0x11d = 4;
    power_extra_0_carga(o,p,in);
    return;
  }
  pontuacao_atualiza(o,p,in);
  return;
}

/* $033F1E */
void power_extra_6_parada(Obj *o,Param *p,Entrada *in)

{
  if (o->barra == *(ushort *)&o->field_0x14e) {
    pontuacao_atualiza(o,p,in);
    return;
  }
  o->field_0x14d = 0;
  power_extra_0_carga(o,p,in);
  return;
}

/* $034526 */
void power_estoque(Obj *o,Param *p,Entrada *in)

{
  byte extraout_D0b;
  byte bVar1;
  int iVar2;
  
  if (*(char *)((short)(o->cpu & 0x7f) + 0x10ecd1) != '\0') {
    power_painel(o,p,in);
    return;
  }
  if ((cRam0010a849 != '\x06') && (o->est_1ec == 2)) {
    power_painel(o,p,in);
    return;
  }
  if (o->modo_extra != 0) {
    power_painel(o,p,in);
    return;
  }
  bVar1 = o->estoque;
  if (-1 < (char)o->field_0x15d) {
    power_estoque_vazio(o,p,in);
    o->field_0x15d = o->field_0x15d | 0x80;
    bVar1 = extraout_D0b;
    if (extraout_D0b == 0) {
      o->field_0x15e = 0;
    }
  }
  if ((o->field_0x15d & 0x20) == 0) {
    if (o->field_0x15e == bVar1) {
      power_painel(o,p,in);
      return;
    }
    if ((byte)o->field_0x15e < bVar1) {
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
    iVar2 = 0x345d8;
    if ((o->field_0x15d & 0x40) != 0) {
      iVar2 = 0x34600;
    }
    (**(code **)(iVar2 + (short)((ushort)(byte)o->field_0x15c << 2)))();
  }
  power_painel(o,p,in);
  return;
}

/* $034624 */
void power_estoque_passo_0(Obj *o,Param *p,Entrada *in)

{
  o->field_0x15c = o->field_0x15c + '\x01';
  o->field_0x15d = o->field_0x15d & 0xf0;
  o->field_0x15d = o->field_0x15d | 2;
  return;
}

/* $034636 */
void power_estoque_passo_1(Obj *o,Param *p,Entrada *in)

{
  short extraout_D1w;
  
  power_estoque_atraso(o,p,in);
  if (extraout_D1w < 0) {
    return;
  }
  power_estoque_bolinha(o,p,in);
  o->field_0x15d = o->field_0x15d & 0xf0;
  o->field_0x15d = o->field_0x15d | 2;
  o->field_0x15c = o->field_0x15c + '\x01';
  return;
}

/* $03465A */
void power_estoque_passo_2(Obj *o,Param *p,Entrada *in)

{
  short extraout_D1w;
  
  power_estoque_atraso(o,p,in);
  if (extraout_D1w < 0) {
    return;
  }
  power_estoque_bolinha(o,p,in);
  o->field_0x15d = o->field_0x15d & 0xf0;
  o->field_0x15d = o->field_0x15d | 2;
  o->field_0x15c = o->field_0x15c + '\x01';
  return;
}

/* $03467E */
void power_estoque_passo_3(Obj *o,Param *p,Entrada *in)

{
  short extraout_D1w;
  
  power_estoque_atraso(o,p,in);
  if (extraout_D1w < 0) {
    return;
  }
  power_estoque_bolinha(o,p,in);
  o->field_0x15d = o->field_0x15d & 0xf0;
  o->field_0x15d = o->field_0x15d | 2;
  o->field_0x15c = o->field_0x15c + '\x01';
  return;
}

/* $0346A2 */
void power_estoque_passo_4(Obj *o,Param *p,Entrada *in)

{
  short extraout_D1w;
  
  power_estoque_atraso(o,p,in);
  if (extraout_D1w < 0) {
    return;
  }
  o->field_0x15d = o->field_0x15d & 0xf0;
  o->field_0x15d = o->field_0x15d | 2;
  o->field_0x15c = o->field_0x15c + '\x01';
  power_estoque_bolinha(o,p,in);
  return;
}

/* $0346C6 */
void power_estoque_passo_5(Obj *o,Param *p,Entrada *in)

{
  short extraout_D1w;
  
  power_estoque_atraso(o,p,in);
  if (extraout_D1w < 0) {
    return;
  }
  power_estoque_bolinha(o,p,in);
  o->field_0x15d = o->field_0x15d & 0xf0;
  o->field_0x15d = o->field_0x15d | 2;
  o->field_0x15c = o->field_0x15c + '\x01';
  return;
}

/* $0346EA */
void power_estoque_bolinha(Obj *o,Param *p,Entrada *in)

{
  u16 unaff_D3w;
  int iVar1;
  
  iVar1 = 0x34792;
  if ((o->cpu & 1) != 0) {
    iVar1 = 0x3479c;
  }
  iVar1 = CONCAT22(*(u16 *)(iVar1 + (short)((ushort)(byte)o->field_0x15e * 2)),unaff_D3w);
  Ram003c0000 = iVar1;
  Ram003c0000 = iVar1 + 0x10010;
  return;
}

/* $034722 */
void power_estoque_atraso(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  bVar1 = (o->field_0x15d & 0xf) - 1;
  if (-1 < (char)bVar1) {
    o->field_0x15d = o->field_0x15d & 0xf0;
    o->field_0x15d = bVar1 | o->field_0x15d;
  }
  return;
}

/* $03473E */
void power_estoque_sobe_fim(Obj *o,Param *p,Entrada *in)

{
  o->field_0x15d = o->field_0x15d & 0xdf;
  o->field_0x15e = o->field_0x15e + '\x01';
  return;
}

/* $03474A */
void power_estoque_desce_fim(Obj *o,Param *p,Entrada *in)

{
  short extraout_D1w;
  int iVar1;
  
  power_estoque_atraso(o,p,in);
  if (extraout_D1w < 0) {
    return;
  }
  iVar1 = 0x34792;
  if ((o->cpu & 1) != 0) {
    iVar1 = 0x3479c;
  }
  iVar1 = CONCAT22(*(u16 *)(iVar1 + (short)((ushort)(byte)o->field_0x15e * 2)),0x58a8);
  Ram003c0000 = iVar1;
  Ram003c0000 = iVar1 + 0x10010;
  o->field_0x15d = o->field_0x15d & 0xdf;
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

/* $03480C */
void power_painel(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  
  if (o->modo_extra == 0) {
    return;
  }
  if (o->est_1ec == 2) {
    return;
  }
  pcVar1 = (char *)0x10ecd1;
  if ((o->cpu & 1) != 0) {
    pcVar1 = (char *)0x10ecd2;
  }
  if (*pcVar1 != '\0') {
    return;
  }
  (**(code **)((short)((ushort)(byte)o->field_0x11f << 2) + 0x3484a))();
  return;
}

/* $03488A */
void power_painel_fora(Obj *o,Param *p,Entrada *in)

{
  o->field_0x11e = 0xff;
  power_painel_adv_ex(o,p,in);
  if (o->field_0x11d == '\0') {
    return;
  }
  o->field_0x11f = o->field_0x11f + '\x01';
  o->field_0x11c = 2;
  return;
}

/* $0348CE */
void power_painel_vira_1(Obj *o,Param *p,Entrada *in)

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
  
  bVar1 = o->field_0x11c - 1;
  o->field_0x11c = bVar1;
  if ((int)((uint)bVar1 << 0x18) < 0) {
    o->field_0x11f = o->field_0x11f + '\x01';
    o->field_0x11c = 2;
  }
  bVar1 = o->cpu & 3;
  uVar2 = (ushort)(byte)(o->field_0x1e7 + 1);
  if (cRam0010ecc6 == '\0') {
    uVar2 = 0;
  }
  iVar8 = 0x34b74;
  if (bVar1 != 0) {
    iVar8 = 0x34ba4;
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

/* $034910 */
void power_painel_vira_2(Obj *o,Param *p,Entrada *in)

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
  
  bVar1 = o->field_0x11c - 1;
  o->field_0x11c = bVar1;
  if ((int)((uint)bVar1 << 0x18) < 0) {
    o->field_0x11f = o->field_0x11f + '\x01';
    o->field_0x11c = 2;
  }
  bVar1 = o->cpu & 3;
  uVar2 = (ushort)(byte)(o->field_0x1e7 + 1);
  if (cRam0010ecc6 == '\0') {
    uVar2 = 0;
  }
  iVar8 = 0x34b7c;
  if (bVar1 != 0) {
    iVar8 = 0x34bac;
  }
  puVar9 = *(u8 **)
            (*(int *)(iVar8 + (short)((o->modo_extra & 1) * 4)) + (int)(short)(uVar2 * 4));
  uVar5 = 0x7038;
  uVar3 = 0xf400;
  if (bVar1 != 0) {
    uVar5 = 0x73f8;
    uVar3 = 0xf500;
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

/* $03497E */
void power_painel_vira_3(Obj *o,Param *p,Entrada *in)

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
  
  bVar1 = o->field_0x11c - 1;
  o->field_0x11c = bVar1;
  if ((int)((uint)bVar1 << 0x18) < 0) {
    o->field_0x11f = o->field_0x11f + '\x01';
    o->field_0x11c = 2;
  }
  bVar1 = o->cpu & 3;
  uVar2 = (ushort)(byte)(o->field_0x1e7 + 1);
  if (cRam0010ecc6 == '\0') {
    uVar2 = 0;
  }
  iVar8 = 0x34b84;
  if (bVar1 != 0) {
    iVar8 = 0x34bb4;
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

/* $0349C0 */
void power_painel_vira_4(Obj *o,Param *p,Entrada *in)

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
  
  bVar1 = o->field_0x11c - 1;
  o->field_0x11c = bVar1;
  if ((int)((uint)bVar1 << 0x18) < 0) {
    o->field_0x11f = o->field_0x11f + '\x01';
    o->field_0x11c = 2;
  }
  bVar1 = o->cpu & 3;
  uVar2 = (ushort)(byte)(o->field_0x1e7 + 1);
  if (cRam0010ecc6 == '\0') {
    uVar2 = 0;
  }
  iVar8 = 0x34b8c;
  if (bVar1 != 0) {
    iVar8 = 0x34bbc;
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

/* $034A02 */
void power_painel_vira_5(Obj *o,Param *p,Entrada *in)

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
  
  bVar1 = o->field_0x11c - 1;
  o->field_0x11c = bVar1;
  if ((int)((uint)bVar1 << 0x18) < 0) {
    o->field_0x11f = o->field_0x11f + '\x01';
    o->field_0x11c = 2;
  }
  bVar1 = o->cpu & 3;
  uVar2 = (ushort)(byte)(o->field_0x1e7 + 1);
  if (cRam0010ecc6 == '\0') {
    uVar2 = 0;
  }
  iVar8 = 0x34b94;
  if (bVar1 != 0) {
    iVar8 = 0x34bc4;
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

/* $034A44 */
void power_painel_vira_6(Obj *o,Param *p,Entrada *in)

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
  
  bVar1 = o->field_0x11c - 1;
  o->field_0x11c = bVar1;
  if ((int)((uint)bVar1 << 0x18) < 0) {
    o->field_0x11f = o->field_0x11f + '\x01';
    o->field_0x11c = 2;
  }
  bVar1 = o->cpu & 3;
  uVar2 = (ushort)(byte)(o->field_0x1e7 + 1);
  if (cRam0010ecc6 == '\0') {
    uVar2 = 0;
  }
  iVar8 = 0x34b9c;
  if (bVar1 != 0) {
    iVar8 = 0x34bcc;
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

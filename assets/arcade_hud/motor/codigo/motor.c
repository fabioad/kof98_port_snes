/* C do Ghidra para as rotinas de motor; na dúvida, vale o .asm. */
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

/* $003662 */
void polar_to_xy(Obj *o,Param *p,Entrada *in,uint d0,uint d1)

{
  u32 extraout_D1;
  
  motor_003678(o,p,in,d0,d1);
  motor_00367c(o,p,in,d0,CONCAT31((int3)((uint)extraout_D1 >> 8),(char)d1));
  return;
}

/* $003678 */
void motor_003678(Obj *o,Param *p,Entrada *in,uint d0,uint d1)

{
  byte bVar1;
  
  bVar1 = (char)d1 + 0x40;
  if ((char)bVar1 < '\0') {
    d0 = -d0;
  }
  if (*(ushort *)(&UNK_00c04000 + (short)((ushort)bVar1 * 2)) != 1) {
    add_signed(o,p,in,d0,*(ushort *)(&UNK_00c04000 + (short)((ushort)bVar1 * 2)));
    return;
  }
  return;
}

/* $00367C */
void motor_00367c(Obj *o,Param *p,Entrada *in,uint d0,uint d1)

{
  if ((char)d1 < '\0') {
    d0 = -d0;
  }
  if (*(ushort *)(&UNK_00c04000 + (short)(((ushort)d1 & 0xff) * 2)) != 1) {
    add_signed(o,p,in,d0,*(ushort *)(&UNK_00c04000 + (short)(((ushort)d1 & 0xff) * 2)));
    return;
  }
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

/* $003822 */
void motor_003822(Obj *o,Param *p,Entrada *in,uint d0,uint d1,uint d2,uint d3)

{
  uint uVar1;
  uint uVar2;
  byte bVar3;
  
  bVar3 = d1 + 0x1400000 < d3 + 0x1400000;
  uVar2 = (d1 + 0x1400000) - (d3 + 0x1400000);
  if ((bool)bVar3) {
    uVar2 = -uVar2;
  }
  uVar1 = (d2 + 0x1400000) - (d0 + 0x1400000);
  if (d2 + 0x1400000 < d0 + 0x1400000) {
    uVar1 = -uVar1;
    bVar3 = bVar3 | 2;
  }
  uVar1 = uVar1 >> 0x10;
  uVar2 = uVar2 >> 0x10;
  while( true ) {
    if ((((ushort)uVar2 | (ushort)uVar1) & 0xffc0) == 0) break;
    uVar1 = (uint)(ushort)((ushort)uVar1 >> 1);
    uVar2 = (uint)(ushort)((ushort)uVar2 >> 1);
  }
  if (bVar3 == 2) {
    return;
  }
  if (bVar3 == 3) {
    return;
  }
  if (bVar3 != 1) {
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

/* $004F2C */
void paletas_soma_brilho_lista(Obj *o,Param *p,Entrada *in,void *a0)

{
  short extraout_D0w;
  u16 extraout_D1w;
  ushort unaff_D2w;
  ushort uVar1;
  uint unaff_D4;
  ushort uVar2;
  short sVar3;
  ushort *puVar4;
  ushort *extraout_A0;
  ushort *puVar5;
  u16 *extraout_A1;
  
  puVar5 = puRam0010d926;
  while (-1 < (short)*(ushort *)a0) {
    puVar4 = (ushort *)((int)a0 + 2);
    *puVar5 = *(ushort *)a0;
    sVar3 = 0xe;
    do {
      uVar1 = *puVar4;
      uVar2 = (ushort)CONCAT31((int3)(unaff_D4 >> 8),*(u8 *)puVar4);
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
      puVar5 = extraout_A1 + 1;
      *extraout_A1 = extraout_D1w;
      sVar3 = sVar3 + -1;
      puVar4 = extraout_A0;
      a0 = extraout_A0;
    } while (sVar3 != -1);
  }
  *puVar5 = 0xffff;
  puRam0010d926 = puVar5;
  return;
}

/* $004F8C */
void paletas_soma_brilho_faixas(Obj *o,Param *p,Entrada *in,void *a0)

{
  short extraout_D0w;
  u16 extraout_D1w;
  ushort unaff_D2w;
  ushort uVar1;
  uint unaff_D4;
  ushort uVar2;
  short sVar3;
  short *extraout_A0;
  ushort *puVar4;
  u16 *extraout_A1;
  ushort *puVar5;
  
  puVar4 = puRam0010d926;
  while (-1 < *(short *)a0) {
    puVar5 = (ushort *)(&UNK_002d77f0 + *(short *)a0 * 0x20);
    *puVar4 = *puVar5;
    *puVar4 = *puVar4 & 0xff;
    sVar3 = 0xe;
    do {
      puVar5 = puVar5 + 1;
      uVar1 = *puVar5;
      uVar2 = (ushort)CONCAT31((int3)(unaff_D4 >> 8),*(u8 *)puVar5);
      cor_para_rgb(o,(Param *)&UNK_002d77f0,in,uVar1,uVar2);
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
      motor_0050f6(o,(Param *)&UNK_002d77f0,in,unaff_D2w,uVar1,(ushort)unaff_D4);
      puVar4 = extraout_A1 + 1;
      *extraout_A1 = extraout_D1w;
      sVar3 = sVar3 + -1;
      a0 = extraout_A0;
    } while (sVar3 != -1);
  }
  *puVar4 = 0xffff;
  puRam0010d926 = puVar4;
  return;
}

/* $004FF4 */
void paletas_soma_brilho(Obj *o,Param *p,Entrada *in,void *a0)

{
  short extraout_D0w;
  u16 extraout_D1w;
  ushort unaff_D2w;
  ushort uVar1;
  uint unaff_D4;
  ushort uVar2;
  short sVar3;
  ushort *extraout_A0;
  ushort *puVar4;
  u16 *extraout_A1;
  ushort *puVar5;
  
  puVar4 = puRam0010d926;
  while( true ) {
    uVar1 = *(ushort *)a0;
    if ((short)uVar1 < 0) break;
    *puVar4 = *(ushort *)((int)a0 + 2);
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
      a0 = extraout_A0;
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

/* $005A74 */
void brilho_desce(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  char cVar2;
  
  uRam0010d92e = o->acao_c;
  paletas_soma_brilho(o,p,in,*(void **)&o->acao_e);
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

/* $0070D6 */
void fix_escreve_bloco(Obj *o,Param *p,Entrada *in,void *a0,uint d0,ushort d1,ushort d2,ushort d3)

{
  char cVar1;
  int iVar2;
  char *extraout_A0;
  char *pcVar3;
  char *extraout_A0_00;
  
  iVar2 = fix_posicao_para_vram(o,p,in,(ushort)d0,d1);
  iVar2 = CONCAT22((short)((uint)iVar2 >> 0x10),d2);
  pcVar3 = extraout_A0;
  while( true ) {
    cVar1 = *pcVar3;
    iVar2 = CONCAT31((int3)((uint)iVar2 >> 8),cVar1);
    if (cVar1 == -1) break;
    if (cVar1 == '\r') {
      d1 = d3 + d1;
      iVar2 = fix_posicao_para_vram(o,p,in,(ushort)d0,d1);
      iVar2 = CONCAT22((short)((uint)iVar2 >> 0x10),d2);
      pcVar3 = extraout_A0_00;
    }
    else {
      Ram003c0000 = iVar2;
      iVar2 = iVar2 + 0x200000;
      pcVar3 = pcVar3 + 1;
    }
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

/* $00722A */
void fix_apaga_bloco_2(Obj *o,Param *p,Entrada *in,uint d0,ushort d2,ushort d3)

{
  int iVar1;
  int iVar2;
  ushort uVar3;
  int iVar4;
  ushort uVar5;
  
  iVar1 = CONCAT22((short)d0,0xf20);
  iVar4 = 0;
  iVar2 = iVar1;
  uVar3 = d2;
  do {
    do {
      uVar5 = (ushort)((uint)iVar2 >> 0x10);
      if ((0x7021 < uVar5) && (uVar5 < 0x74de)) {
        Ram003c0000 = iVar2;
      }
      uVar3 = uVar3 - 1;
      iVar2 = iVar2 + 0x200000;
    } while (uVar3 != 0xffff);
    iVar4 = iVar4 + 0x10000;
    iVar2 = iVar4 + iVar1;
    d3 = d3 - 1;
    uVar3 = d2;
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

/* $0073B2 */
void fix_desenha_mapa(Obj *o,Param *p,Entrada *in,void *a0,ushort d0)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  ushort *puVar5;
  ushort *puVar6;
  
  puVar5 = (ushort *)((int)a0 + 2);
  uVar3 = (ushort)*(byte *)((int)a0 + 1);
  do {
    uVar4 = (ushort)*(byte *)a0;
    puVar6 = puVar5;
    uVar1 = d0;
    do {
      puVar5 = puVar6 + 1;
      uVar2 = *puVar6;
      if (-1 < (char)bRam0010e4fc) {
        uVar2 = (ushort)bRam0010e4fc << 0xc | uVar2 & 0xfff;
      }
      Ram003c0000 = CONCAT22(uVar1,uVar2);
      uVar1 = uVar1 + 0x20;
      uVar4 = uVar4 - 1;
      puVar6 = puVar5;
    } while (uVar4 != 0xffff);
    d0 = d0 + 1;
    uVar3 = uVar3 - 1;
  } while (uVar3 != 0xffff);
  return;
}

/* $0073EC */
void fix_desenha_mapa_2(Obj *o,Param *p,Entrada *in,void *a0,ushort d0)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  ushort *puVar5;
  
  puVar5 = (ushort *)((int)a0 + 2);
  uVar3 = (ushort)*(byte *)((int)a0 + 1);
  do {
    uVar4 = (ushort)*(byte *)a0;
    uVar2 = d0;
    do {
      if ((0x7021 < uVar2) && (uVar2 < 0x74de)) {
        uVar1 = *puVar5;
        if (-1 < (char)bRam0010e4fc) {
          uVar1 = (ushort)bRam0010e4fc << 0xc | uVar1 & 0xfff;
        }
        Ram003c0000 = CONCAT22(uVar2,uVar1);
      }
      puVar5 = puVar5 + 1;
      uVar2 = uVar2 + 0x20;
      uVar4 = uVar4 - 1;
    } while (uVar4 != 0xffff);
    d0 = d0 + 1;
    uVar3 = uVar3 - 1;
  } while (uVar3 != 0xffff);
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

/* $0075C4 */
void fix_texto_grande(Obj *o,Param *p,Entrada *in,void *a0,uint d2)

{
  byte bVar1;
  short sVar2;
  short sVar4;
  int iVar3;
  ushort *puVar5;
  ushort uStack_2;
  
code_r0x000075c4:
  if ((char)bRam0010e4fc < '\0') {
    puVar5 = (ushort *)((int)a0 + 3);
    uStack_2 = (ushort)*(byte *)((int)a0 + 2) << 8;
  }
  else {
    puVar5 = (ushort *)((int)a0 + 3);
    uStack_2 = (ushort)(*(byte *)((int)a0 + 2) & 0xf) << 8;
    uStack_2 = (ushort)bRam0010e4fc << 0xc | uStack_2;
  }
  do {
    sVar4 = (short)d2;
    uRam0010e4fa = uStack_2;
    while( true ) {
      a0 = (void *)((int)puVar5 + 1);
      bVar1 = *(byte *)puVar5;
      if ((bVar1 == 0xd) && (*(byte *)a0 == 10)) break;
      if (bVar1 == 0xfe) {
        d2 = (uint)*(ushort *)a0;
        goto code_r0x000075c4;
      }
      if (bVar1 == 0xff) {
        sRam0010e4f8 = sVar4 + 2;
        return;
      }
      iVar3 = CONCAT22((short)d2,uStack_2 | bVar1);
      Ram003c0000 = iVar3;
      iVar3 = iVar3 + 0x10000;
      sVar2 = (short)((uint)iVar3 >> 0x10);
      Ram003c0000 = CONCAT22(sVar2,(short)iVar3 + 0x100);
      d2 = (uint)(ushort)(sVar2 + 0x1f);
      puVar5 = a0;
    }
    puVar5 = puVar5 + 1;
    d2 = (uint)(ushort)(sVar4 + 2);
  } while( true );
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
void plano_cria(Obj *o,Param *p,Entrada *in,void *a0,ushort d0)

{
  byte *pbVar1;
  short sVar2;
  u32 *puVar3;
  u32 *puVar4;
  u32 *puVar5;
  
  puVar3 = (u32 *)((short)(d0 << 8) + 0x10b0b4);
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
  *puVar3 = a0;
  pbVar1 = (byte *)((short)(d0 << 8) + 0x10b144);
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
  motor_0296d6(o,p,in,CONCAT22(extraout_D0u,o->char_id),o->acao_c,0x1f);
  o->rotina = camada_monta;
  camada_monta(o,p,in);
  return;
}

/* $0119CE */
void camada_monta(Obj *o,Param *p,Entrada *in)

{
  o->pai = *(Obj **)&o->acao_e;
  if ((o->lado & 3) == 0) {
    hud_02d914(o,p,in,o->char_id,o->acao_d,o->acao_c);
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

/* $02833C */
void motor_02833c(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  void *pvVar2;
  uint uVar3;
  u16 uVar4;
  u32 unaff_D4;
  byte bVar5;
  u8 *puVar6;
  char *extraout_A0;
  char *a0;
  int extraout_A1;
  Obj *pOVar7;
  
  o->acao_a = 0;
  pOVar1 = o->pai;
  *(u16 *)&o->field_0x2e = 0xffff;
  o->char_id = 0x28;
  o->camada = 0xffff;
  o->cont_flags = 0;
  *(u16 *)&o->field_0x168 = 0;
  o->field_0x3a = 0x3e;
  *(u16 *)&o->field_0x164 = 0;
  o->acao_e = 0x10;
  o->timer_c4 = -0x25b9;
  puVar6 = (u8 *)0x10a84a;
  uVar4 = 0x7097;
  o->acao = 0;
  if (o->cpu != 0) {
    o->field_0x3a = 0x3f;
    *(u16 *)&o->field_0x164 = 8;
    o->acao = 1;
    o->acao_e = 0x10;
    o->timer_c4 = -0x25a1;
    puVar6 = (u8 *)0x10a85b;
    uVar4 = 0x7397;
  }
  *(u16 *)&o->field_0xae = 0xe20;
  o->field_0xb1 = o->field_0x3a;
  *(u16 *)&o->atacante = 0xffff;
  paletas_carrega_lista(o,(Param *)pOVar1,in);
  *(u8 **)&o->field_0xc6 = puVar6;
  *(u16 *)&o->vel_x = uVar4;
  if ((bRam0010a7f2 & '\x01' << (o->cpu & 7)) == 0) {
    if (bRam0010a849 != 7) {
      motor_029320(o,(Param *)pOVar1,in);
      return;
    }
    pOVar7 = spawn_object(o,(Param *)pOVar1,in,motor_027a98,0xd000);
    pOVar7->cpu = o->cpu;
    o->rotina = motor_029320;
    motor_029320(o,(Param *)pOVar1,in);
    return;
  }
  uVar3 = (uint)(byte)(o->cpu + 2);
  if ((bRam0010ebe7 & '\x01' << (uVar3 & 7)) == 0) {
    bRam0010ebe6 = bRam0010ebe6 & ~('\x01' << (o->cpu & 7)) & ~('\x01' << (uVar3 & 7));
    puVar6[1] = 0;
    *puVar6 = 0;
    puVar6[3] = 0;
    puVar6[4] = 0xff;
    puVar6[5] = 0xff;
    puVar6[6] = 0xff;
    puVar6[7] = 0;
    puVar6[8] = 0;
    puVar6[9] = 0;
    puVar6[0x10] = 0;
    kof_cria_objeto(o,(Param *)pOVar1,in);
    *(byte *)(extraout_A1 + 0x170) = o->cpu;
    o->rotina = motor_02843a;
    motor_02843a(o,(Param *)pOVar1,in);
    return;
  }
  a0 = *(char **)&o->field_0xc6;
  if ((((bRam0010a849 & 1) != 0) && (bRam0010a849 != 6)) && (bRam0010a849 != 7)) {
    a0[3] = '\x03';
    *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
    *(u32 *)&o->field_0x56 = uRam000b444a;
    *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
    texto_8x8(o,(Param *)pOVar1,in,&o->vel_x);
    bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
    pOVar1 = o->pai;
    *(char *)&pOVar1->acao_c = *(char *)&pOVar1->acao_c + -1;
    pvVar2 = *(void **)&o->field_0xc6;
    *(u8 *)((int)pvVar2 + 10) = 0;
    *(u8 *)((int)pvVar2 + 0xb) = 1;
    *(u8 *)((int)pvVar2 + 0xc) = 2;
    motor_028b82(o,(Param *)pOVar1,in,pvVar2);
    o->rotina = motor_028b80;
    motor_028b80(o,(Param *)pOVar1,in);
    return;
  }
  bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
  a0[5] = a0[4];
  a0[6] = a0[4];
  a0[10] = '\0';
  a0[0xb] = '\0';
  a0[0xc] = '\0';
  if (bRam0010a849 == 7) {
    a0[8] = a0[7];
    a0[9] = a0[7];
  }
  a0[3] = '\x03';
  pOVar1 = o->pai;
  *(u8 *)((int)&o->vel_empurrao + 2) = 0;
  bVar5 = *(byte *)(*(int *)&o->field_0x8c + 0x170);
  if ((((bRam0010a7f2 & '\x01' << (bVar5 & 7)) != 0) &&
      ((bRam0010ebe7 & '\x01' << ((byte)(bVar5 + 2) & 7)) != 0)) &&
     ((pvVar2 = *(void **)(*(int *)&o->field_0x8c + 0xc6), a0[4] == *(char *)((int)pvVar2 + 4) &&
      (a0[7] == *(char *)((int)pvVar2 + 7))))) {
    motor_02892a(o,(Param *)pOVar1,in,a0,pvVar2,0,
                 (ushort)CONCAT31((int3)((uint)unaff_D4 >> 8),a0[7]),0);
    a0 = extraout_A0;
  }
  *(char *)&pOVar1->acao_c = *(char *)&pOVar1->acao_c + -1;
  bVar5 = (byte)a0[4] / 3;
  if ((0xb < bVar5) && (bVar5 = 0xe, *a0 != '\x02')) {
    *a0 = '\x01';
  }
  a0[1] = bVar5;
  *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
  *(u32 *)&o->field_0x56 = uRam000b444a;
  *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
  texto_8x8(o,(Param *)pOVar1,in,&o->vel_x);
  if (bRam0010a849 == 7) {
    limpa_fix(o,(Param *)pOVar1,in);
  }
  o->rotina = motor_028b2a;
  motor_028b2a(o,(Param *)pOVar1,in);
  return;
}

/* $02843A */
void motor_02843a(Obj *o,Param *p,Entrada *in)

{
  int extraout_A1;
  
  if ((o->field_0xcf & 2) == 0) {
    return;
  }
  kof_cria_objeto(o,p,in);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  *(u32 *)(extraout_A1 + 0xc6) = *(u32 *)&o->field_0xc6;
  o->rotina = motor_028460;
  motor_028460(o,p,in);
  return;
}

/* $028460 */
void motor_028460(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  int extraout_A1;
  int extraout_A1_00;
  int extraout_A1_01;
  
  bVar1 = o->field_0xce;
  o->field_0xce = bVar1 & 0xfe;
  if ((bVar1 & 1) == 0) {
    return;
  }
  kof_cria_objeto(o,p,in);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  *(u32 *)(extraout_A1 + 0xc6) = *(u32 *)&o->field_0xc6;
  o->salvo_120 = extraout_A1;
  kof_cria_objeto(o,p,in);
  *(byte *)(extraout_A1_00 + 0x170) = o->cpu;
  *(u32 *)(extraout_A1_00 + 0xc6) = *(u32 *)&o->field_0xc6;
  *(int *)&o->timer_124 = extraout_A1_00;
  kof_cria_objeto(o,p,in);
  *(byte *)(extraout_A1_01 + 0x170) = o->cpu;
  *(u32 *)(extraout_A1_01 + 0xc6) = *(u32 *)&o->field_0xc6;
  *(int *)&o->field_0x128 = extraout_A1_01;
  o->rotina = motor_0284c0;
  return;
}

/* $0284C0 */
void motor_0284c0(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  u16 uVar2;
  byte bVar3;
  char cVar4;
  short sVar5;
  byte bVar6;
  short extraout_D0w;
  uint d0;
  ushort uVar7;
  uint extraout_D0;
  uint uVar8;
  uint extraout_D1;
  byte bVar9;
  undefined3 uVar10;
  u32 unaff_D4;
  u32 unaff_D7;
  short sVar11;
  uint d7;
  int iVar12;
  u8 *puVar13;
  char *extraout_A0;
  char *a0;
  char *extraout_A0_00;
  u8 *puVar14;
  void *extraout_A1;
  void *pvVar15;
  
  bVar9 = DAT_0010fd97;
  if (o->cpu != 0) {
    bVar9 = DAT_0010fd9d;
  }
  pOVar1 = o->pai;
  if ((short)pOVar1->acao_a < 0) {
    bVar9 = 0x10;
  }
  uVar10 = (undefined3)((uint)unaff_D4 >> 8);
  bVar6 = o->cpu + 4;
  if ((bRam0010ebe7 & '\x01' << (bVar6 & 7)) == 0) {
    if ((bVar9 & 0x10) != 0) {
      bRam0010ebe7 = bRam0010ebe7 | '\x01' << (bVar6 & 7);
      play_sound(o,(Param *)pOVar1,in,0x1d);
      *(char *)(*(int *)&o->field_0xc6 + 2) = (char)o->acao_c;
      return;
    }
    if (((bVar9 & 0xf) != 0) && (play_sound(o,(Param *)pOVar1,in,0x1c), (o->field_0xce & 6) == 0)) {
      if (o->acao_c == 0) {
        o->acao_c = 1;
        o->field_0xce = o->field_0xce | 2;
      }
      else {
        o->acao_c = 0;
        o->field_0xce = o->field_0xce | 4;
      }
    }
    return;
  }
  if ((o->field_0xce & 8) == 0) {
    return;
  }
  o->field_0xce = o->field_0xce & 0xbf;
  if ((bVar9 & 0xf0) != 0) {
    play_sound(o,(Param *)pOVar1,in,0x1d);
    uVar2 = *(u16 *)
             (*(int *)((short)(*(short *)&o->field_0x168 << 2) + 0xb4452) +
             (int)(short)(*(short *)&o->field_0x164 * 2));
    o->est0 = (char)((ushort)uVar2 >> 8);
    o->est1 = (char)uVar2;
    sVar11._0_1_ = o->est0;
    sVar11._1_1_ = o->est1;
    if (sVar11 == 0x26) {
      **(char **)&o->field_0xc6 = (*(char **)&o->field_0xc6)[3] + '\x02';
      bRam0010ebe6 = bRam0010ebe6 | '\x01' << (o->cpu & 7);
      o->field_0xce = o->field_0xce | 0x80;
      o->field_0x174 = bVar9 & 0xf0;
      o->acao_a = 0x1e;
      o->rotina = motor_0289ae;
      motor_0289ae(o,(Param *)pOVar1,in);
      return;
    }
    a0 = *(char **)&o->field_0xc6;
    bVar6 = a0[3];
    d0 = (uint)bVar6;
    bVar3 = o->est1;
    uVar8 = (uint)bVar3;
    if (bVar3 == a0[4]) {
      return;
    }
    if (bVar3 == a0[5]) {
      return;
    }
    uVar7 = (ushort)bVar6;
    a0[(short)uVar7 + 4] = bVar3;
    sVar5._0_1_ = o->est0;
    sVar5._1_1_ = o->est1;
    if ((sVar5 != 0x26) &&
       (((((bVar3 == 0 || (bVar3 == 0x15)) || (bVar3 == 0x16)) || ((bVar3 == 0x17 || (bVar3 == 3))))
        || ((((bVar3 == 4 || ((bVar3 == 5 || (bVar3 == 6)))) || (bVar3 == 7)) ||
            ((((bVar3 == 8 || (bVar3 == 0x1a)) || (bVar3 == 0x10)) ||
             ((DAT_0010fd82 == '\0' && (bVar3 == 0x24)))))))))) {
      if (((bRam0010a849 != 6) || ((bRam0010a7f2 & '\x01' << (o->cpu & 7)) != 0)) &&
         ((CONCAT31((int3)((uint)unaff_D7 >> 8),DAT_0010fdac) &
          1 << ((byte)(o->cpu * '\x02') & 0x1f)) != 0)) {
        a0[0x10] = a0[0x10] | '\x01' << (bVar6 & 7);
      }
    }
    a0[3] = a0[3] + '\x01';
    if (a0[3] == '\x03') {
      o->field_0xce = o->field_0xce & 0x7f;
    }
    a0[(short)uVar7 + 7] = '\0';
    if ((((bVar9 & 0x10) == 0) && (a0[(short)uVar7 + 7] = '\x01', (bVar9 & 0x20) == 0)) &&
       (a0[(short)uVar7 + 7] = '\x02', (bVar9 & 0x40) == 0)) {
      a0[(short)uVar7 + 7] = '\x03';
    }
    if ((((bRam0010a849 & 1) != 0) && (bRam0010a849 != 7)) && (bRam0010a849 != 6)) {
      if ((bRam0010a7f2 & '\x01' << (*(byte *)(*(int *)&o->field_0x8c + 0x170) & 7)) != 0) {
        cVar4 = a0[(short)uVar7 + 7];
        pvVar15 = *(void **)(*(int *)&o->field_0x8c + 0xc6);
        d7 = 2;
        do {
          sVar11 = (short)d7;
          if (((char)uVar8 == *(char *)((int)pvVar15 + sVar11 + 4)) &&
             (cVar4 == *(char *)((int)pvVar15 + sVar11 + 7))) {
            motor_02892a(o,(Param *)pOVar1,in,a0,pvVar15,d0,(ushort)CONCAT31(uVar10,cVar4),d7);
            d0 = extraout_D0;
            uVar8 = extraout_D1;
            a0 = extraout_A0;
            pvVar15 = extraout_A1;
          }
          d7 = (uint)(ushort)(sVar11 - 1U);
        } while ((ushort)(sVar11 - 1U) != 0xffff);
      }
      *(Rotina **)&o->field_0x36 = o->rotina;
      o->acao_a = 4;
      o->rotina = motor_028878;
      motor_028878(o,(Param *)pOVar1,in);
      return;
    }
    bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
    a0[5] = a0[4];
    a0[6] = a0[4];
    a0[10] = '\0';
    a0[0xb] = '\0';
    a0[0xc] = '\0';
    if (bRam0010a849 == 7) {
      a0[8] = a0[7];
      a0[9] = a0[7];
    }
    a0[3] = '\x03';
    pOVar1 = o->pai;
    *(u8 *)((int)&o->vel_empurrao + 2) = 0;
    bVar9 = *(byte *)(*(int *)&o->field_0x8c + 0x170);
    if ((((bRam0010a7f2 & '\x01' << (bVar9 & 7)) != 0) &&
        ((bRam0010ebe7 & '\x01' << ((byte)(bVar9 + 2) & 7)) != 0)) &&
       ((pvVar15 = *(void **)(*(int *)&o->field_0x8c + 0xc6), a0[4] == *(char *)((int)pvVar15 + 4)
        && (a0[7] == *(char *)((int)pvVar15 + 7))))) {
      motor_02892a(o,(Param *)pOVar1,in,a0,pvVar15,0,(ushort)CONCAT31(uVar10,a0[7]),0);
      a0 = extraout_A0_00;
    }
    *(char *)&pOVar1->acao_c = *(char *)&pOVar1->acao_c + -1;
    bVar9 = (byte)a0[4] / 3;
    if ((0xb < bVar9) && (bVar9 = 0xe, *a0 != '\x02')) {
      *a0 = '\x01';
    }
    a0[1] = bVar9;
    *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
    *(u32 *)&o->field_0x56 = uRam000b444a;
    *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
    texto_8x8(o,(Param *)pOVar1,in,&o->vel_x);
    if (bRam0010a849 == 7) {
      limpa_fix(o,(Param *)pOVar1,in);
    }
    o->rotina = motor_028b2a;
    motor_028b2a(o,(Param *)pOVar1,in);
    return;
  }
LAB_00028578:
  do {
    if ((bVar9 & 0xf) != 0) {
      play_sound(o,(Param *)pOVar1,in,0x1c);
    }
    if ((((bVar9 & 2) != 0) &&
        (*(short *)&o->field_0x168 = *(short *)&o->field_0x168 + 1, 3 < *(short *)&o->field_0x168))
       && ((4 < *(short *)&o->field_0x168 ||
           ((*(short *)&o->field_0x164 < 3 || (5 < *(short *)&o->field_0x164)))))) {
      *(u16 *)&o->field_0x168 = 0;
    }
    if (((((bVar9 & 1) != 0) &&
         (*(short *)&o->field_0x168 = *(short *)&o->field_0x168 + -1, *(short *)&o->field_0x168 < 0)
         ) && (*(u16 *)&o->field_0x168 = 3, 2 < *(short *)&o->field_0x164)) &&
       (*(short *)&o->field_0x164 < 6)) {
      *(u16 *)&o->field_0x168 = 4;
    }
    if ((bVar9 & 8) != 0) {
      *(short *)&o->field_0x164 = *(short *)&o->field_0x164 + 1;
      if (*(short *)&o->field_0x168 != 4) {
        if (*(short *)&o->field_0x164 < 9) goto LAB_00028626;
        *(u16 *)&o->field_0x164 = 0;
      }
      if (5 < *(short *)&o->field_0x164) {
        *(u16 *)&o->field_0x164 = 3;
      }
    }
LAB_00028626:
    if ((bVar9 & 4) != 0) {
      *(short *)&o->field_0x164 = *(short *)&o->field_0x164 + -1;
      if (*(short *)&o->field_0x168 != 4) {
        if (-1 < *(short *)&o->field_0x164) goto LAB_00028656;
        *(u16 *)&o->field_0x164 = 8;
      }
      if (*(short *)&o->field_0x164 < 3) {
        *(u16 *)&o->field_0x164 = 5;
      }
    }
LAB_00028656:
    motor_0286e4(o,(Param *)pOVar1,in);
    o->est0 = o->field_0xca;
    o->est1 = o->field_0xcb;
    if (extraout_D0w == 0x26) {
      if ((bRam0010a849 == 7) || (bRam0010a849 == 6)) goto LAB_00028578;
      o->field_0xce = o->field_0xce | 0x40;
    }
    if (((char)extraout_D0w != *(char *)(*(int *)&o->field_0xc6 + 4)) &&
       ((char)extraout_D0w != *(char *)(*(int *)&o->field_0xc6 + 5))) {
      iVar12 = 0xb404e;
      if (o->cpu != 0) {
        iVar12 = 0xb424a;
      }
      sVar11 = 10;
      puVar13 = (u8 *)(*(short *)(iVar12 + (short)(extraout_D0w << 1)) + iVar12);
      puVar14 = (u8 *)((int)&o->vel_x + 2);
      do {
        *puVar14 = *puVar13;
        sVar11 = sVar11 + -1;
        puVar13 = puVar13 + 1;
        puVar14 = puVar14 + 1;
      } while (sVar11 != -1);
      *(u16 *)&o->x = *(u16 *)((short)(extraout_D0w * 2) + 0xb44c0);
      *(u16 *)&o->field_0x1c = *(u16 *)((short)(extraout_D0w * 2) + 0xb450e);
      texto_8x8(o,(Param *)pOVar1,in,&o->vel_x);
      kof_mostra_sprite(o,(Param *)pOVar1,in);
      return;
    }
  } while( true );
}

/* $0286E4 */
void motor_0286e4(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $028878 */
void motor_028878(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  void *a0;
  ushort uVar1;
  byte bVar2;
  short extraout_D0w;
  
  uRam0010d92e = 0;
  bVar2 = o->field_0xcf;
  o->field_0xcf = bVar2 | 1;
  if ((bVar2 & 1) == 0) {
    uVar1 = o->acao_a - 1;
    o->acao_a = uVar1;
    if ((short)uVar1 < 0) {
      o->rotina = *(Rotina **)&o->field_0x36;
      bVar2 = 0x10;
      if ('\x01' < *(char *)(*(int *)&o->field_0xc6 + 3)) {
        bVar2 = 0x20;
      }
      o->field_0xce = bVar2 | o->field_0xce;
      if ('\x02' < *(char *)(*(int *)&o->field_0xc6 + 3)) {
        *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
        *(u32 *)&o->field_0x56 = uRam000b444a;
        *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
        texto_8x8(o,p,in,&o->vel_x);
        bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
        p_00 = o->pai;
        *(char *)&p_00->acao_c = *(char *)&p_00->acao_c + -1;
        a0 = *(void **)&o->field_0xc6;
        *(u8 *)((int)a0 + 10) = 0;
        *(u8 *)((int)a0 + 0xb) = 1;
        *(u8 *)((int)a0 + 0xc) = 2;
        motor_028b82(o,(Param *)p_00,in,a0);
        o->rotina = motor_028b80;
        motor_028b80(o,(Param *)p_00,in);
        return;
      }
      do {
        *(short *)&o->field_0x164 = *(short *)&o->field_0x164 + 1;
        if (*(short *)&o->field_0x168 == 4) {
LAB_000288ea:
          if (5 < *(short *)&o->field_0x164) {
            *(u16 *)&o->field_0x164 = 3;
          }
        }
        else if (8 < *(short *)&o->field_0x164) {
          *(u16 *)&o->field_0x164 = 0;
          goto LAB_000288ea;
        }
        motor_0286e4(o,p,in);
        if (((char)extraout_D0w != *(char *)(*(int *)&o->field_0xc6 + 4)) &&
           ((char)extraout_D0w != *(char *)(*(int *)&o->field_0xc6 + 5))) {
          *(u16 *)&o->x = *(u16 *)((short)(extraout_D0w * 2) + 0xb44c0);
          *(u16 *)&o->field_0x1c = *(u16 *)((short)(extraout_D0w * 2) + 0xb450e);
          kof_mostra_sprite(o,p,in);
          return;
        }
      } while( true );
    }
    uRam0010d92e = 0xffc1;
  }
  else {
    o->field_0xcf = o->field_0xcf & 0xfe;
    uRam0010d92e = 0;
  }
  paletas_soma_brilho(o,p,in,&o->field_0xae);
  kof_mostra_sprite(o,p,in);
  return;
}

/* $02892A */
void motor_02892a(Obj *o,Param *p,Entrada *in,void *a0,void *a1,uint d0,ushort d4,uint d7)

{
  short sVar1;
  char cVar2;
  char cVar3;
  
  sVar1 = (short)d0;
  if ((((*(char *)((int)a0 + sVar1 + 4) == '\x15') || (*(char *)((int)a0 + sVar1 + 4) == '\x16')) ||
      (*(char *)((int)a0 + sVar1 + 4) == '\x17')) || (*(char *)((int)a0 + sVar1 + 4) == '$')) {
    cVar2 = '\0';
    if ((*(byte *)((int)a0 + 0x10) & '\x01' << (d0 & 7)) != 0) {
      cVar2 = -1;
    }
    cVar3 = '\0';
    if ((*(byte *)((int)a1 + 0x10) & '\x01' << (d7 & 7)) != 0) {
      cVar3 = -1;
    }
    if (cVar3 != cVar2) {
      return;
    }
  }
  *(byte *)((int)a0 + sVar1 + 7) = (char)d4 + 1U & 3;
  return;
}

/* $0289AE */
void motor_0289ae(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    motor_0289b8(o,p,in);
    return;
  }
  return;
}

/* $0289B8 */
void motor_0289b8(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  byte bVar1;
  ushort uVar2;
  uint extraout_D0;
  uint d0;
  uint extraout_D1;
  char cVar4;
  uint uVar3;
  u8 uVar5;
  u16 unaff_D4w;
  byte bVar6;
  uint d7;
  short sVar7;
  u32 unaff_D7;
  char *extraout_A0;
  char *a0;
  char *extraout_A0_00;
  void *extraout_A1;
  void *pvVar8;
  
  a0 = *(char **)&o->field_0xc6;
  bVar6 = a0[3];
  d0 = (uint)bVar6;
  uVar3 = (uint)*(byte *)(*(int *)(o->empurrao + (short)(ushort)(byte)(bVar6 << 2) + 0x7c) + 0xd8);
  while ((cVar4 = (char)uVar3, cVar4 == a0[4] || (cVar4 == a0[5]))) {
    uVar3 = (uint)(byte)(cVar4 + 1U);
    if ('%' < (char)(cVar4 + 1U)) {
      uVar3 = 0;
    }
  }
  o->acao_a = 0x14;
  o->rotina = motor_028a12;
  bVar1 = o->field_0x174;
  play_sound(o,p,in,0x1d);
  uVar2 = (ushort)bVar6;
  a0[(short)uVar2 + 4] = cVar4;
  sVar7._0_1_ = o->est0;
  sVar7._1_1_ = o->est1;
  if ((sVar7 != 0x26) &&
     (((((((cVar4 == '\0' || (cVar4 == '\x15')) || (cVar4 == '\x16')) ||
         ((cVar4 == '\x17' || (cVar4 == '\x03')))) || (cVar4 == '\x04')) ||
       (((cVar4 == '\x05' || (cVar4 == '\x06')) ||
        ((cVar4 == '\a' || (((cVar4 == '\b' || (cVar4 == '\x1a')) || (cVar4 == '\x10')))))))) ||
      ((DAT_0010fd82 == '\0' && (cVar4 == '$')))))) {
    if (((bRam0010a849 != 6) || ((bRam0010a7f2 & '\x01' << (o->cpu & 7)) != 0)) &&
       ((CONCAT31((int3)((uint)unaff_D7 >> 8),DAT_0010fdac) & 1 << ((byte)(o->cpu * '\x02') & 0x1f))
        != 0)) {
      a0[0x10] = a0[0x10] | '\x01' << (d0 & 7);
    }
  }
  a0[3] = a0[3] + '\x01';
  if (a0[3] == '\x03') {
    o->field_0xce = o->field_0xce & 0x7f;
  }
  a0[(short)uVar2 + 7] = '\0';
  if ((((bVar1 & 0x10) == 0) && (a0[(short)uVar2 + 7] = '\x01', (bVar1 & 0x20) == 0)) &&
     (a0[(short)uVar2 + 7] = '\x02', (bVar1 & 0x40) == 0)) {
    a0[(short)uVar2 + 7] = '\x03';
  }
  uVar5 = (u8)((ushort)unaff_D4w >> 8);
  if ((((bRam0010a849 & 1) != 0) && (bRam0010a849 != 7)) && (bRam0010a849 != 6)) {
    if ((bRam0010a7f2 & '\x01' << (*(byte *)(*(int *)&o->field_0x8c + 0x170) & 7)) != 0) {
      cVar4 = a0[(short)uVar2 + 7];
      pvVar8 = *(void **)(*(int *)&o->field_0x8c + 0xc6);
      d7 = 2;
      do {
        sVar7 = (short)d7;
        if (((char)uVar3 == *(char *)((int)pvVar8 + sVar7 + 4)) &&
           (cVar4 == *(char *)((int)pvVar8 + sVar7 + 7))) {
          motor_02892a(o,p,in,a0,pvVar8,d0,CONCAT11(uVar5,cVar4),d7);
          d0 = extraout_D0;
          uVar3 = extraout_D1;
          a0 = extraout_A0;
          pvVar8 = extraout_A1;
        }
        d7 = (uint)(ushort)(sVar7 - 1U);
      } while ((ushort)(sVar7 - 1U) != 0xffff);
    }
    *(Rotina **)&o->field_0x36 = o->rotina;
    o->acao_a = 4;
    o->rotina = motor_028878;
    motor_028878(o,p,in);
    return;
  }
  bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
  a0[5] = a0[4];
  a0[6] = a0[4];
  a0[10] = '\0';
  a0[0xb] = '\0';
  a0[0xc] = '\0';
  if (bRam0010a849 == 7) {
    a0[8] = a0[7];
    a0[9] = a0[7];
  }
  a0[3] = '\x03';
  p_00 = o->pai;
  *(u8 *)((int)&o->vel_empurrao + 2) = 0;
  bVar6 = *(byte *)(*(int *)&o->field_0x8c + 0x170);
  if ((((bRam0010a7f2 & '\x01' << (bVar6 & 7)) != 0) &&
      ((bRam0010ebe7 & '\x01' << ((byte)(bVar6 + 2) & 7)) != 0)) &&
     ((pvVar8 = *(void **)(*(int *)&o->field_0x8c + 0xc6), a0[4] == *(char *)((int)pvVar8 + 4) &&
      (a0[7] == *(char *)((int)pvVar8 + 7))))) {
    motor_02892a(o,(Param *)p_00,in,a0,pvVar8,0,CONCAT11(uVar5,a0[7]),0);
    a0 = extraout_A0_00;
  }
  *(char *)&p_00->acao_c = *(char *)&p_00->acao_c + -1;
  bVar6 = (byte)a0[4] / 3;
  if ((0xb < bVar6) && (bVar6 = 0xe, *a0 != '\x02')) {
    *a0 = '\x01';
  }
  a0[1] = bVar6;
  *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
  *(u32 *)&o->field_0x56 = uRam000b444a;
  *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
  texto_8x8(o,(Param *)p_00,in,&o->vel_x);
  if (bRam0010a849 == 7) {
    limpa_fix(o,(Param *)p_00,in);
  }
  o->rotina = motor_028b2a;
  motor_028b2a(o,(Param *)p_00,in);
  return;
}

/* $028A12 */
void motor_028a12(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = motor_0289b8;
  return;
}

/* $028B2A */
void motor_028b2a(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $028B80 */
void motor_028b80(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $028B82 */
/* WARNING: Removing unreachable block (ram,0x00028bca) */
/* WARNING: Removing unreachable block (ram,0x00028bd0) */
/* WARNING: Removing unreachable block (ram,0x00028bdc) */
/* WARNING: Removing unreachable block (ram,0x00028be0) */


void motor_028b82(Obj *o,Param *p,Entrada *in,void *a0)

{
  u8 extraout_var;
  u8 extraout_var_00;
  u16 in_D0w;
  u16 extraout_D0w;
  char extraout_D1b;
  ushort unaff_D2w;
  ushort unaff_D3w;
  ushort unaff_D4w;
  int extraout_A0;
  int extraout_A0_00;
  char *extraout_A0_01;
  u8 *puVar1;
  u8 *extraout_A1;
  
  puVar1 = (u8 *)0x28bf8;
  do {
    unaff_D2w = CONCAT11((char)(unaff_D2w >> 8),*puVar1);
    unaff_D3w = CONCAT11((char)(unaff_D3w >> 8),puVar1[1]);
    unaff_D4w = CONCAT11((char)(unaff_D4w >> 8),puVar1[2]);
    motor_028be6(o,p,in,CONCAT11((char)((ushort)in_D0w >> 8),*(char *)((int)a0 + 4)),unaff_D2w,
                 unaff_D3w,unaff_D4w,0);
    motor_028be6(o,p,in,CONCAT11(extraout_var,*(u8 *)(extraout_A0 + 5)),unaff_D2w,unaff_D3w,
                 unaff_D4w,0);
    motor_028be6(o,p,in,CONCAT11(extraout_var_00,*(u8 *)(extraout_A0_00 + 6)),unaff_D2w,
                 unaff_D3w,unaff_D4w,0);
    in_D0w = extraout_D0w;
    a0 = extraout_A0_01;
    puVar1 = extraout_A1;
  } while ((char)(extraout_D1b + '\x01') < '\'');
  if (*extraout_A0_01 < '\x02') {
    *extraout_A0_01 = '\x01';
  }
  extraout_A0_01[1] = '\x0e';
  return;
}

/* $028BE6 */
void motor_028be6(Obj *o,Param *p,Entrada *in,ushort d0,ushort d2,ushort d3,ushort d4,ushort d5)

{
  char cVar1;
  
  cVar1 = (char)d0;
  if (((cVar1 != (char)d2) && (cVar1 != (char)d3)) && (cVar1 != (char)d4)) {
    return;
  }
  return;
}

/* $029320 */
void motor_029320(Obj *o,Param *p,Entrada *in)

{
  u8 *in_A0;
  
  in_A0[4] = 0xff;
  in_A0[5] = 0xff;
  in_A0[6] = 0xff;
  in_A0[2] = 0;
  in_A0[0x10] = 0;
  bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 4) & 7);
  *in_A0 = 0;
  in_A0[3] = 0;
  in_A0[7] = 0;
  in_A0[8] = 0;
  in_A0[9] = 0;
  o->rotina = motor_02935e;
  motor_02935e(o,p,in);
  return;
}

/* $02935E */
void motor_02935e(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  ushort uVar1;
  u16 uVar2;
  uint d0;
  uint extraout_D0;
  uint uVar3;
  uint extraout_D0_00;
  short extraout_D0w;
  u32 extraout_D0_01;
  short extraout_D0w_00;
  char cVar4;
  uint extraout_D0_02;
  uint extraout_D0_03;
  uint uVar5;
  uint extraout_D1;
  short sVar6;
  short sVar7;
  uint d7;
  short sVar8;
  u8 uVar9;
  int iVar10;
  u8 *puVar11;
  void *extraout_A0;
  void *a0;
  void *extraout_A1;
  void *a1;
  int extraout_A1_00;
  
  if ((bRam0010a788 & 4) == 0) {
    iVar10 = 0x10a85b;
    if (o->cpu != 0) {
      iVar10 = 0x10a84a;
    }
    if (*(char *)(iVar10 + 3) != '\x03') {
      return;
    }
    if ((bRam0010ed1c & 8) == 0) {
      if ((char)bRam0010ebe6 < '\0') goto LAB_00029412;
      if (bRam0010a849 == 6) {
        o->field_0xce = o->field_0xce | 8;
        o->rotina = motor_02968c;
        o->acao = 0x1c6;
        if (o->cpu != 0) {
          o->acao = 0x1c7;
        }
        kof_cria_objeto(o,p,in);
        *(byte *)(extraout_A1_00 + 0x170) = o->cpu;
        *(u32 *)(extraout_A1_00 + 0xc6) = *(u32 *)&o->field_0xc6;
        o->salvo_120 = extraout_A1_00;
        return;
      }
    }
    else {
      if (bRam0010a7eb == 0xc) goto LAB_00029412;
      motor_02da20(o,p,in);
      if ((char)bRam0010a7eb < '\f') {
        *(ushort *)((short)((extraout_D0w_00 + -1) * 2) + 0x100080) = (ushort)bRam0010a7eb;
      }
    }
  }
  uRam0010a7f0 = 0;
  motor_02da20(o,p,in);
  uVar2 = (u16)(d0 >> 0x10);
  if (bRam0010a849 == 7) {
    cVar4 = (char)d0;
    if ((bRam0010ebf2 & 1) == 0) {
      if (cVar4 < '\f') {
        sorteia_ate(o,p,in,d0,0xd);
        uVar3 = extraout_D0_02;
        while ((uRam0010a796 & 1 << (uVar3 & 0x1f)) != 0) {
          sVar7 = (short)uVar3 + 1;
          uVar3 = CONCAT22((short)(uVar3 >> 0x10),sVar7);
          if (0xc < sVar7) {
            uVar3 = 0;
          }
        }
      }
      else if ((uRam0010a796 & 0x1000) == 0) {
        uVar3 = 0xc;
      }
      else {
        uVar3 = CONCAT22(uVar2,0xd);
        uRam0010a7f0 = 7;
      }
      goto LAB_000293d6;
    }
    if (cVar4 == '\t') {
      uVar9 = 0x12;
      puVar11 = (u8 *)0x28ca4;
    }
    else if (cVar4 == '\n') {
      uVar9 = 0x13;
      puVar11 = (u8 *)0x28ca7;
    }
    else if (cVar4 == '\v') {
      uVar9 = 0x14;
      puVar11 = (u8 *)0x28caa;
    }
    else if (cVar4 == '\f') {
      uRam0010a7f0 = 7;
      uVar9 = 0xd;
      puVar11 = (u8 *)0x28c95;
    }
    else {
      if (cVar4 < '\r') {
        sorteia_ate(o,p,in,d0,0x10);
        uVar3 = extraout_D0_03;
        do {
          if ('\v' < (char)uVar3) {
            uVar3 = (uint)(ushort)((short)uVar3 + 2);
          }
          while( true ) {
            if ((uRam0010a796 & 1 << (uVar3 & 0x1f)) == 0) {
              uVar9 = (u8)uVar3;
              puVar11 = (u8 *)((short)((short)uVar3 * 3) + 0x28c6e);
              goto LAB_00029402;
            }
            uVar1 = (short)uVar3 + 1;
            uVar3 = (uint)uVar1;
            if ((char)uVar1 < '\x10') break;
            uVar3 = 0;
          }
        } while( true );
      }
      uRam0010a7f0 = 7;
      uVar9 = 0xd;
      puVar11 = (u8 *)0x28c95;
      bRam0010ebf2 = bRam0010ebf2 | 2;
    }
  }
  else {
    if ((short)d0 == 5) {
      sorteia_ate(o,p,in,d0,3);
      uVar3 = CONCAT22((short)((uint)extraout_D0_01 >> 0x10),(short)extraout_D0_01 + 9);
    }
    else if ((short)d0 == 6) {
      uVar3 = CONCAT22(uVar2,0xd);
      uRam0010a7f0 = 7;
    }
    else {
      sorteia_ate(o,p,in,d0,9);
      uVar3 = extraout_D0;
      while ((uRam0010a796 & 1 << (uVar3 & 0x1f)) != 0) {
        sVar7 = (short)uVar3 + 1;
        uVar3 = CONCAT22((short)(uVar3 >> 0x10),sVar7);
        if (7 < sVar7) {
          uVar3 = 0;
        }
      }
    }
LAB_000293d6:
    uVar9 = (u8)uVar3;
    sVar7 = *(short *)((short)((short)uVar3 * 2) + 0xb4c5e);
    puVar11 = (u8 *)(sVar7 + 0xb4c5e);
    if (((bRam0010a788 & 4) == 0) && (((bRam0010a849 & 1) == 0 || (bRam0010a849 == 6)))) {
      sorteia_ate(o,p,in,CONCAT22((short)(uVar3 >> 0x10),sVar7),3);
      puVar11 = puVar11 + extraout_D0w;
      uRam0010a7ed = *puVar11;
      uRam0010a7ee = *puVar11;
      uRam0010a7ef = *puVar11;
      uRam0010ebfa = *puVar11;
      uRam0010a7ec = uVar9;
      goto LAB_00029412;
    }
  }
LAB_00029402:
  uRam0010a7ed = *puVar11;
  uRam0010a7ee = puVar11[1];
  uRam0010a7ef = puVar11[2];
  uRam0010a7ec = uVar9;
LAB_00029412:
  a0 = *(void **)&o->field_0xc6;
  *(u8 *)((int)a0 + 1) = uRam0010a7ec;
  bRam0010a7eb = uRam0010a7ec;
  *(u8 *)((int)a0 + 4) = uRam0010a7ed;
  *(u8 *)((int)a0 + 5) = uRam0010a7ee;
  *(u8 *)((int)a0 + 6) = uRam0010a7ef;
  *(u8 *)((int)a0 + 0x10) = uRam0010a7f0;
  uRam0010ebf6 = uRam0010ebf7;
  *(u8 *)((int)a0 + 10) = 0;
  *(u8 *)((int)a0 + 0xb) = 1;
  *(u8 *)((int)a0 + 0xc) = 2;
  p_00 = o->pai;
  *(char *)&p_00->acao_c = *(char *)&p_00->acao_c + -1;
  bRam0010ebe7 = bRam0010ebe7 | '\x01' << (o->cpu & 7) | '\x01' << ((byte)(o->cpu + 2) & 7);
  if (((bRam0010a788 & 4) == 0) || (o->cpu != 0)) {
    a1 = *(void **)(*(int *)&o->field_0x8c + 0xc6);
    uVar3 = 0;
    sVar7 = 2;
    do {
      d7 = 0;
      sVar6 = 2;
      uVar5 = (uint)*(byte *)((int)a0 + (short)uVar3 + 4);
      do {
        sVar8 = (short)d7;
        if (((char)uVar5 == *(char *)((int)a1 + sVar8 + 4)) &&
           (*(char *)((int)a1 + sVar8 + 7) == '\0')) {
          motor_02892a(o,(Param *)p_00,in,a0,a1,uVar3,0,d7);
          uVar3 = extraout_D0_00;
          uVar5 = extraout_D1;
          a0 = extraout_A0;
          a1 = extraout_A1;
        }
        if ((bRam0010a849 & 1) == 0) goto LAB_000294be;
        if (bRam0010a849 == 7) break;
        d7 = (uint)(ushort)(sVar8 + 1);
        sVar6 = sVar6 + -1;
      } while (sVar6 != -1);
      uVar3 = CONCAT22((short)(uVar3 >> 0x10),(short)uVar3 + 1);
      sVar7 = sVar7 + -1;
    } while (sVar7 != -1);
  }
LAB_000294be:
  *(u8 *)((int)a0 + 3) = 3;
  bRam0010ebe6 = bRam0010ebe6 | 0xc0;
  o->rotina = motor_0294d0;
  motor_0294d0(o,(Param *)p_00,in);
  return;
}

/* $0294D0 */
void motor_0294d0(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $02968C */
void motor_02968c(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  u16 uVar1;
  byte bVar2;
  byte bVar3;
  char cVar4;
  short sVar5;
  short extraout_D0w;
  uint d0;
  ushort uVar6;
  uint extraout_D0;
  uint uVar7;
  uint extraout_D1;
  u8 uVar8;
  u16 unaff_D4w;
  byte bVar9;
  short sVar10;
  uint d7;
  u32 unaff_D7;
  int iVar11;
  u8 *puVar12;
  char *extraout_A0;
  char *a0;
  char *extraout_A0_00;
  u8 *puVar13;
  void *extraout_A1;
  void *pvVar14;
  
  bVar9 = DAT_0010fd97;
  if (o->cpu == 0) {
    bVar9 = DAT_0010fd9d;
  }
  if ((o->field_0xce & 8) == 0) {
    return;
  }
  o->field_0xce = o->field_0xce & 0xbf;
  if ((bVar9 & 0xf0) != 0) {
    play_sound(o,p,in,0x1d);
    uVar1 = *(u16 *)
             (*(int *)((short)(*(short *)&o->field_0x168 << 2) + 0xb4452) +
             (int)(short)(*(short *)&o->field_0x164 * 2));
    o->est0 = (char)((ushort)uVar1 >> 8);
    o->est1 = (char)uVar1;
    sVar10._0_1_ = o->est0;
    sVar10._1_1_ = o->est1;
    if (sVar10 == 0x26) {
      **(char **)&o->field_0xc6 = (*(char **)&o->field_0xc6)[3] + '\x02';
      bRam0010ebe6 = bRam0010ebe6 | '\x01' << (o->cpu & 7);
      o->field_0xce = o->field_0xce | 0x80;
      o->field_0x174 = bVar9 & 0xf0;
      o->acao_a = 0x1e;
      o->rotina = motor_0289ae;
      motor_0289ae(o,p,in);
      return;
    }
    a0 = *(char **)&o->field_0xc6;
    bVar2 = a0[3];
    d0 = (uint)bVar2;
    bVar3 = o->est1;
    uVar7 = (uint)bVar3;
    if (bVar3 == a0[4]) {
      return;
    }
    if (bVar3 == a0[5]) {
      return;
    }
    uVar6 = (ushort)bVar2;
    a0[(short)uVar6 + 4] = bVar3;
    sVar5._0_1_ = o->est0;
    sVar5._1_1_ = o->est1;
    if ((sVar5 != 0x26) &&
       (((((bVar3 == 0 || (bVar3 == 0x15)) || (bVar3 == 0x16)) || ((bVar3 == 0x17 || (bVar3 == 3))))
        || ((((bVar3 == 4 || ((bVar3 == 5 || (bVar3 == 6)))) || (bVar3 == 7)) ||
            ((((bVar3 == 8 || (bVar3 == 0x1a)) || (bVar3 == 0x10)) ||
             ((DAT_0010fd82 == '\0' && (bVar3 == 0x24)))))))))) {
      if (((bRam0010a849 != 6) || ((bRam0010a7f2 & '\x01' << (o->cpu & 7)) != 0)) &&
         ((CONCAT31((int3)((uint)unaff_D7 >> 8),DAT_0010fdac) &
          1 << ((byte)(o->cpu * '\x02') & 0x1f)) != 0)) {
        a0[0x10] = a0[0x10] | '\x01' << (bVar2 & 7);
      }
    }
    a0[3] = a0[3] + '\x01';
    if (a0[3] == '\x03') {
      o->field_0xce = o->field_0xce & 0x7f;
    }
    a0[(short)uVar6 + 7] = '\0';
    if ((((bVar9 & 0x10) == 0) && (a0[(short)uVar6 + 7] = '\x01', (bVar9 & 0x20) == 0)) &&
       (a0[(short)uVar6 + 7] = '\x02', (bVar9 & 0x40) == 0)) {
      a0[(short)uVar6 + 7] = '\x03';
    }
    uVar8 = (u8)((ushort)unaff_D4w >> 8);
    if ((((bRam0010a849 & 1) != 0) && (bRam0010a849 != 7)) && (bRam0010a849 != 6)) {
      if ((bRam0010a7f2 & '\x01' << (*(byte *)(*(int *)&o->field_0x8c + 0x170) & 7)) != 0) {
        cVar4 = a0[(short)uVar6 + 7];
        pvVar14 = *(void **)(*(int *)&o->field_0x8c + 0xc6);
        d7 = 2;
        do {
          sVar10 = (short)d7;
          if (((char)uVar7 == *(char *)((int)pvVar14 + sVar10 + 4)) &&
             (cVar4 == *(char *)((int)pvVar14 + sVar10 + 7))) {
            motor_02892a(o,p,in,a0,pvVar14,d0,CONCAT11(uVar8,cVar4),d7);
            d0 = extraout_D0;
            uVar7 = extraout_D1;
            a0 = extraout_A0;
            pvVar14 = extraout_A1;
          }
          d7 = (uint)(ushort)(sVar10 - 1U);
        } while ((ushort)(sVar10 - 1U) != 0xffff);
      }
      *(Rotina **)&o->field_0x36 = o->rotina;
      o->acao_a = 4;
      o->rotina = motor_028878;
      motor_028878(o,p,in);
      return;
    }
    bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
    a0[5] = a0[4];
    a0[6] = a0[4];
    a0[10] = '\0';
    a0[0xb] = '\0';
    a0[0xc] = '\0';
    if (bRam0010a849 == 7) {
      a0[8] = a0[7];
      a0[9] = a0[7];
    }
    a0[3] = '\x03';
    p_00 = o->pai;
    *(u8 *)((int)&o->vel_empurrao + 2) = 0;
    bVar9 = *(byte *)(*(int *)&o->field_0x8c + 0x170);
    if ((((bRam0010a7f2 & '\x01' << (bVar9 & 7)) != 0) &&
        ((bRam0010ebe7 & '\x01' << ((byte)(bVar9 + 2) & 7)) != 0)) &&
       ((pvVar14 = *(void **)(*(int *)&o->field_0x8c + 0xc6), a0[4] == *(char *)((int)pvVar14 + 4)
        && (a0[7] == *(char *)((int)pvVar14 + 7))))) {
      motor_02892a(o,(Param *)p_00,in,a0,pvVar14,0,CONCAT11(uVar8,a0[7]),0);
      a0 = extraout_A0_00;
    }
    *(char *)&p_00->acao_c = *(char *)&p_00->acao_c + -1;
    bVar9 = (byte)a0[4] / 3;
    if ((0xb < bVar9) && (bVar9 = 0xe, *a0 != '\x02')) {
      *a0 = '\x01';
    }
    a0[1] = bVar9;
    *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
    *(u32 *)&o->field_0x56 = uRam000b444a;
    *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
    texto_8x8(o,(Param *)p_00,in,&o->vel_x);
    if (bRam0010a849 == 7) {
      limpa_fix(o,(Param *)p_00,in);
    }
    o->rotina = motor_028b2a;
    motor_028b2a(o,(Param *)p_00,in);
    return;
  }
LAB_00028578:
  do {
    if ((bVar9 & 0xf) != 0) {
      play_sound(o,p,in,0x1c);
    }
    if ((((bVar9 & 2) != 0) &&
        (*(short *)&o->field_0x168 = *(short *)&o->field_0x168 + 1, 3 < *(short *)&o->field_0x168))
       && ((4 < *(short *)&o->field_0x168 ||
           ((*(short *)&o->field_0x164 < 3 || (5 < *(short *)&o->field_0x164)))))) {
      *(u16 *)&o->field_0x168 = 0;
    }
    if (((((bVar9 & 1) != 0) &&
         (*(short *)&o->field_0x168 = *(short *)&o->field_0x168 + -1, *(short *)&o->field_0x168 < 0)
         ) && (*(u16 *)&o->field_0x168 = 3, 2 < *(short *)&o->field_0x164)) &&
       (*(short *)&o->field_0x164 < 6)) {
      *(u16 *)&o->field_0x168 = 4;
    }
    if ((bVar9 & 8) != 0) {
      *(short *)&o->field_0x164 = *(short *)&o->field_0x164 + 1;
      if (*(short *)&o->field_0x168 != 4) {
        if (*(short *)&o->field_0x164 < 9) goto LAB_00028626;
        *(u16 *)&o->field_0x164 = 0;
      }
      if (5 < *(short *)&o->field_0x164) {
        *(u16 *)&o->field_0x164 = 3;
      }
    }
LAB_00028626:
    if ((bVar9 & 4) != 0) {
      *(short *)&o->field_0x164 = *(short *)&o->field_0x164 + -1;
      if (*(short *)&o->field_0x168 != 4) {
        if (-1 < *(short *)&o->field_0x164) goto LAB_00028656;
        *(u16 *)&o->field_0x164 = 8;
      }
      if (*(short *)&o->field_0x164 < 3) {
        *(u16 *)&o->field_0x164 = 5;
      }
    }
LAB_00028656:
    motor_0286e4(o,p,in);
    o->est0 = o->field_0xca;
    o->est1 = o->field_0xcb;
    if (extraout_D0w == 0x26) {
      if ((bRam0010a849 == 7) || (bRam0010a849 == 6)) goto LAB_00028578;
      o->field_0xce = o->field_0xce | 0x40;
    }
    if (((char)extraout_D0w != *(char *)(*(int *)&o->field_0xc6 + 4)) &&
       ((char)extraout_D0w != *(char *)(*(int *)&o->field_0xc6 + 5))) {
      iVar11 = 0xb404e;
      if (o->cpu != 0) {
        iVar11 = 0xb424a;
      }
      sVar10 = 10;
      puVar12 = (u8 *)(*(short *)(iVar11 + (short)(extraout_D0w << 1)) + iVar11);
      puVar13 = (u8 *)((int)&o->vel_x + 2);
      do {
        *puVar13 = *puVar12;
        sVar10 = sVar10 + -1;
        puVar12 = puVar12 + 1;
        puVar13 = puVar13 + 1;
      } while (sVar10 != -1);
      *(u16 *)&o->x = *(u16 *)((short)(extraout_D0w * 2) + 0xb44c0);
      *(u16 *)&o->field_0x1c = *(u16 *)((short)(extraout_D0w * 2) + 0xb450e);
      texto_8x8(o,p,in,&o->vel_x);
      kof_mostra_sprite(o,p,in);
      return;
    }
  } while( true );
}

/* $0296A4 */
void sorteia_ate(Obj *o,Param *p,Entrada *in,uint d0,ushort d1)

{
  random(o,p,in);
  return;
}

/* $0296D6 */
void motor_0296d6(Obj *o,Param *p,Entrada *in,uint d0,ushort d1,ushort d2)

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
  o->rotina = motor_02935e;
  motor_02935e(o,p,in);
  return;
}

/* $02D914 */
void hud_02d914(Obj *o,Param *p,Entrada *in,ushort d0,ushort d2,ushort d4)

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

/* $02DA20 */
void motor_02da20(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sVar1 = 0x1f;
  do {
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  return;
}

/* $02F078 */
void acha_lutador_do_lado(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $02F098 */
void lutador_controlado_pela_cpu(Obj *o,Param *p,Entrada *in)

{
  int unaff_A2;
  
  acha_lutador_do_lado(o,p,in);
  if (bRam0010a849 == 7) {
    if (-1 < *(char *)(unaff_A2 + 0x170)) {
      return;
    }
  }
  else if ((bRam0010a849 & 1) == 0) {
    return;
  }
  if ((*(char *)((int)&p->andar_vel + 1) == '\f') || (*(char *)((int)&p->andar_vel + 1) == '\r')) {
    *(u8 *)((int)&p->andar_vel + 3) = 3;
  }
  return;
}

/* $02FEBA */
void motor_02feba(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $030822 */
void comum_cria_marcas_cpu(Obj *o,Param *p,Entrada *in)

{
  short extraout_D0w;
  short extraout_D0w_00;
  int extraout_A0;
  int extraout_A0_00;
  
  if ((bRam0010a849 & 1) != 0) {
    comum_cria_marca(o,p,in);
    if (extraout_D0w == 0) {
      bRam0010a841 = bRam0010a841 | 4;
    }
    else {
      *(short *)(extraout_A0 + 0x18) = *(short *)(extraout_A0 + 0x18) + -0xc0;
    }
    comum_cria_marca(o,p,in);
    if (extraout_D0w_00 == 0) {
      bRam0010a841 = bRam0010a841 | 8;
    }
    else {
      *(short *)(extraout_A0_00 + 0x18) = *(short *)(extraout_A0_00 + 0x18) + 0xc0;
    }
  }
  return;
}

/* $030868 */
void comum_cria_marca(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $0308EC */
void comum_conta_vitorias_seguidas(Obj *o,Param *p,Entrada *in)

{
  char extraout_D0b;
  char extraout_D0b_00;
  int extraout_A0;
  int unaff_A2;
  
  if (cRam0010a840 < '\0') {
    if ((bRam0010a83f & 4) != 0) {
      comum_quem_venceu(o,p,in);
      if (extraout_D0b != '\x02') {
        *(char *)(unaff_A2 + 0x155) = *(char *)(unaff_A2 + 0x155) + -1;
        *(byte *)(unaff_A2 + 0x155) = *(byte *)(unaff_A2 + 0x155) & 3;
      }
    }
    return;
  }
  if ((bRam0010a83f & 4) != 0) {
    return;
  }
  comum_quem_venceu(o,p,in);
  if (extraout_D0b_00 != '\x02') {
    *(char *)(extraout_A0 + 0x155) = *(char *)(extraout_A0 + 0x155) + '\x01';
    *(byte *)(extraout_A0 + 0x155) = *(byte *)(extraout_A0 + 0x155) & 3;
    return;
  }
  if ((bRam0010a83f & 4) != 0) {
    return;
  }
  bRam00108255 = bRam00108255 + 1 & 3;
  bRam00108455 = bRam00108455 + 1 & 3;
  return;
}

/* $030950 */
void comum_desconta_vitoria(Obj *o,Param *p,Entrada *in)

{
  char extraout_D0b;
  int unaff_A2;
  
  comum_quem_venceu(o,p,in);
  if (extraout_D0b != '\x02') {
    *(char *)(unaff_A2 + 0x155) = *(char *)(unaff_A2 + 0x155) + -1;
  }
  return;
}

/* $030E0C */
void zoom_x_soma(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte in_D0b;
  
  bVar1 = o->field_0x2e;
  o->field_0x2e = in_D0b + bVar1;
  if (!CARRY1(in_D0b,bVar1)) {
    return;
  }
  o->field_0x2e = 0xff;
  return;
}

/* $030E24 */
void zoom_y_soma(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte in_D0b;
  
  bVar1 = o->field_0x2f;
  o->field_0x2f = in_D0b + bVar1;
  if (!CARRY1(in_D0b,bVar1)) {
    return;
  }
  o->field_0x2f = 0xff;
  return;
}

/* $030E3C */
void zoom_x_subtrai(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte in_D0b;
  
  bVar1 = o->field_0x2e;
  o->field_0x2e = bVar1 - in_D0b;
  if (in_D0b <= bVar1) {
    return;
  }
  o->field_0x2e = 0;
  return;
}

/* $030E52 */
void zoom_y_subtrai(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte in_D0b;
  
  bVar1 = o->field_0x2f;
  o->field_0x2f = bVar1 - in_D0b;
  if (in_D0b <= bVar1) {
    return;
  }
  o->field_0x2f = 0;
  return;
}

/* $0316E0 */
void letreiro_prepara_sprite(Obj *o,Param *p,Entrada *in)

{
  int in_A1;
  
  *(Obj **)(in_A1 + 0x84) = o;
  *(u16 *)(in_A1 + 0x2e) = 0xffff;
  *(u16 *)(in_A1 + 0x2c) = 0xfff0;
  *(u16 *)(in_A1 + 0x70) = 0x28;
  *(u32 *)(in_A1 + 0x18) = uRam0010b084;
  *(u32 *)(in_A1 + 0x1c) = uRam0010b094;
  *(short *)(in_A1 + 0x1c) = *(short *)(in_A1 + 0x1c) + 0x53;
  return;
}

/* $031B76 */
void comum_quem_venceu(Obj *o,Param *p,Entrada *in)

{
  acha_lutador_do_lado(o,p,in);
  if (sRam0010ecbe != sRam0010ecc0) {
    return;
  }
  return;
}

/* $032EF8 */
void comum_lado_e_da_cpu(Obj *o,Param *p,Entrada *in)

{
  int in_A0;
  int in_A1;
  
  if (((*(char *)(in_A0 + 0xe7) < '\0') && ((bRam0010a849 & 1) == 0)) &&
     (*(char *)(in_A1 + 3) == '\0')) {
    return;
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
void comum_marca_bit(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  uint unaff_D2;
  uint *in_A1;
  
  bVar1 = (char)unaff_D2 - 0x20;
  if ((char)bVar1 < '\0') {
    *in_A1 = *in_A1 | 1 << (unaff_D2 & 0x1f);
  }
  else {
    in_A1[1] = in_A1[1] | 1 << (bVar1 & 0x1f);
  }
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

/* $03338E */
void comum_zera_entrada(Obj *o,Param *p,Entrada *in)

{
  u8 *in_A0;
  
  in->dir = 0;
  in->botao = 0;
  in->field_0x2 = 0;
  in->field_0x3 = 0;
  in->comando[0] = 0;
  in->comando[1] = 0;
  in->comando[2] = 0;
  in->comando[3] = 0;
  in->comando[4] = 0;
  *in_A0 = 0;
  in_A0[1] = 0;
  return;
}

/* $034B12 */
void comum_confere_memoria(Obj *o,Param *p,Entrada *in)

{
  char cVar1;
  char cVar2;
  short sVar3;
  char *pcVar4;
  
  sVar3 = 0x1e;
  pcVar4 = (char *)0x10e6ac;
  do {
    cVar1 = *pcVar4;
    sVar3 = sVar3 + -1;
    pcVar4 = pcVar4 + 1;
  } while (sVar3 != -1);
  if (cVar1 == '\0') {
    return;
  }
  sVar3 = 0x12;
  pcVar4 = (char *)0x10e6b5;
  do {
    cVar1 = *pcVar4;
    sVar3 = sVar3 + -1;
    pcVar4 = pcVar4 + 1;
  } while (sVar3 != -1);
  sVar3 = 4;
  pcVar4 = (char *)0x10a7e6;
  do {
    cVar2 = *pcVar4;
    sVar3 = sVar3 + -1;
    pcVar4 = pcVar4 + 1;
  } while (sVar3 != -1);
  if (cVar1 == cVar2) {
    bRam0010a83e = bRam0010a83e | 0x10;
    uRam0010db98 = 0xff;
    return;
  }
  return;
}

/* $08DA2E */
void paletas_ciclo_inicio(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = o->acao_b;
  o->rotina = paletas_ciclo;
  paletas_ciclo(o,p,in);
  return;
}

/* $08DA3A */
void paletas_ciclo(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  ushort uVar2;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    return;
  }
  paletas_carrega_seguidas(o,p,in);
  o->acao_e = o->acao_e + 1;
  if (*(ushort *)&o->field_0xc8 != o->acao_e) {
    paletas_ciclo_inicio(o,p,in);
    return;
  }
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

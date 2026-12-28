/* Cena antes da luta contra o Omega Rugal (KOF'98): saída do Ghidra, só para leitura.
   Tipos em decomp/kof98/_motor/kof98.h; o objeto do diretor é $108500. */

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


/* $0034A8 */
void destroy(Obj *o,Param *p,Entrada *in)

{
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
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


/* $004D50 */
void paletas_carrega_lista(Obj *o,Param *p,Entrada *in,void *a0)

{
  ushort uVar1;
  int iVar2;
  ushort *puVar3;
  
  while( true ) {
    puVar3 = (ushort *)((int)a0 + 2);
    uVar1 = *(ushort *)a0;
    if ((short)uVar1 < 0) break;
    a0 = (void *)((int)a0 + 4);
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


/* $004DE0 */
void paletas_carrega_faixa(Obj *o,Param *p,Entrada *in,ushort d1,ushort d2,ushort d3)

{
  ushort *puVar1;
  undefined *puVar2;
  u32 *puVar3;
  
  puVar2 = &UNK_002d77f0 + (uint)d1 * 0x20;
  do {
    *puRam0010d926 = d2 & 0xff;
    d2 = (d2 & 0xff) + 1;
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
    d3 = d3 - 1;
  } while (d3 != 0xffff);
  *puRam0010d926 = 0xffff;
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
  destroy(o,p,in);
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
  destroy(o,p,in);
  return;
}


/* $005ADC */
void brilho_sobe(Obj *o,Param *p,Entrada *in)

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
  destroy(o,p,in);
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


/* $00600E */
void draw(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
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


/* $0072D8 */
void texto_8x8(Obj *o,Param *p,Entrada *in,void *a0)

{
  byte bVar1;
  short sVar2;
  short sVar3;
  byte *pbVar4;
  ushort uStack_2;
  
code_r0x000072d8:
  sVar2 = *(short *)a0;
  if ((char)bRam0010e4fc < '\0') {
    pbVar4 = (byte *)((int)a0 + 3);
    uStack_2 = (ushort)*(byte *)((int)a0 + 2) << 8;
  }
  else {
    pbVar4 = (byte *)((int)a0 + 3);
    uStack_2 = (ushort)(*(byte *)((int)a0 + 2) & 0xf) << 8;
    uStack_2 = (ushort)bRam0010e4fc << 0xc | uStack_2;
  }
  do {
    uRam0010e4fa = uStack_2;
    sVar3 = sVar2;
    while( true ) {
      a0 = pbVar4 + 1;
      bVar1 = *pbVar4;
      if ((bVar1 == 0xd) && (*(byte *)a0 == 10)) break;
      if (bVar1 == 0xfe) goto code_r0x000072d8;
      if (bVar1 == 0xff) {
        sRam0010e4f8 = sVar2 + 1;
        return;
      }
      Ram003c0000 = CONCAT22(sVar3,uStack_2 | bVar1);
      sVar3 = sVar3 + 0x20;
      pbVar4 = a0;
    }
    pbVar4 = pbVar4 + 2;
    sVar2 = sVar2 + 1;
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
Obj * plano_cria(Obj *o,Param *p,Entrada *in,void *a0,ushort d0)

{
  byte *pbVar1;
  short sVar2;
  Obj *pOVar3;
  Obj *pOVar4;
  u8 *puVar5;
  
  pOVar3 = (Obj *)((short)(d0 << 8) + 0x10b0b4);
  sVar2 = 0xf;
  pOVar4 = pOVar3;
  do {
    pOVar4->rotina = (Rotina *)0x0;
    pOVar4->prox = (Obj *)0x0;
    puVar5 = &pOVar4->field_0xc;
    pOVar4->ant = (Obj *)0x0;
    pOVar4 = (Obj *)&pOVar4->field_0x10;
    *(u32 *)puVar5 = 0;
    sVar2 = sVar2 + -1;
  } while (sVar2 != -1);
  pOVar3->rotina = a0;
  pbVar1 = (byte *)((short)(d0 << 8) + 0x10b144);
  *pbVar1 = *pbVar1 | 0x80;
  return pOVar3;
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


/* $011988 */
void plano_cenario(Obj *o,Param *p,Entrada *in,ushort d2,ushort d4,ushort d6)

{
  u16 extraout_D0u;
  
  plano_aloca(o,p,in,(void *)0xb3cde,*(ushort *)&o->field_0xca,o->acao_c + 1);
  *(ushort *)&o->field_0x60 = o->acao_d;
  *(short *)&o->field_0x60 = *(short *)&o->field_0x60 + 1;
  *(ushort *)&o->x = o->acao_a;
  *(ushort *)&o->field_0x1c = o->acao_b;
  motor_0296d6(o,p,in,CONCAT22(extraout_D0u,o->char_id),o->acao_c,0x1f);
  o->rotina = plano_cenario_monta;
  plano_cenario_monta(o,p,in);
  return;
}


/* $0119CE */
void plano_cenario_monta(Obj *o,Param *p,Entrada *in)

{
  o->pai = *(Obj **)&o->acao_e;
  if ((o->lado & 3) == 0) {
    motor_02d914(o,p,in,o->char_id,o->acao_d,o->acao_c);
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


/* $0296A4 */
int sorteia_ate(Obj *o,Param *p,Entrada *in,uint d0,ushort d1)

{
  int iVar1;
  ushort extraout_D1w;
  
  iVar1 = random(o,p,in);
  iVar1 = (CONCAT31((int3)((uint)iVar1 >> 8),(byte)iVar1 << 1 | (byte)iVar1 >> 7) & 0xffff) *
          (uint)extraout_D1w;
  return CONCAT22((short)((uint)iVar1 >> 0x10),(ushort)iVar1 >> 8);
}


/* $0826AE */
void texto_apaga(Obj *o,Param *p,Entrada *in,uint d0,ushort d2,ushort d3)

{
  uint uVar1;
  uint uVar2;
  ushort uVar3;
  
  uVar1 = CONCAT22((short)d0,(short)(d0 >> 0x10)) | 800;
  uVar3 = d2;
  uVar2 = uVar1;
  do {
    do {
      Ram003c0000 = uVar1;
      uVar1 = uVar1 + 0x200000;
      uVar3 = uVar3 - 1;
    } while (uVar3 != 0xffff);
    uVar1 = uVar2 + 0x10000;
    d3 = d3 - 1;
    uVar3 = d2;
    uVar2 = uVar1;
  } while (d3 != 0xffff);
  return;
}


/* $0868E0 */
void anima_e_desenha(Obj *o,Param *p,Entrada *in)

{
  anim_step(o,p,in);
  draw(o,p,in);
  return;
}


/* $089568 */
Obj * cria_objeto_da_cena(Obj *o,Param *p,Entrada *in,void *a0)

{
  Obj *pOVar1;
  
  pOVar1 = spawn_object(o,p,in,a0,0x5000);
  pOVar1->char_id = 0x28;
  pOVar1->camada = 0x100;
  *(u16 *)&pOVar1->field_0x2e = 0xffff;
  pOVar1->pai = o;
  return pOVar1;
}


/* $08958A */
void staff_inicio(Obj *o,Param *p,Entrada *in,uint d6)

{
  uint unaff_D2;
  
  motor_00471e(o,p,in,7);
  limpa_objetos(o,p,in);
  limpa_fix(o,p,in);
  limpa_sprites(o,p,in);
  desliga_planos(o,p,in);
  prepara_cena(o,p,in,unaff_D2,d6);
  play_sound(o,p,in,8);
  play_sound(o,p,in,8);
  paletas_carrega_lista(o,p,in,(void *)0x89ed6);
  paletas_carrega_faixa(o,p,in,0xfe0,0,0xe);
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in,(void *)0x89eca);
  uRam00108500 = 0x89616;
  if (sRam0010d93a != 0x2a) {
    play_sound(o,p,in,0x10);
    play_music(o,p,in,0x2a);
  }
  return;
}


/* $089F70 */
Obj * cria_plano_da_cena(Obj *o,Param *p,Entrada *in,void *a2,ushort d0,ushort d1,ushort d2,
                        ushort d3,ushort d4,ushort d5)

{
  Obj *pOVar1;
  
  pOVar1 = plano_cria(o,p,in,plano_cenario,d0);
  *(void **)&pOVar1->acao_e = a2;
  pOVar1->acao_a = d1;
  pOVar1->acao_b = d2;
  pOVar1->acao_c = d3;
  pOVar1->acao_d = d4;
  *(ushort *)&pOVar1->field_0xca = d5;
  return pOVar1;
}


/* $08A1C2 */
void prepara_cena(Obj *o,Param *p,Entrada *in,uint d2,uint d6)

{
  uRam0010b070 = 0x2580;
  uRam0010b072 = 0x3ac0;
  uRam0010b074 = 0x55;
  uRam0010b07a = 0xa80;
  uRam0010b07c = 0xe80;
  uRam0010b07e = 0x10;
  motor_004d7e(o,p,in,(void *)0x2db90,(void *)0x2db90);
  o->acao_e = 0;
  o->timer_c4 = 0;
  *(u32 *)&o->field_0xc6 = 0;
  *(u32 *)&o->field_0xca = 0;
  *(u32 *)&o->field_0xce = 0;
  bRam0010a788 = bRam0010a788 & 0xf5;
  uRam0010a789 = 3;
  uRam0010d930 = 0;
  uRam0010d932 = 0;
  uRam0010d934 = 0;
  uRam0010b084 = 0;
  uRam0010b094 = 0;
  uRam0010b0a4 = 0xff00;
  uRam0010b0ac = 0xff00;
  o->acao_e = 0;
  o->timer_c4 = 0;
  *(u32 *)&o->field_0xc6 = 0;
  *(u32 *)&o->field_0xca = 0;
  *(u32 *)&o->field_0xce = 0;
  o->acao_a = 0;
  o->acao_b = 0;
  o->acao_c = 0;
  o->acao_d = 0;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  return;
}


/* $08A350 */
Obj * cria_transicao_de_paletas(Obj *o,Param *p,Entrada *in,void *a2,ushort d1)

{
  u16 extraout_D1w;
  Obj *pOVar1;
  
  bRam0010a78a = bRam0010a78a & 0xdf;
  pOVar1 = spawn_object(o,p,in,paletas_transicao,0xe500);
  *(void **)((int)&pOVar1->ant + 2) = a2;
  *(Param **)&pOVar1->field_0xe = p;
  *(u16 *)((int)&pOVar1->x + 2) = extraout_D1w;
  *(u16 *)&pOVar1->field_0x1c = extraout_D1w;
  *(u16 *)&pOVar1->field_0x1e = extraout_D1w;
  *(u8 *)&pOVar1->altura = 1;
  *(u8 *)((int)&pOVar1->altura + 1) = 0x1f;
  return pOVar1;
}


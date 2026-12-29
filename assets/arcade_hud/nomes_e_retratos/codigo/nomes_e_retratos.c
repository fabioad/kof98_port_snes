/* C do Ghidra para as rotinas de nomes_e_retratos; na dúvida, vale o .asm. */
/* $0333DC */
void nomes_troca(Obj *o,Param *p,Entrada *in)

{
  if (sRam00108170 != sRam00108256) {
    uRam0010e4fc = 2;
    nome_do_lutador(o,p,in);
    uRam0010e4fc = 0xff;
    sRam00108256 = sRam00108170;
  }
  if (sRam00108370 != sRam00108456) {
    uRam0010e4fc = 3;
    nome_do_lutador(o,p,in);
    uRam0010e4fc = 0xff;
    sRam00108456 = sRam00108370;
  }
  return;
}

/* $033430 */
void nome_do_lutador(Obj *o,Param *p,Entrada *in)

{
  short in_D0w;
  uint unaff_D2;
  
  fix_texto_com_posicao(o,p,in,*(void **)((short)(in_D0w * 4) + 0xb3e46),unaff_D2);
  return;
}

/* $035602 */
void retrato_some(Obj *o,Param *p,Entrada *in)

{
  o->acao_e = o->acao_e + 0x30;
  o->field_0x2e = (char)o->acao_e;
  if (0xfe < (short)o->acao_e) {
    o->field_0x2e = 0xff;
    o->acao_e = 0xff;
  }
  return;
}

/* $0356AE */
void retrato_acompanha_lutador(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  pOVar1 = o->pai;
  if (pOVar1->acao == 3) {
    return;
  }
  uVar5 = (ushort)o;
  if (pOVar1->field_0xd0 == '\0') {
    *(u16 *)&o->field_0x2e = *(u16 *)&pOVar1->field_0x2e;
    *(u16 *)&o->field_0x24 = *(u16 *)&pOVar1->field_0x24;
    *(u16 *)&o->field_0x26 = *(u16 *)&pOVar1->field_0x26;
    anim_step(o,p,in);
    if ((bRam0010a787 & 0x40) != 0) {
      return;
    }
    uVar2 = o->camada;
    uVar4 = (uVar2 & 0xff8) >> 2;
    while( true ) {
      uVar3 = *(ushort *)((short)uVar4 + 0x10a86c);
      if (uVar3 == 0) break;
      if (uVar2 <= *(ushort *)(uVar3 + 0x10002c)) {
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
  sRam0010a780 = sRam0010a780 + 2;
  *(ushort *)(sRam0010a780 + 0x10a700) = uVar5;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $0356DE */
void retrato_inicio(Obj *o,Param *p,Entrada *in)

{
  if ((cRam0010ed12 == '\0') && ((bRam0010a849 & 1) != 0)) {
    nomes_da_equipe_carrega(o,p,in);
  }
  o->rotina = retrato_escondido;
  retrato_escondido(o,p,in);
  return;
}

/* $0356F6 */
void retrato_escondido(Obj *o,Param *p,Entrada *in)

{
  if (cRam0010a83e < '\0') {
    return;
  }
  if (((cRam0010ed12 == '\0') && ((bRam0010a849 & 1) != 0)) &&
     ((bRam0010a849 == 0xb || (bRam0010a849 < 5)))) {
    nomes_da_equipe_desenha(o,p,in);
  }
  o->rotina = retrato_ativo;
  retrato_ativo(o,p,in);
  return;
}

/* $035726 */
void retrato_ativo(Obj *o,Param *p,Entrada *in)

{
  if (cRam0010a83e < '\0') {
    o->rotina = retrato_escondido;
    return;
  }
  (*(code *)(*(short *)((short)((ushort)(byte)o->field_0xcf * 2) + 0x3574c) + 0x3574c))();
  return;
}

/* $035756 */
void retrato_0_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    o->field_0xcf = 1;
  }
  else {
    uVar3 = o->pai->char_id;
    if (o->ex != 0) {
      if (uVar3 == 0x24) {
        uVar3 = 0x29;
      }
      else if ((ushort)(uVar3 - 0x15) < 3) {
        uVar3 = uVar3 + 0x11;
      }
    }
    o->acao = uVar3 + 0x67;
    anim_step(o,p,in);
  }
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar3 = o->camada;
  uVar4 = (ushort)o;
  uVar2 = (uVar3 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar2 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar3 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar2 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar2;
      }
      *(ushort *)((short)uVar2 + 0x10a86c) = uVar4;
      uVar4 = uVar1;
    }
    uVar2 = uVar2 + 2;
  }
  if (uVar2 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar2;
  }
  *(ushort *)((short)uVar2 + 0x10a86c) = uVar4;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $035768 */
void retrato_1_desliza(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  o->vel_x = *(int *)&o->field_0x88 + o->vel_x;
  *(short *)&o->field_0x24 = *(short *)&o->vel_x + *(short *)&o->field_0x24;
  if (o->field_0xce == '\0') {
    if (*(short *)&o->field_0x24 < (short)o->acao_b) goto LAB_0000600e;
  }
  else if ((short)o->acao_b < *(short *)&o->field_0x24) goto LAB_0000600e;
  o->cont_flags = 0;
  o->field_0xcf = 2;
LAB_0000600e:
  if ((bRam0010a787 & 0x40) == 0) {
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
  return;
}

/* $0357A2 */
void retrato_2_balanca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  short sVar3;
  ushort uVar4;
  ushort uVar5;
  int iVar6;
  
  iVar6 = 0x357ee;
  if (o->field_0xce != '\0') {
    iVar6 = 0x357f6;
  }
  sVar3 = *(short *)(iVar6 + (short)((ushort)o->cont_flags * 2));
  if (sVar3 < 0) {
    *(ushort *)&o->field_0x24 = o->acao_b;
    o->field_0xd0 = o->field_0x3a;
    o->acao_a = 1;
    o->field_0xcf = 3;
    o->cont_flags = 0;
  }
  else {
    o->cont_flags = o->cont_flags + 1;
    *(short *)&o->field_0x24 = sVar3;
  }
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

/* $0357FE */
void retrato_3_pisca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  char cVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    o->acao_a = 1;
    cVar2 = *(char *)((short)(ushort)o->cont_flags + 0x3583e);
    if (cVar2 == -1) {
      o->field_0x3a = o->field_0xd0;
      o->field_0xcf = 4;
    }
    else {
      o->cont_flags = o->cont_flags + 1;
      o->field_0x3a = cVar2;
    }
  }
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar3 = o->camada;
  uVar5 = (ushort)o;
  uVar4 = (uVar3 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar4 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar3 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar4 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar4;
      }
      *(ushort *)((short)uVar4 + 0x10a86c) = uVar5;
      uVar5 = uVar1;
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

/* $035842 */
void retrato_4_parado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (cRam0010a83e < '\0') {
    return;
  }
  if (-1 < cRam0010ecd6) {
    cRam0010ecd6 = -1;
    uVar3 = o->pai->char_id;
    if (o->ex != 0) {
      if (uVar3 == 0x24) {
        uVar3 = 0x29;
      }
      else if ((ushort)(uVar3 - 0x15) < 3) {
        uVar3 = uVar3 + 0x11;
      }
    }
    o->acao = uVar3 + 0x67;
    anim_step(o,p,in);
  }
  if ((bRam0010a787 & 0x40) == 0) {
    uVar3 = o->camada;
    uVar4 = (ushort)o;
    uVar2 = (uVar3 & 0xff8) >> 2;
    while( true ) {
      uVar1 = *(ushort *)((short)uVar2 + 0x10a86c);
      if (uVar1 == 0) break;
      if (uVar3 <= *(ushort *)(uVar1 + 0x10002c)) {
        if (uVar2 <= uRam0010e4d6) {
          uRam0010e4d6 = uVar2;
        }
        *(ushort *)((short)uVar2 + 0x10a86c) = uVar4;
        uVar4 = uVar1;
      }
      uVar2 = uVar2 + 2;
    }
    if (uVar2 <= uRam0010e4d6) {
      uRam0010e4d6 = uVar2;
    }
    *(ushort *)((short)uVar2 + 0x10a86c) = uVar4;
    sRam0010ae6e = sRam0010ae6e + 1;
    sRam0010e4d2 = sRam0010e4d2 + 1;
    return;
  }
  return;
}

/* $035896 */
/* WARNING: Type propagation algorithm not settling */


void nomes_da_equipe_carrega(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  byte bVar2;
  u8 uVar3;
  short sVar4;
  int extraout_A0;
  u8 *puVar5;
  Param *pPVar6;
  Entrada *pEVar7;
  Entrada *in_00;
  Param *p_00;
  
  iVar1 = *(int *)&o->acao_e;
  sVar4 = 2;
  puVar5 = &o->field_0xca;
  pPVar6 = (Param *)(iVar1 + 10);
  pEVar7 = (Entrada *)&o->field_0xc6;
  do {
    p_00 = (Param *)((int)&pPVar6->andar_vel + 1);
    bVar2 = *(byte *)&pPVar6->andar_vel;
    *puVar5 = *(u8 *)(iVar1 + 4 + (int)(short)(ushort)bVar2);
    in_00 = (Entrada *)&pEVar7->botao;
    pEVar7->dir = *(u8 *)(iVar1 + 7 + (int)(short)(ushort)bVar2);
    sVar4 = sVar4 + -1;
    puVar5 = puVar5 + 1;
    pPVar6 = p_00;
    pEVar7 = in_00;
  } while (sVar4 != -1);
  if ((*(char *)(*(int *)&o->acao_e + 3) != '\0') &&
     (nomes_da_equipe_gira(o,p_00,in_00), *(char *)(extraout_A0 + 3) != '\x01')) {
    bVar2 = o->field_0xca;
    uVar3 = o->field_0xc6;
    o->field_0xca = o->field_0xcb;
    o->field_0xc6 = o->field_0xc7;
    o->field_0xcb = o->field_0xcc;
    o->field_0xc7 = o->field_0xc8;
    o->field_0xcc = bVar2 | 0x80;
    o->field_0xc8 = uVar3;
  }
  return;
}

/* $0358DE */
void nomes_da_equipe_gira(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  u8 uVar2;
  
  bVar1 = o->field_0xca;
  uVar2 = o->field_0xc6;
  o->field_0xca = o->field_0xcb;
  o->field_0xc6 = o->field_0xc7;
  o->field_0xcb = o->field_0xcc;
  o->field_0xc7 = o->field_0xc8;
  o->field_0xcc = bVar1 | 0x80;
  o->field_0xc8 = uVar2;
  return;
}

/* $03590C */
void nomes_da_equipe_desenha(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  byte bVar2;
  u8 uVar3;
  u16 uVar4;
  uint uVar5;
  short sVar6;
  ushort uVar7;
  short sVar8;
  byte *pbVar9;
  int iVar10;
  char *pcVar11;
  
  sVar6 = 0;
  sVar8 = 1;
  pbVar9 = &o->field_0xcb;
  do {
    if (((o->field_0xce == '\0') && (cRam0010a84b != '\f')) && (cRam0010a84b != '\r')) {
      uVar4 = *(u16 *)((short)(sVar6 * 2) + 0xb7c84);
      iVar10 = 0xb7c8c;
    }
    else {
      if (cRam0010a85c == '\f') {
        return;
      }
      if (cRam0010a85c == '\r') {
        return;
      }
      uVar4 = *(u16 *)((short)(sVar6 * 2) + 0xb7c88);
      iVar10 = 0xb7cd8;
    }
    bVar2 = *pbVar9;
    uVar7 = (ushort)bVar2;
    if ((char)bVar2 < '\0') {
      uVar7 = bVar2 & 0xff7f;
    }
    puVar1 = (u8 *)(iVar10 + *(short *)(iVar10 + (short)(uVar7 * 2)));
    pcVar11 = puVar1 + 1;
    uVar3 = *puVar1;
    uVar5 = (uint)CONCAT21(uVar4,uVar3) << 8;
    if ((char)bVar2 < '\0') {
      uVar5 = (CONCAT21(uVar4,uVar3) & 0xffff0f) << 8 | 0xb000;
    }
    while( true ) {
      iVar10 = CONCAT31((int3)(uVar5 >> 8),*pcVar11);
      if (*pcVar11 == -1) break;
      Ram003c0000 = iVar10;
      uVar5 = iVar10 + 0x200000;
      pcVar11 = pcVar11 + 1;
    }
    sVar6 = sVar6 + 1;
    sVar8 = sVar8 + -1;
    pbVar9 = pbVar9 + 1;
    if (sVar8 == -1) {
      return;
    }
  } while( true );
}

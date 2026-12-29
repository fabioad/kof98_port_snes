/* C do Ghidra para as rotinas de vs; na dúvida, vale o .asm. */
/* $02F948 */
void vs_escreve_nome(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  u32 unaff_D2;
  short sVar2;
  int iVar3;
  
  iVar3 = 0x108100;
  if (o->cpu != 0) {
    iVar3 = 0x108300;
  }
  bVar1 = *(byte *)(iVar3 + 0x71);
  iVar3 = 0xb48ca;
  sVar2 = 0x7078;
  uRam0010e4fc = 2;
  if (o->cpu != 0) {
    iVar3 = 0xb455c;
    sVar2 = 0x72b8;
    uRam0010e4fc = 3;
  }
  if ((((((bVar1 == 9) || (bVar1 == 10)) || (bVar1 == 0xb)) || ((bVar1 == 0x11 || (bVar1 == 0x16))))
      || ((bVar1 == 0x17 || ((bVar1 == 0x1c || (bVar1 == 0x1d)))))) ||
     ((bVar1 == 0x1e || ((bVar1 == 0x21 || (bVar1 == 0x24)))))) {
    sVar2 = sVar2 + 1;
  }
  fix_texto_grande(o,p,in,*(void **)(iVar3 + (short)((ushort)bVar1 << 2)),
                   CONCAT22((short)((uint)unaff_D2 >> 0x10),sVar2 + 0x80));
  uRam0010e4fc = 0xff;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02F9E6 */
void vs_oval_quadro_0(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (2 < o->pai->cont_flags) {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  *(u16 *)&o->field_0x2e = 0xff;
  paletas_carrega_seguidas(o,p,in);
  o->rotina = vs_oval_quadro_1;
  vs_oval_quadro_1(o,p,in);
  return;
}

/* $02FA1A */
void vs_oval_quadro_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte bVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar5 = (ushort)o;
  if (2 < o->pai->cont_flags) {
    sRam0010a780 = sRam0010a780 + 2;
    *(ushort *)(sRam0010a780 + 0x10a700) = uVar5;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  bVar3 = o->field_0x2e;
  o->field_0x2e = bVar3 + 0x20;
  if (0xdf < bVar3) {
    *(u16 *)&o->field_0x2e = 0xffff;
    o->acao_a = 2;
    o->rotina = vs_oval_quadro_2;
    vs_oval_quadro_2(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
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

/* $02FA48 */
void vs_oval_quadro_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  if (2 < o->pai->cont_flags) {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  vs_oval_desenha_5x5(o,p,in);
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  pOVar2 = spawn_object(o,p,in,vs_escreve_nome,0x3500);
  pOVar2->pai = o;
  pOVar2->cpu = 0;
  pOVar2 = spawn_object(o,p,in,vs_escreve_nome,0x3500);
  pOVar2->pai = o;
  pOVar2->cpu = 1;
  motor_004d7e(o,p,in,(void *)0x2fbba,(void *)0x2fbda);
  o->acao_a = 2;
  o->rotina = vs_oval_quadro_3;
  vs_oval_quadro_3(o,p,in);
  return;
}

/* $02FAAE */
void vs_oval_quadro_3(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar4 = (ushort)o;
  if (2 < o->pai->cont_flags) {
    sRam0010a780 = sRam0010a780 + 2;
    *(ushort *)(sRam0010a780 + 0x10a700) = uVar4;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    motor_004d7e(o,p,in,(void *)0x2fbc2,(void *)0x2fbda);
    o->acao_a = 2;
    o->rotina = vs_oval_quadro_4;
    vs_oval_quadro_4(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar2 = o->camada;
  uVar3 = (uVar2 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar2 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(ushort *)((short)uVar3 + 0x10a86c) = uVar4;
      uVar4 = uVar1;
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

/* $02FAE2 */
void vs_oval_quadro_4(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar5 = (ushort)o;
  if (2 < o->pai->cont_flags) {
    sRam0010a780 = sRam0010a780 + 2;
    *(ushort *)(sRam0010a780 + 0x10a700) = uVar5;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    motor_004d7e(o,p,in,(void *)0x2fbca,(void *)0x2fbda);
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = vs_oval_parado;
    vs_oval_parado(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar3 = o->camada;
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

/* $02FB18 */
void vs_oval_parado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar4 = (ushort)o;
  if (2 < o->pai->cont_flags) {
    sRam0010a780 = sRam0010a780 + 2;
    *(ushort *)(sRam0010a780 + 0x10a700) = uVar4;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar1 = o->camada;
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

/* $02FB2C */
void vs_oval_desenha_5x5(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  int iVar2;
  short sVar3;
  short sVar4;
  u8 *puVar5;
  u8 *puVar6;
  
  puVar5 = (u8 *)0x2fb88;
  sVar4 = 9;
  iVar1 = 0x71f8ea00;
  do {
    sVar3 = 4;
    puVar6 = puVar5;
    do {
      puVar5 = puVar6 + 1;
      iVar2 = CONCAT31((int3)((uint)iVar1 >> 8),*puVar6);
      Ram003c0000 = iVar2;
      iVar1 = iVar2 + 0x10000;
      sVar3 = sVar3 + -1;
      puVar6 = puVar5;
    } while (sVar3 != -1);
    iVar1 = iVar2 + 0x1c0000;
    sVar4 = sVar4 + -1;
  } while (sVar4 != -1);
  return;
}

/* $02FB5E */
void vs_oval_apaga(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  int iVar2;
  short sVar3;
  short sVar4;
  
  sVar4 = 9;
  iVar1 = 0x71f8eaff;
  do {
    sVar3 = 4;
    do {
      iVar2 = iVar1;
      Ram003c0000 = iVar2;
      sVar3 = sVar3 + -1;
      iVar1 = iVar2 + 0x10000;
    } while (sVar3 != -1);
    iVar1 = iVar2 + 0x1c0000;
    sVar4 = sVar4 + -1;
  } while (sVar4 != -1);
  return;
}

/* $030960 */
void vs_locutor_nome_p1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (cRam001085d6 != '\0') {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  play_sound(o,p,in,*(ushort *)((short)(sRam00108170 * 2) + 0x309dc));
  o->acao_a = 0x3c;
  o->rotina = vs_locutor_versus;
  vs_locutor_versus(o,p,in);
  return;
}

/* $030990 */
void vs_locutor_versus(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (cRam001085d6 != '\0') {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  play_sound(o,p,in,0x49d);
  o->acao_a = 0x28;
  o->rotina = vs_locutor_nome_p2;
  vs_locutor_nome_p2(o,p,in);
  return;
}

/* $0309B4 */
void vs_locutor_nome_p2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (cRam001085d6 == '\0') {
    uVar1 = o->acao_a - 1;
    o->acao_a = uVar1;
    if (-1 < (short)uVar1) {
      return;
    }
    play_sound(o,p,in,*(ushort *)((short)(sRam00108370 * 2) + 0x309dc));
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $032E4C */
void vs_locutor_nome_atrasado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Param *p_00;
  
  if ((bRam0010a840 & 4) == 0) {
    uVar1 = o->acao_a - 1;
    o->acao_a = uVar1;
    if (-1 < (short)uVar1) {
      return;
    }
    acha_lutador_do_lado(o,p,in);
    play_sound(o,p_00,in,*(ushort *)((short)(*(short *)&p_00->field_0x70 * 2) + 0x309dc));
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

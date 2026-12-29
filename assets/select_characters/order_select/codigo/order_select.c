/* C do Ghidra para as rotinas de order_select; na dúvida, vale o .asm. */
/* $02AA2A */
void paineis_entram(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  if ((bRam0010a849 & 1) == 0) {
    paineis_no_lugar(o,p,in);
    return;
  }
  if (bRam0010a849 == 7) {
    paineis_no_lugar(o,p,in);
    return;
  }
  sVar1 = *(short *)((short)(o->acao_a * 2) + 0x2aab8);
  sRam0010b2cc = sRam0010b2cc - sVar1;
  sRam0010b3cc = sVar1 + sRam0010b3cc;
  o->acao_a = o->acao_a + 1;
  if (o->acao_a != 6) {
    return;
  }
  o->rotina = paineis_entram_voltam;
  return;
}

/* $02AA6E */
void paineis_entram_voltam(Obj *o,Param *p,Entrada *in)

{
  sRam0010b2cc = sRam0010b2cc + 0x10;
  sRam0010b3cc = sRam0010b3cc + -0x10;
  if (sRam0010b2cc < 0) {
    return;
  }
  o->rotina = paineis_entram_param;
  return;
}

/* $02AA8C */
void paineis_entram_param(Obj *o,Param *p,Entrada *in)

{
  uRam0010b2cc = 0;
  uRam0010b3cc = 0xff40;
  o->rotina = paineis_no_lugar;
  return;
}

/* $02AAA0 */
void paineis_no_lugar(Obj *o,Param *p,Entrada *in)

{
  uRam0010b2cc = 0xfff0;
  uRam0010b3cc = 0xff50;
  bRam001085cf = bRam001085cf | 0x20;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02AAC4 */
void paineis_abrem(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 3;
  o->rotina = paineis_abrem_recuo;
  paineis_abrem_recuo(o,p,in);
  return;
}

/* $02AAD0 */
void paineis_abrem_recuo(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  sRam0010b2cc = sRam0010b2cc + -10;
  sRam0010b3cc = sRam0010b3cc + 10;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = paineis_abrem_2;
  return;
}

/* $02AAEE */
void paineis_abrem_2(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 5;
  o->rotina = paineis_abrem_avanco;
  paineis_abrem_avanco(o,p,in);
  return;
}

/* $02AAFA */
void paineis_abrem_avanco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  sRam0010b2cc = sRam0010b2cc + 0x10;
  sRam0010b3cc = sRam0010b3cc + -0x10;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = paineis_abertos;
  return;
}

/* $02AB18 */
void paineis_abertos(Obj *o,Param *p,Entrada *in)

{
  uRam0010b2cc = 8;
  uRam0010b3cc = 0xff38;
  bRam001085ca = bRam001085ca | 4;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02AFFC */
void ordem_prepara(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  char extraout_D0b;
  uint extraout_D0;
  ushort uVar2;
  ushort unaff_D6w;
  int iVar3;
  Obj *pOVar4;
  u32 uVar5;
  
  if ((((bRam0010ed44 & 0x80) != 0) && ((char)bRam0010a7f2 < '\x03')) &&
     (bVar1 = bRam0010ed44 & 0x20, bRam0010ed44 = bRam0010ed44 | 0x20, bVar1 == 0)) {
    uRam001085c2 = 0;
    uRam001085ce = 0;
    times_vencidos_conta(o,p,in);
    if ('\x04' < extraout_D0b) {
      sorteia_ate(o,p,in);
      uRam0010ebf0 = uRam0010ebf0 & ~(ushort)(1 << (extraout_D0 & 7));
    }
    pOVar4 = spawn_object(o,p,in,brilho_sobe,0x3500);
    pOVar4->pai = o;
    pOVar4->acao_e = 2;
    pOVar4->timer_c4 = -0x5048;
    pOVar4->acao_a = 1;
    pOVar4->acao_b = 8;
    pOVar4->acao_c = 0;
    *(u8 *)&pOVar4->acao_d = 1;
    *(u8 *)((int)&pOVar4->acao_d + 1) = *(u8 *)&pOVar4->acao_d;
    *(Obj **)&o->field_0x8c = pOVar4;
    pcRam00108500 = (code *)0x2aba0;
    if (*(char *)(*(int *)&o->field_0x8c + 0xd8) != -1) {
      return;
    }
    uRam0010d92e = 8;
    paletas_soma_brilho(o,p,in);
    camada_cria(o,p,in,0xa0,0,0xd,0xd,0x1440,unaff_D6w);
    camada_cria(o,p,in,0xfff8,0xff58,0x12,2,0x4b40,unaff_D6w);
    bRam0010b444 = bRam0010b444 | 0x21;
    iVar3 = 0x10a85b;
    uVar5 = 0x10a84a;
    if ((bRam0010a7f2 & 1) == 0) {
      iVar3 = 0x10a84a;
      uVar5 = 0x10a85b;
    }
    *(u32 *)&o->field_0x88 = uVar5;
    *(int *)&o->field_0x8c = iVar3;
    uVar2 = 0xa48;
    if (*(char *)(iVar3 + 7) != '\0') {
      uVar2 = 0xa58;
    }
    o->acao_d = uVar2;
    paletas_carrega_seguidas(o,p,in);
    play_sound(o,p,in,0x6e6);
    obj_cria(o,p,in,(void *)0x2ac6c);
    pcRam00108500 = (code *)0x2ac5e;
    if ((uRam001085c2 & 0x1000000) == 0) {
      return;
    }
  }
  uRam0010a784 = 0;
  bRam0010ebe6 = bRam0010ebe6 | 0x10;
  limpa_objetos(o,p,in);
  limpa_fix(o,p,in);
  func_0x00c004c8();
  desliga_planos(o,p,in);
  limpa_sprites(o,p,in);
  tela_zera_2(o,p,in);
  uRam0010b070 = 0x43c0;
  uRam0010b072 = 0x4b40;
  uRam0010b074 = 0x1e;
  uRam0010b07a = 0x1440;
  uRam0010b07c = 0x2980;
  uRam0010b07e = 0x55;
  bRam0010b644 = bRam0010b644 | 1;
  bRam0010b744 = bRam0010b744 | 1;
  pcRam00108500 = ordem_monta_fundo;
  return;
}

/* $02B07E */
void ordem_monta_fundo(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort unaff_D6w;
  int extraout_A1;
  int extraout_A1_00;
  Obj *pOVar2;
  
  uRam0010b644 = 1;
  uRam0010b744 = 1;
  uRam0010a84d = 0;
  uRam0010a85e = 0;
  camada_cria(o,p,in,0,0,0x13,0xd,0x40,unaff_D6w);
  *(u8 *)(extraout_A1 + 0x30) = 0x78;
  paletas_carrega_lista(o,p,in);
  uVar1 = 0xfff0;
  if (((bRam0010a849 & 1) != 0) && (bRam0010a849 != 7)) {
    uVar1 = 0x70;
  }
  camada_cria(o,p,in,uVar1,0,7,0xd,0x540,unaff_D6w);
  uVar1 = 0xff50;
  if (((bRam0010a849 & 1) != 0) && (bRam0010a849 != 7)) {
    uVar1 = 0xfed0;
  }
  camada_cria(o,p,in,uVar1,0,7,0xd,0x7c0,unaff_D6w);
  *(u8 *)(extraout_A1_00 + 0x30) = 1;
  pOVar2 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 0xb;
  pOVar2->timer_c4 = 0x3c42;
  pOVar2->acao_a = 10;
  pOVar2->acao_b = 0;
  pOVar2->acao_c = 0x3f;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = ordem_espera_clarear;
  return;
}

/* $02B162 */
void ordem_espera_clarear(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort unaff_D6w;
  Obj *pOVar2;
  Obj *p_00;
  int extraout_A1;
  int extraout_A1_00;
  int extraout_A1_01;
  int extraout_A1_02;
  int extraout_A1_03;
  int extraout_A1_04;
  
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    return;
  }
  obj_cria(o,p,in,paineis_entram);
  pcRam00108500 = ordem_espera_paineis;
  if ((bRam001085cf & 0x20) == 0) {
    return;
  }
  obj_cria(o,p,in,vs_inicio);
  o->acao_a = 5;
  pcRam00108500 = ordem_espera_5;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  pcRam00108500 = ordem_espera_vs_e_cria_lutadores;
  if ((bRam001085ce & 1) == 0) {
    return;
  }
  *(u8 *)&o->acao_c = 2;
  pOVar2 = spawn_object(o,p,in,ordem_jogador_inicio,0x2000);
  pOVar2->pai = o;
  pOVar2->cpu = 0;
  *(u32 *)&pOVar2->field_0xc6 = 0x10a84a;
  p_00 = spawn_object(o,p,in,ordem_jogador_inicio,0x2000);
  p_00->pai = o;
  *(u32 *)&p_00->field_0xc6 = 0x10a85b;
  p_00->cpu = 1;
  *(Obj **)&pOVar2->field_0x88 = p_00;
  *(Obj **)&p_00->field_0x88 = pOVar2;
  obj_cria(o,(Param *)p_00,in,fila_frente_inicio);
  *(Obj **)(extraout_A1 + 0x88) = pOVar2;
  *(Obj **)(extraout_A1 + 0x8c) = p_00;
  pOVar2->vel_x = extraout_A1;
  *(byte *)(extraout_A1 + 0x3b) = *(byte *)(extraout_A1 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_meio_inicio);
  *(Obj **)(extraout_A1_00 + 0x88) = pOVar2;
  *(Obj **)(extraout_A1_00 + 0x8c) = p_00;
  *(int *)&pOVar2->freio_x = extraout_A1_00;
  *(byte *)(extraout_A1_00 + 0x3b) = *(byte *)(extraout_A1_00 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_fundo_inicio);
  *(Obj **)(extraout_A1_01 + 0x88) = pOVar2;
  *(Obj **)(extraout_A1_01 + 0x8c) = p_00;
  pOVar2->vel_y = extraout_A1_01;
  *(byte *)(extraout_A1_01 + 0x3b) = *(byte *)(extraout_A1_01 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_frente_inicio);
  *(Obj **)(extraout_A1_02 + 0x88) = p_00;
  *(Obj **)(extraout_A1_02 + 0x8c) = pOVar2;
  p_00->vel_x = extraout_A1_02;
  *(byte *)(extraout_A1_02 + 0x3b) = *(byte *)(extraout_A1_02 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_meio_inicio);
  *(Obj **)(extraout_A1_03 + 0x88) = p_00;
  *(Obj **)(extraout_A1_03 + 0x8c) = pOVar2;
  *(int *)&p_00->freio_x = extraout_A1_03;
  *(byte *)(extraout_A1_03 + 0x3b) = *(byte *)(extraout_A1_03 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_fundo_inicio);
  *(Obj **)(extraout_A1_04 + 0x88) = p_00;
  *(Obj **)(extraout_A1_04 + 0x8c) = pOVar2;
  p_00->vel_y = extraout_A1_04;
  *(byte *)(extraout_A1_04 + 0x3b) = *(byte *)(extraout_A1_04 + 0x3b) | 0x80;
  pcRam00108500 = ordem_cria_titulo;
  if ((bRam001085ce & 2) == 0) {
    return;
  }
  camada_cria(o,(Param *)p_00,in,0xffa0,0xfff8,7,5,0x3ec0,unaff_D6w);
  if ((bRam0010a849 & 1) == 0) {
    bRam0010b244 = bRam0010b244 | 1;
  }
  bRam0010b244 = bRam0010b244 | 0x10;
  bRam0010b344 = bRam0010b344 | 0x10;
  bRam0010b444 = bRam0010b444 | 0x10;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,(Param *)p_00,in);
  o->acao_a = 2;
  o->rotina = ordem_titulo_branco;
  ordem_titulo_branco(o,(Param *)p_00,in);
  return;
}

/* $02B180 */
void ordem_espera_paineis(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort unaff_D6w;
  Obj *pOVar2;
  Obj *p_00;
  int extraout_A1;
  int extraout_A1_00;
  int extraout_A1_01;
  int extraout_A1_02;
  int extraout_A1_03;
  int extraout_A1_04;
  
  if ((bRam001085cf & 0x20) == 0) {
    return;
  }
  obj_cria(o,p,in,vs_inicio);
  o->acao_a = 5;
  pcRam00108500 = ordem_espera_5;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  pcRam00108500 = ordem_espera_vs_e_cria_lutadores;
  if ((bRam001085ce & 1) == 0) {
    return;
  }
  *(u8 *)&o->acao_c = 2;
  pOVar2 = spawn_object(o,p,in,ordem_jogador_inicio,0x2000);
  pOVar2->pai = o;
  pOVar2->cpu = 0;
  *(u32 *)&pOVar2->field_0xc6 = 0x10a84a;
  p_00 = spawn_object(o,p,in,ordem_jogador_inicio,0x2000);
  p_00->pai = o;
  *(u32 *)&p_00->field_0xc6 = 0x10a85b;
  p_00->cpu = 1;
  *(Obj **)&pOVar2->field_0x88 = p_00;
  *(Obj **)&p_00->field_0x88 = pOVar2;
  obj_cria(o,(Param *)p_00,in,fila_frente_inicio);
  *(Obj **)(extraout_A1 + 0x88) = pOVar2;
  *(Obj **)(extraout_A1 + 0x8c) = p_00;
  pOVar2->vel_x = extraout_A1;
  *(byte *)(extraout_A1 + 0x3b) = *(byte *)(extraout_A1 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_meio_inicio);
  *(Obj **)(extraout_A1_00 + 0x88) = pOVar2;
  *(Obj **)(extraout_A1_00 + 0x8c) = p_00;
  *(int *)&pOVar2->freio_x = extraout_A1_00;
  *(byte *)(extraout_A1_00 + 0x3b) = *(byte *)(extraout_A1_00 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_fundo_inicio);
  *(Obj **)(extraout_A1_01 + 0x88) = pOVar2;
  *(Obj **)(extraout_A1_01 + 0x8c) = p_00;
  pOVar2->vel_y = extraout_A1_01;
  *(byte *)(extraout_A1_01 + 0x3b) = *(byte *)(extraout_A1_01 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_frente_inicio);
  *(Obj **)(extraout_A1_02 + 0x88) = p_00;
  *(Obj **)(extraout_A1_02 + 0x8c) = pOVar2;
  p_00->vel_x = extraout_A1_02;
  *(byte *)(extraout_A1_02 + 0x3b) = *(byte *)(extraout_A1_02 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_meio_inicio);
  *(Obj **)(extraout_A1_03 + 0x88) = p_00;
  *(Obj **)(extraout_A1_03 + 0x8c) = pOVar2;
  *(int *)&p_00->freio_x = extraout_A1_03;
  *(byte *)(extraout_A1_03 + 0x3b) = *(byte *)(extraout_A1_03 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_fundo_inicio);
  *(Obj **)(extraout_A1_04 + 0x88) = p_00;
  *(Obj **)(extraout_A1_04 + 0x8c) = pOVar2;
  p_00->vel_y = extraout_A1_04;
  *(byte *)(extraout_A1_04 + 0x3b) = *(byte *)(extraout_A1_04 + 0x3b) | 0x80;
  pcRam00108500 = ordem_cria_titulo;
  if ((bRam001085ce & 2) == 0) {
    return;
  }
  camada_cria(o,(Param *)p_00,in,0xffa0,0xfff8,7,5,0x3ec0,unaff_D6w);
  if ((bRam0010a849 & 1) == 0) {
    bRam0010b244 = bRam0010b244 | 1;
  }
  bRam0010b244 = bRam0010b244 | 0x10;
  bRam0010b344 = bRam0010b344 | 0x10;
  bRam0010b444 = bRam0010b444 | 0x10;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,(Param *)p_00,in);
  o->acao_a = 2;
  o->rotina = ordem_titulo_branco;
  ordem_titulo_branco(o,(Param *)p_00,in);
  return;
}

/* $02B1A2 */
void ordem_espera_5(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort unaff_D6w;
  Obj *pOVar2;
  Obj *p_00;
  int extraout_A1;
  int extraout_A1_00;
  int extraout_A1_01;
  int extraout_A1_02;
  int extraout_A1_03;
  int extraout_A1_04;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  pcRam00108500 = ordem_espera_vs_e_cria_lutadores;
  if ((bRam001085ce & 1) == 0) {
    return;
  }
  *(u8 *)&o->acao_c = 2;
  pOVar2 = spawn_object(o,p,in,ordem_jogador_inicio,0x2000);
  pOVar2->pai = o;
  pOVar2->cpu = 0;
  *(u32 *)&pOVar2->field_0xc6 = 0x10a84a;
  p_00 = spawn_object(o,p,in,ordem_jogador_inicio,0x2000);
  p_00->pai = o;
  *(u32 *)&p_00->field_0xc6 = 0x10a85b;
  p_00->cpu = 1;
  *(Obj **)&pOVar2->field_0x88 = p_00;
  *(Obj **)&p_00->field_0x88 = pOVar2;
  obj_cria(o,(Param *)p_00,in,fila_frente_inicio);
  *(Obj **)(extraout_A1 + 0x88) = pOVar2;
  *(Obj **)(extraout_A1 + 0x8c) = p_00;
  pOVar2->vel_x = extraout_A1;
  *(byte *)(extraout_A1 + 0x3b) = *(byte *)(extraout_A1 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_meio_inicio);
  *(Obj **)(extraout_A1_00 + 0x88) = pOVar2;
  *(Obj **)(extraout_A1_00 + 0x8c) = p_00;
  *(int *)&pOVar2->freio_x = extraout_A1_00;
  *(byte *)(extraout_A1_00 + 0x3b) = *(byte *)(extraout_A1_00 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_fundo_inicio);
  *(Obj **)(extraout_A1_01 + 0x88) = pOVar2;
  *(Obj **)(extraout_A1_01 + 0x8c) = p_00;
  pOVar2->vel_y = extraout_A1_01;
  *(byte *)(extraout_A1_01 + 0x3b) = *(byte *)(extraout_A1_01 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_frente_inicio);
  *(Obj **)(extraout_A1_02 + 0x88) = p_00;
  *(Obj **)(extraout_A1_02 + 0x8c) = pOVar2;
  p_00->vel_x = extraout_A1_02;
  *(byte *)(extraout_A1_02 + 0x3b) = *(byte *)(extraout_A1_02 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_meio_inicio);
  *(Obj **)(extraout_A1_03 + 0x88) = p_00;
  *(Obj **)(extraout_A1_03 + 0x8c) = pOVar2;
  *(int *)&p_00->freio_x = extraout_A1_03;
  *(byte *)(extraout_A1_03 + 0x3b) = *(byte *)(extraout_A1_03 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_fundo_inicio);
  *(Obj **)(extraout_A1_04 + 0x88) = p_00;
  *(Obj **)(extraout_A1_04 + 0x8c) = pOVar2;
  p_00->vel_y = extraout_A1_04;
  *(byte *)(extraout_A1_04 + 0x3b) = *(byte *)(extraout_A1_04 + 0x3b) | 0x80;
  pcRam00108500 = ordem_cria_titulo;
  if ((bRam001085ce & 2) == 0) {
    return;
  }
  camada_cria(o,(Param *)p_00,in,0xffa0,0xfff8,7,5,0x3ec0,unaff_D6w);
  if ((bRam0010a849 & 1) == 0) {
    bRam0010b244 = bRam0010b244 | 1;
  }
  bRam0010b244 = bRam0010b244 | 0x10;
  bRam0010b344 = bRam0010b344 | 0x10;
  bRam0010b444 = bRam0010b444 | 0x10;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,(Param *)p_00,in);
  o->acao_a = 2;
  o->rotina = ordem_titulo_branco;
  ordem_titulo_branco(o,(Param *)p_00,in);
  return;
}

/* $02B1B4 */
void ordem_espera_vs_e_cria_lutadores(Obj *o,Param *p,Entrada *in)

{
  ushort unaff_D6w;
  Obj *pOVar1;
  Obj *p_00;
  int extraout_A1;
  int extraout_A1_00;
  int extraout_A1_01;
  int extraout_A1_02;
  int extraout_A1_03;
  int extraout_A1_04;
  
  if ((bRam001085ce & 1) == 0) {
    return;
  }
  *(u8 *)&o->acao_c = 2;
  pOVar1 = spawn_object(o,p,in,ordem_jogador_inicio,0x2000);
  pOVar1->pai = o;
  pOVar1->cpu = 0;
  *(u32 *)&pOVar1->field_0xc6 = 0x10a84a;
  p_00 = spawn_object(o,p,in,ordem_jogador_inicio,0x2000);
  p_00->pai = o;
  *(u32 *)&p_00->field_0xc6 = 0x10a85b;
  p_00->cpu = 1;
  *(Obj **)&pOVar1->field_0x88 = p_00;
  *(Obj **)&p_00->field_0x88 = pOVar1;
  obj_cria(o,(Param *)p_00,in,fila_frente_inicio);
  *(Obj **)(extraout_A1 + 0x88) = pOVar1;
  *(Obj **)(extraout_A1 + 0x8c) = p_00;
  pOVar1->vel_x = extraout_A1;
  *(byte *)(extraout_A1 + 0x3b) = *(byte *)(extraout_A1 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_meio_inicio);
  *(Obj **)(extraout_A1_00 + 0x88) = pOVar1;
  *(Obj **)(extraout_A1_00 + 0x8c) = p_00;
  *(int *)&pOVar1->freio_x = extraout_A1_00;
  *(byte *)(extraout_A1_00 + 0x3b) = *(byte *)(extraout_A1_00 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_fundo_inicio);
  *(Obj **)(extraout_A1_01 + 0x88) = pOVar1;
  *(Obj **)(extraout_A1_01 + 0x8c) = p_00;
  pOVar1->vel_y = extraout_A1_01;
  *(byte *)(extraout_A1_01 + 0x3b) = *(byte *)(extraout_A1_01 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_frente_inicio);
  *(Obj **)(extraout_A1_02 + 0x88) = p_00;
  *(Obj **)(extraout_A1_02 + 0x8c) = pOVar1;
  p_00->vel_x = extraout_A1_02;
  *(byte *)(extraout_A1_02 + 0x3b) = *(byte *)(extraout_A1_02 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_meio_inicio);
  *(Obj **)(extraout_A1_03 + 0x88) = p_00;
  *(Obj **)(extraout_A1_03 + 0x8c) = pOVar1;
  *(int *)&p_00->freio_x = extraout_A1_03;
  *(byte *)(extraout_A1_03 + 0x3b) = *(byte *)(extraout_A1_03 + 0x3b) | 0x80;
  obj_cria(o,(Param *)p_00,in,fila_fundo_inicio);
  *(Obj **)(extraout_A1_04 + 0x88) = p_00;
  *(Obj **)(extraout_A1_04 + 0x8c) = pOVar1;
  p_00->vel_y = extraout_A1_04;
  *(byte *)(extraout_A1_04 + 0x3b) = *(byte *)(extraout_A1_04 + 0x3b) | 0x80;
  pcRam00108500 = ordem_cria_titulo;
  if ((bRam001085ce & 2) == 0) {
    return;
  }
  camada_cria(o,(Param *)p_00,in,0xffa0,0xfff8,7,5,0x3ec0,unaff_D6w);
  if ((bRam0010a849 & 1) == 0) {
    bRam0010b244 = bRam0010b244 | 1;
  }
  bRam0010b244 = bRam0010b244 | 0x10;
  bRam0010b344 = bRam0010b344 | 0x10;
  bRam0010b444 = bRam0010b444 | 0x10;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,(Param *)p_00,in);
  o->acao_a = 2;
  o->rotina = ordem_titulo_branco;
  ordem_titulo_branco(o,(Param *)p_00,in);
  return;
}

/* $02B2C0 */
void ordem_cria_titulo(Obj *o,Param *p,Entrada *in)

{
  ushort unaff_D6w;
  
  if ((bRam001085ce & 2) == 0) {
    return;
  }
  camada_cria(o,p,in,0xffa0,0xfff8,7,5,0x3ec0,unaff_D6w);
  if ((bRam0010a849 & 1) == 0) {
    bRam0010b244 = bRam0010b244 | 1;
  }
  bRam0010b244 = bRam0010b244 | 0x10;
  bRam0010b344 = bRam0010b344 | 0x10;
  bRam0010b444 = bRam0010b444 | 0x10;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_titulo_branco;
  ordem_titulo_branco(o,p,in);
  return;
}

/* $02B320 */
void ordem_titulo_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_titulo_preto;
  ordem_titulo_preto(o,p,in);
  return;
}

/* $02B348 */
void ordem_titulo_preto(Obj *o,Param *p,Entrada *in)

{
  u8 uVar2;
  ushort uVar1;
  char cVar3;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  bRam001085cf = bRam001085cf | 0x40;
  o->acao_a = 0x20;
  o->acao_b = 0x3c;
  if ((DAT_0010fd82 != '\0') && ((bRam0010a849 & 1) != 0)) {
    texto_8x8(o,p,in,(void *)0xb3cec);
    tempo_desenha(o,p,in);
  }
  pcRam00108500 = ordem_conta_tempo;
  if (DAT_0010fd82 == '\0') {
    if ('\x03' < (char)bRam0010a849) {
      ordem_espera_os_dois_lados(o,p,in);
      return;
    }
    if (cRam0010a7f2 < '\x03') {
      ordem_espera_os_dois_lados(o,p,in);
      return;
    }
    texto_apaga(o,p,in);
    if (cRam001000cc != '\0') {
      texto_8x8(o,p,in,(void *)0x2d7e6);
    }
    ordem_espera_os_dois_lados(o,p,in);
    return;
  }
  if ((bRam0010a849 & 1) == 0) {
    ordem_espera_os_dois_lados(o,p,in);
    return;
  }
  uVar1 = o->acao_b - 1;
  o->acao_b = uVar1;
  if ((short)uVar1 < 0) {
    o->acao_b = 0x3c;
    cVar3 = (char)o->acao_a;
    uVar2 = bcdAdjust(cVar3 + -1);
    uVar1 = CONCAT11((char)(o->acao_a >> 8),uVar2);
    if (cVar3 == '\0') {
      uVar1 = 0xffff;
      pcRam00108500 = ordem_espera_os_dois_lados;
    }
    o->acao_a = uVar1;
  }
  if ((short)o->acao_a < 0) {
    ordem_espera_os_dois_lados(o,p,in);
    return;
  }
  tempo_desenha(o,p,in);
  if (*(char *)&o->acao_c != '\0') {
    return;
  }
  o->acao_a = 0x1e;
  pcRam00108500 = ordem_saida_pausa_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_saida_branco;
  ordem_saida_branco(o,p,in);
  return;
}

/* $02B3A0 */
void ordem_conta_tempo(Obj *o,Param *p,Entrada *in)

{
  u8 uVar2;
  ushort uVar1;
  char cVar3;
  
  if (DAT_0010fd82 == '\0') {
    if ('\x03' < (char)bRam0010a849) {
      ordem_espera_os_dois_lados(o,p,in);
      return;
    }
    if (cRam0010a7f2 < '\x03') {
      ordem_espera_os_dois_lados(o,p,in);
      return;
    }
    texto_apaga(o,p,in);
    if (cRam001000cc != '\0') {
      texto_8x8(o,p,in,(void *)0x2d7e6);
    }
    ordem_espera_os_dois_lados(o,p,in);
    return;
  }
  if ((bRam0010a849 & 1) == 0) {
    ordem_espera_os_dois_lados(o,p,in);
    return;
  }
  uVar1 = o->acao_b - 1;
  o->acao_b = uVar1;
  if ((short)uVar1 < 0) {
    o->acao_b = 0x3c;
    cVar3 = (char)o->acao_a;
    uVar2 = bcdAdjust(cVar3 + -1);
    uVar1 = CONCAT11((char)(o->acao_a >> 8),uVar2);
    if (cVar3 == '\0') {
      uVar1 = 0xffff;
      pcRam00108500 = ordem_espera_os_dois_lados;
    }
    o->acao_a = uVar1;
  }
  if ((short)o->acao_a < 0) {
    ordem_espera_os_dois_lados(o,p,in);
    return;
  }
  tempo_desenha(o,p,in);
  if (*(char *)&o->acao_c != '\0') {
    return;
  }
  o->acao_a = 0x1e;
  pcRam00108500 = ordem_saida_pausa_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_saida_branco;
  ordem_saida_branco(o,p,in);
  return;
}

/* $02B41E */
void ordem_espera_os_dois_lados(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (*(char *)&o->acao_c != '\0') {
    return;
  }
  o->acao_a = 0x1e;
  pcRam00108500 = ordem_saida_pausa_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_saida_branco;
  ordem_saida_branco(o,p,in);
  return;
}

/* $02B434 */
void ordem_saida_pausa_30(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_saida_branco;
  ordem_saida_branco(o,p,in);
  return;
}

/* $02B45C */
void ordem_saida_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_saida_preto;
  ordem_saida_preto(o,p,in);
  return;
}

/* $02B484 */
void ordem_saida_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  tempo_apaga(o,p,in);
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  obj_cria(o,p,in,titulo_sai);
  bRam001085cf = bRam001085cf | 0x80;
  o->acao_a = 4;
  o->rotina = ordem_saida_paineis_abrem;
  ordem_saida_paineis_abrem(o,p,in);
  return;
}

/* $02B4BE */
void ordem_saida_paineis_abrem(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u16 uVar2;
  code *a0;
  Obj *pOVar3;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  obj_cria(o,p,in,paineis_abrem);
  o->acao_a = 0xf;
  pcRam00108500 = ordem_cria_cenario;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  a0 = battle_in_inicio;
  if ((((cRam0010a849 < '\x04') && (a0 = battle_in_inicio, '\x02' < cRam0010a7f2)) &&
      (DAT_0010fd82 == '\0')) && (cRam001000cc != '\0')) {
    a0 = cenario_escolha_inicio;
  }
  obj_cria(o,p,in,a0);
  pcRam00108500 = ordem_espera_cenario;
  if ((bRam001085cf & 1) == 0) {
    return;
  }
  o->acao_a = 5;
  pcRam00108500 = ordem_espera_5_b;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((cRam0010e6ca != '\0') && (cRam0010a7ea == cRam0010e6c8)) {
    uRam0010a798 = uRam0010a798 | 0x1b7;
    uRam0010ebf0 = 0xff;
    if (cRam0010a7eb == '\r') {
      cRam0010a7eb = '\x04';
    }
  }
  pOVar3 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar3->pai = o;
  uVar2 = *(u16 *)&o->field_0x8e;
  pOVar3->acao_e = *(u16 *)&o->field_0x8c;
  pOVar3->timer_c4 = uVar2;
  pOVar3->acao_a = 0xd;
  pOVar3->acao_b = 0xffc1;
  pOVar3->acao_c = 0;
  pOVar3->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar3;
  o->rotina = ordem_clarao;
  return;
}

/* $02B4DE */
void ordem_cria_cenario(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u16 uVar2;
  code *a0;
  Obj *pOVar3;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  a0 = battle_in_inicio;
  if ((((cRam0010a849 < '\x04') && (a0 = battle_in_inicio, '\x02' < cRam0010a7f2)) &&
      (DAT_0010fd82 == '\0')) && (cRam001000cc != '\0')) {
    a0 = cenario_escolha_inicio;
  }
  obj_cria(o,p,in,a0);
  pcRam00108500 = ordem_espera_cenario;
  if ((bRam001085cf & 1) == 0) {
    return;
  }
  o->acao_a = 5;
  pcRam00108500 = ordem_espera_5_b;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((cRam0010e6ca != '\0') && (cRam0010a7ea == cRam0010e6c8)) {
    uRam0010a798 = uRam0010a798 | 0x1b7;
    uRam0010ebf0 = 0xff;
    if (cRam0010a7eb == '\r') {
      cRam0010a7eb = '\x04';
    }
  }
  pOVar3 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar3->pai = o;
  uVar2 = *(u16 *)&o->field_0x8e;
  pOVar3->acao_e = *(u16 *)&o->field_0x8c;
  pOVar3->timer_c4 = uVar2;
  pOVar3->acao_a = 0xd;
  pOVar3->acao_b = 0xffc1;
  pOVar3->acao_c = 0;
  pOVar3->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar3;
  o->rotina = ordem_clarao;
  return;
}

/* $02B51E */
void ordem_espera_cenario(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u16 uVar2;
  Obj *pOVar3;
  
  if ((bRam001085cf & 1) == 0) {
    return;
  }
  o->acao_a = 5;
  pcRam00108500 = ordem_espera_5_b;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((cRam0010e6ca != '\0') && (cRam0010a7ea == cRam0010e6c8)) {
    uRam0010a798 = uRam0010a798 | 0x1b7;
    uRam0010ebf0 = 0xff;
    if (cRam0010a7eb == '\r') {
      cRam0010a7eb = '\x04';
    }
  }
  pOVar3 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar3->pai = o;
  uVar2 = *(u16 *)&o->field_0x8e;
  pOVar3->acao_e = *(u16 *)&o->field_0x8c;
  pOVar3->timer_c4 = uVar2;
  pOVar3->acao_a = 0xd;
  pOVar3->acao_b = 0xffc1;
  pOVar3->acao_c = 0;
  pOVar3->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar3;
  o->rotina = ordem_clarao;
  return;
}

/* $02B536 */
void ordem_espera_5_b(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u16 uVar2;
  Obj *pOVar3;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((cRam0010e6ca != '\0') && (cRam0010a7ea == cRam0010e6c8)) {
    uRam0010a798 = uRam0010a798 | 0x1b7;
    uRam0010ebf0 = 0xff;
    if (cRam0010a7eb == '\r') {
      cRam0010a7eb = '\x04';
    }
  }
  pOVar3 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar3->pai = o;
  uVar2 = *(u16 *)&o->field_0x8e;
  pOVar3->acao_e = *(u16 *)&o->field_0x8c;
  pOVar3->timer_c4 = uVar2;
  pOVar3->acao_a = 0xd;
  pOVar3->acao_b = 0xffc1;
  pOVar3->acao_c = 0;
  pOVar3->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar3;
  o->rotina = ordem_clarao;
  return;
}

/* $02B5AE */
void ordem_clarao(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  char extraout_D0b;
  
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    return;
  }
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  play_music(o,p,in,0xe);
  pcRam00108500 = ordem_decide_proxima_tela;
  times_vencidos_conta(o,p,in);
  if (extraout_D0b != '\x06') {
    ordem_fim(o,p,in);
    return;
  }
  if ('\x02' < cRam0010a7f2) {
    ordem_fim(o,p,in);
    return;
  }
  if ('\x01' < cRam0010a849) {
    ordem_fim(o,p,in);
    return;
  }
  bVar1 = bRam0010ebe6 & 0x20;
  bRam0010ebe6 = bRam0010ebe6 | 0x20;
  if (bVar1 != 0) {
    ordem_fim(o,p,in);
    return;
  }
  bRam0010a786 = bRam0010a786 | 1;
  pcRam00108500 = (code *)0x868e8;
  return;
}

/* $02B5E4 */
void ordem_decide_proxima_tela(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  char extraout_D0b;
  
  times_vencidos_conta(o,p,in);
  if (extraout_D0b != '\x06') {
    ordem_fim(o,p,in);
    return;
  }
  if ('\x02' < cRam0010a7f2) {
    ordem_fim(o,p,in);
    return;
  }
  if ('\x01' < cRam0010a849) {
    ordem_fim(o,p,in);
    return;
  }
  bVar1 = bRam0010ebe6 & 0x20;
  bRam0010ebe6 = bRam0010ebe6 | 0x20;
  if (bVar1 != 0) {
    ordem_fim(o,p,in);
    return;
  }
  bRam0010a786 = bRam0010a786 | 1;
  uRam00108500 = 0x868e8;
  return;
}

/* $02B616 */
void ordem_fim(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  short extraout_D0w;
  short extraout_D1w;
  ushort uVar2;
  int iVar3;
  int extraout_A0;
  bool bVar4;
  
  uRam0010db9a = 1;
  uRam0010db9c = 0;
  uRam0010db9e = 1;
  uRam0010dba0 = 0x1b;
  bRam0010a788 = bRam0010a788 | 10;
  pcRam00108500 = ordem_fim_espera_cortina;
  bVar4 = false;
  motor_002cc8(o,p,in);
  if (bVar4) {
    return;
  }
  if (cRam0010a7f2 == '\x03') {
    bVar1 = DAT_0010fd96;
    if ((bRam0010a849 & 2) == 0) {
      if (bRam0010ec35 == 0) {
        iVar3 = 0x10a84a;
        if (cRam0010ebfb != '\0') {
          iVar3 = 0x10a85b;
          bVar1 = DAT_0010fd9c;
        }
      }
      else {
        iVar3 = 0x10a85b;
        bVar1 = DAT_0010fd9c;
        if ((bRam0010ec35 & 2) == 0) {
          iVar3 = 0x10a84a;
          bVar1 = DAT_0010fd96;
        }
      }
    }
    else {
      iVar3 = 0x10a84a;
      if (sRam0010daf8 != 0) {
        iVar3 = 0x10a85b;
        bVar1 = DAT_0010fd9c;
      }
    }
    uVar2 = (ushort)((bVar1 & 0x20) != 0);
    if ((bVar1 & 0x40) != 0) {
      uVar2 = 2;
    }
    bVar1 = *(byte *)(iVar3 + 10 + (int)(short)uVar2);
    lutador_versao_orochi(o,p,in);
    uRam0010ed5f = *(u8 *)(extraout_D0w + 0xb3c00);
    if ((extraout_D1w == 0) && ((*(byte *)(extraout_A0 + 0x10) & '\x01' << (bVar1 & 7)) != 0)) {
      uRam0010ed5f = 0x11;
    }
    if (*(char *)(extraout_A0 + 1) == '&') {
      uRam0010ed5f = 0x15;
    }
  }
  uRam0010a84d = 0;
  uRam0010a857 = 0;
  uRam0010a858 = 0;
  uRam0010a859 = 0;
  uRam0010a85e = 0;
  uRam0010a868 = 0;
  uRam0010a869 = 0;
  uRam0010a86a = 0;
  uRam0010a7f1 = 0;
  bRam0010ec35 = 0;
  bRam0010a83e = bRam0010a83e & 0xfb;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  desliga_planos(o,p,in);
  limpa_objetos(o,p,in);
  func_0x00c004c8();
  if ((bRam0010a788 & 4) == 0) {
    motor_001bc8(o,p,in);
    o->acao_a = 0x3c;
    pcRam00108500 = ordem_fim_espera_som;
    return;
  }
  bRam0010ebe6 = bRam0010ebe6 & 0xef;
  pcRam00108500 = (code *)0x2e52c;
  random(o,p,in);
  return;
}

/* $02B63C */
void ordem_fim_espera_cortina(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  short extraout_D0w;
  short extraout_D1w;
  ushort uVar2;
  int iVar3;
  int extraout_A0;
  u8 in_ZF;
  
  motor_002cc8(o,p,in);
  if ((bool)in_ZF) {
    return;
  }
  if (cRam0010a7f2 == '\x03') {
    bVar1 = DAT_0010fd96;
    if ((bRam0010a849 & 2) == 0) {
      if (bRam0010ec35 == 0) {
        iVar3 = 0x10a84a;
        if (cRam0010ebfb != '\0') {
          iVar3 = 0x10a85b;
          bVar1 = DAT_0010fd9c;
        }
      }
      else {
        iVar3 = 0x10a85b;
        bVar1 = DAT_0010fd9c;
        if ((bRam0010ec35 & 2) == 0) {
          iVar3 = 0x10a84a;
          bVar1 = DAT_0010fd96;
        }
      }
    }
    else {
      iVar3 = 0x10a84a;
      if (sRam0010daf8 != 0) {
        iVar3 = 0x10a85b;
        bVar1 = DAT_0010fd9c;
      }
    }
    uVar2 = (ushort)((bVar1 & 0x20) != 0);
    if ((bVar1 & 0x40) != 0) {
      uVar2 = 2;
    }
    bVar1 = *(byte *)(iVar3 + 10 + (int)(short)uVar2);
    lutador_versao_orochi(o,p,in);
    uRam0010ed5f = *(u8 *)(extraout_D0w + 0xb3c00);
    if ((extraout_D1w == 0) && ((*(byte *)(extraout_A0 + 0x10) & '\x01' << (bVar1 & 7)) != 0)) {
      uRam0010ed5f = 0x11;
    }
    if (*(char *)(extraout_A0 + 1) == '&') {
      uRam0010ed5f = 0x15;
    }
  }
  uRam0010a84d = 0;
  uRam0010a857 = 0;
  uRam0010a858 = 0;
  uRam0010a859 = 0;
  uRam0010a85e = 0;
  uRam0010a868 = 0;
  uRam0010a869 = 0;
  uRam0010a86a = 0;
  uRam0010a7f1 = 0;
  bRam0010ec35 = 0;
  bRam0010a83e = bRam0010a83e & 0xfb;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  desliga_planos(o,p,in);
  limpa_objetos(o,p,in);
  func_0x00c004c8();
  if ((bRam0010a788 & 4) == 0) {
    motor_001bc8(o,p,in);
    o->acao_a = 0x3c;
    pcRam00108500 = ordem_fim_espera_som;
    return;
  }
  bRam0010ebe6 = bRam0010ebe6 & 0xef;
  pcRam00108500 = (code *)0x2e52c;
  random(o,p,in);
  return;
}

/* $02B76C */
void ordem_fim_espera_som(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    cRam0010dba4 = '\0';
  }
  else if (cRam0010dba4 != '\0') {
    return;
  }
  bRam0010ebe6 = bRam0010ebe6 & 0xef;
  uRam00108500 = 0x2e52c;
  random(o,p,in);
  return;
}

/* $02B7BC */
void titulo_sai(Obj *o,Param *p,Entrada *in)

{
  uRam0010b220 = 0x302;
  o->rotina = titulo_achata;
  titulo_achata(o,p,in);
  return;
}

/* $02B7C8 */
void titulo_achata(Obj *o,Param *p,Entrada *in)

{
  cRam0010b1e3 = cRam0010b1e3 + -0x20;
  sRam0010b220 = sRam0010b220 + -0x37;
  if (cRam0010b1e3 != '\x1f') {
    return;
  }
  o->rotina = titulo_achata_2;
  return;
}

/* $02B7E6 */
void titulo_achata_2(Obj *o,Param *p,Entrada *in)

{
  sRam0010b220 = sRam0010b220 + -0x3a;
  uRam0010b1e3 = 0;
  o->rotina = titulo_apaga;
  return;
}

/* $02B7FA */
void titulo_apaga(Obj *o,Param *p,Entrada *in)

{
  bRam0010b244 = bRam0010b244 | 1;
  o->rotina = titulo_sai_fim;
  return;
}

/* $02B808 */
void titulo_sai_fim(Obj *o,Param *p,Entrada *in)

{
  bRam0010b244 = bRam0010b244 & 0x7f;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02B814 */
void battle_in_inicio(Obj *o,Param *p,Entrada *in)

{
  (**(code **)((short)((bRam0010a7f2 & 3) << 2) + 0x2b7ac))();
  return;
}

/* $02B8A8 */
void cenario_abre(Obj *o,Param *p,Entrada *in)

{
  uRam0010b220 = 0xff69;
  uRam0010b244 = 0x80;
  uRam0010b1e3 = 0x1f;
  o->rotina = cenario_abre_cresce;
  return;
}

/* $02B8C2 */
void cenario_abre_cresce(Obj *o,Param *p,Entrada *in)

{
  short extraout_D0w;
  Obj *pOVar1;
  
  cRam0010b1e3 = cRam0010b1e3 + ' ';
  sRam0010b220 = sRam0010b220 + 0x3a;
  if (cRam0010b1e3 != -1) {
    return;
  }
  sRam0010b220 = 0;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  times_vencidos_conta(o,p,in);
  if (5 < extraout_D0w) {
    Ram003c0006 = 2;
  }
  pOVar1 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar1->pai = o;
  *(byte **)&pOVar1->acao_e = &o->est0;
  pOVar1->acao_a = 0x10;
  pOVar1->acao_b = 0;
  pOVar1->acao_c = 0xffc1;
  pOVar1->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = battle_in_espera_clarear;
  return;
}

/* $02B946 */
void battle_in_espera_clarear(Obj *o,Param *p,Entrada *in)

{
  short extraout_D0w;
  int extraout_A1;
  int extraout_A1_00;
  int iVar1;
  
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  obj_cria(o,p,in,letreiro_battle_in);
  times_vencidos_conta(o,p,in);
  iVar1 = extraout_A1;
  if (extraout_D0w < 6) {
    obj_cria(o,p,in,letreiro_pais);
    iVar1 = extraout_A1_00;
  }
  *(short *)(iVar1 + 0x72) = *(short *)o->caixa0 + 0x123;
  o->acao_a = 0x2d;
  o->rotina = battle_in_mostra_45;
  battle_in_mostra_45(o,p,in);
  return;
}

/* $02B998 */
void battle_in_mostra_45(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = battle_in_paineis_fecham;
  *(byte **)&o->pai->field_0x8c = &o->est0;
  *(u32 *)&o->field_0x100 = 0xe4600d0;
  *(u32 *)&o->field_0x104 = 0xe2a008a;
  o->idx_pontos = 0xe;
  o->n_acertos = 0x2b;
  *(u16 *)&o->field_0x10a = 0x8b;
  *(u32 *)&o->field_0x10c = 0xdf50055;
  *(u32 *)&o->field_0x110 = 0xe4700d1;
  *(u32 *)&o->field_0x114 = 0xe280088;
  *(u32 *)&o->field_0x118 = 0xe270087;
  *(u16 *)&o->field_0x11c = 0xffff;
  bRam001085cf = bRam001085cf | 1;
  return;
}

/* $02B9FA */
void battle_in_paineis_fecham(Obj *o,Param *p,Entrada *in)

{
  sRam0010b2cc = sRam0010b2cc + -0x10;
  sRam0010b3cc = sRam0010b3cc + 0x10;
  o->rotina = battle_in_paineis_abrem;
  return;
}

/* $02BA0E */
void battle_in_paineis_abrem(Obj *o,Param *p,Entrada *in)

{
  sRam0010b2cc = sRam0010b2cc + 0x10;
  sRam0010b3cc = sRam0010b3cc + -0x10;
  if (sRam0010b2cc < 0x6c) {
    return;
  }
  bRam001085c6 = bRam001085c6 | 2;
  o->rotina = battle_in_parado;
  battle_in_parado(o,p,in);
  return;
}

/* $02BA30 */
void battle_in_parado(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $02BA32 */
void letreiro_battle_in(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0x1c = 0x33;
  o->acao = 0x122;
  o->camada = 0x200;
  *(u16 *)&o->x = 0xa0;
  o->acao_a = 0x19;
  o->field_0x3a = 0xfe;
  o->acao_a = 2;
  o->rotina = letreiro_branco;
  letreiro_branco(o,p,in);
  return;
}

/* $02BA40 */
void letreiro_pais(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0x1c = 0x86;
  o->camada = 0x200;
  *(u16 *)&o->x = 0xa0;
  o->acao_a = 0x19;
  o->field_0x3a = 0xfe;
  o->acao_a = 2;
  o->rotina = letreiro_branco;
  letreiro_branco(o,p,in);
  return;
}

/* $02BA6A */
void letreiro_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0xfd;
  o->acao_a = 2;
  o->rotina = letreiro_preto;
  letreiro_preto(o,p,in);
  return;
}

/* $02BA86 */
void letreiro_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02BA98 */
void tempo_apaga(Obj *o,Param *p,Entrada *in)

{
  texto_apaga(o,p,in);
  return;
}

/* $02BAF0 */
void cenario_escolha_inicio(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  uRam0010d92e = 0x18;
  paletas_soma_brilho(o,p,in);
  sVar1 = (bRam001000cc - 1 & 0xff07) * 2;
  o->tremor = *(short *)(sVar1 + 0x2bac4);
  *(u16 *)&o->field_0x6c = *(u16 *)(sVar1 + 0x2bada);
  o->rotina = cenario_escolha_monta;
  return;
}

/* $02BB2A */
void cenario_escolha_monta(Obj *o,Param *p,Entrada *in)

{
  ushort unaff_D6w;
  
  cenario_lista_de_paletas(o,p,in);
  paletas_carrega_lista(o,p,in);
  texto_8x16(o,p,in,(void *)0xb3d28);
  camada_cria(o,p,in,0xff98,0xffc4,6,4,0x3ec0,unaff_D6w);
  obj_cria_com_prioridade(o,p,in,moldura_inicio,0x6000);
  o->rotina = cenario_escolha_le_controle;
  return;
}

/* $02BB78 */
void cenario_escolha_le_controle(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  byte bVar2;
  ushort extraout_D0w;
  ushort uVar3;
  short extraout_D0w_00;
  short extraout_D0w_01;
  
  texto_8x16_so_cor(o,p,in,(void *)0xb3d38);
  bVar2 = bRam0010da83;
  if ((bRam0010da83 & 0x10) != 0) {
    play_sound(o,p,in,0x1d);
    if (o->acao_d != 9) {
      o->acao_c = 5;
      uRam0010d92e = 0xffc1;
      paletas_soma_brilho(o,p,in);
      o->rotina = cenario_escolhido_pisca_2;
      return;
    }
    sorteia_ate(o,p,in);
    o->acao_c = extraout_D0w_01 + 0x14;
    o->rotina = cenario_sorteia;
    cenario_sorteia(o,p,in);
    return;
  }
  if ((bRam0010da83 & 0xf) != 0) {
    play_sound(o,p,in,0x1c);
  }
  if (((bVar2 & 1) != 0) &&
     (sVar1 = *(short *)&o->field_0x6c + -1, *(short *)&o->field_0x6c = sVar1, sVar1 < 0)) {
    *(u16 *)&o->field_0x6c = 2;
  }
  if (((bVar2 & 2) != 0) &&
     (*(short *)&o->field_0x6c = *(short *)&o->field_0x6c + 1, 2 < *(short *)&o->field_0x6c)) {
    *(u16 *)&o->field_0x6c = 0;
  }
  if (((bVar2 & 4) != 0) && (sVar1 = o->tremor + -1, o->tremor = sVar1, sVar1 < 0)) {
    o->tremor = 2;
  }
  if (((bVar2 & 8) != 0) && (o->tremor = o->tremor + 1, 2 < o->tremor)) {
    o->tremor = 0;
  }
  sVar1 = o->tremor + *(short *)&o->field_0x6c * 3;
  texto_8x16_so_cor(o,p,in,(void *)(*(short *)((short)(sVar1 * 2) + 0xb3db6) + 0xb3db6));
  uVar3 = *(ushort *)((short)(sVar1 * 2) + 0xb3c82);
  if (uVar3 == 9) {
    o->acao_a = o->acao_a + 1;
    if ((short)o->acao_a < 4) {
      return;
    }
    o->acao_a = 0;
    sorteia_ate(o,p,in);
    uVar3 = extraout_D0w;
  }
  if (uVar3 == o->acao_d) {
    return;
  }
  o->acao_d = uVar3;
  cenario_lista_de_paletas(o,p,in);
  paletas_carrega_lista(o,p,in);
  uRam0010b238 = *(u32 *)((short)(extraout_D0w_00 << 2) + 0xb4d24);
  cenario_troca_tiles(o,p,in);
  return;
}

/* $02BCB4 */
void cenario_escolhido_pisca(Obj *o,Param *p,Entrada *in)

{
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->rotina = cenario_escolhido_pisca_2;
  return;
}

/* $02BCCC */
void cenario_escolhido_pisca_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  short sVar2;
  
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  uVar1 = o->acao_c - 1;
  o->acao_c = uVar1;
  if (uVar1 != 0) {
    o->rotina = cenario_escolhido_pisca;
    return;
  }
  sVar2 = o->acao_d + 1;
  if (8 < sVar2) {
    sVar2 = 0;
  }
  uRam001000cc = (u8)sVar2;
  cenario_grava(o,p,in);
  o->rotina = battle_in_paineis_fecham;
  *(byte **)&o->pai->field_0x8c = &o->est0;
  *(u32 *)&o->field_0x100 = 0xe4600d0;
  *(u32 *)&o->field_0x104 = 0xe2a008a;
  o->idx_pontos = 0xe;
  o->n_acertos = 0x2b;
  *(u16 *)&o->field_0x10a = 0x8b;
  *(u32 *)&o->field_0x10c = 0xdf50055;
  *(u32 *)&o->field_0x110 = 0xe4700d1;
  *(u32 *)&o->field_0x114 = 0xe280088;
  *(u32 *)&o->field_0x118 = 0xe270087;
  *(u16 *)&o->field_0x11c = 0xffff;
  bRam001085cf = bRam001085cf | 1;
  return;
}

/* $02BD1C */
void cenario_sorteia(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  short extraout_D0w;
  ushort extraout_D0w_00;
  
  uVar1 = o->acao_c - 1;
  o->acao_c = uVar1;
  if (uVar1 != 0) {
    sorteia_ate(o,p,in);
    o->acao_d = extraout_D0w_00;
    cenario_lista_de_paletas(o,p,in);
    paletas_carrega_lista(o,p,in);
    uRam0010b238 = *(u32 *)((short)(extraout_D0w << 2) + 0xb4d24);
    cenario_troca_tiles(o,p,in);
    return;
  }
  o->acao_c = 5;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->rotina = cenario_escolhido_pisca_2;
  return;
}

/* $02BD2E */
void moldura_inicio(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x68;
  *(u16 *)&o->field_0x1c = 0x3e;
  o->acao = 0x1c5;
  o->rotina = moldura_mostra;
  moldura_mostra(o,p,in);
  return;
}

/* $02BD46 */
void moldura_mostra(Obj *o,Param *p,Entrada *in)

{
  o->field_0x2f = uRam0010b1e3;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02BD50 */
void cenario_lista_de_paletas(Obj *o,Param *p,Entrada *in)

{
  short in_D1w;
  short sVar1;
  short sVar2;
  short sVar3;
  byte *pbVar4;
  byte *pbVar5;
  
  pbVar5 = &o->est0;
  sVar1 = in_D1w * 8 + 0xf10;
  sVar2 = 0x28;
  sVar3 = 7;
  do {
    pbVar4 = pbVar5 + 2;
    *(short *)pbVar5 = sVar1;
    pbVar5 = pbVar5 + 4;
    *(short *)pbVar4 = sVar2;
    sVar1 = sVar1 + 1;
    sVar2 = sVar2 + 1;
    sVar3 = sVar3 + -1;
  } while (sVar3 != -1);
  *(short *)pbVar5 = -1;
  return;
}

/* $02BD72 */
void vs_inicio(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x99;
  o->acao = 0xe;
  o->camada = 0x200;
  o->rotina = vs_entra;
  vs_entra(o,p,in);
  return;
}

/* $02BD90 */
void vs_entra(Obj *o,Param *p,Entrada *in)

{
  if ((o->quadro_flags & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x2e = 0xcccc;
  o->acao_a = 2;
  o->rotina = vs_branco;
  vs_branco(o,p,in);
  return;
}

/* $02BDAC */
void vs_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = vs_parado;
  bRam001085ce = bRam001085ce | 1;
  *(u16 *)&o->field_0x2e = 0xffff;
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = vs_achata;
  vs_achata(o,p,in);
  return;
}

/* $02BDC8 */
void vs_parado(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = vs_achata;
  vs_achata(o,p,in);
  return;
}

/* $02BDD8 */
void vs_achata(Obj *o,Param *p,Entrada *in)

{
  o->field_0x2f = o->field_0x2f + -0x20;
  if (o->field_0x2f != '\x1f') {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = vs_achata_2;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02BDF2 */
void vs_achata_2(Obj *o,Param *p,Entrada *in)

{
  o->field_0x2f = 1;
  o->rotina = vs_fim;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02BE02 */
void vs_fim(Obj *o,Param *p,Entrada *in)

{
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02BE06 */
void fila_frente_inicio(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  char *pcVar2;
  u8 uVar3;
  short extraout_D0w;
  int extraout_A1;
  
  uVar3 = *(u8 *)(*(int *)(*(int *)&o->field_0x88 + 0xc6) + 4);
  o->cpu = *(byte *)(*(int *)&o->field_0x88 + 0x170);
  *(u8 *)&o->acao_b = uVar3;
  o->field_0x3a = o->cpu + 0x40;
  *(u16 *)&o->x = 0x50;
  *(u8 *)&o->vel_empurrao = uRam0010a851;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0xf0;
    *(u8 *)&o->vel_empurrao = uRam0010a862;
    o->lado = 1;
  }
  *(u16 *)&o->field_0x1c = 0xffc0;
  o->camada = 0x160;
  retrato_grande_carrega(o,p,in);
  times_vencidos_conta(o,p,in);
  if ((extraout_D0w == 6) && ((bRam0010a7f2 & '\x01' << (o->cpu & 7)) == 0)) {
    o->acao_e = 0xfe;
  }
  retrato_grande_brilho(o,p,in);
  iVar1 = *(int *)(*(int *)&o->field_0x88 + 0xc6);
  if (*(char *)(iVar1 + 4) != *(char *)(iVar1 + 5)) {
    o->rotina = fila_frente_cai;
    fila_frente_cai(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0xcf;
  iVar1 = *(int *)(*(int *)&o->field_0x88 + 0xc6);
  if (*(char *)(iVar1 + 4) == *(char *)(iVar1 + 5)) {
    bRam001085ce = bRam001085ce | 2;
  }
  *(u16 *)((int)&o->vel_empurrao + 2) = 0;
  pcVar2 = *(char **)(*(int *)&o->field_0x88 + 0xc6);
  *(code **)&o->field_0x36 = fila_frente_pronto;
  o->acao_c = 0x28;
  if (*pcVar2 != '\x02') {
    fila_frente_pronto(o,p,in);
    return;
  }
  if ((bRam0010a849 & 1) != 0) {
    roleta_inicio(o,p,in);
    return;
  }
  obj_cria(o,p,in,roulette_start_inicio);
  *(u32 *)(extraout_A1 + 0x88) = *(u32 *)&o->field_0x88;
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  roleta_inicio(o,p,in);
  return;
}

/* $02BE9A */
void fila_frente_cai(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  char *pcVar2;
  int extraout_A1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0x20;
  if (*(short *)&o->field_0x1c != 0x100) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0xcf;
  iVar1 = *(int *)(*(int *)&o->field_0x88 + 0xc6);
  if (*(char *)(iVar1 + 4) == *(char *)(iVar1 + 5)) {
    bRam001085ce = bRam001085ce | 2;
  }
  *(u16 *)((int)&o->vel_empurrao + 2) = 0;
  pcVar2 = *(char **)(*(int *)&o->field_0x88 + 0xc6);
  *(code **)&o->field_0x36 = fila_frente_pronto;
  o->acao_c = 0x28;
  if (*pcVar2 != '\x02') {
    fila_frente_pronto(o,p,in);
    return;
  }
  if ((bRam0010a849 & 1) != 0) {
    roleta_inicio(o,p,in);
    return;
  }
  obj_cria(o,p,in,roulette_start_inicio);
  *(u32 *)(extraout_A1 + 0x88) = *(u32 *)&o->field_0x88;
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  roleta_inicio(o,p,in);
  return;
}

/* $02BF10 */
void fila_frente_pronto(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = *(int *)(*(int *)&o->field_0x88 + 0xc6);
  if (*(char *)(iVar1 + 4) == *(char *)(iVar1 + 5)) {
    single_inicio(o,p,in);
    return;
  }
  o->rotina = fila_frente_espera;
  fila_frente_espera(o,p,in);
  return;
}

/* $02BF2A */
void fila_frente_espera(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x40) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  if ((bRam001085c6 & 3) != 3) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = fila_frente;
  fila_frente(o,p,in);
  return;
}

/* $02BF4A */
void fila_frente(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = *(int *)&o->field_0x88;
  if (*(char *)(iVar1 + 0xd8) == '\0') {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->acao_a = 4;
  if (*(char *)(iVar1 + 0xd8) != '\x02') {
    if (*(char *)(iVar1 + 0xd8) != '\x03') {
      *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0x20;
      o->rotina = frente_vai_para_o_fundo;
      obj_mostra_sprite(o,p,in);
      return;
    }
    *(byte *)(*(int *)(*(int *)&o->field_0x88 + 0xc6) + 10) = o->est0;
    retrato_grande_brilho(o,p,in);
    o->acao_a = 2;
    o->rotina = ordem_1_branco;
    ordem_1_branco(o,p,in);
    return;
  }
  o->rotina = frente_vai_para_o_meio;
  frente_vai_para_o_meio(o,p,in);
  return;
}

/* $02BF7E */
void frente_vai_para_o_fundo(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0x1c = 0x10;
  retrato_grande_brilho(o,p,in);
  o->camada = 0x100;
  o->rotina = frente_vai_para_o_fundo_2;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02BF9A */
void frente_vai_para_o_fundo_2(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0x1c = 0x20;
  o->rotina = frente_vai_para_o_fundo_3;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02BFAA */
void frente_vai_para_o_fundo_3(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0x1c = 0x40;
  o->rotina = frente_vai_para_o_fundo_4;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02BFBA */
void frente_vai_para_o_fundo_4(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0x1c = 0x5f;
  o->rotina = fila_fundo;
  *(Obj **)(*(int *)&o->field_0x88 + 0x58) = o;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02BFD8 */
void frente_vai_para_o_meio(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + -0x12;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->camada = 0x120;
  *(u16 *)&o->field_0x1c = 0x8f;
  o->rotina = fila_meio;
  *(Obj **)(*(int *)&o->field_0x88 + 0x54) = o;
  retrato_grande_brilho(o,p,in);
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C02C */
void ordem_1_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_1_preto;
  ordem_1_preto(o,p,in);
  return;
}

/* $02C04A */
void ordem_1_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int extraout_A1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->rotina = ordem_1_sobe;
  o->acao_a = 5;
  *(u16 *)&o->field_0x1c = *(u16 *)((short)(o->acao_a * 2) + 0xb3cb8);
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    if (o->acao_a != 4) {
      obj_mostra_sprite(o,p,in);
      return;
    }
    retrato_grande_brilho(o,p,in);
    o->camada = 0x80;
    obj_mostra_sprite(o,p,in);
    return;
  }
  obj_cria(o,p,in,numero_1);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  o->rotina = ordem_1_espera;
  ordem_1_espera(o,p,in);
  return;
}

/* $02C066 */
void ordem_1_sobe(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int extraout_A1;
  
  *(u16 *)&o->field_0x1c = *(u16 *)((short)(o->acao_a * 2) + 0xb3cb8);
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    obj_cria(o,p,in,numero_1);
    *(byte *)(extraout_A1 + 0x170) = o->cpu;
    o->rotina = ordem_1_espera;
    ordem_1_espera(o,p,in);
    return;
  }
  if (o->acao_a != 4) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->camada = 0x80;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C0AC */
void ordem_1_no_lugar(Obj *o,Param *p,Entrada *in)

{
  o->rotina = ordem_1_espera;
  ordem_1_espera(o,p,in);
  return;
}

/* $02C0B2 */
void ordem_1_espera(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_1_saida_branco;
  ordem_1_saida_branco(o,p,in);
  return;
}

/* $02C0CE */
void ordem_1_saida_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_1_saida_preto;
  ordem_1_saida_preto(o,p,in);
  return;
}

/* $02C0EA */
void ordem_1_saida_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->rotina = ordem_1_sai;
  ordem_1_sai(o,p,in);
  return;
}

/* $02C100 */
void ordem_1_sai(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 3;
  o->rotina = ordem_1_recua;
  ordem_1_recua(o,p,in);
  return;
}

/* $02C10C */
void ordem_1_recua(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->x = *(short *)&o->x + 10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x14;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->rotina = ordem_1_escurece;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C138 */
void ordem_1_escurece(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 5;
  o->rotina = ordem_1_avanca;
  ordem_1_avanca(o,p,in);
  return;
}

/* $02C144 */
void ordem_1_avanca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->x = *(short *)&o->x + -0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + 0x20;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = ordem_1_na_borda;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C16A */
void ordem_1_na_borda(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x38;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0x108;
  }
  if ((((char)bRam0010a849 < '\x04') && ((bRam0010a849 & 2) != 0)) && (cRam001000cc != '\0')) {
    retrato_grande_brilho(o,p,in);
  }
  o->rotina = ordem_1_espera_cenario;
  ordem_1_espera_cenario(o,p,in);
  return;
}

/* $02C19E */
void ordem_1_espera_cenario(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 1) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(short *)&o->x = *(short *)&o->x + 0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x20;
  }
  o->acao_a = 6;
  o->rotina = ordem_1_sai_da_tela;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C1CA */
void ordem_1_sai_da_tela(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (o->acao_a == 1) {
    retrato_grande_brilho(o,p,in);
  }
  *(short *)&o->x = *(short *)&o->x + -0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + 0x20;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02C1F8 */
void single_inicio(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  bRam001085ce = bRam001085ce | 2;
  pbVar1 = (byte *)(*(int *)&o->field_0x88 + 0xce);
  *pbVar1 = *pbVar1 | 4;
  bRam001085c6 = bRam001085c6 | '\x01' << (o->cpu & 7);
  o->acao_a = 0x3c;
  retrato_grande_brilho(o,p,in);
  o->rotina = single_espera_60;
  single_espera_60(o,p,in);
  return;
}

/* $02C222 */
void single_espera_60(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  play_sound(o,p,in,0x1d);
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = single_branco;
  single_branco(o,p,in);
  return;
}

/* $02C250 */
void single_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = single_preto;
  single_preto(o,p,in);
  return;
}

/* $02C26E */
void single_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = single_branco_2;
  single_branco_2(o,p,in);
  return;
}

/* $02C28C */
void single_branco_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = single_preto_2;
  single_preto_2(o,p,in);
  return;
}

/* $02C2AA */
void single_preto_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  ordem_1_no_lugar(o,p,in);
  return;
}

/* $02C2BE */
void fila_meio_inicio(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = *(int *)(*(int *)&o->field_0x88 + 0xc6);
  if (*(char *)(iVar1 + 4) == *(char *)(iVar1 + 5)) {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  o->cpu = *(byte *)(*(int *)&o->field_0x88 + 0x170);
  *(u8 *)&o->acao_b = *(u8 *)(iVar1 + 5);
  o->field_0x3a = o->cpu + 0x42;
  *(u16 *)&o->x = 0x50;
  *(u8 *)&o->vel_empurrao = uRam0010a852;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0xf0;
    *(u8 *)&o->vel_empurrao = uRam0010a863;
    o->lado = 1;
  }
  *(u16 *)&o->field_0x1c = 0xffc0;
  o->camada = 0x120;
  retrato_grande_carrega(o,p,in);
  o->est0 = 1;
  retrato_grande_brilho(o,p,in);
  o->acao_a = 6;
  o->rotina = fila_meio_espera_6;
  fila_meio_espera_6(o,p,in);
  return;
}

/* $02C342 */
void fila_meio_espera_6(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  ushort uVar2;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    return;
  }
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0x20;
  if (*(short *)&o->field_0x1c != 0xc0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0x8f;
  *(u16 *)((int)&o->vel_empurrao + 2) = 1;
  *(code **)&o->field_0x36 = fila_meio_pronto;
  o->acao_c = 0x32;
  pcVar1 = *(char **)(*(int *)&o->field_0x88 + 0xc6);
  if (*pcVar1 == '\x02') {
    roleta_inicio(o,p,in);
    return;
  }
  if (*pcVar1 == '\x03') {
    roleta_inicio(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->rotina = fila_meio_espera;
  fila_meio_espera(o,p,in);
  return;
}

/* $02C39A */
void fila_meio_pronto(Obj *o,Param *p,Entrada *in)

{
  retrato_grande_brilho(o,p,in);
  o->rotina = fila_meio_espera;
  fila_meio_espera(o,p,in);
  return;
}

/* $02C3A8 */
void fila_meio_espera(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x40) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  if ((bRam001085c6 & 3) != 3) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = fila_meio;
  fila_meio(o,p,in);
  return;
}

/* $02C3C8 */
void fila_meio(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = *(int *)&o->field_0x88;
  if (*(char *)(iVar1 + 0xd8) == '\0') {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->acao_a = 4;
  if (*(char *)(iVar1 + 0xd8) != '\x02') {
    if (*(char *)(iVar1 + 0xd8) != '\x03') {
      o->rotina = meio_vai_para_a_frente;
      meio_vai_para_a_frente(o,p,in);
      return;
    }
    o->rotina = meio_vira_frente_de_2;
    meio_vira_frente_de_2(o,p,in);
    return;
  }
  o->rotina = meio_vai_para_o_fundo;
  meio_vai_para_o_fundo(o,p,in);
  return;
}

/* $02C3F2 */
void meio_vai_para_a_frente(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0x12;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0xcf;
  o->camada = 0x160;
  o->rotina = fila_frente;
  *(Obj **)(*(int *)&o->field_0x88 + 0x50) = o;
  retrato_grande_brilho(o,p,in);
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C42C */
void meio_vai_para_o_fundo(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + -8;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = fila_fundo;
  *(u16 *)&o->field_0x1c = 0x5f;
  o->camada = 0x100;
  *(Obj **)(*(int *)&o->field_0x88 + 0x58) = o;
  retrato_grande_brilho(o,p,in);
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C466 */
void meio_vira_frente_de_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0x10;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0xcf;
  o->camada = 0x160;
  o->rotina = fila_de_2_frente;
  *(Obj **)(*(int *)&o->field_0x88 + 0x54) = o;
  retrato_grande_brilho(o,p,in);
  *(u8 *)(*(int *)&o->field_0x88 + 0xd8) = 0;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C4A2 */
void fila_de_2_frente(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) == '\0') {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->acao_a = 4;
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != '\x03') {
    o->rotina = frente_de_2_vai_para_tras;
    frente_de_2_vai_para_tras(o,p,in);
    return;
  }
  *(byte *)(*(int *)(*(int *)&o->field_0x88 + 0xc6) + 0xb) = o->est0;
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_2_branco;
  ordem_2_branco(o,p,in);
  return;
}

/* $02C4C4 */
void frente_de_2_vai_para_tras(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + -0x10;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = fila_de_2_tras;
  o->camada = 0x120;
  *(Obj **)(*(int *)&o->field_0x88 + 0x58) = o;
  *(u16 *)&o->field_0x1c = 0x8f;
  retrato_grande_brilho(o,p,in);
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C518 */
void ordem_2_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_2_preto;
  ordem_2_preto(o,p,in);
  return;
}

/* $02C536 */
void ordem_2_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int extraout_A1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->rotina = ordem_2_sobe;
  o->acao_a = 5;
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c - *(short *)((short)(o->acao_a * 2) + 0xb3ca0)
  ;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  obj_cria(o,p,in,numero_2);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  o->rotina = ordem_2_espera;
  ordem_2_espera(o,p,in);
  return;
}

/* $02C552 */
void ordem_2_sobe(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int extraout_A1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c - *(short *)((short)(o->acao_a * 2) + 0xb3ca0)
  ;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  obj_cria(o,p,in,numero_2);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  o->rotina = ordem_2_espera;
  ordem_2_espera(o,p,in);
  return;
}

/* $02C598 */
void ordem_2_espera(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_2_saida_branco;
  ordem_2_saida_branco(o,p,in);
  return;
}

/* $02C5B4 */
void ordem_2_saida_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_2_saida_preto;
  ordem_2_saida_preto(o,p,in);
  return;
}

/* $02C5D0 */
void ordem_2_saida_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->rotina = ordem_2_sai;
  ordem_2_sai(o,p,in);
  return;
}

/* $02C5E6 */
void ordem_2_sai(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 3;
  o->rotina = ordem_2_recua;
  ordem_2_recua(o,p,in);
  return;
}

/* $02C5F2 */
void ordem_2_recua(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->x = *(short *)&o->x + 10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x14;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->rotina = ordem_2_escurece;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C61E */
void ordem_2_escurece(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 5;
  o->rotina = ordem_2_avanca;
  ordem_2_avanca(o,p,in);
  return;
}

/* $02C62A */
void ordem_2_avanca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->x = *(short *)&o->x + -0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + 0x20;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = ordem_2_na_borda;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C650 */
void ordem_2_na_borda(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x38;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0x108;
  }
  if ((((char)bRam0010a849 < '\x04') && ((bRam0010a849 & 2) != 0)) && (cRam001000cc != '\0')) {
    retrato_grande_brilho(o,p,in);
  }
  o->rotina = ordem_2_espera_cenario;
  ordem_2_espera_cenario(o,p,in);
  return;
}

/* $02C684 */
void ordem_2_espera_cenario(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 1) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(short *)&o->x = *(short *)&o->x + 0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x20;
  }
  o->acao_a = 6;
  o->rotina = ordem_2_sai_da_tela;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C6B0 */
void ordem_2_sai_da_tela(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (o->acao_a == 1) {
    retrato_grande_brilho(o,p,in);
  }
  *(short *)&o->x = *(short *)&o->x + -0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + 0x20;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02C6E0 */
void fila_fundo_inicio(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  char cVar2;
  
  iVar1 = *(int *)(*(int *)&o->field_0x88 + 0xc6);
  cVar2 = *(char *)(iVar1 + 6);
  if (cVar2 == *(char *)(iVar1 + 5)) {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  o->cpu = *(byte *)(*(int *)&o->field_0x88 + 0x170);
  *(char *)&o->acao_b = cVar2;
  o->field_0x3a = o->cpu + 0x45;
  *(u16 *)&o->x = 0x50;
  *(u8 *)&o->vel_empurrao = uRam0010a853;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0xf0;
    *(u8 *)&o->vel_empurrao = uRam0010a864;
    o->lado = 1;
  }
  *(u16 *)&o->field_0x1c = 0xffc0;
  retrato_grande_carrega(o,p,in);
  o->est0 = 2;
  retrato_grande_brilho(o,p,in);
  o->acao_a = 0xc;
  o->rotina = fila_fundo_espera_12;
  fila_fundo_espera_12(o,p,in);
  return;
}

/* $02C75A */
void fila_fundo_espera_12(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = fila_fundo_cai;
  fila_fundo_cai(o,p,in);
  return;
}

/* $02C76A */
void fila_fundo_cai(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  int extraout_A1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0x20;
  if (*(short *)&o->field_0x1c != 0xa0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 2;
  *(u16 *)&o->field_0x1c = 0x5f;
  *(u16 *)((int)&o->vel_empurrao + 2) = 2;
  pcVar1 = *(char **)(*(int *)&o->field_0x88 + 0xc6);
  *(code **)&o->field_0x36 = fila_fundo_pronto;
  o->acao_c = 0x3c;
  if (*pcVar1 < '\x02') {
    fila_fundo_pronto(o,p,in);
    return;
  }
  obj_cria(o,p,in,roulette_start_inicio);
  *(u32 *)(extraout_A1 + 0x88) = *(u32 *)&o->field_0x88;
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  roleta_inicio(o,p,in);
  return;
}

/* $02C7C6 */
void fila_fundo_pronto(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  retrato_grande_brilho(o,p,in);
  o->rotina = fila_fundo_espera;
  pbVar1 = (byte *)(*(int *)&o->field_0x88 + 0xce);
  *pbVar1 = *pbVar1 | 4;
  bRam001085c6 = bRam001085c6 | '\x01' << (o->cpu & 7);
  if ((bRam001085cf & 0x40) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  if ((bRam001085c6 & 3) != 3) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = fila_fundo;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C7E6 */
void fila_fundo_espera(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x40) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  if ((bRam001085c6 & 3) != 3) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = fila_fundo;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C80A */
void fila_fundo(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = *(int *)&o->field_0x88;
  if (*(char *)(iVar1 + 0xd8) == '\0') {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->acao_a = 4;
  if (*(char *)(iVar1 + 0xd8) != '\x02') {
    if (*(char *)(iVar1 + 0xd8) != '\x03') {
      o->rotina = fundo_vai_para_o_meio;
      fundo_vai_para_o_meio(o,p,in);
      return;
    }
    o->rotina = fundo_vira_tras_de_2;
    fundo_vira_tras_de_2(o,p,in);
    return;
  }
  o->rotina = fundo_vai_para_a_frente;
  *(u16 *)&o->field_0x1c = 0x40;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C834 */
void fundo_vai_para_o_meio(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 8;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = fila_meio;
  *(u16 *)&o->field_0x1c = 0x8f;
  o->camada = 0x120;
  *(Obj **)(*(int *)&o->field_0x88 + 0x54) = o;
  retrato_grande_brilho(o,p,in);
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C878 */
void fundo_vai_para_a_frente(Obj *o,Param *p,Entrada *in)

{
  o->rotina = fundo_vai_para_a_frente_2;
  *(u16 *)&o->field_0x1c = 0x20;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C888 */
void fundo_vai_para_a_frente_2(Obj *o,Param *p,Entrada *in)

{
  o->rotina = fundo_vai_para_a_frente_3;
  *(u16 *)&o->field_0x1c = 0x10;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C898 */
void fundo_vai_para_a_frente_3(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0x1c = 0xef;
  o->camada = 0x160;
  o->rotina = fundo_vai_para_a_frente_4;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C8AE */
void fundo_vai_para_a_frente_4(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0x1c = 0xcf;
  o->rotina = fila_frente;
  *(Obj **)(*(int *)&o->field_0x88 + 0x50) = o;
  retrato_grande_brilho(o,p,in);
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C8D2 */
void fundo_vira_tras_de_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0xb;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0x8f;
  o->camada = 0x120;
  o->rotina = fila_de_2_tras;
  *(Obj **)(*(int *)&o->field_0x88 + 0x58) = o;
  retrato_grande_brilho(o,p,in);
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C906 */
void fila_de_2_tras(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) == '\0') {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->acao_a = 4;
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != '\x03') {
    o->rotina = tras_de_2_vai_para_a_frente;
    tras_de_2_vai_para_a_frente(o,p,in);
    return;
  }
  *(byte *)(*(int *)(*(int *)&o->field_0x88 + 0xc6) + 0xc) = o->est0;
  o->acao_a = 4;
  o->rotina = ordem_3_espera_4;
  ordem_3_espera_4(o,p,in);
  return;
}

/* $02C928 */
void tras_de_2_vai_para_a_frente(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0xb;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = fila_de_2_frente;
  o->camada = 0x160;
  *(Obj **)(*(int *)&o->field_0x88 + 0x54) = o;
  *(u16 *)&o->field_0x1c = 0xcf;
  retrato_grande_brilho(o,p,in);
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02C976 */
void ordem_3_espera_4(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int extraout_A1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = ordem_3_desce;
  o->acao_a = 5;
  *(short *)&o->field_0x1c = *(short *)((short)(o->acao_a * 2) + 0xb3ca0) + *(short *)&o->field_0x1c
  ;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->camada = 0x170;
  obj_cria(o,p,in,numero_3);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  o->rotina = ordem_3_espera;
  ordem_3_espera(o,p,in);
  return;
}

/* $02C98C */
void ordem_3_desce(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int extraout_A1;
  
  *(short *)&o->field_0x1c = *(short *)((short)(o->acao_a * 2) + 0xb3ca0) + *(short *)&o->field_0x1c
  ;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->camada = 0x170;
  obj_cria(o,p,in,numero_3);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  o->rotina = ordem_3_espera;
  ordem_3_espera(o,p,in);
  return;
}

/* $02C9D8 */
void ordem_3_espera(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_3_saida_branco;
  ordem_3_saida_branco(o,p,in);
  return;
}

/* $02C9F4 */
void ordem_3_saida_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = ordem_3_saida_preto;
  ordem_3_saida_preto(o,p,in);
  return;
}

/* $02CA10 */
void ordem_3_saida_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->rotina = ordem_3_sai;
  ordem_3_sai(o,p,in);
  return;
}

/* $02CA26 */
void ordem_3_sai(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 3;
  o->rotina = ordem_3_recua;
  ordem_3_recua(o,p,in);
  return;
}

/* $02CA32 */
void ordem_3_recua(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->x = *(short *)&o->x + 10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x14;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->rotina = ordem_3_escurece;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02CA5E */
void ordem_3_escurece(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 5;
  o->rotina = ordem_3_avanca;
  ordem_3_avanca(o,p,in);
  return;
}

/* $02CA6A */
void ordem_3_avanca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->x = *(short *)&o->x + -0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + 0x20;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = ordem_3_na_borda;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02CA90 */
void ordem_3_na_borda(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x38;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0x108;
  }
  if ((((char)bRam0010a849 < '\x04') && ((bRam0010a849 & 2) != 0)) && (cRam001000cc != '\0')) {
    retrato_grande_brilho(o,p,in);
  }
  o->rotina = ordem_3_espera_cenario;
  ordem_3_espera_cenario(o,p,in);
  return;
}

/* $02CAC4 */
void ordem_3_espera_cenario(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 1) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(short *)&o->x = *(short *)&o->x + 0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x20;
  }
  o->acao_a = 6;
  o->rotina = ordem_3_sai_da_tela;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02CAF0 */
void ordem_3_sai_da_tela(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (o->acao_a == 1) {
    retrato_grande_brilho(o,p,in);
  }
  *(short *)&o->x = *(short *)&o->x + -0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + 0x20;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02CB1E */
void retrato_grande_carrega(Obj *o,Param *p,Entrada *in)

{
  short extraout_D0w;
  
  time_acha_posicao(o,p,in);
  lutador_versao_orochi(o,p,in);
  o->acao = extraout_D0w + 0x3d;
  o->acao_e = (ushort)*(byte *)&o->vel_empurrao * 0x10 +
              *(short *)((short)(extraout_D0w << 3) + 0x4a1a) + 6;
  *(u8 *)((int)&o->timer_c4 + 1) = o->field_0x3a;
  *(u16 *)&o->field_0xc6 = 0xffff;
  return;
}

/* $02CB5E */
void retrato_grande_brilho(Obj *o,Param *p,Entrada *in)

{
  u16 in_D0w;
  
  uRam0010d92e = in_D0w;
  paletas_soma_brilho(o,p,in);
  return;
}

/* $02CB8E */
void time_acha_posicao(Obj *o,Param *p,Entrada *in)

{
  char in_D0b;
  int in_A0;
  
  if (in_D0b == *(char *)(in_A0 + 4)) {
    return;
  }
  if (in_D0b == *(char *)(in_A0 + 5)) {
    return;
  }
  return;
}

/* $02CBBE */
void lutador_versao_orochi(Obj *o,Param *p,Entrada *in)

{
  char in_D0b;
  uint unaff_D7;
  int in_A0;
  
  if ((*(byte *)(in_A0 + 0x10) & '\x01' << (unaff_D7 & 7)) == 0) {
    return;
  }
  if (in_D0b == '\x15') {
    return;
  }
  if (in_D0b == '\x16') {
    return;
  }
  if (in_D0b != '\x17') {
    if (in_D0b != '$') {
      return;
    }
    return;
  }
  return;
}

/* $02CBF8 */
void roulette_start_inicio(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  ushort uVar2;
  
  bVar1 = o->cpu;
  if ((bRam001085cb & '\x01' << (bVar1 & 7)) == 0) {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  o->field_0x30 = bVar1;
  o->acao_a = 0x32;
  o->acao_a = 6;
  o->rotina = roulette_start_entra;
  o->acao = 499;
  *(u16 *)&o->field_0x1c = 199;
  *(u16 *)&o->x = 0xfff0;
  if (bVar1 == 0) {
    roulette_start_entra(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0x150;
  *(short *)&o->x = *(short *)&o->x + 0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x20;
  }
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0xfe;
  o->field_0x30 = 0;
  *(u16 *)&o->x = 0x50;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0xf0;
  }
  o->acao_a = 2;
  o->rotina = roulette_start_branco;
  roulette_start_branco(o,p,in);
  return;
}

/* $02CC42 */
void roulette_start_entra(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->x = *(short *)&o->x + 0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x20;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0xfe;
  o->field_0x30 = 0;
  *(u16 *)&o->x = 0x50;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0xf0;
  }
  o->acao_a = 2;
  o->rotina = roulette_start_branco;
  roulette_start_branco(o,p,in);
  return;
}

/* $02CC86 */
void roulette_start_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->acao_a = 2;
  o->rotina = roulette_start_preto;
  o->field_0x3a = 0xfd;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0;
  o->field_0x30 = o->cpu;
  o->acao_a = 0x32;
  o->rotina = roulette_start_mostra_50;
  roulette_start_mostra_50(o,p,in);
  return;
}

/* $02CCA2 */
void roulette_start_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0;
  o->field_0x30 = o->cpu;
  o->acao_a = 0x32;
  o->rotina = roulette_start_mostra_50;
  roulette_start_mostra_50(o,p,in);
  return;
}

/* $02CCC2 */
void roulette_start_mostra_50(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = roulette_start_achata;
  roulette_start_achata(o,p,in);
  return;
}

/* $02CCD2 */
void roulette_start_achata(Obj *o,Param *p,Entrada *in)

{
  o->field_0x2f = o->field_0x2f + -0x20;
  if (o->field_0x2f != -1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02CCE8 */
void roleta_inicio(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cb & '\x01' << (o->cpu & 7)) == 0) {
    roleta_fim(o,p,in);
    return;
  }
  o->acao_a = 0xf;
  o->rotina = roleta_espera_15;
  roleta_espera_15(o,p,in);
  return;
}

/* $02CD00 */
void roleta_espera_15(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  byte *pbVar2;
  byte bVar3;
  ushort uVar4;
  
  uVar4 = o->acao_a - 1;
  o->acao_a = uVar4;
  if (-1 < (short)uVar4) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  iVar1 = *(int *)(*(int *)&o->field_0x88 + 0xc6);
  bVar3 = o->est0;
  pbVar2 = (byte *)(iVar1 + 0x10);
  *pbVar2 = *pbVar2 & ~('\x01' << (bVar3 & 7));
  *(u8 *)(iVar1 + 7 + (int)(short)(ushort)bVar3) = 0;
  *(u8 *)&o->vel_empurrao = 0;
  o->rotina = roleta_gira;
  roleta_gira(o,p,in);
  return;
}

/* $02CD2A */
void roleta_gira(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  ushort uVar2;
  uint extraout_D0;
  char cVar5;
  uint uVar3;
  u32 uVar4;
  u32 extraout_D0_00;
  uint uVar6;
  uint extraout_D1;
  short sVar7;
  int extraout_A0;
  int iVar8;
  int extraout_A1;
  int iVar9;
  
  if ((char)o->acao_d < '\x02') {
    iVar8 = *(int *)(*(int *)&o->field_0x88 + 0xc6);
    pcVar1 = (char *)((int)&o->acao_d + 1);
    *pcVar1 = *pcVar1 + '\x01';
    uVar3 = (uint)*(byte *)&o->acao_d;
    while (((cVar5 = (char)uVar3, cVar5 == *(char *)(iVar8 + 4) || (cVar5 == *(char *)(iVar8 + 5)))
           || (cVar5 == *(char *)(iVar8 + 6)))) {
      uVar2 = (short)uVar3 + 1;
      uVar3 = (uint)uVar2;
      if ('$' < (char)uVar2) {
        uVar3 = 0;
      }
    }
  }
  else {
    play_sound(o,p,in,0x1c);
    sorteia_ate(o,p,in);
    iVar8 = *(int *)(*(int *)&o->field_0x88 + 0xc6);
    uVar3 = extraout_D0;
    while (((cVar5 = (char)uVar3, cVar5 == *(char *)(iVar8 + 4) || (cVar5 == *(char *)(iVar8 + 5)))
           || (cVar5 == *(char *)(iVar8 + 6)))) {
      uVar2 = (short)uVar3 + 1;
      uVar3 = (uint)uVar2;
      if ('$' < (char)uVar2) {
        uVar3 = 0;
      }
    }
    *(char *)&o->acao_d = cVar5;
    *(u8 *)((int)&o->acao_d + 1) = 0;
  }
  iVar9 = *(int *)(*(int *)&o->field_0x8c + 0xc6);
  *(u8 *)(iVar8 + 7 + (int)(short)(ushort)o->est0) = 0;
  uVar6 = uVar3 & 0xffff;
  uVar4 = CONCAT31((int3)(uVar3 >> 8),o->est0);
  sVar7 = 2;
  if ((bRam0010a849 & 1) == 0) {
    sVar7 = 0;
  }
  do {
    if (((char)uVar6 == *(char *)(iVar9 + 4 + (int)sVar7)) &&
       (*(char *)(iVar9 + 7 + (int)sVar7) == '\0')) {
      cor_evita_repetida(o,p,in);
      uVar4 = extraout_D0_00;
      uVar6 = extraout_D1;
      iVar8 = extraout_A0;
      iVar9 = extraout_A1;
    }
    sVar7 = sVar7 + -1;
  } while (sVar7 != -1);
  *(u8 *)&o->vel_empurrao = *(u8 *)(iVar8 + 7 + (int)(short)uVar4);
  retrato_grande_carrega(o,p,in);
  retrato_grande_brilho(o,p,in);
  uVar2 = o->acao_c - 1;
  o->acao_c = uVar2;
  if (-1 < (short)uVar2) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  play_sound(o,p,in,0x1d);
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = roleta_para_branco;
  roleta_para_branco(o,p,in);
  return;
}

/* $02CE38 */
void roleta_para_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = roleta_para_normal;
  roleta_para_normal(o,p,in);
  return;
}

/* $02CE56 */
void roleta_para_normal(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_grande_brilho(o,p,in);
  o->acao_a = 2;
  o->rotina = roleta_para_branco_2;
  roleta_para_branco_2(o,p,in);
  return;
}

/* $02CE74 */
void roleta_para_branco_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u8 extraout_D0b;
  short extraout_D1w;
  int extraout_A0;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    retrato_grande_brilho(o,p,in);
    lutador_versao_normal(o,p,in);
    *(u8 *)(extraout_A0 + 4 + (int)extraout_D1w) = extraout_D0b;
    *(u8 *)&o->acao_b = extraout_D0b;
    if ((((cRam0010a849 == '\0') || (cRam0010a849 == '\x02')) || (cRam0010a849 == '\x06')) ||
       (cRam0010a849 == '\a')) {
      *(u8 *)(extraout_A0 + 5 + (int)extraout_D1w) = extraout_D0b;
      *(u8 *)(extraout_A0 + 6 + (int)extraout_D1w) = extraout_D0b;
    }
    o->acao_a = 10;
    o->rotina = roleta_espera_10;
    roleta_espera_10(o,p,in);
    return;
  }
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02CEEC */
void roleta_espera_10(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  (**(code **)&o->field_0x36)();
  return;
}

/* $02CEF6 */
void roleta_fim(Obj *o,Param *p,Entrada *in)

{
  (**(code **)&o->field_0x36)();
  return;
}

/* $02CEFC */
void lutador_versao_normal(Obj *o,Param *p,Entrada *in)

{
  char in_D0b;
  
  if (in_D0b == ')') {
    return;
  }
  if (in_D0b == '&') {
    return;
  }
  if (in_D0b == '\'') {
    return;
  }
  return;
}

/* $02CF2C */
void ordem_jogador_inicio(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte bVar2;
  byte bVar3;
  u16 uVar4;
  short sVar5;
  u32 *puVar6;
  u32 *puVar7;
  
  sVar5 = 5;
  puVar6 = (u32 *)0xb4c38;
  puVar7 = (u32 *)&o->field_0xfc;
  do {
    *puVar7 = *puVar6;
    sVar5 = sVar5 + -1;
    puVar6 = puVar6 + 1;
    puVar7 = puVar7 + 1;
  } while (sVar5 != -1);
  bVar3 = o->cpu + 2;
  bVar1 = '\x01' << (bVar3 & 7);
  bVar2 = bRam0010ebe6 & bVar1;
  bRam0010ebe6 = bRam0010ebe6 | bVar1;
  if (bVar2 != 0) {
    bVar3 = o->cpu;
    bRam001085cb = bRam001085cb | '\x01' << (bVar3 & 7);
  }
  o->acao_d = 0;
  uVar4 = 0x7095;
  if (bVar3 != 0) {
    uVar4 = 0x7395;
  }
  *(u16 *)&o->field_0xfc = uVar4;
  o->rotina = ordem_jogador_espera_fila;
  ordem_jogador_espera_fila(o,p,in);
  return;
}

/* $02CF6E */
void ordem_jogador_espera_fila(Obj *o,Param *p,Entrada *in)

{
  int extraout_A1;
  
  if ((bRam001085c6 & 3) != 3) {
    return;
  }
  if (*(char *)(*(int *)&o->field_0xc6 + 4) == *(char *)(*(int *)&o->field_0xc6 + 5)) {
    ordem_jogador_single(o,p,in);
    return;
  }
  obj_cria(o,p,in,painel_1st_inicio);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  *(u32 *)(extraout_A1 + 0xc6) = *(u32 *)&o->field_0xc6;
  o->rotina = ordem_jogador_espera_painel;
  ordem_jogador_espera_painel(o,p,in);
  return;
}

/* $02CFAA */
void ordem_jogador_espera_painel(Obj *o,Param *p,Entrada *in)

{
  if ((o->field_0xce & 1) == 0) {
    return;
  }
  o->acao_a = 10;
  o->rotina = ordem_jogador_le_controle;
  ordem_jogador_le_controle(o,p,in);
  return;
}

/* $02CFC0 */
void ordem_jogador_le_controle(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  int iVar1;
  byte bVar2;
  byte bVar4;
  u16 uVar3;
  char extraout_D1b;
  char extraout_D1b_00;
  char extraout_D1b_01;
  uint unaff_D2;
  void *a0;
  Param *p_01;
  
  if ((bRam0010a7f2 & '\x01' << (o->cpu & 7)) == 0) {
    ordem_cpu_decide(o,p,in);
    return;
  }
  bVar2 = o->cpu * '\x02';
  a0 = (void *)0xb4cca;
  bVar4 = DAT_0010fd97;
  if (bVar2 != 0) {
    a0 = (void *)0xb4ce8;
    bVar4 = DAT_0010fd9d;
  }
  texto_8x8(o,p,in,a0);
  if ((((DAT_0010fd82 == '\0') && (cRam0010a849 < '\x04')) && (bRam0010a7f2 == 3)) &&
     (unaff_D2 = CONCAT31((int3)(unaff_D2 >> 8),DAT_0010fdad),
     (unaff_D2 & 1 << ((ushort)(bVar2 + 1) & 0x1f)) != 0)) {
    if (cRam001000cc == '\0') {
      cRam001000cc = cRam0010a7ea + '\x01';
      if ('\b' < cRam001000cc) {
        cRam001000cc = '\0';
      }
    }
    else {
      cRam001000cc = '\0';
    }
    play_sound(o,p,in,0x1d);
  }
  p_00 = o->pai;
  if ((short)p_00->acao_a < 0) {
    bVar4 = 0x10;
  }
  if ((bVar4 & 0xf) != 0) {
    play_sound(o,(Param *)p_00,in,0x1c);
  }
  *(u8 *)&o->acao_d = 0;
  if ((bVar4 & 8) == 0) {
    if ((bVar4 & 4) == 0) {
      if ((bVar4 & 1) == 0) {
        if ((bVar4 & 2) != 0) {
          *(u8 *)&o->acao_d = 2;
        }
      }
      else {
        *(u8 *)&o->acao_d = 1;
      }
    }
    else {
      *(u8 *)&o->acao_d = 1;
    }
  }
  else {
    *(u8 *)&o->acao_d = 2;
  }
  if ((bVar4 & 0x10) == 0) {
    if (((bRam0010a7f2 & '\x01' << (o->cpu & 7)) != 0) &&
       ((CONCAT31((int3)(unaff_D2 >> 8),DAT_0010fdac) & 1 << ((ushort)((ushort)o->cpu * 2) & 0x1f))
        != 0)) {
      p_01 = (Param *)o->vel_x;
      iVar1 = *(int *)&o->field_0xc6;
      if (*(char *)(iVar1 + 3) != '\0') {
        if (*(char *)(iVar1 + 3) == '\x01') {
          p_01 = *(Param **)&o->freio_x;
        }
        else {
          p_01 = *(Param **)&o->freio_x;
        }
      }
      if (*(char *)(iVar1 + 3) < '\x02') {
        afinidade_monta_carinha(o,p_01,in);
        uVar3 = 0x7093;
        if (extraout_D1b != '\0') {
          uVar3 = 0x7453;
        }
        o->est0 = (char)((ushort)uVar3 >> 8);
        o->est1 = (char)uVar3;
        texto_8x8(o,p_01,in,&o->est0);
        afinidade_monta_carinha(o,p_01,in);
        uVar3 = 0x708c;
        if (extraout_D1b_00 != '\0') {
          uVar3 = 0x744c;
        }
        o->est0 = (char)((ushort)uVar3 >> 8);
        o->est1 = (char)uVar3;
        texto_8x8(o,p_01,in,&o->est0);
        afinidade_monta_carinha(o,p_01,in);
        uVar3 = 0x7085;
        if (extraout_D1b_01 != '\0') {
          uVar3 = 0x7445;
        }
        o->est0 = (char)((ushort)uVar3 >> 8);
        o->est1 = (char)uVar3;
        texto_8x8(o,p_01,in,&o->est0);
      }
    }
    return;
  }
  ordem_jogador_confirma(o,(Param *)p_00,in);
  return;
}

/* $02D190 */
void ordem_jogador_confirma(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  ushort *puVar2;
  
  play_sound(o,p,in,0x1d);
  *(u8 *)&o->acao_d = 3;
  if (*(char *)(*(int *)&o->field_0xc6 + 3) == '\0') {
    bRam001085ca = bRam001085ca | '\x01' << (o->cpu & 7);
    o->rotina = ordem_jogador_confirma_2;
    return;
  }
  bRam001085ca = bRam001085ca | '\x01' << (o->cpu & 7);
  *(u8 *)(*(int *)&o->field_0xc6 + 3) = 2;
  puVar2 = &o->pai->acao_c;
  *(char *)puVar2 = *(char *)puVar2 + -1;
  pcVar1 = *(char **)&o->field_0xc6;
  pcVar1[3] = '\x03';
  if ('\x01' < *pcVar1) {
    time_reconhece(o,p,in);
  }
  o->rotina = ordem_jogador_parado;
  ordem_jogador_parado(o,p,in);
  return;
}

/* $02D1C0 */
void ordem_jogador_confirma_2(Obj *o,Param *p,Entrada *in)

{
  o->rotina = ordem_jogador_proximo;
  return;
}

/* $02D1C8 */
void ordem_jogador_proximo(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  
  pcVar1 = (char *)(*(int *)&o->field_0xc6 + 3);
  *pcVar1 = *pcVar1 + '\x01';
  o->acao_a = 6;
  o->rotina = ordem_jogador_espera_6;
  ordem_jogador_espera_6(o,p,in);
  return;
}

/* $02D1DC */
void ordem_jogador_espera_6(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_a = 10;
  o->rotina = ordem_jogador_le_controle;
  return;
}

/* $02D22A */
void ordem_jogador_parado(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $02D22C */
void afinidade_monta_carinha(Obj *o,Param *p,Entrada *in)

{
  u32 uVar1;
  int iVar2;
  short extraout_D0w;
  ushort uVar3;
  
  lutador_versao_normal(o,p,in);
  uVar3 = (ushort)*(byte *)(extraout_D0w + 0x1000a1);
  if ('\x02' < (char)*(byte *)(extraout_D0w + 0x1000a1)) {
    uVar3 = 2;
  }
  iVar2 = (int)*(short *)((short)(uVar3 * 2) + 0xb4ca4);
  uVar1 = *(u32 *)(iVar2 + 0xb4ca4);
  o->est0 = (char)((uint)uVar1 >> 0x18);
  o->est1 = (char)((uint)uVar1 >> 0x10);
  o->est2 = (char)((uint)uVar1 >> 8);
  o->est3 = (char)uVar1;
  uVar1 = *(u32 *)(iVar2 + 0xb4ca8);
  o->est4 = (char)((uint)uVar1 >> 0x18);
  o->est5 = (char)((uint)uVar1 >> 0x10);
  *(short *)&o->field_0xe6 = (short)uVar1;
  *(u32 *)&o->barra = *(u32 *)(iVar2 + 0xb4cac);
  return;
}

/* $02D264 */
void numero_1(Obj *o,Param *p,Entrada *in)

{
  o->rotina = numero_1_mostra;
  o->acao = 0x1b9;
  *(u16 *)&o->field_0x1c = 0x43;
  *(u16 *)&o->x = 0x18;
  o->field_0x3a = 0x8a;
  if (o->cpu == 0) {
    numero_1_mostra(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0x124;
  o->field_0x3a = 0x8b;
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02D294 */
void numero_1_mostra(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02D2A4 */
void numero_2(Obj *o,Param *p,Entrada *in)

{
  o->rotina = numero_2_mostra;
  o->acao = 0x1ba;
  *(u16 *)&o->field_0x1c = 0x73;
  *(u16 *)&o->x = 0x18;
  o->field_0x3a = 0x8a;
  if (o->cpu == 0) {
    numero_2_mostra(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0x124;
  o->field_0x3a = 0x8b;
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02D2D4 */
void numero_2_mostra(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02D2E4 */
void numero_3(Obj *o,Param *p,Entrada *in)

{
  o->rotina = numero_3_mostra;
  o->acao = 0x1bb;
  *(u16 *)&o->field_0x1c = 0xa5;
  *(u16 *)&o->x = 0x18;
  o->field_0x3a = 0x8a;
  if (o->cpu == 0) {
    numero_3_mostra(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0x124;
  o->field_0x3a = 0x8b;
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02D314 */
void numero_3_mostra(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02D324 */
void ordem_jogador_single(Obj *o,Param *p,Entrada *in)

{
  int in_A0;
  
  *(u8 *)(in_A0 + 10) = 0;
  *(u8 *)(in_A0 + 0xb) = 1;
  *(u8 *)(in_A0 + 0xc) = 2;
  o->acao_a = 0x50;
  o->rotina = ordem_jogador_single_espera;
  ordem_jogador_single_espera(o,p,in);
  return;
}

/* $02D342 */
void ordem_jogador_single_espera(Obj *o,Param *p,Entrada *in)

{
  ushort *puVar1;
  ushort uVar2;
  u32 unaff_D2;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    *(u8 *)(*(int *)&o->field_0xc6 + 3) = 3;
    puVar1 = &o->pai->acao_c;
    *(char *)puVar1 = *(char *)puVar1 + -1;
    o->rotina = ordem_jogador_parado;
    return;
  }
  if ((((DAT_0010fd82 == '\0') && (cRam0010a849 < '\x04')) && ('\x02' < cRam0010a7f2)) &&
     ((CONCAT31((int3)((uint)unaff_D2 >> 8),DAT_0010fdad) &
      1 << ((ushort)((ushort)o->cpu * 2 + 1) & 0x1f)) != 0)) {
    if (cRam001000cc == '\0') {
      cRam001000cc = cRam0010a7ea + '\x01';
      if ('\b' < cRam001000cc) {
        cRam001000cc = '\0';
      }
    }
    else {
      cRam001000cc = '\0';
    }
    play_sound(o,p,in,0x1d);
  }
  return;
}

/* $02D3C6 */
void ordem_cpu_decide(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  ushort uVar2;
  u16 uVar4;
  char extraout_D0b;
  uint uVar3;
  char extraout_D1b;
  char extraout_D1b_00;
  char extraout_D1b_01;
  u32 unaff_D2;
  Param *p_00;
  
  if ((bRam001085cf & 8) == 0) {
    if ((bRam001085cf & 4) != 0) {
      bRam001085cf = bRam001085cf | 8;
      ordem_jogador_confirma(o,p,in);
      return;
    }
    uVar2 = o->acao_a - 1;
    o->acao_a = uVar2;
    if (-1 < (short)uVar2) {
      return;
    }
    sorteia_ate(o,p,in);
    if (extraout_D0b == '\0') {
      bRam001085cf = bRam001085cf | 8;
      ordem_jogador_confirma(o,p,in);
      return;
    }
    bRam001085cf = bRam001085cf | 4;
    *(u8 *)&o->acao_d = 2;
    if (extraout_D0b != '\x02') {
      *(u8 *)&o->acao_d = 1;
    }
  }
  else {
    if ((bRam001085cf & 0x10) != 0) {
      ordem_jogador_confirma(o,p,in);
      return;
    }
    uVar2 = o->acao_a - 1;
    o->acao_a = uVar2;
    if (-1 < (short)uVar2) {
      return;
    }
    uVar3 = random(o,p,in);
    if ((uVar3 & 0x80) == 0) {
      ordem_jogador_confirma(o,p,in);
      return;
    }
    bRam001085cf = bRam001085cf | 0x10;
    *(u8 *)&o->acao_d = 1;
  }
  if (((bRam0010a7f2 & '\x01' << (o->cpu & 7)) != 0) &&
     ((CONCAT31((int3)((uint)unaff_D2 >> 8),DAT_0010fdac) &
      1 << ((ushort)((ushort)o->cpu * 2) & 0x1f)) != 0)) {
    p_00 = (Param *)o->vel_x;
    iVar1 = *(int *)&o->field_0xc6;
    if (*(char *)(iVar1 + 3) != '\0') {
      if (*(char *)(iVar1 + 3) == '\x01') {
        p_00 = *(Param **)&o->freio_x;
      }
      else {
        p_00 = *(Param **)&o->freio_x;
      }
    }
    if (*(char *)(iVar1 + 3) < '\x02') {
      afinidade_monta_carinha(o,p_00,in);
      uVar4 = 0x7093;
      if (extraout_D1b != '\0') {
        uVar4 = 0x7453;
      }
      o->est0 = (char)((ushort)uVar4 >> 8);
      o->est1 = (char)uVar4;
      texto_8x8(o,p_00,in,&o->est0);
      afinidade_monta_carinha(o,p_00,in);
      uVar4 = 0x708c;
      if (extraout_D1b_00 != '\0') {
        uVar4 = 0x744c;
      }
      o->est0 = (char)((ushort)uVar4 >> 8);
      o->est1 = (char)uVar4;
      texto_8x8(o,p_00,in,&o->est0);
      afinidade_monta_carinha(o,p_00,in);
      uVar4 = 0x7085;
      if (extraout_D1b_01 != '\0') {
        uVar4 = 0x7445;
      }
      o->est0 = (char)((ushort)uVar4 >> 8);
      o->est1 = (char)uVar4;
      texto_8x8(o,p_00,in,&o->est0);
    }
  }
  return;
}

/* $02D452 */
void painel_1st_inicio(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  ushort uVar2;
  
  o->camada = 0x220;
  o->acao = 6;
  o->field_0x3b = o->field_0x3b | 0x80;
  o->rotina = painel_1st_entra;
  o->acao_a = 7;
  o->field_0x3a = 0x83;
  *(u16 *)&o->field_0x1c = 199;
  *(u16 *)&o->x = 0xfff0;
  if (o->cpu == 0) {
    painel_1st_entra(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0x150;
  o->field_0x3a = 0x84;
  *(short *)&o->x = *(short *)&o->x + 0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x20;
  }
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0x50;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0xf0;
  }
  puVar1 = &o->pai->field_0xce;
  *puVar1 = *puVar1 | 1;
  o->rotina = painel_1st_branco;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02D494 */
void painel_1st_entra(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  ushort uVar2;
  
  *(short *)&o->x = *(short *)&o->x + 0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x20;
  }
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0x50;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0xf0;
  }
  puVar1 = &o->pai->field_0xce;
  *puVar1 = *puVar1 | 1;
  o->rotina = painel_1st_branco;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02D4D6 */
void painel_1st_branco(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 2;
  o->field_0x3a = 0xfe;
  o->rotina = painel_1st_branco_2;
  painel_1st_branco_2(o,p,in);
  return;
}

/* $02D4E8 */
void painel_1st_branco_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0xfd;
  o->rotina = painel_1st_preto;
  o->acao_a = 2;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0x83;
  if (o->cpu != 0) {
    o->field_0x3a = 0x84;
  }
  o->rotina = painel_1st_mostra;
  painel_1st_mostra(o,p,in);
  return;
}

/* $02D504 */
void painel_1st_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0x83;
  if (o->cpu != 0) {
    o->field_0x3a = 0x84;
  }
  o->rotina = painel_1st_mostra;
  painel_1st_mostra(o,p,in);
  return;
}

/* $02D526 */
void painel_1st_mostra(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0xc6 + 3) == '\0') {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = painel_1st_achata;
  painel_1st_achata(o,p,in);
  return;
}

/* $02D538 */
void painel_1st_achata(Obj *o,Param *p,Entrada *in)

{
  o->field_0x2f = o->field_0x2f + -0x20;
  if (o->field_0x2f != '\x1f') {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = painel_1st_achata_2;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02D552 */
void painel_1st_achata_2(Obj *o,Param *p,Entrada *in)

{
  o->field_0x2f = 0;
  o->rotina = painel_vira_2nd;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02D560 */
void painel_vira_2nd(Obj *o,Param *p,Entrada *in)

{
  o->acao = 7;
  o->acao_a = 4;
  o->rotina = painel_vira_2nd_espera;
  painel_vira_2nd_espera(o,p,in);
  return;
}

/* $02D572 */
void painel_vira_2nd_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = painel_2nd_abre;
  painel_2nd_abre(o,p,in);
  return;
}

/* $02D582 */
void painel_2nd_abre(Obj *o,Param *p,Entrada *in)

{
  o->field_0x2f = o->field_0x2f + ' ';
  if (o->field_0x2f != -0x20) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = painel_2nd_branco;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02D59C */
void painel_2nd_branco(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  
  o->field_0x2f = 0xff;
  puVar1 = &o->pai->field_0xce;
  *puVar1 = *puVar1 | 2;
  o->acao_a = 2;
  o->field_0x3a = 0xfe;
  o->rotina = painel_2nd_branco_2;
  painel_2nd_branco_2(o,p,in);
  return;
}

/* $02D5BE */
void painel_2nd_branco_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0xfd;
  o->rotina = painel_2nd_preto;
  o->acao_a = 2;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0x83;
  if (o->cpu != 0) {
    o->field_0x3a = 0x84;
  }
  o->rotina = painel_2nd_mostra;
  painel_2nd_mostra(o,p,in);
  return;
}

/* $02D5DA */
void painel_2nd_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->field_0x3a = 0x83;
  if (o->cpu != 0) {
    o->field_0x3a = 0x84;
  }
  o->rotina = painel_2nd_mostra;
  painel_2nd_mostra(o,p,in);
  return;
}

/* $02D5FC */
void painel_2nd_mostra(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0xc6 + 3) < '\x02') {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = painel_2nd_achata;
  painel_2nd_achata(o,p,in);
  return;
}

/* $02D610 */
void painel_2nd_achata(Obj *o,Param *p,Entrada *in)

{
  o->field_0x2f = o->field_0x2f + -0x20;
  if (o->field_0x2f != '\x1f') {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = painel_2nd_achata_2;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02D62A */
void painel_2nd_achata_2(Obj *o,Param *p,Entrada *in)

{
  o->field_0x2f = 0;
  o->rotina = painel_fim;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02D638 */
void painel_fim(Obj *o,Param *p,Entrada *in)

{
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02D67A */
void retrato_pequeno_pisca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (*(char *)&o->acao_b == '\0') {
    uRam0010d92e = 0xffc1;
    *(byte *)&o->acao_b = *(byte *)&o->acao_b | 1;
  }
  else {
    *(u8 *)&o->acao_b = 0;
    uRam0010d92e = 0;
  }
  paletas_soma_brilho(o,p,in);
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = retrato_pequeno_escurece;
  retrato_pequeno_escurece(o,p,in);
  return;
}

/* $02D6B0 */
void retrato_pequeno_escurece(Obj *o,Param *p,Entrada *in)

{
  uRam0010d92e = 0x18;
  paletas_soma_brilho(o,p,in);
  o->rotina = retrato_pequeno_espera;
  retrato_pequeno_espera(o,p,in);
  return;
}

/* $02D6C6 */
void retrato_pequeno_espera(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 4) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = retrato_pequeno_sai;
  retrato_pequeno_sai(o,p,in);
  return;
}

/* $02D6D6 */
void retrato_pequeno_sai(Obj *o,Param *p,Entrada *in)

{
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02D6F0 */
void retrato_pequeno_desliza(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->x = *(short *)&o->x + -0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + 0x20;
  }
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $096286 */
void cenario_da_luta_0(Obj *o,Param *p,Entrada *in)

{
  uint uVar1;
  
  uVar1 = random(o,p,in);
  uRam0010a7ea = (char)(uVar1 % 7);
  return;
}

/* $096298 */
void cenario_da_luta_1p(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  uint uVar2;
  byte extraout_D0b;
  short extraout_D0w;
  
  if (cRam0010a849 == '\a') {
    comum_conta_bits(o,p,in);
    if (extraout_D0w == 0) {
      uVar2 = random(o,p,in);
      bRam0010a7ea = (byte)(uVar2 % 7);
    }
    else if (cRam0010a85c == '\r') {
      bRam0010a7ea = 8;
    }
    else {
      bRam0010a7ea = bRam0010a7ea + 1;
      if (7 < bRam0010a7ea) {
        bRam0010a7ea = 0;
      }
    }
  }
  else {
    if (cRam0010a85c == '\t') {
      uRam0010ebf0 = 0x1f;
    }
    else if (cRam0010a85c == '\n') {
      uRam0010ebf0 = 0x3f;
    }
    else if (cRam0010a85c == '\v') {
      uRam0010ebf0 = 0x7f;
    }
    else {
      if (cRam0010a85c != '\r') {
        if ((char)bRam0010ebf9 < '\0') {
          if (cRam0010ebf8 == '\0') {
            uVar2 = random(o,p,in);
            uVar2 = uVar2 % 4;
            while (((uint)uRam0010ebf0 & 1 << (uVar2 & 0x1f)) != 0) {
              uVar1 = (short)uVar2 + 1;
              uVar2 = (uint)uVar1;
              if (4 < (byte)uVar1) {
                uVar2 = 0;
              }
            }
            bRam0010a7ea = (byte)uVar2;
          }
          else {
            cRam0010ebf8 = '\0';
          }
        }
        else {
          bRam0010a7ea = bRam0010ebf9;
          bRam0010ebf9 = 0xff;
        }
        goto LAB_0009633e;
      }
      uRam0010ebf0 = 0xff;
    }
    motor_0964c8(o,p,in);
    bRam0010a7ea = extraout_D0b;
  }
LAB_0009633e:
  if ((cRam0010a85c != '\f') || (cRam0010ed44 == '\0')) {
    uRam0010a7ed = uRam0010a85f;
    uRam0010a7ee = uRam0010a860;
    uRam0010a7ef = uRam0010a861;
    uRam0010a7f0 = uRam0010a86b;
  }
  uRam0010ebf7 = uRam0010ebf6;
  return;
}

/* $0963B0 */
void cenario_da_luta_2p(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  uint uVar2;
  byte extraout_D0b;
  short extraout_D0w;
  
  if (cRam0010a849 == '\a') {
    comum_conta_bits(o,p,in);
    if (extraout_D0w == 0) {
      uVar2 = random(o,p,in);
      bRam0010a7ea = (byte)(uVar2 % 7);
    }
    else if (cRam0010a84b == '\r') {
      bRam0010a7ea = 8;
    }
    else {
      bRam0010a7ea = bRam0010a7ea + 1;
      if (7 < bRam0010a7ea) {
        bRam0010a7ea = 0;
      }
    }
  }
  else {
    if (cRam0010a84b == '\t') {
      uRam0010ebf0 = 0x1f;
    }
    else if (cRam0010a84b == '\n') {
      uRam0010ebf0 = 0x3f;
    }
    else if (cRam0010a84b == '\v') {
      uRam0010ebf0 = 0x7f;
    }
    else {
      if (cRam0010a84b != '\r') {
        if ((char)bRam0010ebf9 < '\0') {
          if (cRam0010ebf8 == '\0') {
            uVar2 = random(o,p,in);
            uVar2 = uVar2 % 4;
            while (((uint)uRam0010ebf0 & 1 << (uVar2 & 0x1f)) != 0) {
              uVar1 = (short)uVar2 + 1;
              uVar2 = (uint)uVar1;
              if (4 < (byte)uVar1) {
                uVar2 = 0;
              }
            }
            bRam0010a7ea = (byte)uVar2;
          }
          else {
            cRam0010ebf8 = '\0';
          }
        }
        else {
          bRam0010a7ea = bRam0010ebf9;
          bRam0010ebf9 = 0xff;
        }
        goto LAB_00096456;
      }
      uRam0010ebf0 = 0xff;
    }
    motor_0964c8(o,p,in);
    bRam0010a7ea = extraout_D0b;
  }
LAB_00096456:
  if ((cRam0010a84b != '\f') || (cRam0010ed44 == '\0')) {
    uRam0010a7ed = uRam0010a84e;
    uRam0010a7ee = uRam0010a84f;
    uRam0010a7ef = uRam0010a850;
    uRam0010a7f0 = uRam0010a85a;
  }
  uRam0010ebf7 = uRam0010ebf6;
  return;
}

/* $0964C8 */
void motor_0964c8(Obj *o,Param *p,Entrada *in)

{
  uint uVar1;
  short sVar2;
  
  uVar1 = 0;
  sVar2 = 8;
  do {
    if (((uint)uRam0010ebf0 & 1 << (uVar1 & 0x1f)) != 0) {
      uVar1 = (uint)(ushort)((short)uVar1 + 1);
    }
    sVar2 = sVar2 + -1;
  } while (sVar2 != -1);
  return;
}

/* $0964DE */
void cenario_grava(Obj *o,Param *p,Entrada *in)

{
  uint uVar1;
  byte bVar2;
  
  if (cRam001000cc != '\0') {
    cRam0010ebf4 = 2;
    bRam0010a7ea = cRam001000cc + -1;
    return;
  }
  if (cRam0010ebf4 < '\0') {
    uVar1 = random(o,p,in);
    if ((uVar1 & 1) != 0) goto LAB_00096512;
  }
  else if (cRam0010ebf4 != '\0') {
LAB_00096512:
    cRam0010ebf4 = 1;
    uVar1 = random(o,p,in);
    bVar2 = (byte)(uVar1 % 8);
    goto LAB_00096524;
  }
  cRam0010ebf4 = 0;
  uVar1 = random(o,p,in);
  bVar2 = (byte)(uVar1 % 8);
LAB_00096524:
  if ((bVar2 == bRam0010a7ea) && (bVar2 = bVar2 + 1, 7 < bVar2)) {
    bVar2 = 0;
  }
  bRam0010a7ea = bVar2;
  return;
}

/* C do Ghidra para as rotinas de winner; na dúvida, vale o .asm. */
/* $02E14A */
void winner_fim_proxima_tela(Obj *o,Param *p,Entrada *in)

{
  uint extraout_D0;
  uint extraout_D0_00;
  
  if (bRam0010ec35 != 3) {
    if ((bRam0010ec35 & 1) != 0) {
      motor_032f20((Obj *)0x108100,p,in);
    }
    if ((bRam0010ec35 & 2) != 0) {
      motor_032f20((Obj *)0x108300,p,in);
    }
    return;
  }
  if ((bRam0010a849 == 7) || ((bRam0010a849 & 2) == 0)) {
    uRam0010a784 = 3;
    bRam0010ed1b = bRam0010a7f2;
    bRam0010a7f2 = bRam0010a7f2 & 0xfc;
    DAT_0010fdb6 = 0;
    DAT_0010fdb7 = 0;
    if (((bRam0010a849 != 7) || ((bRam0010ebf2 & 1) == 0)) &&
       (((DAT_0010fd82 != '\0' || (sRam0010a816 != 0)) && (DAT_0010fd8b != '\0')))) {
      motor_001ce8(o,p,in);
      if ((extraout_D0 & 1) != 0) {
        DAT_0010fdb6 = 2;
      }
      if ((extraout_D0 & 2) != 0) {
        DAT_0010fdb7 = 2;
      }
      uRam0010a790 = 0;
      uRam0010a791 = 0;
      uRam0010ebe7 = 0;
      uRam00108500 = 0x8a55c;
      return;
    }
  }
  else {
    motor_029ace(o,p,in);
    if (bRam0010a849 != 0xb) {
      uRam00108500 = 0x273a6;
      return;
    }
  }
  uRam00108500 = 0x8a4bc;
  motor_001ce8(o,p,in);
  if ((extraout_D0_00 & 1) != 0) {
    DAT_0010fdb6 = 3;
  }
  if ((extraout_D0_00 & 2) != 0) {
    DAT_0010fdb7 = 3;
  }
  return;
}

/* $02EFCA */
void luta_fim_vai_para_winner(Obj *o,Param *p,Entrada *in)

{
  u8 in_ZF;
  
  cortina_fecha(o,p,in);
  if (!(bool)in_ZF) {
    if (*(code **)&o->field_0x36 != winner_entrada) {
      play_sound(o,p,in,5);
    }
    if (sRam0010825a != 0) {
      sRam00108238 = sRam0010825a + sRam00108238;
      if (0x66 < sRam00108238) {
        sRam00108238 = 0x67;
      }
    }
    if (sRam0010845a != 0) {
      sRam00108438 = sRam0010845a + sRam00108438;
      if (0x66 < sRam00108438) {
        sRam00108438 = 0x67;
      }
    }
    if ((cRam0010a849 == '\a') && (cRam0010ec3f != '\0')) {
      cRam0010ec3f = bcdAdjust(cRam0010ec3f + -1);
    }
    bRam0010a788 = bRam0010a788 & 0x7f;
    uRam00108500 = *(u32 *)&o->field_0x36;
  }
  if (-1 < cRam0010a841) {
    (*pcRam0010ec0c)();
    (*pcRam0010ec10)();
  }
  motor_030628((Obj *)0x108500,p,in);
  return;
}

/* $0332B0 */
void conta_times_vencidos(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sVar1 = 0x1f;
  do {
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  return;
}

/* $08D354 */
void camada_desenha(Obj *o,Param *p,Entrada *in)

{
  camada_zoom(o,p,in);
  camada_posiciona(o,p,in);
  return;
}

/* $08D360 */
void winner_entrada(Obj *o,Param *p,Entrada *in)

{
  int *piVar1;
  
  play_sound(o,p,in,5);
  play_sound(o,p,in,8);
  play_sound(o,p,in,8);
  limpa_objetos(o,p,in);
  desliga_planos(o,p,in);
  func_0x00c004c8();
  winner_zera_variaveis(o,p,in);
  uRam0010ed1c = 0;
  if ((bRam0010a7f2 & 3) == 3) {
    uRam0010daec = uRam0010ec36;
    uRam0010daf0 = uRam0010ec3a;
  }
  uRam0010ed24 = 0;
  uRam0010ed28 = 0;
  bRam0010a788 = bRam0010a788 & 0xfb | 2;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0x7fff;
  piVar1 = (int *)0x10ec1c;
  if ((bRam0010ec35 & 1) != 0) {
    piVar1 = (int *)0x10ec28;
  }
  if (*piVar1 != 0) {
    bRam0010ed43 = bRam0010ed43 | 1;
  }
  pcRam00108500 = winner_paletas;
  return;
}

/* $08D3F0 */
void winner_paletas(Obj *o,Param *p,Entrada *in)

{
  paletas_carrega_lista(o,p,in);
  pcRam00108500 = winner_escolhe_a_abertura;
  return;
}

/* $08D40C */
void winner_escolhe_a_abertura(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  short extraout_D0w;
  short extraout_D0w_00;
  int *extraout_A0;
  Obj *pOVar2;
  Param *p_00;
  
  winner_perdeu_o_chefe(o,p,in);
  if (extraout_D0w == 0) {
    if ((bRam0010a83d & 1) != 0) {
      bRam0010a78a = bRam0010a78a & 0xfd;
      uRam0010d936 = 0;
      pOVar2 = spawn_object(o,p,in,curta_inicio,0x1000);
      pOVar2->pai = o;
      pcRam00108500 = winner_espera_fim;
      winner_espera_fim(o,p,in);
      return;
    }
    pOVar2 = spawn_object(o,p,in,longa_inicio,0x1000);
    pOVar2->pai = o;
    pcRam00108500 = winner_espera_abertura_longa;
    winner_espera_abertura_longa(o,p,in);
    return;
  }
  if (extraout_D0w != 2) {
    pOVar2 = spawn_object(o,p,in,bonus_sem_tela,0x1000);
    pOVar2->pai = o;
    pcRam00108500 = winner_espera_fim;
    winner_espera_fim(o,p,in);
    return;
  }
  uRam0010ec14 = 0;
  uRam0010ec20 = 0;
  uRam0010ec18 = 0;
  uRam0010ec24 = 0;
  uRam0010ec36 = uRam0010daec;
  uRam0010ec3a = uRam0010daf0;
  if (((cRam0010a849 != '\0') && (cRam0010a849 != '\x01')) || (cRam0010a7f2 == '\x03'))
  goto LAB_0008d602;
  p_00 = (Param *)0x108270;
  if ((bRam0010ec35 & 1) != 0) {
    p_00 = (Param *)0x108470;
  }
  if ((*(char *)&p_00->andar_vel < '\0') || ((char)bRam0010ed44 < '\0')) goto LAB_0008d602;
  conta_times_vencidos(o,p_00,in);
  if (extraout_D0w_00 == 2) {
    if ((bRam0010a83f & 1) == 0) goto LAB_0008d602;
    iVar1 = *extraout_A0;
joined_r0x0008d5d2:
    if (iVar1 < 0x100000) goto LAB_0008d602;
  }
  else {
    if (extraout_D0w_00 == 3) {
      if ((bRam0010ed43 & 1) == 0) goto LAB_0008d602;
      iVar1 = *extraout_A0;
      goto joined_r0x0008d5d2;
    }
    if ((extraout_D0w_00 != 4) || ((bRam0010ed43 & 2) == 0)) goto LAB_0008d602;
  }
  bRam0010ed44 = bRam0010ed44 | 0x80;
LAB_0008d602:
  uRam0010ed24 = 0;
  uRam0010ed28 = 0;
  uRam0010ec1c = 0;
  uRam0010ec28 = 0;
  pcRam00108500 = winner_fim;
  return;
}

/* $08D488 */
void winner_espera_abertura_longa(Obj *o,Param *p,Entrada *in)

{
  if (cRam0010ed2c < '\0') {
    pcRam00108500 = winner_espera_fim;
    winner_espera_fim(o,p,in);
    return;
  }
  if (cRam0010ed2c != '\x01') {
    return;
  }
  limpa_objetos(o,p,in);
  pcRam00108500 = winner_pula_inicio;
  return;
}

/* $08D4B2 */
void winner_pula_inicio(Obj *o,Param *p,Entrada *in)

{
  bool bVar1;
  
  uRam0010db9a = 1;
  uRam0010db9c = 0;
  uRam0010db9e = 1;
  uRam0010dba0 = 0x1b;
  bRam0010a788 = bRam0010a788 | 10;
  pcRam00108500 = winner_pula_fecha_cortina;
  bVar1 = false;
  cortina_fecha(o,p,in);
  if (bVar1) {
    return;
  }
  limpa_objetos(o,p,in);
  desliga_planos(o,p,in);
  func_0x00c004c8();
  pcRam00108500 = winner_pula_cria_curta;
  return;
}

/* $08D4D8 */
void winner_pula_fecha_cortina(Obj *o,Param *p,Entrada *in)

{
  u8 in_ZF;
  
  cortina_fecha(o,p,in);
  if ((bool)in_ZF) {
    return;
  }
  limpa_objetos(o,p,in);
  desliga_planos(o,p,in);
  func_0x00c004c8();
  pcRam00108500 = winner_pula_cria_curta;
  return;
}

/* $08D4FE */
void winner_pula_cria_curta(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  ushort uVar2;
  short extraout_D0w;
  int *extraout_A0;
  Obj *pOVar3;
  Param *p_00;
  
  pOVar3 = spawn_object(o,p,in,curta_inicio,0x1000);
  pOVar3->pai = o;
  pcRam00108500 = winner_espera_fim;
  if (o->cont_flags == 0) {
    return;
  }
  o->acao_a = 0;
  o->rotina = winner_espera_fim_60;
  if ((bRam0010ed43 & 0x40) == 0) {
    winner_espera_fim_60(o,p,in);
    return;
  }
  play_music(o,p,in,0xe);
  o->acao_a = 0x3c;
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    return;
  }
  uRam0010ec14 = 0;
  uRam0010ec20 = 0;
  uRam0010ec18 = 0;
  uRam0010ec24 = 0;
  uRam0010ec36 = uRam0010daec;
  uRam0010ec3a = uRam0010daf0;
  if (((cRam0010a849 != '\0') && (cRam0010a849 != '\x01')) || (cRam0010a7f2 == '\x03'))
  goto LAB_0008d602;
  p_00 = (Param *)0x108270;
  if ((bRam0010ec35 & 1) != 0) {
    p_00 = (Param *)0x108470;
  }
  if ((*(char *)&p_00->andar_vel < '\0') || ((char)bRam0010ed44 < '\0')) goto LAB_0008d602;
  conta_times_vencidos(o,p_00,in);
  if (extraout_D0w == 2) {
    if ((bRam0010a83f & 1) == 0) goto LAB_0008d602;
    iVar1 = *extraout_A0;
joined_r0x0008d5d2:
    if (iVar1 < 0x100000) goto LAB_0008d602;
  }
  else {
    if (extraout_D0w == 3) {
      if ((bRam0010ed43 & 1) == 0) goto LAB_0008d602;
      iVar1 = *extraout_A0;
      goto joined_r0x0008d5d2;
    }
    if ((extraout_D0w != 4) || ((bRam0010ed43 & 2) == 0)) goto LAB_0008d602;
  }
  bRam0010ed44 = bRam0010ed44 | 0x80;
LAB_0008d602:
  uRam0010ed24 = 0;
  uRam0010ed28 = 0;
  uRam0010ec1c = 0;
  uRam0010ec28 = 0;
  pcRam00108500 = winner_fim;
  return;
}

/* $08D518 */
void winner_espera_fim(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  ushort uVar2;
  short extraout_D0w;
  int *extraout_A0;
  Param *p_00;
  
  if (o->cont_flags == 0) {
    return;
  }
  o->acao_a = 0;
  o->rotina = winner_espera_fim_60;
  if ((bRam0010ed43 & 0x40) == 0) {
    winner_espera_fim_60(o,p,in);
    return;
  }
  play_music(o,p,in,0xe);
  o->acao_a = 0x3c;
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    return;
  }
  uRam0010ec14 = 0;
  uRam0010ec20 = 0;
  uRam0010ec18 = 0;
  uRam0010ec24 = 0;
  uRam0010ec36 = uRam0010daec;
  uRam0010ec3a = uRam0010daf0;
  if (((cRam0010a849 != '\0') && (cRam0010a849 != '\x01')) || (cRam0010a7f2 == '\x03'))
  goto LAB_0008d602;
  p_00 = (Param *)0x108270;
  if ((bRam0010ec35 & 1) != 0) {
    p_00 = (Param *)0x108470;
  }
  if ((*(char *)&p_00->andar_vel < '\0') || ((char)bRam0010ed44 < '\0')) goto LAB_0008d602;
  conta_times_vencidos(o,p_00,in);
  if (extraout_D0w == 2) {
    if ((bRam0010a83f & 1) == 0) goto LAB_0008d602;
    iVar1 = *extraout_A0;
joined_r0x0008d5d2:
    if (iVar1 < 0x100000) goto LAB_0008d602;
  }
  else {
    if (extraout_D0w == 3) {
      if ((bRam0010ed43 & 1) == 0) goto LAB_0008d602;
      iVar1 = *extraout_A0;
      goto joined_r0x0008d5d2;
    }
    if ((extraout_D0w != 4) || ((bRam0010ed43 & 2) == 0)) goto LAB_0008d602;
  }
  bRam0010ed44 = bRam0010ed44 | 0x80;
LAB_0008d602:
  uRam0010ed24 = 0;
  uRam0010ed28 = 0;
  uRam0010ec1c = 0;
  uRam0010ec28 = 0;
  pcRam00108500 = winner_fim;
  return;
}

/* $08D548 */
void winner_espera_fim_60(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  ushort uVar2;
  short extraout_D0w;
  int *extraout_A0;
  Param *p_00;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    return;
  }
  uRam0010ec14 = 0;
  uRam0010ec20 = 0;
  uRam0010ec18 = 0;
  uRam0010ec24 = 0;
  uRam0010ec36 = uRam0010daec;
  uRam0010ec3a = uRam0010daf0;
  if (((cRam0010a849 != '\0') && (cRam0010a849 != '\x01')) || (cRam0010a7f2 == '\x03'))
  goto LAB_0008d602;
  p_00 = (Param *)0x108270;
  if ((bRam0010ec35 & 1) != 0) {
    p_00 = (Param *)0x108470;
  }
  if ((*(char *)&p_00->andar_vel < '\0') || ((char)bRam0010ed44 < '\0')) goto LAB_0008d602;
  conta_times_vencidos(o,p_00,in);
  if (extraout_D0w == 2) {
    if ((bRam0010a83f & 1) == 0) goto LAB_0008d602;
    iVar1 = *extraout_A0;
joined_r0x0008d5d2:
    if (iVar1 < 0x100000) goto LAB_0008d602;
  }
  else {
    if (extraout_D0w == 3) {
      if ((bRam0010ed43 & 1) == 0) goto LAB_0008d602;
      iVar1 = *extraout_A0;
      goto joined_r0x0008d5d2;
    }
    if ((extraout_D0w != 4) || ((bRam0010ed43 & 2) == 0)) goto LAB_0008d602;
  }
  bRam0010ed44 = bRam0010ed44 | 0x80;
LAB_0008d602:
  uRam0010ed24 = 0;
  uRam0010ed28 = 0;
  uRam0010ec1c = 0;
  uRam0010ec28 = 0;
  pcRam00108500 = winner_fim;
  return;
}

/* $08D61C */
void winner_fim(Obj *o,Param *p,Entrada *in)

{
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  pcRam00108536 = winner_entrada;
  pcRam00108500 = winner_fim_proxima_tela;
  return;
}

/* $08D638 */
void longa_inicio(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  pOVar1 = spawn_object(o,p,in,longa_pular_com_botao_a,0x3500);
  pOVar1->pai = (Obj *)0x108500;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0x7fff;
  o->rotina = longa_limpa_fix;
  return;
}

/* $08D664 */
void longa_limpa_fix(Obj *o,Param *p,Entrada *in)

{
  limpa_fix(o,p,in);
  bRam0010a788 = bRam0010a788 & 0xf7;
  o->rotina = longa_som;
  longa_som(o,p,in);
  return;
}

/* $08D676 */
void longa_som(Obj *o,Param *p,Entrada *in)

{
  play_sound(o,p,in,0x10);
  play_music(o,p,in,0x24);
  o->cont_flags = 5;
  o->rotina = longa_cria_clarao;
  longa_cria_clarao(o,p,in);
  return;
}

/* $08D69A */
void longa_cria_clarao(Obj *o,Param *p,Entrada *in)

{
  int extraout_A1;
  
  camada_cria(o,p,in);
  *(Obj **)(extraout_A1 + 0x36) = o;
  o->rotina = longa_espera_clarao;
  longa_espera_clarao(o,p,in);
  return;
}

/* $08D6B0 */
void longa_espera_clarao(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 6) {
    return;
  }
  o->rotina = longa_cria_fundo;
  return;
}

/* $08D6C2 */
void longa_cria_fundo(Obj *o,Param *p,Entrada *in)

{
  int extraout_A1;
  
  bRam0010b385 = bRam0010b385 & 0x7f;
  camada_cria(o,p,in);
  *(Obj **)(extraout_A1 + 0x36) = o;
  o->rotina = longa_espera_fundo;
  longa_espera_fundo(o,p,in);
  return;
}

/* $08D6DE */
void longa_espera_fundo(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  int extraout_A1;
  Obj *pOVar2;
  
  if (o->cont_flags < 7) {
    return;
  }
  camada_cria(o,p,in);
  *(u16 *)(extraout_A1 + 0xc6) = 0;
  *(u16 *)(extraout_A1 + 200) = 0;
  *(Obj **)(extraout_A1 + 0x36) = o;
  pcVar1 = (char *)0x10a84b;
  if ((bRam0010ec35 & 1) != 0) {
    pcVar1 = (char *)0x10a85c;
  }
  if (((*pcVar1 == '\f') || (*pcVar1 == '\r')) || ((bRam0010a849 & 1) == 0)) {
    o->cont_flags = o->cont_flags + 2;
  }
  else {
    pOVar2 = spawn_object(o,p,in,companheiro_inicio,0x3500);
    pOVar2->pai = o;
    pOVar2->field_0x3b = 0x80;
    pOVar2->field_0xc6 = 0;
    pOVar2 = spawn_object(o,p,in,companheiro_inicio,0x3500);
    pOVar2->pai = o;
    pOVar2->field_0x3b = 0x80;
    pOVar2->field_0xc6 = 1;
  }
  o->rotina = longa_espera_retratos;
  longa_espera_retratos(o,p,in);
  return;
}

/* $08D76E */
void longa_espera_retratos(Obj *o,Param *p,Entrada *in)

{
  int extraout_A1;
  
  if (o->cont_flags < 10) {
    return;
  }
  uRam0010ed2c = 0xff;
  paletas_carrega(o,p,in);
  camada_cria(o,p,in);
  camada_cria(o,p,in);
  *(Obj **)(extraout_A1 + 0x84) = o;
  o->rotina = longa_abre_painel;
  longa_abre_painel(o,p,in);
  return;
}

/* $08D7BE */
void longa_abre_painel(Obj *o,Param *p,Entrada *in)

{
  uRam0010b504 = 0xff;
  o->rotina = longa_espera_frase;
  longa_espera_frase(o,p,in);
  return;
}

/* $08D7CA */
void longa_espera_frase(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 0xb) {
    return;
  }
  o->rotina = bonus_escolhe;
  return;
}

/* $08D7DC */
void sobra_escurece_entrada(Obj *o,Param *p,Entrada *in)

{
  u16 extraout_D1w;
  u16 extraout_D1w_00;
  u16 extraout_D1w_01;
  short sVar1;
  u16 *puVar2;
  u16 *puVar3;
  
  sVar1 = 6;
  puVar2 = (u16 *)0x8d8e6;
  puVar3 = (u16 *)&o->field_0x40;
  do {
    *puVar3 = *puVar2;
    sVar1 = sVar1 + -1;
    puVar2 = puVar2 + 1;
    puVar3 = puVar3 + 1;
  } while (sVar1 != -1);
  sobra_paleta_do_vencedor(o,p,in);
  *(u16 *)&o->field_0x40 = extraout_D1w;
  o->field_0xc6 = 0;
  sobra_paleta_do_companheiro(o,p,in);
  *(u16 *)&o->field_0x44 = extraout_D1w_00;
  o->field_0xc6 = 1;
  sobra_paleta_do_companheiro(o,p,in);
  *(u16 *)&o->field_0x48 = extraout_D1w_01;
  o->acao_e = 0xffc0;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  o->rotina = sobra_escurece_entrada_2;
  return;
}

/* $08D832 */
void sobra_escurece_entrada_2(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  o->acao_e = o->acao_e + 2;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  if ((short)o->acao_e < 0) {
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

/* $08D85E */
void sobra_escurece_saida_2(Obj *o,Param *p,Entrada *in)

{
  o->acao_e = 0;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  o->rotina = sobra_escurece_saida_3;
  return;
}

/* $08D87C */
void sobra_escurece_saida_3(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  o->acao_e = o->acao_e - 2;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  if (o->acao_e != 0xffc0) {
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

/* $08D8AA */
void sobra_escurece_saida(Obj *o,Param *p,Entrada *in)

{
  u16 extraout_D1w;
  u16 extraout_D1w_00;
  u16 extraout_D1w_01;
  short sVar1;
  u16 *puVar2;
  u16 *puVar3;
  
  sVar1 = 6;
  puVar2 = (u16 *)0x8d8e6;
  puVar3 = (u16 *)&o->field_0x40;
  do {
    *puVar3 = *puVar2;
    sVar1 = sVar1 + -1;
    puVar2 = puVar2 + 1;
    puVar3 = puVar3 + 1;
  } while (sVar1 != -1);
  sobra_paleta_do_vencedor(o,p,in);
  *(u16 *)&o->field_0x40 = extraout_D1w;
  o->field_0xc6 = 0;
  sobra_paleta_do_companheiro(o,p,in);
  *(u16 *)&o->field_0x44 = extraout_D1w_00;
  o->field_0xc6 = 1;
  sobra_paleta_do_companheiro(o,p,in);
  *(u16 *)&o->field_0x48 = extraout_D1w_01;
  sobra_escurece_saida_2(o,p,in);
  return;
}

/* $08D8F4 */
void sobra_paleta_do_vencedor(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  int iVar2;
  int iVar3;
  byte *pbVar4;
  
  iVar2 = 0x108100;
  iVar3 = 0x10a84a;
  if ((bRam0010ec35 & 1) != 0) {
    iVar2 = 0x108300;
    iVar3 = 0x10a85b;
  }
  pbVar4 = (byte *)(iVar3 + 10);
  do {
    bVar1 = *pbVar4;
    pbVar4 = pbVar4 + 1;
  } while (*(char *)(iVar3 + 4 + (int)(short)(ushort)bVar1) != *(char *)(iVar2 + 0x71));
  return;
}

/* $08D980 */
void sobra_paleta_do_companheiro(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  char cVar2;
  int iVar3;
  int iVar4;
  byte *pbVar5;
  byte *pbVar6;
  
  iVar3 = 0x108100;
  iVar4 = 0x10a84a;
  if ((bRam0010ec35 & 1) != 0) {
    iVar3 = 0x108300;
    iVar4 = 0x10a85b;
  }
  cVar2 = '\0';
  pbVar5 = (byte *)(iVar4 + 10);
  while( true ) {
    do {
      pbVar6 = pbVar5 + 1;
      bVar1 = *pbVar5;
      pbVar5 = pbVar6;
    } while (*(char *)(iVar4 + 4 + (int)(short)(ushort)bVar1) == *(char *)(iVar3 + 0x71));
    if (cVar2 == o->field_0xc6) break;
    cVar2 = cVar2 + '\x01';
  }
  o->field_0x3a = (char)*(u16 *)((short)((ushort)(byte)o->field_0xc6 * 2) + 0x8e1ec);
  return;
}

/* $08DA2E */
void ciclo_de_paletas(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = o->acao_b;
  o->rotina = ciclo_de_paletas_2;
  ciclo_de_paletas_2(o,p,in);
  return;
}

/* $08DA3A */
void ciclo_de_paletas_2(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  ushort uVar2;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    return;
  }
  paletas_carrega(o,p,in);
  o->acao_e = o->acao_e + 1;
  if (*(ushort *)&o->field_0xc8 != o->acao_e) {
    ciclo_de_paletas(o,p,in);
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

/* $08DA76 */
void sobra_texto_com_cursor(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0x2e = 0xffff;
  o->camada = 0xffff;
  o->char_id = 0x28;
  o->acao = 0xd5;
  o->acao_b = o->acao_a;
  o->acao_a = o->acao_c;
  *(ushort *)&o->vel_x = o->acao_d;
  *(u16 *)&o->field_0xca = 0;
  *(u16 *)&o->field_0xcc = 0;
  *(u16 *)&o->field_0x8c = 0;
  *(u16 *)&o->field_0x8e = 0;
  o->rotina = sobra_texto_com_cursor_2;
  sobra_texto_com_cursor_2(o,p,in);
  return;
}

/* $08DAB6 */
void sobra_texto_com_cursor_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  sobra_cursor_posicao(o,p,in);
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->acao_a = o->acao_b;
    *(short *)&o->field_0xca = *(short *)&o->field_0xca + 8;
    sobra_cursor_posicao(o,p,in);
    o->rotina = sobra_texto_com_cursor_3;
    sobra_texto_com_cursor_3(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar2 = o->camada;
  uVar4 = (ushort)o;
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

/* $08DAD8 */
void sobra_texto_com_cursor_3(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  Obj *pOVar2;
  ushort uVar3;
  ushort uVar4;
  byte *pbVar5;
  ushort uVar6;
  ushort uVar7;
  u32 extraout_A0;
  
  pcVar1 = *(char **)&o->field_0x88;
  if (*pcVar1 == '\r') {
    *(u16 *)&o->field_0xca = 0;
    *(u16 *)&o->field_0x8c = 0;
    *(short *)&o->field_0xcc = *(short *)&o->field_0xcc + 0x10;
    *(short *)&o->field_0x8e = *(short *)&o->field_0x8e + 2;
    *(char **)&o->field_0x88 = pcVar1 + 1;
    o->acao_a = o->acao_c;
    sobra_cursor_posicao(o,p,in);
    o->rotina = sobra_texto_com_cursor_2;
    anim_step(o,p,in);
    if ((bRam0010a787 & 0x40) != 0) {
      return;
    }
    uVar3 = o->camada;
    uVar7 = (ushort)o;
    uVar6 = (uVar3 & 0xff8) >> 2;
    while( true ) {
      uVar4 = *(ushort *)((short)uVar6 + 0x10a86c);
      if (uVar4 == 0) break;
      if (uVar3 <= *(ushort *)(uVar4 + 0x10002c)) {
        if (uVar6 <= uRam0010e4d6) {
          uRam0010e4d6 = uVar6;
        }
        *(ushort *)((short)uVar6 + 0x10a86c) = uVar7;
        uVar7 = uVar4;
      }
      uVar6 = uVar6 + 2;
    }
    if (uVar6 <= uRam0010e4d6) {
      uRam0010e4d6 = uVar6;
    }
    *(ushort *)((short)uVar6 + 0x10a86c) = uVar7;
    sRam0010ae6e = sRam0010ae6e + 1;
    sRam0010e4d2 = sRam0010e4d2 + 1;
    return;
  }
  if (*pcVar1 != -1) {
    sobra_texto_letra(o,p,in);
    *(u32 *)&o->field_0x88 = extraout_A0;
    o->rotina = sobra_texto_com_cursor_4;
    sobra_texto_com_cursor_4(o,p,in);
    return;
  }
  *(short *)&o->field_0xca = *(short *)&o->field_0xca + -8;
  sobra_cursor_posicao(o,p,in);
  pOVar2 = o->pai;
  pbVar5 = &pOVar2->cont_flags;
  *pbVar5 = *pbVar5 + 1;
  o->cont_flags = pOVar2->cont_flags;
  o->rotina = sobra_texto_com_cursor_fim;
  sobra_texto_com_cursor_fim(o,p,in);
  return;
}

/* $08DAFE */
void sobra_texto_com_cursor_4(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  int extraout_A0;
  
  uVar2 = o->acao_d - 1;
  o->acao_d = uVar2;
  if ((short)uVar2 < 0) {
    o->acao_d = *(ushort *)&o->vel_x;
    sobra_texto_letra(o,p,in);
    *(int *)&o->field_0x88 = extraout_A0 + 1;
    *(short *)&o->field_0x8c = *(short *)&o->field_0x8c + 0x20;
    o->rotina = sobra_texto_com_cursor_2;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar2 = o->camada;
  uVar4 = (ushort)o;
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

/* $08DB88 */
void sobra_texto_com_cursor_fim(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar4 = (ushort)o;
  if (o->cont_flags != o->pai->cont_flags) {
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

/* $08DB9E */
void sobra_cursor_posicao(Obj *o,Param *p,Entrada *in)

{
  *(ushort *)&o->x = *(short *)&o->field_0xca + o->acao_e;
  *(short *)&o->field_0x1c = *(short *)&o->field_0xcc + o->timer_c4;
  return;
}

/* $08DBB8 */
void sobra_texto_letra(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  u8 in_D1b;
  u8 *in_A0;
  
  iVar1 = CONCAT22(*(short *)&o->field_0x8e +
                   *(short *)&o->field_0x8c +
                   *(short *)&o->field_0xc8 + *(short *)&o->field_0xc6 + 0x7002,
                   CONCAT11(in_D1b,*in_A0));
  Ram003c0000 = iVar1;
  Ram003c0000 = iVar1 + 0x10100;
  play_sound(o,p,in,0x20);
  return;
}

/* $08DBF8 */
void curta_inicio(Obj *o,Param *p,Entrada *in)

{
  camada_carrega_paletas(o,p,in);
  paletas_carrega(o,p,in);
  o->rotina = curta_cria_tudo;
  return;
}

/* $08DC26 */
void curta_cria_tudo(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  int extraout_A1;
  int extraout_A1_00;
  Obj *pOVar2;
  
  camada_cria(o,p,in);
  camada_cria(o,p,in);
  *(u16 *)(extraout_A1 + 0xc6) = 0;
  *(u16 *)(extraout_A1 + 200) = 0;
  camada_cria(o,p,in);
  camada_cria(o,p,in);
  *(Obj **)(extraout_A1_00 + 0x84) = o;
  pcVar1 = (char *)0x10a84b;
  if ((bRam0010ec35 & 1) != 0) {
    pcVar1 = (char *)0x10a85c;
  }
  if (((*pcVar1 != '\f') && (*pcVar1 != '\r')) && ((bRam0010a849 & 1) != 0)) {
    pOVar2 = spawn_object(o,p,in,companheiro_pronto_inicio,0x3500);
    pOVar2->pai = o;
    pOVar2->field_0x3b = 0x80;
    pOVar2->field_0xc6 = 0;
    pOVar2 = spawn_object(o,p,in,companheiro_pronto_inicio,0x3500);
    pOVar2->pai = o;
    pOVar2->field_0x3b = 0x80;
    pOVar2->field_0xc6 = 1;
  }
  uRam0010ed2c = 0xff;
  o->rotina = curta_abre_cortina;
  return;
}

/* $08DCD2 */
void curta_abre_cortina(Obj *o,Param *p,Entrada *in)

{
  u8 in_ZF;
  
  cortina_abre(o,p,in);
  if ((bool)in_ZF) {
    return;
  }
  if (sRam0010d93a != 0x24) {
    play_sound(o,p,in,0x10);
    play_music(o,p,in,0x49);
  }
  if (-1 < cRam0010ed43) {
    play_sound(o,p,in,0x4ac);
  }
  uRam0010b504 = 0xff;
  bRam0010a788 = bRam0010a788 & 0xf7;
  o->rotina = curta_espera_frase;
  curta_espera_frase(o,p,in);
  return;
}

/* $08DD1C */
void curta_espera_frase(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags == 0) {
    return;
  }
  o->rotina = bonus_escolhe;
  return;
}

/* $08DD2C */
void bonus_escolhe(Obj *o,Param *p,Entrada *in)

{
  char cVar1;
  int iVar2;
  void *a0;
  u16 *puVar3;
  int iVar4;
  char *pcVar5;
  
  iVar2 = 0x108300;
  iVar4 = 0x108100;
  pcVar5 = (char *)0x10daf8;
  if ((bRam0010ec35 & 1) != 0) {
    iVar2 = 0x108100;
    iVar4 = 0x108300;
    pcVar5 = (char *)0x10dafa;
  }
  if (-1 < *(char *)(iVar2 + 0x170)) {
    if (-1 < *(char *)(iVar4 + 0x170)) {
      if (pcVar5[1] == -0x67) {
        if (*pcVar5 != '\t') {
          cVar1 = *pcVar5 + '\x01';
          bcdAdjust(cVar1);
          *pcVar5 = cVar1;
          pcVar5[1] = '\0';
        }
      }
      else {
        cVar1 = pcVar5[1] + '\x01';
        bcdAdjust(cVar1);
        pcVar5[1] = cVar1;
      }
      hud_001caa(o,p,in);
      hud_001c00(o,p,in);
      puVar3 = (u16 *)0x10dafa;
      if ((bRam0010ec35 & 1) != 0) {
        puVar3 = (u16 *)0x10daf8;
      }
      *puVar3 = 0;
    }
    o->acao_a = 0x78;
    o->rotina = winner_espera_120;
    winner_espera_120(o,p,in);
    return;
  }
  if (cRam0010a849 == '\a') {
    desafio_bonus(o,p,in);
  }
  else {
    bonus_de_time_sem_perder(o,p,in);
  }
  bonus_enderecos(o,p,in);
  a0 = (void *)0xbaf98;
  if ((bRam0010ec35 & 1) != 0) {
    a0 = (void *)0xbafc8;
  }
  texto_grande(o,p,in,a0);
  bonus_desenha(o,p,in);
  o->acao_a = 0x1e;
  o->rotina = bonus_espera_30;
  bonus_espera_30(o,p,in);
  return;
}

/* $08DDD0 */
void bonus_espera_30(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  pOVar2 = spawn_object(o,p,in,bonus_pular_com_botao_a,0x3500);
  pOVar2->pai = o;
  uRam0010ec2c = 0x100;
  o->rotina = bonus_conta;
  bonus_conta(o,p,in);
  return;
}

/* $08DDFA */
void bonus_conta(Obj *o,Param *p,Entrada *in)

{
  if (-1 < cRam0010ed42) {
    bonus_passa_para_o_total(o,p,in);
    if ((bRam0010ed2d & 2) != 0) {
      bonus_desenha(o,p,in);
      return;
    }
  }
  o->acao_a = 0x3c;
  cRam0010ed42 = 0;
  o->rotina = bonus_espera_60;
  bonus_espera_60(o,p,in);
  return;
}

/* $08DE24 */
void bonus_espera_60(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  bonus_desenha(o,p,in);
  if ((-1 < cRam0010ed42) && (uVar1 = o->acao_a - 1, o->acao_a = uVar1, -1 < (short)uVar1)) {
    return;
  }
  o->acao_a = 0x78;
  o->rotina = winner_espera_120;
  winner_espera_120(o,p,in);
  return;
}

/* $08DE64 */
void winner_espera_120(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  limpa_fix(o,p,in);
  o->rotina = winner_pausa;
  winner_pausa(o,p,in);
  return;
}

/* $08DE78 */
void winner_pausa(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 0x3c;
  o->rotina = winner_espera_60;
  winner_espera_60(o,p,in);
  return;
}

/* $08DE84 */
void winner_espera_60(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = winner_avisa_o_controle;
  return;
}

/* $08DE98 */
void winner_avisa_o_controle(Obj *o,Param *p,Entrada *in)

{
  o->pai->cont_flags = 0xff;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $08DEA8 */
void bonus_de_time_sem_perder(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  u32 *puVar2;
  
  iVar1 = 0x10a84a;
  puVar2 = (u32 *)0x10ed24;
  if ((bRam0010ec35 & 1) != 0) {
    iVar1 = 0x10a85b;
    puVar2 = (u32 *)0x10ed28;
  }
  if (*(char *)(iVar1 + 3) != '\0') {
    return;
  }
  *puVar2 = 0x20000;
  bRam0010ed43 = bRam0010ed43 | 2;
  return;
}

/* $08DED8 */
void bonus_enderecos(Obj *o,Param *p,Entrada *in)

{
  uRam0010ed2e = 0x10ec18;
  uRam0010ed32 = 0x10ec14;
  uRam0010ed36 = 0x10ec1c;
  uRam0010ed3a = 0x10ed24;
  uRam0010ed3e = 0x10daec;
  if ((bRam0010ec35 & 1) != 0) {
    uRam0010ed2e = 0x10ec24;
    uRam0010ed32 = 0x10ec20;
    uRam0010ed36 = 0x10ec28;
    uRam0010ed3a = 0x10ed28;
    uRam0010ed3e = 0x10daf0;
  }
  return;
}

/* $08DF32 */
void bonus_desenha(Obj *o,Param *p,Entrada *in)

{
  bonus_desenha_numero(o,p,in);
  bonus_desenha_numero(o,p,in);
  bonus_desenha_numero(o,p,in);
  bonus_desenha_numero(o,p,in);
  bonus_desenha_numero(o,p,in);
  return;
}

/* $08DF8E */
void bonus_desenha_numero(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  byte *in_A0;
  byte *extraout_A0;
  byte *extraout_A0_00;
  
  sVar1 = 3;
  bRam0010ed2d = bRam0010ed2d & 0xfe;
  do {
    if (((bRam0010ed2d & 1) == 0) && (*in_A0 >> 4 != 0)) {
      bRam0010ed2d = bRam0010ed2d | 1;
    }
    texto_grande_letra(o,p,in);
    if ((((bRam0010ed2d & 1) == 0) && (sVar1 != 0)) && ((*extraout_A0 & 0xf) != 0)) {
      bRam0010ed2d = bRam0010ed2d | 1;
    }
    texto_grande_letra(o,p,in);
    sVar1 = sVar1 + -1;
    in_A0 = extraout_A0_00;
  } while (sVar1 != -1);
  return;
}

/* $08E048 */
void bonus_passa_para_o_total(Obj *o,Param *p,Entrada *in)

{
  int *extraout_A1;
  int *extraout_A1_00;
  int *extraout_A1_01;
  int *extraout_A1_02;
  
  if ((bRam0010008f & 1) != 0) {
    play_sound(o,p,in,0x20);
  }
  bRam0010ed2d = bRam0010ed2d & 0xfd;
  if ((*piRam0010ed2e != 0) && (-1 < *piRam0010ed2e)) {
    hud_003924(o,p,in,(void *)0x10ec30,piRam0010ed2e + 1);
    if (*extraout_A1 < 0) {
      bonus_soma_o_resto(o,p,in);
    }
    else {
      bonus_soma_100(o,p,in);
      bRam0010ed2d = bRam0010ed2d | 2;
    }
  }
  if ((*piRam0010ed32 != 0) && (-1 < *piRam0010ed32)) {
    hud_003924(o,p,in,(void *)0x10ec30,piRam0010ed32 + 1);
    if (*extraout_A1_00 < 0) {
      bonus_soma_o_resto(o,p,in);
    }
    else {
      bonus_soma_100(o,p,in);
      bRam0010ed2d = bRam0010ed2d | 2;
    }
  }
  if ((*piRam0010ed36 != 0) && (-1 < *piRam0010ed36)) {
    hud_003924(o,p,in,(void *)0x10ec30,piRam0010ed36 + 1);
    if (*extraout_A1_01 < 0) {
      bonus_soma_o_resto(o,p,in);
    }
    else {
      bonus_soma_100(o,p,in);
      bRam0010ed2d = bRam0010ed2d | 2;
    }
  }
  if ((*piRam0010ed3a != 0) && (-1 < *piRam0010ed3a)) {
    hud_003924(o,p,in,(void *)0x10ec30,piRam0010ed3a + 1);
    if (*extraout_A1_02 < 0) {
      bonus_soma_o_resto(o,p,in);
    }
    else {
      bonus_soma_100(o,p,in);
      bRam0010ed2d = bRam0010ed2d | 2;
    }
  }
  return;
}

/* $08E130 */
void bonus_soma_100(Obj *o,Param *p,Entrada *in)

{
  uint *puVar1;
  char *pcVar2;
  
  puVar1 = puRam0010ed3e;
  pcVar2 = (char *)((int)puRam0010ed3e + 3);
  *pcVar2 = *pcVar2 + cRam0010ec2f;
  bcdAdjust(*pcVar2);
  pcVar2 = (char *)((int)puVar1 + 2);
  *pcVar2 = *pcVar2 + cRam0010ec2e;
  bcdAdjust(*pcVar2);
  pcVar2 = (char *)((int)puVar1 + 1);
  *pcVar2 = *pcVar2 + cRam0010ec2d;
  bcdAdjust(*pcVar2);
  *(char *)puVar1 = *(char *)puVar1 + cRam0010ec2c;
  bcdAdjust(*(u8 *)puVar1);
  if (0x999998f < *puRam0010ed3e) {
    *puRam0010ed3e = 0x9999990;
  }
  return;
}

/* $08E15C */
void bonus_soma_o_resto(Obj *o,Param *p,Entrada *in)

{
  u32 *extraout_A0;
  u32 *extraout_A1;
  
  hud_003918(o,p,in);
  if (*puRam0010ed3e < 0x9999990) {
    hud_003918(o,p,in);
    *extraout_A0 = 0;
    return;
  }
  *puRam0010ed3e = 0x9999990;
  *extraout_A1 = 0;
  return;
}

/* $08E194 */
void bonus_sem_tela(Obj *o,Param *p,Entrada *in)

{
  uRam0010b084 = 0;
  uRam0010b094 = 0;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  *(code **)&o->field_0x36 = bonus_sem_tela_soma;
  o->acao_a = 0x1e;
  o->rotina = bonus_sem_tela_espera_30;
  bonus_sem_tela_espera_30(o,p,in);
  return;
}

/* $08E1BC */
void bonus_sem_tela_espera_30(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = bonus_sem_tela_soma;
  bonus_sem_tela_soma(o,p,in);
  return;
}

/* $08E1CA */
/* WARNING: Control flow encountered bad instruction data */


void bonus_sem_tela_soma(Obj *o,Param *p,Entrada *in)

{
  short extraout_D0w;
  int extraout_A1;
  
  bonus_de_time_sem_perder(o,p,in);
  bonus_enderecos(o,p,in);
  bonus_soma_tudo(o,p,in);
  o->pai->cont_flags = 0xff;
  if (cRam0010db98 == '\0') {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  in[1].comando[extraout_D0w + 5] = in[1].comando[extraout_D0w + 5] | 0x46;
  *(byte *)(extraout_A1 + -1) = *(byte *)(extraout_A1 + -1) | 0xe0;
                    /* WARNING: Bad instruction - Truncating control flow here */
  halt_baddata();
}

/* $08E20C */
void companheiro_pronto_inicio(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte bVar2;
  Param *p_00;
  char cVar3;
  int iVar4;
  int iVar5;
  byte *pbVar6;
  byte *pbVar7;
  
  *(u16 *)&o->field_0x2e = 0xffff;
  o->char_id = 0x28;
  iVar4 = 0x108100;
  iVar5 = 0x10a84a;
  if ((bRam0010ec35 & 1) != 0) {
    iVar4 = 0x108300;
    iVar5 = 0x10a85b;
  }
  cVar3 = '\0';
  pbVar6 = (byte *)(iVar5 + 10);
  while( true ) {
    do {
      pbVar7 = pbVar6 + 1;
      bVar1 = *pbVar6;
      bVar2 = *(byte *)(iVar5 + 4 + (int)(short)(ushort)bVar1);
      pbVar6 = pbVar7;
    } while (bVar2 == *(byte *)(iVar4 + 0x71));
    if (cVar3 == o->field_0xc6) break;
    cVar3 = cVar3 + '\x01';
  }
  o->acao = (ushort)bVar2;
  *(ushort *)&o->field_0xca = (ushort)bVar2;
  if ((o->acao != 0) && ((*(byte *)(iVar5 + 0x10) & '\x01' << (bVar1 & 7)) != 0)) {
    o->ex = 1;
    if (o->acao == 0x24) {
      o->acao = o->acao + 5;
    }
    else if (((o->acao == 0x15) || (o->acao == 0x16)) || (o->acao == 0x17)) {
      o->acao = o->acao + 0x11;
    }
  }
  o->acao = o->acao + 0xf8;
  o->field_0x30 = (char)*(u16 *)((short)((ushort)(byte)o->field_0xc6 * 2) + 0x8e1f4);
  p_00 = (Param *)(iVar5 + 7);
  o->field_0xda = *(u8 *)((int)&p_00->andar_vel + (int)(short)(ushort)bVar1);
  uRam0010d930 = 6;
  uRam0010d932 = 6;
  uRam0010d934 = 6;
  paleta_do_lutador(o,p_00,in);
  uRam0010d930 = 0;
  uRam0010d932 = 0;
  uRam0010d934 = 0;
  o->field_0x30 = (char)*(u16 *)((short)((ushort)(byte)o->field_0xc6 * 2) + 0x8e208);
  *(u16 *)&o->field_0x1c = 0xcf;
  *(u16 *)&o->x = 0x37;
  if (o->field_0xc6 != '\0') {
    *(u16 *)&o->x = 0x107;
  }
  o->rotina = companheiro_pronto_parado;
  companheiro_pronto_parado(o,p_00,in);
  return;
}

/* $08E320 */
void companheiro_pronto_parado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar4 = (ushort)o;
  if (cRam001085d8 != '\0') {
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

/* $08E32E */
void companheiro_inicio(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte bVar2;
  Param *p_00;
  short sVar3;
  char cVar4;
  int iVar5;
  int iVar6;
  byte *pbVar7;
  byte *pbVar8;
  
  *(u16 *)&o->field_0x2e = 0xffff;
  o->char_id = 0x28;
  iVar5 = 0x108100;
  iVar6 = 0x10a84a;
  if ((bRam0010ec35 & 1) != 0) {
    iVar5 = 0x108300;
    iVar6 = 0x10a85b;
  }
  cVar4 = '\0';
  pbVar7 = (byte *)(iVar6 + 10);
  while( true ) {
    do {
      pbVar8 = pbVar7 + 1;
      bVar1 = *pbVar7;
      bVar2 = *(byte *)(iVar6 + 4 + (int)(short)(ushort)bVar1);
      pbVar7 = pbVar8;
    } while (bVar2 == *(byte *)(iVar5 + 0x71));
    if (cVar4 == o->field_0xc6) break;
    cVar4 = cVar4 + '\x01';
  }
  o->acao = (ushort)bVar2;
  *(ushort *)&o->field_0xca = (ushort)bVar2;
  if ((o->acao != 0) && ((*(byte *)(iVar6 + 0x10) & '\x01' << (bVar1 & 7)) != 0)) {
    o->ex = 1;
    if (o->acao == 0x24) {
      o->acao = o->acao + 5;
    }
    else if (((o->acao == 0x15) || (o->acao == 0x16)) || (o->acao == 0x17)) {
      o->acao = o->acao + 0x11;
    }
  }
  o->acao = o->acao + 0xf8;
  o->field_0x30 = (char)*(u16 *)((short)((ushort)(byte)o->field_0xc6 * 2) + 0x8e1f4);
  p_00 = (Param *)(iVar6 + 7);
  o->field_0xda = *(u8 *)((int)&p_00->andar_vel + (int)(short)(ushort)bVar1);
  uRam0010d930 = 6;
  uRam0010d932 = 6;
  uRam0010d934 = 6;
  paleta_do_lutador(o,p_00,in);
  uRam0010d930 = 0;
  uRam0010d932 = 0;
  uRam0010d934 = 0;
  o->field_0x30 = (char)*(u16 *)((short)((ushort)(byte)o->field_0xc6 * 2) + 0x8e208);
  sVar3 = (ushort)(byte)o->field_0xc6 * 2;
  *(u16 *)&o->x = *(u16 *)(sVar3 + 0x8e45c);
  *(u16 *)&o->field_0xca = *(u16 *)(sVar3 + 0x8e45c);
  *(short *)&o->x = *(short *)&o->x + -0x120;
  *(u16 *)&o->vel_x = 10;
  *(u16 *)&o->field_0x1c = 0xcf;
  o->rotina = companheiro_entra;
  companheiro_entra(o,p_00,in);
  return;
}

/* $08E460 */
void companheiro_entra(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  
  *(short *)&o->x = *(short *)&o->vel_x + *(short *)&o->x;
  if (*(short *)&o->field_0xca <= *(short *)&o->x) {
    *(short *)&o->x = *(short *)&o->field_0xca;
    pbVar3 = &o->pai->cont_flags;
    *pbVar3 = *pbVar3 + 1;
    o->rotina = companheiro_parado;
    companheiro_parado(o,p,in);
    return;
  }
  anim_step(o,p,in);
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

/* $08E486 */
void companheiro_parado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar4 = (ushort)o;
  if (cRam001085d8 != '\0') {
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

/* $08E494 */
void winner_zera_variaveis(Obj *o,Param *p,Entrada *in)

{
  uRam0010b070 = 0x4d80;
  uRam0010b072 = 0x5080;
  uRam0010b074 = 0xc;
  uRam0010b07a = 0x1d80;
  uRam0010b07c = 0x2d80;
  uRam0010b07e = 0x40;
  uRam0010a789 = 3;
  camada_carrega_paletas(o,p,in);
  camada_carrega_paletas(o,p,in);
  uRam0010b084 = 0;
  uRam0010b094 = 0;
  uRam0010b0a4 = 0xff00;
  uRam0010b0ac = 0xff00;
  uRam001085d1 = 0;
  uRam0010ed2c = 0;
  uRam0010ed42 = 0;
  uRam0010ec2c = 0;
  uRam0010ed2d = 0;
  uRam0010ed43 = 0;
  uRam001085d8 = 0;
  play_sound(o,p,in,8);
  play_sound(o,p,in,8);
  return;
}

/* $08E510 */
void clarao_inicio(Obj *o,Param *p,Entrada *in)

{
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0xe;
  o->caixa0[0] = o->caixa0[0] | 0x21;
  camada_apaga_tiles(o,p,in);
  o->pai = (Obj *)0xe7792;
  camada_envia_tiles(o,p,in);
  uRam0010d936 = 0;
  paletas_carrega(o,p,in);
  paletas_carrega(o,p,in);
  o->acao_a = 0xc;
  o->cont_flags = 0;
  o->rotina = clarao_espera_12;
  clarao_espera_12(o,p,in);
  return;
}

/* $08E58E */
void clarao_espera_12(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    camada_desenha(o,p,in);
    return;
  }
  o->caixa0[0] = o->caixa0[0] & 0xfe;
  pOVar2 = spawn_object(o,p,in,ciclo_de_paletas,0x3500);
  pOVar2->pai = o;
  pOVar2->acao_b = 1;
  pOVar2->acao_e = 0xed0;
  pOVar2->timer_c4 = 0x20;
  *(u16 *)&pOVar2->field_0xc6 = 0;
  *(u16 *)&pOVar2->field_0xc8 = 0xee0;
  o->rotina = clarao_risco;
  clarao_risco(o,p,in);
  return;
}

/* $08E5D2 */
void clarao_risco(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags == 0) {
    camada_desenha(o,p,in);
    return;
  }
  o->caixa0[0] = o->caixa0[0] | 1;
  o->acao_a = 6;
  o->rotina = clarao_espera_6;
  clarao_espera_6(o,p,in);
  return;
}

/* $08E5EC */
void clarao_espera_6(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    camada_desenha(o,p,in);
    return;
  }
  camada_apaga_tiles(o,p,in);
  o->pai = (Obj *)0xe7bf2;
  camada_envia_tiles(o,p,in);
  o->acao_a = 3;
  o->rotina = clarao_espera_3;
  clarao_espera_3(o,p,in);
  return;
}

/* $08E628 */
void clarao_espera_3(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    camada_desenha(o,p,in);
    return;
  }
  o->caixa0[0] = o->caixa0[0] & 0xfe;
  pOVar2 = spawn_object(o,p,in,ciclo_de_paletas,0x3500);
  pOVar2->pai = o;
  pOVar2->acao_b = 3;
  pOVar2->acao_e = 0xee0;
  pOVar2->timer_c4 = 0x21;
  *(u16 *)&pOVar2->field_0xc6 = 0;
  *(u16 *)&pOVar2->field_0xc8 = 0xef0;
  o->rotina = clarao_abre;
  clarao_abre(o,p,in);
  return;
}

/* $08E66C */
void clarao_abre(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  
  if (o->cont_flags < 2) {
    camada_desenha(o,p,in);
    return;
  }
  uRam0010d936 = 0x7fff;
  pcVar1 = (char *)(*(int *)&o->field_0x36 + 0xd1);
  *pcVar1 = *pcVar1 + '\x01';
  o->caixa0[0] = o->caixa0[0] | 1;
  o->rotina = clarao_fim;
  camada_desenha(o,p,in);
  return;
}

/* $08E694 */
void clarao_fim(Obj *o,Param *p,Entrada *in)

{
  o->caixa0[0] = o->caixa0[0] & 0x7f;
  camada_desenha(o,p,in);
  return;
}

/* $08E69E */
void fundo_inicio(Obj *o,Param *p,Entrada *in)

{
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0xe;
  camada_apaga_tiles(o,p,in);
  paletas_carrega(o,p,in);
  uRam0010d936 = 0x7fff;
  o->rotina = fundo_monta;
  fundo_monta(o,p,in);
  return;
}

/* $08E6E2 */
void fundo_monta(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  o->pai = (Obj *)0xe8052;
  camada_envia_tiles(o,p,in);
  pOVar1 = spawn_object(o,p,in,fundo_sai_do_branco,0x7500);
  pOVar1->pai = o;
  o->cont_flags = 0;
  o->rotina = fundo_espera_clarear;
  fundo_espera_clarear(o,p,in);
  return;
}

/* $08E718 */
void fundo_espera_clarear(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags == 0) {
    camada_desenha(o,p,in);
    return;
  }
  play_sound(o,p,in,0x4ac);
  bRam0010ed43 = bRam0010ed43 | 0x80;
  o->acao_a = 0x2d;
  o->rotina = fundo_espera_45;
  fundo_espera_45(o,p,in);
  return;
}

/* $08E73A */
void fundo_espera_45(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  ushort uVar2;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    camada_desenha(o,p,in);
    return;
  }
  pcVar1 = (char *)(*(int *)&o->field_0x36 + 0xd1);
  *pcVar1 = *pcVar1 + '\x01';
  o->rotina = fundo_parado;
  fundo_parado(o,p,in);
  return;
}

/* $08E750 */
void fundo_parado(Obj *o,Param *p,Entrada *in)

{
  camada_desenha(o,p,in);
  return;
}

/* $08E754 */
void fundo_sai_do_branco(Obj *o,Param *p,Entrada *in)

{
  o->acao_e = 0xffc0;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  o->rotina = fundo_sai_do_branco_2;
  return;
}

/* $08E782 */
void fundo_sai_do_branco_2(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  o->acao_e = o->acao_e + 2;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  if ((short)o->acao_e < 0) {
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

/* $08E7CA */
void fundo_pronto_inicio(Obj *o,Param *p,Entrada *in)

{
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0xe;
  camada_apaga_tiles(o,p,in);
  o->rotina = fundo_pronto_monta;
  fundo_pronto_monta(o,p,in);
  return;
}

/* $08E7F6 */
void fundo_pronto_monta(Obj *o,Param *p,Entrada *in)

{
  o->pai = (Obj *)0xe8052;
  camada_envia_tiles(o,p,in);
  o->rotina = fundo_pronto_parado;
  fundo_pronto_parado(o,p,in);
  return;
}

/* $08E816 */
void fundo_pronto_parado(Obj *o,Param *p,Entrada *in)

{
  camada_desenha(o,p,in);
  return;
}

/* $08E81A */
void sobra_camada(Obj *o,Param *p,Entrada *in)

{
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0x10;
  camada_apaga_tiles(o,p,in);
  o->x = 0;
  *(u32 *)&o->field_0x1c = 0;
  o->rotina = sobra_camada_monta;
  sobra_camada_monta(o,p,in);
  return;
}

/* $08E84E */
void sobra_camada_monta(Obj *o,Param *p,Entrada *in)

{
  camada_envia_tiles(o,p,in);
  o->rotina = sobra_camada_parada;
  sobra_camada_parada(o,p,in);
  return;
}

/* $08E866 */
void sobra_camada_parada(Obj *o,Param *p,Entrada *in)

{
  camada_desenha(o,p,in);
  return;
}

/* $08E86A */
void painel_inicio(Obj *o,Param *p,Entrada *in)

{
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 3;
  *(u16 *)&o->field_0x2e = 0xff;
  o->caixa0[0] = o->caixa0[0] | 0x20;
  camada_apaga_tiles(o,p,in);
  *(u16 *)&o->x = 0xfff8;
  *(u16 *)&o->field_0x1c = 0xff58;
  o->pai = (Obj *)0xe84b2;
  camada_envia_tiles(o,p,in);
  o->rotina = painel_espera;
  camada_desenha(o,p,in);
  return;
}

/* $08E8CC */
void painel_espera(Obj *o,Param *p,Entrada *in)

{
  if (cRam0010b504 == '\0') {
    camada_desenha(o,p,in);
    return;
  }
  o->rotina = painel_abre;
  painel_abre(o,p,in);
  return;
}

/* $08E8DA */
void painel_abre(Obj *o,Param *p,Entrada *in)

{
  o->acao_e = o->acao_e + 0x10;
  o->field_0x2e = (char)o->acao_e;
  if ((short)o->acao_e < 0xff) {
    camada_desenha(o,p,in);
    return;
  }
  o->field_0x2e = 0xff;
  uRam0010b604 = 0xff;
  o->rotina = camada_desenha;
  camada_desenha(o,p,in);
  return;
}

/* $08E906 */
void frase_inicio(Obj *o,Param *p,Entrada *in)

{
  u16 extraout_D0w;
  
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 3;
  camada_apaga_tiles(o,p,in);
  frase_escolhe(o,p,in);
  uRam0010ed1e = extraout_D0w;
  *(u16 *)&o->x = 0xfff0;
  *(u16 *)&o->field_0x1c = 0xff52;
  uRam0010b604 = 0;
  o->rotina = frase_prepara;
  return;
}

/* $08E94E */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void frase_prepara(Obj *o,Param *p,Entrada *in)

{
  u32 extraout_A0;
  
  o->field_0xc8 = 0;
  *(u16 *)&o->field_0xca = 0;
  *(u16 *)&o->field_0xce = 0;
  *(short *)&o->field_0xcc = *(short *)&o->field_0xca << 6;
  *(short *)&o->field_0xd0 = *(short *)&o->field_0xce * 2;
  *(u16 *)&o->field_0x30 = 0xf00;
  if (cRam001000ce != '\0') {
    *(u16 *)&o->field_0x30 = 0xfd00;
    o->field_0xc8 = 0;
    *(u16 *)&o->field_0xca = 2;
    *(u16 *)&o->field_0xce = 0x16;
    *(u16 *)&o->field_0xcc = *(u16 *)&o->field_0xca;
    o->field_0xd0 = o->field_0xce;
    o->cont_flags = o->field_0xcf;
  }
  do {
    _DAT_002ffffe = 0;
  } while (_DAT_00200000 != 0);
  frase_acha_texto(o,p,in);
  o->acao_e = (short)((uint)extraout_A0 >> 0x10);
  o->timer_c4 = (short)extraout_A0;
  *(u16 *)&o->field_0xc6 = 1;
  o->field_0xc9 = o->field_0xc8;
  camada_posiciona(o,p,in);
  o->rotina = frase_espera_painel;
  frase_espera_painel(o,p,in);
  return;
}

/* $08E9DC */
void frase_espera_painel(Obj *o,Param *p,Entrada *in)

{
  if (cRam0010b604 == '\0') {
    return;
  }
  o->rotina = frase_escreve_inteira;
  frase_escreve_inteira(o,p,in);
  return;
}

/* $08E9EA */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void frase_escreve_inteira(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  short extraout_D0w;
  
  do {
    do {
      _DAT_002ffffe = 0;
    } while (_DAT_00200000 != 0);
    frase_escreve(o,p,in);
    do {
      _DAT_002ffffe = 2;
    } while (_DAT_00200000 != 2);
  } while (extraout_D0w == 0);
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  o->rotina = frase_pronta;
  frase_pronta(o,p,in);
  return;
}

/* $08EA28 */
void frase_pronta(Obj *o,Param *p,Entrada *in)

{
  camada_posiciona(o,p,in);
  return;
}

/* $08EA2E */
void frase_acha_texto(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $08EA52 */
void frase_escolhe(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  short sVar2;
  byte bVar3;
  byte *pbVar4;
  
  if (cRam001000ce != '\0') {
    return;
  }
  if ((((bRam0010a849 != 7) && ((bRam0010a849 & 1) != 0)) && (bRam0010a84b < 0x11)) &&
     (bRam0010a85c < 0x11)) {
    sVar2 = sRam00108170;
    bVar3 = bRam0010a84b;
    bVar1 = bRam0010a85c;
    if ((bRam0010ec35 & 2) == 0) {
      sVar2 = sRam00108370;
      bVar3 = bRam0010a85c;
      bVar1 = bRam0010a84b;
    }
    if ((sVar2 == 0x24) && (bVar3 != 0xd)) goto LAB_0008eb58;
    if (*(char *)(*(short *)((short)(sVar2 * 2) + 0x8eb8a) + 0x8eb8a + (int)(short)(ushort)bVar1) !=
        -1) {
      return;
    }
  }
  pbVar4 = (byte *)0x10a85c;
  sVar2 = sRam00108170;
  if ((bRam0010ec35 & 2) == 0) {
    pbVar4 = (byte *)0x10a84b;
    sVar2 = sRam00108370;
  }
  if (((*pbVar4 < 0x11) && (-1 < (char)*pbVar4)) &&
     (((bRam0010a849 & 1) != 0 &&
      (*(char *)(*(short *)((short)(sVar2 * 2) + 0x8eb8a) + 0x8eb8a + (int)(short)(ushort)*pbVar4)
       != -1)))) {
    return;
  }
LAB_0008eb58:
  sorteia(o,p,in);
  return;
}

/* $08EEF4 */
void retrato_inicio(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0xe;
  o->caixa0[0] = o->caixa0[0] | 0x20;
  camada_apaga_tiles(o,p,in);
  *(u16 *)&o->field_0x1c = *(u16 *)&o->field_0xc8;
  iVar1 = 0x108100;
  if ((bRam0010ec35 & 1) != 0) {
    iVar1 = 0x108300;
  }
  o->acao_e = *(ushort *)(iVar1 + 0x70);
  *(u8 *)&o->timer_c4 = *(u8 *)(iVar1 + 0x1d6);
  o->field_0xda = *(u8 *)(iVar1 + 0xda);
  retrato_paletas(o,p,in);
  o->rotina = retrato_acha_posicao;
  retrato_acha_posicao(o,p,in);
  return;
}

/* $08EF5A */
void retrato_acha_posicao(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  ushort uVar2;
  
  uVar2 = o->acao_e;
  if ((*(char *)&o->timer_c4 != '\0') && (uVar2 != 0)) {
    if (uVar2 == 0x24) {
      uVar2 = 0x29;
    }
    else if (((uVar2 == 0x15) || (uVar2 == 0x16)) || (uVar2 == 0x17)) {
      uVar2 = uVar2 + 0x11;
    }
  }
  *(u16 *)&o->field_0xca = *(u16 *)((short)(uVar2 * 2) + 0x8f34a);
  sVar1 = *(short *)&o->field_0xca;
  *(short *)&o->field_0xca = -*(short *)&o->field_0xca;
  *(short *)&o->x = -(sVar1 + 0x100);
  *(short *)&o->field_0xcc = *(short *)&o->field_0xca + -0x10;
  *(u16 *)&o->vel_x = 0x24;
  *(u32 *)&o->field_0xc6 = 0xfffdd000;
  retrato_monta(o,p,in);
  o->rotina = retrato_entra;
  retrato_entra(o,p,in);
  return;
}

/* $08EFCE */
void retrato_entra(Obj *o,Param *p,Entrada *in)

{
  o->vel_x = *(int *)&o->field_0xc6 + o->vel_x;
  o->x = o->vel_x + o->x;
  if (*(short *)&o->x < *(short *)&o->field_0xcc) {
    camada_desenha(o,p,in);
    return;
  }
  *(u16 *)&o->x = *(u16 *)&o->field_0xcc;
  o->rotina = retrato_chega_devagar;
  retrato_chega_devagar(o,p,in);
  return;
}

/* $08EFF6 */
void retrato_chega_devagar(Obj *o,Param *p,Entrada *in)

{
  char *pcVar1;
  
  o->x = o->vel_x + o->x;
  if (*(short *)&o->x < *(short *)&o->field_0xca) {
    camada_desenha(o,p,in);
    return;
  }
  *(short *)&o->x = *(short *)&o->field_0xca;
  pcVar1 = (char *)(*(int *)&o->field_0x36 + 0xd1);
  *pcVar1 = *pcVar1 + '\x01';
  o->rotina = retrato_parado;
  retrato_parado(o,p,in);
  return;
}

/* $08F01C */
void retrato_parado(Obj *o,Param *p,Entrada *in)

{
  camada_desenha(o,p,in);
  return;
}

/* $08F11C */
void retrato_pronto_inicio(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0xe;
  o->caixa0[0] = o->caixa0[0] | 0x20;
  camada_apaga_tiles(o,p,in);
  *(u16 *)&o->field_0x1c = *(u16 *)&o->field_0xc8;
  iVar1 = 0x108100;
  if ((bRam0010ec35 & 1) != 0) {
    iVar1 = 0x108300;
  }
  o->acao_e = *(ushort *)(iVar1 + 0x70);
  *(u8 *)&o->timer_c4 = *(u8 *)(iVar1 + 0x1d6);
  o->field_0xda = *(u8 *)(iVar1 + 0xda);
  retrato_paletas(o,p,in);
  o->rotina = retrato_pronto_acha_posicao;
  retrato_pronto_acha_posicao(o,p,in);
  return;
}

/* $08F182 */
void retrato_pronto_acha_posicao(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_e;
  if ((*(char *)&o->timer_c4 != '\0') && (uVar1 != 0)) {
    if (uVar1 == 0x24) {
      uVar1 = 0x29;
    }
    else if (((uVar1 == 0x15) || (uVar1 == 0x16)) || (uVar1 == 0x17)) {
      uVar1 = uVar1 + 0x11;
    }
  }
  *(u16 *)&o->x = *(u16 *)((short)(uVar1 * 2) + 0x8f34a);
  *(short *)&o->x = -*(short *)&o->x;
  retrato_monta(o,p,in);
  o->rotina = retrato_pronto_parado;
  retrato_pronto_parado(o,p,in);
  return;
}

/* $08F1CE */
void retrato_pronto_parado(Obj *o,Param *p,Entrada *in)

{
  camada_desenha(o,p,in);
  return;
}

/* $08F1D2 */
void retrato_paletas(Obj *o,Param *p,Entrada *in)

{
  paleta_do_lutador_2(o,p,in);
  return;
}

/* $08F206 */
void sobra_companheiro_1(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 8;
  camada_apaga_tiles(o,p,in);
  *(u16 *)&o->x = *(u16 *)&o->field_0xc6;
  *(u16 *)&o->field_0x1c = *(u16 *)&o->field_0xc8;
  pbVar1 = (byte *)0x10a84f;
  if ((bRam0010ec35 & 1) != 0) {
    pbVar1 = (byte *)0x10a860;
  }
  o->acao_e = (ushort)*pbVar1;
  o->field_0x30 = 0xe0;
  paleta_do_lutador(o,p,in);
  o->rotina = sobra_companheiro_1_monta;
  sobra_companheiro_1_monta(o,p,in);
  return;
}

/* $08F264 */
void sobra_companheiro_1_monta(Obj *o,Param *p,Entrada *in)

{
  o->field_0x30 = 0;
  sobra_companheiro_vazio(o,p,in);
  o->rotina = sobra_companheiro_1_parado;
  sobra_companheiro_1_parado(o,p,in);
  return;
}

/* $08F272 */
void sobra_companheiro_1_parado(Obj *o,Param *p,Entrada *in)

{
  camada_desenha(o,p,in);
  return;
}

/* $08F276 */
void sobra_companheiro_2(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 8;
  camada_apaga_tiles(o,p,in);
  *(u16 *)&o->x = *(u16 *)&o->field_0xc6;
  *(u16 *)&o->field_0x1c = *(u16 *)&o->field_0xc8;
  pbVar1 = (byte *)0x10a850;
  if ((bRam0010ec35 & 1) != 0) {
    pbVar1 = (byte *)0x10a861;
  }
  o->acao_e = (ushort)*pbVar1;
  o->field_0x30 = 0xe2;
  paleta_do_lutador(o,p,in);
  o->rotina = sobra_companheiro_2_monta;
  sobra_companheiro_2_monta(o,p,in);
  return;
}

/* $08F2D4 */
void sobra_companheiro_2_monta(Obj *o,Param *p,Entrada *in)

{
  o->field_0x30 = 2;
  sobra_companheiro_vazio(o,p,in);
  o->rotina = sobra_companheiro_2_parado;
  sobra_companheiro_2_parado(o,p,in);
  return;
}

/* $08F2E4 */
void sobra_companheiro_2_parado(Obj *o,Param *p,Entrada *in)

{
  camada_desenha(o,p,in);
  return;
}

/* $08F2E8 */
void retrato_monta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u32 unaff_D2;
  
  uVar1 = o->acao_e;
  if ((*(char *)&o->timer_c4 != '\0') && (uVar1 != 0)) {
    if (uVar1 == 0x24) {
      uVar1 = 0x29;
    }
    else if (((uVar1 == 0x15) || (uVar1 == 0x16)) || (uVar1 == 0x17)) {
      uVar1 = uVar1 + 0x11;
    }
  }
  o->pai = *(Obj **)((short)((short)CONCAT31((int3)((uint)unaff_D2 >> 8),uRam0010db98) + uVar1 * 4)
                    + 0xe85a2);
  camada_envia_tiles(o,p,in);
  return;
}

/* $08F3F2 */
void sobra_companheiro_vazio(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $08F3F4 */
void sobra_paleta_do_retrato(Obj *o,Param *p,Entrada *in)

{
  paletas_carrega(o,p,in);
  return;
}

/* $08F430 */
void sobra_numero_do_vencedor(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = 0x108100;
  if ((bRam0010ec35 & 1) != 0) {
    iVar1 = 0x108300;
  }
  o->acao_e = *(ushort *)(iVar1 + 0x70);
  o->field_0xda = *(u8 *)(iVar1 + 0xda);
  if (o->acao_e == 0) {
    return;
  }
  if (*(char *)(iVar1 + 0x1d6) == '\0') {
    return;
  }
  o->acao_e = o->acao_e + 0xb;
  return;
}

/* $08F724 */
void winner_perdeu_o_chefe(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = 0x10a84a;
  if ((bRam0010ec35 & 1) == 0) {
    iVar1 = 0x10a85b;
  }
  if (*(char *)(iVar1 + 1) != '\r') {
    return;
  }
  return;
}

/* $08F764 */
void longa_pular_com_botao_a(Obj *o,Param *p,Entrada *in)

{
  if (-1 < cRam0010ed2c) {
    if ((bRam0010da83 & 0x10) == 0) {
      return;
    }
    cRam0010ed2c = '\x01';
    bRam0010ed43 = bRam0010ed43 | 0x40;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $08F786 */
void bonus_pular_com_botao_a(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  pbVar1 = (byte *)0x10da47;
  if ((bRam0010ec35 & 1) != 0) {
    pbVar1 = (byte *)0x10da5f;
  }
  if ((*pbVar1 & 0x10) == 0) {
    return;
  }
  bonus_soma_tudo(o,p,in);
  uRam0010ed42 = 0xff;
  return;
}

/* $08F7AA */
void bonus_pular_com_botao_a_b(Obj *o,Param *p,Entrada *in)

{
  if ((bRam0010da83 & 0x10) == 0) {
    return;
  }
  bonus_soma_tudo(o,p,in);
  uRam0010ed42 = 0xff;
  return;
}

/* $08F7C0 */
void bonus_soma_tudo(Obj *o,Param *p,Entrada *in)

{
  u32 *extraout_A0;
  u32 *extraout_A0_00;
  u32 *extraout_A0_01;
  u32 *extraout_A0_02;
  
  if (*puRam0010ed3e < 0x9999990) {
    hud_003918(o,p,in);
    *extraout_A0 = 0;
    if (*puRam0010ed3e < 0x9999990) {
      hud_003918(o,p,in);
      *extraout_A0_00 = 0;
      if (*puRam0010ed3e < 0x9999990) {
        hud_003918(o,p,in);
        *extraout_A0_01 = 0;
        if (*puRam0010ed3e < 0x9999990) {
          hud_003918(o,p,in);
          *extraout_A0_02 = 0;
          return;
        }
      }
    }
  }
  *puRam0010ed3e = 0x9999990;
  *puRam0010ed2e = 0;
  *puRam0010ed32 = 0;
  *puRam0010ed36 = 0;
  *puRam0010ed3a = 0;
  return;
}

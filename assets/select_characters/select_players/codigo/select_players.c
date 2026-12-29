/* C do Ghidra para as rotinas de select_players; na dúvida, vale o .asm. */
/* $027476 */
void sel_entrada(Obj *o,Param *p,Entrada *in)

{
  motor_004d7e(o,p,in,(void *)0x2db90,(void *)0x2db90);
  bRam0010a786 = bRam0010a786 & 0xdf;
  motor_029ace(o,p,in);
  uRam0010b084 = 0;
  uRam0010b094 = 0;
  pcRam00108500 = sel_entrada_2;
  return;
}

/* $0274A6 */
void sel_entrada_2(Obj *o,Param *p,Entrada *in)

{
  if ((bRam0010a788 & 4) == 0) {
    play_sound(o,p,in,8);
    play_sound(o,p,in,8);
  }
  if ('\x04' < cRam0010a849) {
    uRam0010a84a = 1;
    uRam0010a85b = 1;
  }
  bRam0010ebe7 = bRam0010ebe7 | 3;
  o->rotina = sel_prepara;
  return;
}

/* $0274E0 */
void sel_continua(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte bVar2;
  
  bVar1 = bRam0010a788 & 0x7f;
  bRam0010a787 = bRam0010a787 & 0xf8;
  bVar2 = bRam0010a788 & 4;
  bRam0010a788 = bVar1;
  if (bVar2 == 0) {
    if ((bRam0010ebe7 & 0xc) == 0) {
      uRam0010a784 = 4;
    }
    if (cRam0010a849 != '\a') {
      play_sound(o,p,in,8);
      play_sound(o,p,in,8);
      motor_001aca(o,p,in);
    }
  }
  if ((cRam0010a7f2 == '\x03') || ((bRam0010ebe7 == 0 && (iRam0010a796 == 0)))) {
    func_0x00c004c8();
    desliga_planos(o,p,in);
    tela_zera_2(o,p,in);
  }
  uRam0010ebf6 = 0;
  pcRam00108500 = sel_limpa_e_prepara;
  return;
}

/* $027558 */
void sel_limpa_e_prepara(Obj *o,Param *p,Entrada *in)

{
  uint extraout_D0;
  
  motor_001ccc(o,p,in);
  if ((extraout_D0 & 1) != 0) {
    uRam0010a790 = 2;
  }
  if ((extraout_D0 & 2) != 0) {
    uRam0010a791 = 2;
  }
  if ((bRam0010a818 & 0x18) == 0) {
    motor_002098(o,p,in);
  }
  pcRam00108500 = sel_prepara;
  bRam0010a786 = bRam0010a786 & 0xdf;
  return;
}

/* $027596 */
void sel_prepara(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  char extraout_D0b;
  short extraout_D0w;
  ushort unaff_D6w;
  int extraout_A1;
  Obj *pOVar2;
  Obj *pOVar3;
  int extraout_A1_00;
  int extraout_A1_01;
  int extraout_A1_02;
  Param *pPVar4;
  
  limpa_fix(o,p,in);
  if (bRam0010a7f2 != 3) {
    iVar1 = 2;
    if ((bRam0010a7f2 & 1) == 0) {
      iVar1 = 3;
    }
    if ((bRam0010ebe7 & '\x01' << iVar1) != 0) {
      if (cRam0010a849 != '\a') {
        times_vencidos_conta(o,p,in);
        if (extraout_D0w < 6) {
          play_sound(o,p,in,0x10);
          play_music(o,p,in,0x23);
        }
        uRam0010a784 = 0;
        bRam0010ebe6 = bRam0010ebe6 | 0x10;
        uRam001085c2 = 0;
        uRam001085c6 = 0;
        uRam001085ca = 0;
        uRam001085ce = 0;
        uRam001085d2 = 0;
        uRam001085d6 = 0;
        uRam0010a84d = 0;
        uRam0010a85e = 0;
        obj_cria_com_prioridade(o,p,in,(void *)0x29c56,0x2000);
        obj_cria(o,p,in,motor_029d48);
        pPVar4 = (Param *)0x10a84a;
        if ((bRam0010a7f2 & 1) == 0) {
          pPVar4 = (Param *)0x10a85b;
        }
        *(int *)(extraout_A1_00 + 0x8c) = extraout_A1_01;
        *(int *)(extraout_A1_01 + 0x8c) = extraout_A1_00;
        *(Param **)(extraout_A1_01 + 0xc6) = pPVar4;
        *(Param **)&o->field_0x88 = pPVar4;
        pcRam00108500 = (code *)0x29bb4;
        if ((bRam0010ebe6 & 0x80) == 0) {
          return;
        }
        uRam0010a84d = 0;
        uRam0010a85e = 0;
        bRam0010b644 = bRam0010b644 | 1;
        obj_cria(o,pPVar4,in,(void *)0x29d76);
        bRam0010b544 = 0x80;
        *(u32 *)(extraout_A1_02 + 0x88) = *(u32 *)&o->field_0x88;
        pcRam00108500 = (code *)0x29bea;
        if ((uRam001085ce & 0x20000) == 0) {
          return;
        }
        bRam0010b544 = bRam0010b544 & 0x7f;
        bRam0010b644 = bRam0010b644 & 0x7f;
        bRam0010b144 = bRam0010b144 | 1;
        bRam0010b244 = bRam0010b244 | 1;
        pcRam00108500 = (code *)0x29c16;
        return;
      }
      limpa_objetos(o,p,in);
      limpa_fix(o,p,in);
      func_0x00c004c8();
      desliga_planos(o,p,in);
      limpa_sprites(o,p,in);
      uRam0010d930 = 0;
      uRam0010d932 = 0;
      uRam0010d934 = 0;
      uRam001085c2 = 0;
      uRam001085c6 = 0;
      uRam001085ca = 0;
      uRam001085ce = 0;
      bRam0010a78a = bRam0010a78a & 0xfd;
      uRam0010d936 = 0;
      uRam0010a84d = 0;
      uRam0010a85e = 0;
      pOVar2 = spawn_object(o,p,in,motor_029d4a,0x2000);
      pOVar2->pai = o;
      pOVar2->pai = o;
      pOVar3 = spawn_object(o,p,in,motor_029d48,0x2100);
      pPVar4 = (Param *)0x10a84a;
      if ((bRam0010a7f2 & 1) == 0) {
        pPVar4 = (Param *)0x10a85b;
      }
      *(Obj **)&pOVar2->field_0x8c = pOVar3;
      *(Obj **)&pOVar3->field_0x8c = pOVar2;
      *(Param **)&pOVar3->field_0xc6 = pPVar4;
      *(Param **)&o->field_0x88 = pPVar4;
      pcRam00108500 = sel_fim_modo_7;
      if ((bRam0010ebe6 & 0x80) == 0) {
        return;
      }
      uRam0010a84d = 0;
      uRam0010a85e = 0;
      play_music(o,pPVar4,in,0xe);
      pcRam00108500 = ordem_fim;
      (**(code **)((short)((bRam0010a7f2 & 3) * 4) + 0x2b7ac))();
      return;
    }
  }
  if ((sRam0010d93a != 0x23) && (sRam0010d93a != 0x25)) {
    times_vencidos_conta(o,p,in);
    if ((extraout_D0b < '\x06') || ('\x02' < (char)bRam0010a7f2)) {
      play_sound(o,p,in,0x10);
      play_music(o,p,in,0x23);
    }
    else {
      play_sound(o,p,in,0x10);
      play_music(o,p,in,0x4a);
    }
  }
  paletas_carrega_lista(o,p,in);
  if (((((bRam0010a7f2 & 3) != 3) && ((bRam0010a788 & 4) == 0)) && (iRam0010a796 == 0)) &&
     (cRam0010a849 != '\a')) {
    camada_cria(o,p,in,0,0,0x13,0xd,0x40,unaff_D6w);
    *(u8 *)(extraout_A1 + 0x30) = 0xf0;
    obj_cria(o,p,in,kof_inicio);
    pcRam00108500 = sel_monta;
    return;
  }
  camada_cria(o,p,in,0xffe0,0,0xf,0xb,0xf40,unaff_D6w);
  camada_cria(o,p,in,0xfff0,0,0x11,0xb,0x1440,unaff_D6w);
  camada_cria(o,p,in,0,0,0x13,0xd,0x40,unaff_D6w);
  camada_cria(o,p,in,0,0,0x13,0xf,0x540,unaff_D6w);
  camada_cria(o,p,in,0,0x100,0x13,0xf,0xa40,unaff_D6w);
  obj_cria(o,p,in,letras_kof_inicio);
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  uRam0010d936 = 0;
  pOVar2 = spawn_object(o,p,in,cursor_inicio,0x2000);
  pOVar2->pai = o;
  pOVar2->cpu = 0;
  *(u32 *)&pOVar2->field_0xc6 = 0x10a84e;
  pOVar3 = spawn_object(o,p,in,cursor_inicio,0x2000);
  pOVar3->pai = o;
  pOVar3->cpu = 1;
  *(u32 *)&pOVar3->field_0xc6 = 0x10a85f;
  *(Obj **)&pOVar3->field_0x8c = pOVar2;
  *(Obj **)&pOVar2->field_0x8c = pOVar3;
  pcRam00108500 = sel_comeca_a_contar;
  o->acao_a = 0x30;
  o->acao_b = 0x3c;
  *(u8 *)&o->acao_c = 2;
  if (DAT_0010fd82 != '\0') {
    texto_8x8(o,p,in,(void *)0xb3cec);
    tempo_desenha(o,p,in);
  }
  return;
}

/* $027676 */
void sel_monta(Obj *o,Param *p,Entrada *in)

{
  ushort unaff_D6w;
  Obj *pOVar1;
  Obj *pOVar2;
  
  if ((bRam001085ce & 1) == 0) {
    return;
  }
  camada_cria(o,p,in,0xffe0,0,0xf,0xb,0xf40,unaff_D6w);
  camada_cria(o,p,in,0xfff0,0,0x11,0xb,0x1440,unaff_D6w);
  camada_cria(o,p,in,0,0,0x13,0xd,0x40,unaff_D6w);
  camada_cria(o,p,in,0,0,0x13,0xf,0x540,unaff_D6w);
  camada_cria(o,p,in,0,0x100,0x13,0xf,0xa40,unaff_D6w);
  obj_cria(o,p,in,letras_kof_inicio);
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  uRam0010d936 = 0;
  pOVar1 = spawn_object(o,p,in,cursor_inicio,0x2000);
  pOVar1->pai = o;
  pOVar1->cpu = 0;
  *(u32 *)&pOVar1->field_0xc6 = 0x10a84e;
  pOVar2 = spawn_object(o,p,in,cursor_inicio,0x2000);
  pOVar2->pai = o;
  pOVar2->cpu = 1;
  *(u32 *)&pOVar2->field_0xc6 = 0x10a85f;
  *(Obj **)&pOVar2->field_0x8c = pOVar1;
  *(Obj **)&pOVar1->field_0x8c = pOVar2;
  pcRam00108500 = sel_comeca_a_contar;
  o->acao_a = 0x30;
  o->acao_b = 0x3c;
  *(u8 *)&o->acao_c = 2;
  if (DAT_0010fd82 != '\0') {
    texto_8x8(o,p,in,(void *)0xb3cec);
    tempo_desenha(o,p,in);
  }
  return;
}

/* $0277A2 */
void sel_comeca_a_contar(Obj *o,Param *p,Entrada *in)

{
  u8 uVar2;
  ushort uVar1;
  Obj *pOVar4;
  char cVar3;
  
  o->cont_flags = 0;
  uRam0010b184 = 0;
  pcRam00108500 = sel_conta_tempo;
  if (DAT_0010fd82 == '\0') {
    sel_espera_os_dois_lados(o,p,in);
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
      pcRam00108500 = sel_espera_os_dois_lados;
    }
    o->acao_a = uVar1;
  }
  if ((short)o->acao_a < 0) {
    sel_espera_os_dois_lados(o,p,in);
    return;
  }
  tempo_desenha(o,p,in);
  if (*(char *)&o->acao_c != '\0') {
    return;
  }
  o->acao_a = 0x1e;
  pcRam00108500 = sel_saida_pausa_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  obj_cria(o,p,in,grade_sai_parte_f5);
  obj_cria(o,p,in,grade_sai_parte_f4);
  obj_cria(o,p,in,grade_sai_parte_f6);
  obj_cria(o,p,in,grade_sai_parte_f7);
  bRam0010b144 = bRam0010b144 | 1;
  bRam0010b244 = bRam0010b244 | 1;
  bRam0010b344 = bRam0010b344 | 1;
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = sel_saida_grade_branca;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam0010b144 = 1;
  bRam0010b244 = 1;
  bRam0010b344 = 1;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = sel_saida_grade_preta;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  bRam001085ce = bRam001085ce | 4;
  o->acao_a = 10;
  pcRam00108500 = sel_saida_grade_encolhe;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam001085ce = 1;
  texto_apaga(o,p,in);
  texto_8x8(o,p,in,(void *)0xb4d78);
  pOVar4 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar4->pai = o;
  pOVar4->acao_e = 0xb;
  pOVar4->timer_c4 = 0x3c30;
  pOVar4->acao_a = 0xb;
  pOVar4->acao_b = 0x3f;
  pOVar4->acao_c = 0;
  pOVar4->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar4;
  o->rotina = sel_saida_escurece;
  sel_saida_escurece(o,p,in);
  return;
}

/* $0277B2 */
void sel_conta_tempo(Obj *o,Param *p,Entrada *in)

{
  u8 uVar2;
  ushort uVar1;
  Obj *pOVar4;
  char cVar3;
  
  if (DAT_0010fd82 == '\0') {
    sel_espera_os_dois_lados(o,p,in);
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
      pcRam00108500 = sel_espera_os_dois_lados;
    }
    o->acao_a = uVar1;
  }
  if ((short)o->acao_a < 0) {
    sel_espera_os_dois_lados(o,p,in);
    return;
  }
  tempo_desenha(o,p,in);
  if (*(char *)&o->acao_c != '\0') {
    return;
  }
  o->acao_a = 0x1e;
  pcRam00108500 = sel_saida_pausa_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  obj_cria(o,p,in,grade_sai_parte_f5);
  obj_cria(o,p,in,grade_sai_parte_f4);
  obj_cria(o,p,in,grade_sai_parte_f6);
  obj_cria(o,p,in,grade_sai_parte_f7);
  bRam0010b144 = bRam0010b144 | 1;
  bRam0010b244 = bRam0010b244 | 1;
  bRam0010b344 = bRam0010b344 | 1;
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = sel_saida_grade_branca;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam0010b144 = 1;
  bRam0010b244 = 1;
  bRam0010b344 = 1;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = sel_saida_grade_preta;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  bRam001085ce = bRam001085ce | 4;
  o->acao_a = 10;
  pcRam00108500 = sel_saida_grade_encolhe;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam001085ce = 1;
  texto_apaga(o,p,in);
  texto_8x8(o,p,in,(void *)0xb4d78);
  pOVar4 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar4->pai = o;
  pOVar4->acao_e = 0xb;
  pOVar4->timer_c4 = 0x3c30;
  pOVar4->acao_a = 0xb;
  pOVar4->acao_b = 0x3f;
  pOVar4->acao_c = 0;
  pOVar4->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar4;
  o->rotina = sel_saida_escurece;
  sel_saida_escurece(o,p,in);
  return;
}

/* $0277F0 */
void sel_espera_os_dois_lados(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  if (*(char *)&o->acao_c != '\0') {
    return;
  }
  o->acao_a = 0x1e;
  pcRam00108500 = sel_saida_pausa_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  obj_cria(o,p,in,grade_sai_parte_f5);
  obj_cria(o,p,in,grade_sai_parte_f4);
  obj_cria(o,p,in,grade_sai_parte_f6);
  obj_cria(o,p,in,grade_sai_parte_f7);
  bRam0010b144 = bRam0010b144 | 1;
  bRam0010b244 = bRam0010b244 | 1;
  bRam0010b344 = bRam0010b344 | 1;
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = sel_saida_grade_branca;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam0010b144 = 1;
  bRam0010b244 = 1;
  bRam0010b344 = 1;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = sel_saida_grade_preta;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  bRam001085ce = bRam001085ce | 4;
  o->acao_a = 10;
  pcRam00108500 = sel_saida_grade_encolhe;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam001085ce = 1;
  texto_apaga(o,p,in);
  texto_8x8(o,p,in,(void *)0xb4d78);
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 0xb;
  pOVar2->timer_c4 = 0x3c30;
  pOVar2->acao_a = 0xb;
  pOVar2->acao_b = 0x3f;
  pOVar2->acao_c = 0;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = sel_saida_escurece;
  sel_saida_escurece(o,p,in);
  return;
}

/* $027806 */
void sel_saida_pausa_30(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  obj_cria(o,p,in,grade_sai_parte_f5);
  obj_cria(o,p,in,grade_sai_parte_f4);
  obj_cria(o,p,in,grade_sai_parte_f6);
  obj_cria(o,p,in,grade_sai_parte_f7);
  bRam0010b144 = bRam0010b144 | 1;
  bRam0010b244 = bRam0010b244 | 1;
  bRam0010b344 = bRam0010b344 | 1;
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = sel_saida_grade_branca;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam0010b144 = 1;
  bRam0010b244 = 1;
  bRam0010b344 = 1;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = sel_saida_grade_preta;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  bRam001085ce = bRam001085ce | 4;
  o->acao_a = 10;
  pcRam00108500 = sel_saida_grade_encolhe;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam001085ce = 1;
  texto_apaga(o,p,in);
  texto_8x8(o,p,in,(void *)0xb4d78);
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 0xb;
  pOVar2->timer_c4 = 0x3c30;
  pOVar2->acao_a = 0xb;
  pOVar2->acao_b = 0x3f;
  pOVar2->acao_c = 0;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = sel_saida_escurece;
  sel_saida_escurece(o,p,in);
  return;
}

/* $027868 */
void sel_saida_grade_branca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010b144 = 1;
  uRam0010b244 = 1;
  uRam0010b344 = 1;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = sel_saida_grade_preta;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  bRam001085ce = bRam001085ce | 4;
  o->acao_a = 10;
  pcRam00108500 = sel_saida_grade_encolhe;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam001085ce = 1;
  texto_apaga(o,p,in);
  texto_8x8(o,p,in,(void *)0xb4d78);
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 0xb;
  pOVar2->timer_c4 = 0x3c30;
  pOVar2->acao_a = 0xb;
  pOVar2->acao_b = 0x3f;
  pOVar2->acao_c = 0;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = sel_saida_escurece;
  sel_saida_escurece(o,p,in);
  return;
}

/* $0278A4 */
void sel_saida_grade_preta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in);
  bRam001085ce = bRam001085ce | 4;
  o->acao_a = 10;
  pcRam00108500 = sel_saida_grade_encolhe;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam001085ce = 1;
  texto_apaga(o,p,in);
  texto_8x8(o,p,in,(void *)0xb4d78);
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 0xb;
  pOVar2->timer_c4 = 0x3c30;
  pOVar2->acao_a = 0xb;
  pOVar2->acao_b = 0x3f;
  pOVar2->acao_c = 0;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = sel_saida_escurece;
  sel_saida_escurece(o,p,in);
  return;
}

/* $0278D2 */
void sel_saida_grade_encolhe(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam001085ce = 1;
  texto_apaga(o,p,in);
  texto_8x8(o,p,in,(void *)0xb4d78);
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 0xb;
  pOVar2->timer_c4 = 0x3c30;
  pOVar2->acao_a = 0xb;
  pOVar2->acao_b = 0x3f;
  pOVar2->acao_c = 0;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = sel_saida_escurece;
  sel_saida_escurece(o,p,in);
  return;
}

/* $027940 */
void sel_saida_escurece(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    return;
  }
  if ((bRam0010a849 != 5) && ((bRam0010a849 & 1) != 0)) {
    uRam0010b185 = 8;
    uRam0010b184 = 1;
    pcRam00108500 = sel_fim;
    sel_fim(o,p,in);
    return;
  }
  pcRam00108500 = sel_fim;
  return;
}

/* $027984 */
void sel_fim(Obj *o,Param *p,Entrada *in)

{
  uRam0010a84d = 0;
  uRam0010a85e = 0;
  if (cRam0010a849 != '\a') {
    pcRam00108500 = (code *)0x29fd0;
    if (('\x02' < (char)bRam0010a7f2) || ((bRam0010a788 & 4) != 0)) {
      pcRam00108500 = ordem_prepara;
    }
    return;
  }
  play_music(o,p,in,0xe);
  pcRam00108500 = ordem_fim;
  (**(code **)((short)((bRam0010a7f2 & 3) * 4) + 0x2b7ac))();
  return;
}

/* $027A56 */
void sel_fim_modo_7(Obj *o,Param *p,Entrada *in)

{
  if ((bRam0010ebe6 & 0x80) == 0) {
    return;
  }
  uRam0010a84d = 0;
  uRam0010a85e = 0;
  play_music(o,p,in,0xe);
  pcRam00108500 = ordem_fim;
  (**(code **)((short)((bRam0010a7f2 & 3) * 4) + 0x2b7ac))();
  return;
}

/* $0280DA */
void letras_kof_inicio(Obj *o,Param *p,Entrada *in)

{
  bRam0010b644 = bRam0010b644 | 0x40;
  bRam0010b744 = bRam0010b744 | 0x40;
  o->rotina = letras_kof_rolam;
  letras_kof_rolam(o,p,in);
  return;
}

/* $0280EC */
void letras_kof_rolam(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 2;
  o->rotina = letras_kof_espera_2;
  letras_kof_espera_2(o,p,in);
  return;
}

/* $0280F8 */
void letras_kof_espera_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_a = 2;
  sRam0010b5d0 = sRam0010b5d0 + 1;
  sRam0010b6d0 = sRam0010b6d0 + 1;
  letras_kof_rolam(o,p,in);
  return;
}

/* $0281EC */
void grade_sai_parte_f5(Obj *o,Param *p,Entrada *in)

{
  o->acao = 0xf5;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x6d;
  o->rotina = grade_sai_espera;
  grade_sai_espera(o,p,in);
  return;
}

/* $028204 */
void grade_sai_espera(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 4) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = grade_sai_encolhe;
  if ((bRam001085ce & 8) == 0) {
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

/* $028216 */
void grade_sai_encolhe(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->field_0x2e = *(short *)&o->field_0x2e + -0x2010;
  if (o->field_0x2e == -1) {
    *(u16 *)&o->field_0x2e = 0;
    o->rotina = grade_sai_fim;
    obj_mostra_sprite(o,p,in);
    return;
  }
  if ((bRam001085ce & 8) == 0) {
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

/* $02823C */
void grade_sai_fim(Obj *o,Param *p,Entrada *in)

{
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $028242 */
void grade_sai_parte_f4(Obj *o,Param *p,Entrada *in)

{
  o->acao = 0xf4;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x6d;
  o->rotina = grade_sai_espera;
  grade_sai_espera(o,p,in);
  return;
}

/* $02825C */
void grade_sai_parte_f6(Obj *o,Param *p,Entrada *in)

{
  o->acao = 0xf6;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x6d;
  o->rotina = grade_sai_espera;
  grade_sai_espera(o,p,in);
  return;
}

/* $028276 */
void grade_sai_parte_f7(Obj *o,Param *p,Entrada *in)

{
  o->acao = 0xf7;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x69;
  o->rotina = grade_sai_espera;
  grade_sai_espera(o,p,in);
  return;
}

/* $028304 */
void paleta_transicao_cria(Obj *o,Param *p,Entrada *in)

{
  u16 extraout_D1w;
  Obj *pOVar1;
  u32 unaff_A2;
  
  bRam0010a78a = bRam0010a78a & 0xdf;
  pOVar1 = spawn_object(o,p,in,paletas_transicao,0xe500);
  *(u32 *)((int)&pOVar1->ant + 2) = unaff_A2;
  *(Param **)&pOVar1->field_0xe = p;
  *(u16 *)((int)&pOVar1->x + 2) = extraout_D1w;
  *(u16 *)&pOVar1->field_0x1c = extraout_D1w;
  *(u16 *)&pOVar1->field_0x1e = extraout_D1w;
  *(u8 *)&pOVar1->altura = 1;
  *(u8 *)((int)&pOVar1->altura + 1) = 0x1f;
  return;
}

/* $02833C */
void cursor_inicio(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  uint uVar1;
  u16 uVar2;
  u8 *puVar3;
  int extraout_A1;
  
  o->acao_a = 0;
  p_00 = o->pai;
  *(u16 *)&o->field_0x2e = 0xffff;
  o->char_id = 0x28;
  o->camada = 0xffff;
  o->cont_flags = 0;
  *(u16 *)&o->field_0x168 = 0;
  o->field_0x3a = 0x3e;
  *(u16 *)&o->field_0x164 = 0;
  o->acao_e = 0x10;
  o->timer_c4 = -0x25b9;
  puVar3 = (u8 *)0x10a84a;
  uVar2 = 0x7097;
  o->acao = 0;
  if (o->cpu != 0) {
    o->field_0x3a = 0x3f;
    *(u16 *)&o->field_0x164 = 8;
    o->acao = 1;
    o->acao_e = 0x10;
    o->timer_c4 = -0x25a1;
    puVar3 = (u8 *)0x10a85b;
    uVar2 = 0x7397;
  }
  *(u16 *)&o->field_0xae = 0xe20;
  o->field_0xb1 = o->field_0x3a;
  *(u16 *)&o->atacante = 0xffff;
  paletas_carrega_lista(o,(Param *)p_00,in);
  *(u8 **)&o->field_0xc6 = puVar3;
  *(u16 *)&o->vel_x = uVar2;
  if ((bRam0010a7f2 & '\x01' << (o->cpu & 7)) == 0) {
    cpu_inicio(o,(Param *)p_00,in);
    return;
  }
  uVar1 = (uint)(byte)(o->cpu + 2);
  if ((bRam0010ebe7 & '\x01' << (uVar1 & 7)) != 0) {
    cursor_ja_escolhido(o,(Param *)p_00,in);
    return;
  }
  bRam0010ebe6 = bRam0010ebe6 & ~('\x01' << (o->cpu & 7)) & ~('\x01' << (uVar1 & 7));
  puVar3[1] = 0;
  *puVar3 = 0;
  puVar3[3] = 0;
  puVar3[4] = 0xff;
  puVar3[5] = 0xff;
  puVar3[6] = 0xff;
  puVar3[7] = 0;
  puVar3[8] = 0;
  puVar3[9] = 0;
  puVar3[0x10] = 0;
  obj_cria(o,(Param *)p_00,in,letreiro_mode_select_inicio);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  o->rotina = cursor_cria_modo;
  cursor_cria_modo(o,(Param *)p_00,in);
  return;
}

/* $02843A */
void cursor_cria_modo(Obj *o,Param *p,Entrada *in)

{
  int extraout_A1;
  
  if ((o->field_0xcf & 2) == 0) {
    return;
  }
  obj_cria(o,p,in,modo_inicio);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  *(u32 *)(extraout_A1 + 0xc6) = *(u32 *)&o->field_0xc6;
  o->rotina = cursor_cria_retratos;
  cursor_cria_retratos(o,p,in);
  return;
}

/* $028460 */
void cursor_cria_retratos(Obj *o,Param *p,Entrada *in)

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
  obj_cria(o,p,in,retrato_1_inicio);
  *(byte *)(extraout_A1 + 0x170) = o->cpu;
  *(u32 *)(extraout_A1 + 0xc6) = *(u32 *)&o->field_0xc6;
  o->salvo_120 = extraout_A1;
  obj_cria(o,p,in,retrato_2_inicio);
  *(byte *)(extraout_A1_00 + 0x170) = o->cpu;
  *(u32 *)(extraout_A1_00 + 0xc6) = *(u32 *)&o->field_0xc6;
  *(int *)&o->timer_124 = extraout_A1_00;
  obj_cria(o,p,in,retrato_3_inicio);
  *(byte *)(extraout_A1_01 + 0x170) = o->cpu;
  *(u32 *)(extraout_A1_01 + 0xc6) = *(u32 *)&o->field_0xc6;
  *(int *)&o->field_0x128 = extraout_A1_01;
  o->rotina = cursor_le_controle;
  return;
}

/* $0284C0 */
void cursor_le_controle(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  u16 uVar2;
  byte bVar3;
  byte bVar4;
  char cVar5;
  short sVar6;
  short extraout_D0w;
  ushort uVar7;
  uint uVar8;
  uint extraout_D1;
  byte bVar9;
  u32 unaff_D7;
  short sVar10;
  int iVar11;
  u8 *puVar12;
  char *extraout_A0;
  char *pcVar13;
  u8 *puVar14;
  int extraout_A1;
  
  bVar9 = DAT_0010fd97;
  if (o->cpu != 0) {
    bVar9 = DAT_0010fd9d;
  }
  pOVar1 = o->pai;
  if ((short)pOVar1->acao_a < 0) {
    bVar9 = 0x10;
  }
  uVar8 = (uint)(byte)(o->cpu + 4);
  if ((bRam0010ebe7 & '\x01' << (uVar8 & 7)) == 0) {
    if ((bVar9 & 0x10) != 0) {
      bRam0010ebe7 = bRam0010ebe7 | '\x01' << (uVar8 & 7);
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
    sVar10._0_1_ = o->est0;
    sVar10._1_1_ = o->est1;
    if (sVar10 == 0x26) {
      **(char **)&o->field_0xc6 = (*(char **)&o->field_0xc6)[3] + '\x02';
      bRam0010ebe6 = bRam0010ebe6 | '\x01' << (o->cpu & 7);
      o->field_0xce = o->field_0xce | 0x80;
      o->field_0x174 = bVar9 & 0xf0;
      o->acao_a = 0x1e;
      o->rotina = sorteio_espera_30;
      sorteio_espera_30(o,(Param *)pOVar1,in);
      return;
    }
    pcVar13 = *(char **)&o->field_0xc6;
    bVar3 = pcVar13[3];
    bVar4 = o->est1;
    uVar8 = (uint)bVar4;
    if (bVar4 == pcVar13[4]) {
      return;
    }
    if (bVar4 == pcVar13[5]) {
      return;
    }
    uVar7 = (ushort)bVar3;
    pcVar13[(short)uVar7 + 4] = bVar4;
    sVar6._0_1_ = o->est0;
    sVar6._1_1_ = o->est1;
    if ((sVar6 != 0x26) &&
       (((((bVar4 == 0 || (bVar4 == 0x15)) || (bVar4 == 0x16)) || ((bVar4 == 0x17 || (bVar4 == 3))))
        || ((((bVar4 == 4 || ((bVar4 == 5 || (bVar4 == 6)))) || (bVar4 == 7)) ||
            ((((bVar4 == 8 || (bVar4 == 0x1a)) || (bVar4 == 0x10)) ||
             ((DAT_0010fd82 == '\0' && (bVar4 == 0x24)))))))))) {
      if (((bRam0010a849 != 6) || ((bRam0010a7f2 & '\x01' << (o->cpu & 7)) != 0)) &&
         ((CONCAT31((int3)((uint)unaff_D7 >> 8),DAT_0010fdac) &
          1 << ((byte)(o->cpu * '\x02') & 0x1f)) != 0)) {
        pcVar13[0x10] = pcVar13[0x10] | '\x01' << (bVar3 & 7);
      }
    }
    pcVar13[3] = pcVar13[3] + '\x01';
    if (pcVar13[3] == '\x03') {
      o->field_0xce = o->field_0xce & 0x7f;
    }
    pcVar13[(short)uVar7 + 7] = '\0';
    if ((((bVar9 & 0x10) == 0) && (pcVar13[(short)uVar7 + 7] = '\x01', (bVar9 & 0x20) == 0)) &&
       (pcVar13[(short)uVar7 + 7] = '\x02', (bVar9 & 0x40) == 0)) {
      pcVar13[(short)uVar7 + 7] = '\x03';
    }
    if ((((bRam0010a849 & 1) != 0) && (bRam0010a849 != 7)) && (bRam0010a849 != 6)) {
      if ((bRam0010a7f2 & '\x01' << (*(byte *)(*(int *)&o->field_0x8c + 0x170) & 7)) != 0) {
        cVar5 = pcVar13[(short)uVar7 + 7];
        iVar11 = *(int *)(*(int *)&o->field_0x8c + 0xc6);
        sVar10 = 2;
        do {
          if (((char)uVar8 == *(char *)(iVar11 + 4 + (int)sVar10)) &&
             (cVar5 == *(char *)(iVar11 + 7 + (int)sVar10))) {
            cor_evita_repetida(o,(Param *)pOVar1,in);
            uVar8 = extraout_D1;
            iVar11 = extraout_A1;
          }
          sVar10 = sVar10 + -1;
        } while (sVar10 != -1);
      }
      *(Rotina **)&o->field_0x36 = o->rotina;
      o->acao_a = 4;
      o->rotina = cursor_pisca;
      cursor_pisca(o,(Param *)pOVar1,in);
      return;
    }
    bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
    pcVar13[5] = pcVar13[4];
    pcVar13[6] = pcVar13[4];
    pcVar13[10] = '\0';
    pcVar13[0xb] = '\0';
    pcVar13[0xc] = '\0';
    if (bRam0010a849 == 7) {
      pcVar13[8] = pcVar13[7];
      pcVar13[9] = pcVar13[7];
    }
    pcVar13[3] = '\x03';
    pOVar1 = o->pai;
    *(u8 *)((int)&o->vel_empurrao + 2) = 0;
    bVar9 = *(byte *)(*(int *)&o->field_0x8c + 0x170);
    if ((((bRam0010a7f2 & '\x01' << (bVar9 & 7)) != 0) &&
        ((bRam0010ebe7 & '\x01' << ((byte)(bVar9 + 2) & 7)) != 0)) &&
       ((iVar11 = *(int *)(*(int *)&o->field_0x8c + 0xc6), pcVar13[4] == *(char *)(iVar11 + 4) &&
        (pcVar13[7] == *(char *)(iVar11 + 7))))) {
      cor_evita_repetida(o,(Param *)pOVar1,in);
      pcVar13 = extraout_A0;
    }
    *(char *)&pOVar1->acao_c = *(char *)&pOVar1->acao_c + -1;
    bVar9 = (byte)pcVar13[4] / 3;
    if ((0xb < bVar9) && (bVar9 = 0xe, *pcVar13 != '\x02')) {
      *pcVar13 = '\x01';
    }
    pcVar13[1] = bVar9;
    *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
    *(u32 *)&o->field_0x56 = uRam000b444a;
    *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
    texto_8x8(o,(Param *)pOVar1,in,&o->vel_x);
    if (bRam0010a849 == 7) {
      limpa_fix(o,(Param *)pOVar1,in);
    }
    o->rotina = cursor_parado;
    cursor_parado(o,(Param *)pOVar1,in);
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
    grade_lutador_sob_o_cursor(o,(Param *)pOVar1,in);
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
      puVar14 = (u8 *)((int)&o->vel_x + 2);
      do {
        *puVar14 = *puVar12;
        sVar10 = sVar10 + -1;
        puVar12 = puVar12 + 1;
        puVar14 = puVar14 + 1;
      } while (sVar10 != -1);
      *(u16 *)&o->x = *(u16 *)((short)(extraout_D0w * 2) + 0xb44c0);
      *(u16 *)&o->field_0x1c = *(u16 *)((short)(extraout_D0w * 2) + 0xb450e);
      texto_8x8(o,(Param *)pOVar1,in,&o->vel_x);
      obj_mostra_sprite(o,(Param *)pOVar1,in);
      return;
    }
  } while( true );
}

/* $0286E4 */
void grade_lutador_sob_o_cursor(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $028878 */
void cursor_pisca(Obj *o,Param *p,Entrada *in)

{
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
        cursor_terminou(o,p,in);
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
        grade_lutador_sob_o_cursor(o,p,in);
        if (((char)extraout_D0w != *(char *)(*(int *)&o->field_0xc6 + 4)) &&
           ((char)extraout_D0w != *(char *)(*(int *)&o->field_0xc6 + 5))) {
          *(u16 *)&o->x = *(u16 *)((short)(extraout_D0w * 2) + 0xb44c0);
          *(u16 *)&o->field_0x1c = *(u16 *)((short)(extraout_D0w * 2) + 0xb450e);
          obj_mostra_sprite(o,p,in);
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
  paletas_soma_brilho(o,p,in);
  obj_mostra_sprite(o,p,in);
  return;
}

/* $02892A */
void cor_evita_repetida(Obj *o,Param *p,Entrada *in)

{
  uint in_D0;
  short sVar1;
  char cVar2;
  char cVar3;
  char unaff_D4b;
  uint unaff_D7;
  int in_A0;
  int in_A1;
  
  sVar1 = (short)in_D0;
  if ((((*(char *)(in_A0 + 4 + (int)sVar1) == '\x15') ||
       (*(char *)(in_A0 + 4 + (int)sVar1) == '\x16')) ||
      (*(char *)(in_A0 + 4 + (int)sVar1) == '\x17')) || (*(char *)(in_A0 + 4 + (int)sVar1) == '$'))
  {
    cVar2 = '\0';
    if ((*(byte *)(in_A0 + 0x10) & '\x01' << (in_D0 & 7)) != 0) {
      cVar2 = -1;
    }
    cVar3 = '\0';
    if ((*(byte *)(in_A1 + 0x10) & '\x01' << (unaff_D7 & 7)) != 0) {
      cVar3 = -1;
    }
    if (cVar3 != cVar2) {
      return;
    }
  }
  *(byte *)(in_A0 + 7 + (int)sVar1) = unaff_D4b + 1U & 3;
  return;
}

/* $0289AE */
void sorteio_espera_30(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    sorteio_escolhe_um(o,p,in);
    return;
  }
  return;
}

/* $0289B8 */
void sorteio_escolhe_um(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  byte bVar1;
  ushort uVar2;
  uint extraout_D1;
  char cVar4;
  uint uVar3;
  byte bVar5;
  short sVar6;
  u32 unaff_D7;
  char *extraout_A0;
  char *pcVar7;
  int extraout_A1;
  int iVar8;
  
  pcVar7 = *(char **)&o->field_0xc6;
  bVar5 = pcVar7[3];
  uVar3 = (uint)*(byte *)(*(int *)(o->empurrao + (short)(ushort)(byte)(bVar5 << 2) + 0x7c) + 0xd8);
  while ((cVar4 = (char)uVar3, cVar4 == pcVar7[4] || (cVar4 == pcVar7[5]))) {
    uVar3 = (uint)(byte)(cVar4 + 1U);
    if ('%' < (char)(cVar4 + 1U)) {
      uVar3 = 0;
    }
  }
  o->acao_a = 0x14;
  o->rotina = sorteio_espera_20;
  bVar1 = o->field_0x174;
  play_sound(o,p,in,0x1d);
  uVar2 = (ushort)bVar5;
  pcVar7[(short)uVar2 + 4] = cVar4;
  sVar6._0_1_ = o->est0;
  sVar6._1_1_ = o->est1;
  if ((sVar6 != 0x26) &&
     (((((((cVar4 == '\0' || (cVar4 == '\x15')) || (cVar4 == '\x16')) ||
         ((cVar4 == '\x17' || (cVar4 == '\x03')))) || (cVar4 == '\x04')) ||
       (((cVar4 == '\x05' || (cVar4 == '\x06')) ||
        ((cVar4 == '\a' || (((cVar4 == '\b' || (cVar4 == '\x1a')) || (cVar4 == '\x10')))))))) ||
      ((DAT_0010fd82 == '\0' && (cVar4 == '$')))))) {
    if (((bRam0010a849 != 6) || ((bRam0010a7f2 & '\x01' << (o->cpu & 7)) != 0)) &&
       ((CONCAT31((int3)((uint)unaff_D7 >> 8),DAT_0010fdac) & 1 << ((byte)(o->cpu * '\x02') & 0x1f))
        != 0)) {
      pcVar7[0x10] = pcVar7[0x10] | '\x01' << (bVar5 & 7);
    }
  }
  pcVar7[3] = pcVar7[3] + '\x01';
  if (pcVar7[3] == '\x03') {
    o->field_0xce = o->field_0xce & 0x7f;
  }
  pcVar7[(short)uVar2 + 7] = '\0';
  if ((((bVar1 & 0x10) == 0) && (pcVar7[(short)uVar2 + 7] = '\x01', (bVar1 & 0x20) == 0)) &&
     (pcVar7[(short)uVar2 + 7] = '\x02', (bVar1 & 0x40) == 0)) {
    pcVar7[(short)uVar2 + 7] = '\x03';
  }
  if ((((bRam0010a849 & 1) != 0) && (bRam0010a849 != 7)) && (bRam0010a849 != 6)) {
    if ((bRam0010a7f2 & '\x01' << (*(byte *)(*(int *)&o->field_0x8c + 0x170) & 7)) != 0) {
      cVar4 = pcVar7[(short)uVar2 + 7];
      iVar8 = *(int *)(*(int *)&o->field_0x8c + 0xc6);
      sVar6 = 2;
      do {
        if (((char)uVar3 == *(char *)(iVar8 + 4 + (int)sVar6)) &&
           (cVar4 == *(char *)(iVar8 + 7 + (int)sVar6))) {
          cor_evita_repetida(o,p,in);
          uVar3 = extraout_D1;
          iVar8 = extraout_A1;
        }
        sVar6 = sVar6 + -1;
      } while (sVar6 != -1);
    }
    *(Rotina **)&o->field_0x36 = o->rotina;
    o->acao_a = 4;
    o->rotina = cursor_pisca;
    cursor_pisca(o,p,in);
    return;
  }
  bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
  pcVar7[5] = pcVar7[4];
  pcVar7[6] = pcVar7[4];
  pcVar7[10] = '\0';
  pcVar7[0xb] = '\0';
  pcVar7[0xc] = '\0';
  if (bRam0010a849 == 7) {
    pcVar7[8] = pcVar7[7];
    pcVar7[9] = pcVar7[7];
  }
  pcVar7[3] = '\x03';
  p_00 = o->pai;
  *(u8 *)((int)&o->vel_empurrao + 2) = 0;
  bVar5 = *(byte *)(*(int *)&o->field_0x8c + 0x170);
  if ((((bRam0010a7f2 & '\x01' << (bVar5 & 7)) != 0) &&
      ((bRam0010ebe7 & '\x01' << ((byte)(bVar5 + 2) & 7)) != 0)) &&
     ((iVar8 = *(int *)(*(int *)&o->field_0x8c + 0xc6), pcVar7[4] == *(char *)(iVar8 + 4) &&
      (pcVar7[7] == *(char *)(iVar8 + 7))))) {
    cor_evita_repetida(o,(Param *)p_00,in);
    pcVar7 = extraout_A0;
  }
  *(char *)&p_00->acao_c = *(char *)&p_00->acao_c + -1;
  bVar5 = (byte)pcVar7[4] / 3;
  if ((0xb < bVar5) && (bVar5 = 0xe, *pcVar7 != '\x02')) {
    *pcVar7 = '\x01';
  }
  pcVar7[1] = bVar5;
  *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
  *(u32 *)&o->field_0x56 = uRam000b444a;
  *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
  texto_8x8(o,(Param *)p_00,in,&o->vel_x);
  if (bRam0010a849 == 7) {
    limpa_fix(o,(Param *)p_00,in);
  }
  o->rotina = cursor_parado;
  cursor_parado(o,(Param *)p_00,in);
  return;
}

/* $028A12 */
void sorteio_espera_20(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = sorteio_escolhe_um;
  return;
}

/* $028A24 */
void cursor_ja_escolhido(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  int iVar1;
  byte bVar2;
  char *extraout_A0;
  char *pcVar3;
  
  pcVar3 = *(char **)&o->field_0xc6;
  if ((((bRam0010a849 & 1) != 0) && (bRam0010a849 != 6)) && (bRam0010a849 != 7)) {
    pcVar3[3] = '\x03';
    cursor_terminou(o,p,in);
    return;
  }
  bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
  pcVar3[5] = pcVar3[4];
  pcVar3[6] = pcVar3[4];
  pcVar3[10] = '\0';
  pcVar3[0xb] = '\0';
  pcVar3[0xc] = '\0';
  if (bRam0010a849 == 7) {
    pcVar3[8] = pcVar3[7];
    pcVar3[9] = pcVar3[7];
  }
  pcVar3[3] = '\x03';
  p_00 = o->pai;
  *(u8 *)((int)&o->vel_empurrao + 2) = 0;
  bVar2 = *(byte *)(*(int *)&o->field_0x8c + 0x170);
  if ((((bRam0010a7f2 & '\x01' << (bVar2 & 7)) != 0) &&
      ((bRam0010ebe7 & '\x01' << ((byte)(bVar2 + 2) & 7)) != 0)) &&
     ((iVar1 = *(int *)(*(int *)&o->field_0x8c + 0xc6), pcVar3[4] == *(char *)(iVar1 + 4) &&
      (pcVar3[7] == *(char *)(iVar1 + 7))))) {
    cor_evita_repetida(o,(Param *)p_00,in);
    pcVar3 = extraout_A0;
  }
  *(char *)&p_00->acao_c = *(char *)&p_00->acao_c + -1;
  bVar2 = (byte)pcVar3[4] / 3;
  if ((0xb < bVar2) && (bVar2 = 0xe, *pcVar3 != '\x02')) {
    *pcVar3 = '\x01';
  }
  pcVar3[1] = bVar2;
  *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
  *(u32 *)&o->field_0x56 = uRam000b444a;
  *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
  texto_8x8(o,(Param *)p_00,in,&o->vel_x);
  if (bRam0010a849 == 7) {
    limpa_fix(o,(Param *)p_00,in);
  }
  o->rotina = cursor_parado;
  cursor_parado(o,(Param *)p_00,in);
  return;
}

/* $028B2A */
void cursor_parado(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $028B2C */
void cursor_terminou(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  int iVar1;
  
  *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
  *(u32 *)&o->field_0x56 = uRam000b444a;
  *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
  texto_8x8(o,p,in,&o->vel_x);
  bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
  p_00 = o->pai;
  *(char *)&p_00->acao_c = *(char *)&p_00->acao_c + -1;
  iVar1 = *(int *)&o->field_0xc6;
  *(u8 *)(iVar1 + 10) = 0;
  *(u8 *)(iVar1 + 0xb) = 1;
  *(u8 *)(iVar1 + 0xc) = 2;
  time_reconhece(o,(Param *)p_00,in);
  o->rotina = cursor_parado_2;
  cursor_parado_2(o,(Param *)p_00,in);
  return;
}

/* $028B80 */
void cursor_parado_2(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $028B82 */
/* WARNING: Removing unreachable block (ram,0x00028bca) */
/* WARNING: Removing unreachable block (ram,0x00028bd0) */
/* WARNING: Removing unreachable block (ram,0x00028bdc) */
/* WARNING: Removing unreachable block (ram,0x00028be0) */


void time_reconhece(Obj *o,Param *p,Entrada *in)

{
  char extraout_D1b;
  char *extraout_A0;
  
  do {
    time_conta_se_pertence(o,p,in);
    time_conta_se_pertence(o,p,in);
    time_conta_se_pertence(o,p,in);
  } while ((char)(extraout_D1b + '\x01') < '\'');
  if (*extraout_A0 < '\x02') {
    *extraout_A0 = '\x01';
  }
  extraout_A0[1] = '\x0e';
  return;
}

/* $028BE6 */
void time_conta_se_pertence(Obj *o,Param *p,Entrada *in)

{
  char in_D0b;
  char unaff_D2b;
  char unaff_D3b;
  char unaff_D4b;
  
  if (((in_D0b != unaff_D2b) && (in_D0b != unaff_D3b)) && (in_D0b != unaff_D4b)) {
    return;
  }
  return;
}

/* $028CB0 */
void retrato_3_inicio(Obj *o,Param *p,Entrada *in)

{
  if (((bRam0010a849 & 1) != 0) && (bRam0010a849 != 6)) {
    *(u8 *)&o->acao_a = 2;
    *(u16 *)&o->x = 0x60;
    if (o->cpu != 0) {
      *(u16 *)&o->x = 0xe0;
    }
    *(u16 *)&o->field_0x1c = 0xc6;
    o->field_0x3a = o->cpu + 0x4c;
    o->rotina = retrato_segue_o_cursor;
    retrato_segue_o_cursor(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $028CE6 */
void retrato_2_inicio(Obj *o,Param *p,Entrada *in)

{
  if (((bRam0010a849 & 1) != 0) && (bRam0010a849 != 6)) {
    *(u8 *)&o->acao_a = 1;
    *(u16 *)&o->x = 0x40;
    if (o->cpu != 0) {
      *(u16 *)&o->x = 0x100;
    }
    *(u16 *)&o->field_0x1c = 0xc6;
    o->field_0x3a = o->cpu + 0x4a;
    o->rotina = retrato_segue_o_cursor;
    retrato_segue_o_cursor(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $028D1E */
void retrato_1_inicio(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x20;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0x120;
  }
  *(u16 *)&o->field_0x1c = 0xc6;
  o->field_0x3a = o->cpu + 0x48;
  o->rotina = retrato_segue_o_cursor;
  retrato_segue_o_cursor(o,p,in);
  return;
}

/* $028D4C */
void retrato_segue_o_cursor(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  char *pcVar2;
  ushort uVar3;
  uint extraout_D0;
  char cVar5;
  uint uVar4;
  
  pOVar1 = o->pai;
  if (((pOVar1->field_0xce & 0xc0) == 0) &&
     ((pOVar1->field_0xce & '\x01' << ((byte)(*(char *)&o->acao_a + 3) & 7)) == 0)) {
    return;
  }
  if (*(char *)(*(int *)&o->field_0xc6 + 3) <= *(char *)&o->acao_a) {
    if ((char)*(u16 *)
               (*(int *)((short)(*(short *)&pOVar1->field_0x168 << 2) + 0xb4452) +
               (int)(short)(*(short *)&pOVar1->field_0x164 * 2)) == '&') {
      if ((char)o->acao_d < '\x02') {
        pcVar2 = (char *)((int)&o->acao_d + 1);
        *pcVar2 = *pcVar2 + '\x01';
      }
      else {
        play_sound(o,p,in,0x1c);
        sorteia_ate(o,p,in);
        uVar4 = extraout_D0;
        while ((cVar5 = (char)uVar4, cVar5 == *(char *)(*(int *)&o->field_0xc6 + 4) ||
               (cVar5 == *(char *)(*(int *)&o->field_0xc6 + 5)))) {
          uVar3 = (short)uVar4 + 1;
          uVar4 = (uint)uVar3;
          if ('%' < (char)uVar3) {
            uVar4 = 0;
          }
        }
        *(char *)&o->acao_d = cVar5;
        *(u8 *)((int)&o->acao_d + 1) = 0;
      }
    }
    retrato_troca_lutador(o,p,in);
    obj_mostra_sprite(o,p,in);
    return;
  }
  retrato_troca_lutador(o,p,in);
  *(ushort *)&o->field_0xca = o->acao_c;
  o->field_0xcd = o->field_0x3a;
  *(u16 *)&o->field_0xce = 0xffff;
  o->rotina = retrato_pisca;
  o->acao_a = 0xc;
  *(u8 *)&o->acao_b = 0;
  if (*(char *)&o->acao_b == '\0') {
    uRam0010d92e = 0xffc1;
    *(byte *)&o->acao_b = *(byte *)&o->acao_b | 1;
  }
  else {
    *(u8 *)&o->acao_b = 0;
    uRam0010d92e = 0;
  }
  paletas_soma_brilho(o,p,in);
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if (-1 < (short)uVar3) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = retrato_escurece;
  retrato_escurece(o,p,in);
  return;
}

/* $028DFE */
void retrato_troca_lutador(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  short in_D0w;
  char cVar2;
  ushort uVar3;
  
  uVar3 = in_D0w + 0xdfa;
  uVar1 = in_D0w + 0x13;
  o->acao_b = uVar1;
  cVar2 = (char)uVar1;
  if (cVar2 == '9') {
    uVar3 = 0xdf1;
  }
  else if (cVar2 == ':') {
    uVar3 = 0xdf2;
  }
  else if (cVar2 == ';') {
    uVar3 = 0xdf3;
  }
  else if (cVar2 == '<') {
    uVar3 = 0xdf6;
  }
  o->acao_c = uVar3;
  o->acao = uVar1;
  paletas_carrega_seguidas(o,p,in);
  return;
}

/* $028F38 */
void retrato_pisca(Obj *o,Param *p,Entrada *in)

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
  o->rotina = retrato_escurece;
  retrato_escurece(o,p,in);
  return;
}

/* $028F6E */
void retrato_escurece(Obj *o,Param *p,Entrada *in)

{
  uRam0010d92e = 0x18;
  paletas_soma_brilho(o,p,in);
  o->rotina = retrato_espera_saida;
  retrato_espera_saida(o,p,in);
  return;
}

/* $028F84 */
void retrato_espera_saida(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 4) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->acao_a = o->acao_a * 8 + 10;
  o->rotina = retrato_sai_espera;
  retrato_sai_espera(o,p,in);
  return;
}

/* $028FA2 */
void retrato_sai_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->rotina = retrato_sai_desliza;
  o->acao_a = 7;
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

/* $028FB8 */
void retrato_sai_desliza(Obj *o,Param *p,Entrada *in)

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

/* $028FDA */
void letreiro_mode_select_inicio(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 3;
  o->rotina = letreiro_espera;
  letreiro_espera(o,p,in);
  return;
}

/* $028FE6 */
void letreiro_espera(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  byte bVar2;
  ushort uVar3;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if (-1 < (short)uVar3) {
    return;
  }
  o->acao = 4;
  *(u16 *)&o->field_0x1c = 0xb7;
  bVar2 = o->cpu + 0x42;
  o->field_0x3a = bVar2;
  o->acao_e = 0xe21;
  o->timer_c4 = (ushort)bVar2;
  *(u16 *)&o->field_0xc6 = 0xffff;
  paletas_carrega_lista(o,p,in);
  if ((bRam0010ebe7 & '\x01' << ((byte)(o->cpu + 4) & 7)) != 0) {
    puVar1 = &o->pai->field_0xcf;
    *puVar1 = *puVar1 | 2;
    *(u16 *)&o->x = 0x46;
    if (o->cpu != 0) {
      *(u16 *)&o->x = 0xf6;
    }
    o->acao = 5;
    o->rotina = letreiro_player_select_mostra;
    o->acao_a = 0xe;
    uVar3 = o->acao_a - 1;
    o->acao_a = uVar3;
    if (-1 < (short)uVar3) {
      obj_mostra_sprite(o,p,in);
      return;
    }
    puVar1 = &o->pai->field_0xce;
    *puVar1 = *puVar1 | 8;
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  o->rotina = letreiro_mode_select_mostra;
  o->acao_a = 0xe;
  *(u16 *)&o->x = 0x40;
  if (o->cpu == 0) {
    letreiro_mode_select_mostra(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0xff;
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if (-1 < (short)uVar3) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  puVar1 = &o->pai->field_0xcf;
  *puVar1 = *puVar1 | 2;
  o->rotina = letreiro_espera_modo;
  letreiro_espera_modo(o,p,in);
  return;
}

/* $02904E */
void letreiro_mode_select_mostra(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  ushort uVar2;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  puVar1 = &o->pai->field_0xcf;
  *puVar1 = *puVar1 | 2;
  o->rotina = letreiro_espera_modo;
  letreiro_espera_modo(o,p,in);
  return;
}

/* $029068 */
void letreiro_espera_modo(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  ushort uVar2;
  
  if ((o->pai->field_0xcf & 4) == 0) {
    return;
  }
  puVar1 = &o->pai->field_0xcf;
  *puVar1 = *puVar1 | 2;
  *(u16 *)&o->x = 0x46;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0xf6;
  }
  o->acao = 5;
  o->rotina = letreiro_player_select_mostra;
  o->acao_a = 0xe;
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  puVar1 = &o->pai->field_0xce;
  *puVar1 = *puVar1 | 8;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $0290A4 */
void letreiro_player_select_mostra(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  ushort uVar2;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  puVar1 = &o->pai->field_0xce;
  *puVar1 = *puVar1 | 8;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $0290BE */
void modo_inicio(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  u32 uVar2;
  short *psVar3;
  u8 *puVar4;
  u16 uVar5;
  
  o->acao = 0xf;
  *(u16 *)&o->field_0x1c = 0xa6;
  if ((bRam0010ebe7 & '\x01' << ((byte)(o->cpu + 4) & 7)) != 0) {
    pOVar1 = o->pai;
    puVar4 = &pOVar1->field_0xce;
    *puVar4 = *puVar4 | 1;
    *(u8 *)&o->acao_b = *(u8 *)(*(int *)&pOVar1->field_0xc6 + 2);
    puVar4 = &o->pai->field_0xcf;
    *puVar4 = *puVar4 | 4;
    uVar5 = 0x7055;
    if (o->cpu != 0) {
      uVar5 = 0x7455;
    }
    *(u16 *)&o->vel_x = uVar5;
    *(u32 *)((int)&o->vel_x + 2) = uRam000b4d6c;
    *(u32 *)&o->field_0x56 = uRam000b4d70;
    *(u32 *)((int)&o->vel_y + 2) = uRam000b4d74;
    *(u8 *)((int)&o->vel_x + 2) = 0x36;
    if (*(char *)&o->acao_b != '\0') {
      psVar3 = (short *)((int)&o->vel_x + 2);
      *psVar3 = *psVar3 + -0x5fb0;
      *(int *)&o->freio_x = *(int *)&o->freio_x + 0x50505000;
      o->vel_y = o->vel_y + 0x505050;
      *(char *)&o->gravidade = *(char *)&o->gravidade + 'P';
    }
    texto_8x8(o,p,in,&o->vel_x);
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  o->acao_e = 0xe2e;
  o->timer_c4 = 0x40;
  *(u16 *)&o->field_0xc6 = 0xffff;
  o->field_0x3a = 0x40;
  *(u16 *)&o->x = 0xffdc;
  o->acao_a = 4;
  if (o->cpu != 0) {
    o->field_0x3a = 0x41;
    o->timer_c4 = 0x41;
    *(u16 *)&o->x = 0x164;
  }
  paletas_carrega_lista(o,p,in);
  *(u16 *)&o->field_0xca = 0xe2f;
  *(short *)&o->field_0xcc = o->timer_c4;
  *(u16 *)&o->field_0xce = *(u16 *)&o->field_0xc6;
  o->est0 = 0xe;
  o->est1 = 0x25;
  uVar2 = *(u32 *)&o->timer_c4;
  o->est2 = (char)((uint)uVar2 >> 0x18);
  o->est3 = (char)((uint)uVar2 >> 0x10);
  o->est4 = (char)((uint)uVar2 >> 8);
  o->est5 = (char)uVar2;
  o->acao_a = 7;
  o->rotina = modo_entra;
  modo_entra(o,p,in);
  return;
}

/* $029158 */
void modo_entra(Obj *o,Param *p,Entrada *in)

{
  short *psVar1;
  u8 *puVar2;
  ushort uVar3;
  u16 uVar4;
  
  *(short *)&o->x = *(short *)&o->x + 0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + -0x20;
  }
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if (-1 < (short)uVar3) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0x3e;
  if (o->cpu != 0) {
    *(u16 *)&o->x = 0x100;
  }
  o->rotina = modo_espera_escolha;
  puVar2 = &o->pai->field_0xce;
  *puVar2 = *puVar2 | 1;
  o->acao_a = 4;
  if ((bRam0010ebe7 & '\x01' << ((byte)(o->cpu + 4) & 7)) != 0) {
    o->rotina = modo_sai;
    o->acao_a = 7;
    *(short *)&o->x = *(short *)&o->x + -0x10;
    if (o->cpu != 0) {
      *(short *)&o->x = *(short *)&o->x + 0x20;
    }
    uVar3 = o->acao_a - 1;
    o->acao_a = uVar3;
    if (-1 < (short)uVar3) {
      obj_mostra_sprite(o,p,in);
      return;
    }
    puVar2 = &o->pai->field_0xcf;
    *puVar2 = *puVar2 | 4;
    uVar4 = 0x7055;
    if (o->cpu != 0) {
      uVar4 = 0x7455;
    }
    *(u16 *)&o->vel_x = uVar4;
    *(u32 *)((int)&o->vel_x + 2) = uRam000b4d6c;
    *(u32 *)&o->field_0x56 = uRam000b4d70;
    *(u32 *)((int)&o->vel_y + 2) = uRam000b4d74;
    *(u8 *)((int)&o->vel_x + 2) = 0x36;
    if (*(char *)&o->acao_b != '\0') {
      psVar1 = (short *)((int)&o->vel_x + 2);
      *psVar1 = *psVar1 + -0x5fb0;
      *(int *)&o->freio_x = *(int *)&o->freio_x + 0x50505000;
      o->vel_y = o->vel_y + 0x505050;
      *(char *)&o->gravidade = *(char *)&o->gravidade + 'P';
    }
    texto_8x8(o,p,in,&o->vel_x);
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  if ((o->pai->field_0xce & 2) != 0) {
    o->acao = 0x10;
    paleta_transicao_cria(o,(Param *)&o->field_0xca,in);
    o->acao_a = 8;
    o->rotina = modo_vira_extra;
    modo_vira_extra(o,(Param *)&o->field_0xca,in);
    return;
  }
  if ((o->pai->field_0xce & 4) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->acao = 0xf;
  paleta_transicao_cria(o,(Param *)&o->acao_e,in);
  o->acao_a = 8;
  o->rotina = modo_vira_advanced;
  modo_vira_advanced(o,(Param *)&o->acao_e,in);
  return;
}

/* $02919C */
void modo_espera_escolha(Obj *o,Param *p,Entrada *in)

{
  short *psVar1;
  u8 *puVar2;
  ushort uVar3;
  u16 uVar4;
  
  if ((bRam0010ebe7 & '\x01' << ((byte)(o->cpu + 4) & 7)) != 0) {
    o->rotina = modo_sai;
    o->acao_a = 7;
    *(short *)&o->x = *(short *)&o->x + -0x10;
    if (o->cpu != 0) {
      *(short *)&o->x = *(short *)&o->x + 0x20;
    }
    uVar3 = o->acao_a - 1;
    o->acao_a = uVar3;
    if (-1 < (short)uVar3) {
      obj_mostra_sprite(o,p,in);
      return;
    }
    puVar2 = &o->pai->field_0xcf;
    *puVar2 = *puVar2 | 4;
    uVar4 = 0x7055;
    if (o->cpu != 0) {
      uVar4 = 0x7455;
    }
    *(u16 *)&o->vel_x = uVar4;
    *(u32 *)((int)&o->vel_x + 2) = uRam000b4d6c;
    *(u32 *)&o->field_0x56 = uRam000b4d70;
    *(u32 *)((int)&o->vel_y + 2) = uRam000b4d74;
    *(u8 *)((int)&o->vel_x + 2) = 0x36;
    if (*(char *)&o->acao_b != '\0') {
      psVar1 = (short *)((int)&o->vel_x + 2);
      *psVar1 = *psVar1 + -0x5fb0;
      *(int *)&o->freio_x = *(int *)&o->freio_x + 0x50505000;
      o->vel_y = o->vel_y + 0x505050;
      *(char *)&o->gravidade = *(char *)&o->gravidade + 'P';
    }
    texto_8x8(o,p,in,&o->vel_x);
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  if ((o->pai->field_0xce & 2) != 0) {
    o->acao = 0x10;
    paleta_transicao_cria(o,(Param *)&o->field_0xca,in);
    o->acao_a = 8;
    o->rotina = modo_vira_extra;
    modo_vira_extra(o,(Param *)&o->field_0xca,in);
    return;
  }
  if ((o->pai->field_0xce & 4) == 0) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  o->acao = 0xf;
  paleta_transicao_cria(o,(Param *)&o->acao_e,in);
  o->acao_a = 8;
  o->rotina = modo_vira_advanced;
  modo_vira_advanced(o,(Param *)&o->acao_e,in);
  return;
}

/* $0291B6 */
void modo_sai(Obj *o,Param *p,Entrada *in)

{
  short *psVar1;
  u8 *puVar2;
  ushort uVar3;
  u16 uVar4;
  
  *(short *)&o->x = *(short *)&o->x + -0x10;
  if (o->cpu != 0) {
    *(short *)&o->x = *(short *)&o->x + 0x20;
  }
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if (-1 < (short)uVar3) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  puVar2 = &o->pai->field_0xcf;
  *puVar2 = *puVar2 | 4;
  uVar4 = 0x7055;
  if (o->cpu != 0) {
    uVar4 = 0x7455;
  }
  *(u16 *)&o->vel_x = uVar4;
  *(u32 *)((int)&o->vel_x + 2) = uRam000b4d6c;
  *(u32 *)&o->field_0x56 = uRam000b4d70;
  *(u32 *)((int)&o->vel_y + 2) = uRam000b4d74;
  *(u8 *)((int)&o->vel_x + 2) = 0x36;
  if (*(char *)&o->acao_b != '\0') {
    psVar1 = (short *)((int)&o->vel_x + 2);
    *psVar1 = *psVar1 + -0x5fb0;
    *(int *)&o->freio_x = *(int *)&o->freio_x + 0x50505000;
    o->vel_y = o->vel_y + 0x505050;
    *(char *)&o->gravidade = *(char *)&o->gravidade + 'P';
  }
  texto_8x8(o,p,in,&o->vel_x);
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $029272 */
void modo_vira_extra(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  u8 *puVar2;
  ushort uVar3;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if (-1 < (short)uVar3) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  paletas_carrega_lista(o,p,in);
  o->rotina = modo_espera_escolha;
  pOVar1 = o->pai;
  puVar2 = &pOVar1->field_0xce;
  *puVar2 = *puVar2 & 0xfd;
  pOVar1->acao_c = 1;
  *(u8 *)&o->acao_b = 1;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $0292C6 */
void modo_vira_advanced(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  u8 *puVar2;
  ushort uVar3;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if (-1 < (short)uVar3) {
    obj_mostra_sprite(o,p,in);
    return;
  }
  paletas_carrega_lista(o,p,in);
  o->rotina = modo_espera_escolha;
  pOVar1 = o->pai;
  puVar2 = &pOVar1->field_0xce;
  *puVar2 = *puVar2 & 0xfb;
  pOVar1->acao_c = 0;
  *(u8 *)&o->acao_b = 0;
  obj_mostra_sprite(o,p,in);
  return;
}

/* $0292F6 */
void cpu_inicio(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (cRam0010a849 != '\a') {
    cpu_inicio_2(o,p,in);
    return;
  }
  pOVar1 = spawn_object(o,p,in,estatistica_modo_7,0xd000);
  pOVar1->cpu = o->cpu;
  o->rotina = cpu_inicio_2;
  cpu_inicio_2(o,p,in);
  return;
}

/* $029320 */
void cpu_inicio_2(Obj *o,Param *p,Entrada *in)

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
  o->rotina = cpu_escolhe_time;
  cpu_escolhe_time(o,p,in);
  return;
}

/* $02935E */
void cpu_escolhe_time(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  ushort uVar1;
  short extraout_D0w;
  uint extraout_D0;
  uint uVar2;
  uint extraout_D0_00;
  short extraout_D0w_00;
  short extraout_D0w_01;
  short extraout_D0w_02;
  char cVar3;
  uint extraout_D0_01;
  uint extraout_D0_02;
  uint uVar4;
  uint extraout_D1;
  short sVar5;
  short sVar6;
  u8 uVar8;
  short sVar7;
  int iVar9;
  u8 *puVar10;
  int extraout_A0;
  int extraout_A1;
  int iVar11;
  int extraout_A1_00;
  
  if ((bRam0010a788 & 4) == 0) {
    iVar9 = 0x10a85b;
    if (o->cpu != 0) {
      iVar9 = 0x10a84a;
    }
    if (*(char *)(iVar9 + 3) != '\x03') {
      return;
    }
    if ((bRam0010ed1c & 8) == 0) {
      if ((char)bRam0010ebe6 < '\0') goto LAB_00029412;
      if (bRam0010a849 == 6) {
        o->field_0xce = o->field_0xce | 8;
        o->rotina = treino_le_controle_do_outro;
        o->acao = 0x1c6;
        if (o->cpu != 0) {
          o->acao = 0x1c7;
        }
        obj_cria(o,p,in,retrato_1_inicio);
        *(byte *)(extraout_A1_00 + 0x170) = o->cpu;
        *(u32 *)(extraout_A1_00 + 0xc6) = *(u32 *)&o->field_0xc6;
        o->salvo_120 = extraout_A1_00;
        return;
      }
    }
    else {
      if (bRam0010a7eb == 0xc) goto LAB_00029412;
      times_vencidos_conta(o,p,in);
      if ((char)bRam0010a7eb < '\f') {
        *(ushort *)((short)((extraout_D0w_02 + -1) * 2) + 0x100080) = (ushort)bRam0010a7eb;
      }
    }
  }
  uRam0010a7f0 = 0;
  times_vencidos_conta(o,p,in);
  if (bRam0010a849 == 7) {
    cVar3 = (char)extraout_D0w;
    if ((bRam0010ebf2 & 1) == 0) {
      if (cVar3 < '\f') {
        sorteia_ate(o,p,in);
        uVar2 = extraout_D0_01;
        while (sVar6 = (short)uVar2, (uRam0010a796 & 1 << (uVar2 & 0x1f)) != 0) {
          uVar2 = (uint)(ushort)(sVar6 + 1U);
          if (0xc < (short)(sVar6 + 1U)) {
            uVar2 = 0;
          }
        }
      }
      else if ((uRam0010a796 & 0x1000) == 0) {
        sVar6 = 0xc;
      }
      else {
        sVar6 = 0xd;
        uRam0010a7f0 = 7;
      }
      goto LAB_000293d6;
    }
    if (cVar3 == '\t') {
      uVar8 = 0x12;
      puVar10 = (u8 *)0x28ca4;
    }
    else if (cVar3 == '\n') {
      uVar8 = 0x13;
      puVar10 = (u8 *)0x28ca7;
    }
    else if (cVar3 == '\v') {
      uVar8 = 0x14;
      puVar10 = (u8 *)0x28caa;
    }
    else if (cVar3 == '\f') {
      uRam0010a7f0 = 7;
      uVar8 = 0xd;
      puVar10 = (u8 *)0x28c95;
    }
    else {
      if (cVar3 < '\r') {
        sorteia_ate(o,p,in);
        uVar2 = extraout_D0_02;
        do {
          if ('\v' < (char)uVar2) {
            uVar2 = (uint)(ushort)((short)uVar2 + 2);
          }
          while( true ) {
            if ((uRam0010a796 & 1 << (uVar2 & 0x1f)) == 0) {
              uVar8 = (u8)uVar2;
              puVar10 = (u8 *)((short)((short)uVar2 * 3) + 0x28c6e);
              goto LAB_00029402;
            }
            uVar1 = (short)uVar2 + 1;
            uVar2 = (uint)uVar1;
            if ((char)uVar1 < '\x10') break;
            uVar2 = 0;
          }
        } while( true );
      }
      uRam0010a7f0 = 7;
      uVar8 = 0xd;
      puVar10 = (u8 *)0x28c95;
      bRam0010ebf2 = bRam0010ebf2 | 2;
    }
  }
  else {
    if (extraout_D0w == 5) {
      sorteia_ate(o,p,in);
      sVar6 = extraout_D0w_01 + 9;
    }
    else if (extraout_D0w == 6) {
      sVar6 = 0xd;
      uRam0010a7f0 = 7;
    }
    else {
      sorteia_ate(o,p,in);
      uVar2 = extraout_D0;
      while (sVar6 = (short)uVar2, (uRam0010a796 & 1 << (uVar2 & 0x1f)) != 0) {
        uVar2 = (uint)(ushort)(sVar6 + 1U);
        if (7 < (short)(sVar6 + 1U)) {
          uVar2 = 0;
        }
      }
    }
LAB_000293d6:
    uVar8 = (u8)sVar6;
    puVar10 = (u8 *)(*(short *)((short)(sVar6 * 2) + 0xb4c5e) + 0xb4c5e);
    if (((bRam0010a788 & 4) == 0) && (((bRam0010a849 & 1) == 0 || (bRam0010a849 == 6)))) {
      sorteia_ate(o,p,in);
      puVar10 = puVar10 + extraout_D0w_00;
      uRam0010a7ed = *puVar10;
      uRam0010a7ee = *puVar10;
      uRam0010a7ef = *puVar10;
      uRam0010ebfa = *puVar10;
      uRam0010a7ec = uVar8;
      goto LAB_00029412;
    }
  }
LAB_00029402:
  uRam0010a7ed = *puVar10;
  uRam0010a7ee = puVar10[1];
  uRam0010a7ef = puVar10[2];
  uRam0010a7ec = uVar8;
LAB_00029412:
  iVar9 = *(int *)&o->field_0xc6;
  *(u8 *)(iVar9 + 1) = uRam0010a7ec;
  bRam0010a7eb = uRam0010a7ec;
  *(u8 *)(iVar9 + 4) = uRam0010a7ed;
  *(u8 *)(iVar9 + 5) = uRam0010a7ee;
  *(u8 *)(iVar9 + 6) = uRam0010a7ef;
  *(u8 *)(iVar9 + 0x10) = uRam0010a7f0;
  uRam0010ebf6 = uRam0010ebf7;
  *(u8 *)(iVar9 + 10) = 0;
  *(u8 *)(iVar9 + 0xb) = 1;
  *(u8 *)(iVar9 + 0xc) = 2;
  p_00 = o->pai;
  *(char *)&p_00->acao_c = *(char *)&p_00->acao_c + -1;
  bRam0010ebe7 = bRam0010ebe7 | '\x01' << (o->cpu & 7) | '\x01' << ((byte)(o->cpu + 2) & 7);
  if (((bRam0010a788 & 4) == 0) || (o->cpu != 0)) {
    iVar11 = *(int *)(*(int *)&o->field_0x8c + 0xc6);
    uVar2 = 0;
    sVar6 = 2;
    do {
      sVar7 = 0;
      sVar5 = 2;
      uVar4 = (uint)*(byte *)(iVar9 + 4 + (int)(short)uVar2);
      do {
        if (((char)uVar4 == *(char *)(iVar11 + 4 + (int)sVar7)) &&
           (*(char *)(iVar11 + 7 + (int)sVar7) == '\0')) {
          cor_evita_repetida(o,(Param *)p_00,in);
          uVar2 = extraout_D0_00;
          uVar4 = extraout_D1;
          iVar9 = extraout_A0;
          iVar11 = extraout_A1;
        }
        if ((bRam0010a849 & 1) == 0) goto LAB_000294be;
        if (bRam0010a849 == 7) break;
        sVar7 = sVar7 + 1;
        sVar5 = sVar5 + -1;
      } while (sVar5 != -1);
      uVar2 = (uint)(ushort)((short)uVar2 + 1);
      sVar6 = sVar6 + -1;
    } while (sVar6 != -1);
  }
LAB_000294be:
  *(u8 *)(iVar9 + 3) = 3;
  bRam0010ebe6 = bRam0010ebe6 | 0xc0;
  o->rotina = cpu_parado;
  cpu_parado(o,(Param *)p_00,in);
  return;
}

/* $0294D0 */
void cpu_parado(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $02968C */
void treino_le_controle_do_outro(Obj *o,Param *p,Entrada *in)

{
  Obj *p_00;
  u16 uVar1;
  byte bVar2;
  byte bVar3;
  char cVar4;
  short sVar5;
  short extraout_D0w;
  ushort uVar6;
  uint uVar7;
  uint extraout_D1;
  byte bVar8;
  short sVar9;
  u32 unaff_D7;
  int iVar10;
  u8 *puVar11;
  char *extraout_A0;
  char *pcVar12;
  u8 *puVar13;
  int extraout_A1;
  
  bVar8 = DAT_0010fd97;
  if (o->cpu == 0) {
    bVar8 = DAT_0010fd9d;
  }
  if ((o->field_0xce & 8) == 0) {
    return;
  }
  o->field_0xce = o->field_0xce & 0xbf;
  if ((bVar8 & 0xf0) != 0) {
    play_sound(o,p,in,0x1d);
    uVar1 = *(u16 *)
             (*(int *)((short)(*(short *)&o->field_0x168 << 2) + 0xb4452) +
             (int)(short)(*(short *)&o->field_0x164 * 2));
    o->est0 = (char)((ushort)uVar1 >> 8);
    o->est1 = (char)uVar1;
    sVar9._0_1_ = o->est0;
    sVar9._1_1_ = o->est1;
    if (sVar9 == 0x26) {
      **(char **)&o->field_0xc6 = (*(char **)&o->field_0xc6)[3] + '\x02';
      bRam0010ebe6 = bRam0010ebe6 | '\x01' << (o->cpu & 7);
      o->field_0xce = o->field_0xce | 0x80;
      o->field_0x174 = bVar8 & 0xf0;
      o->acao_a = 0x1e;
      o->rotina = sorteio_espera_30;
      sorteio_espera_30(o,p,in);
      return;
    }
    pcVar12 = *(char **)&o->field_0xc6;
    bVar2 = pcVar12[3];
    bVar3 = o->est1;
    uVar7 = (uint)bVar3;
    if (bVar3 == pcVar12[4]) {
      return;
    }
    if (bVar3 == pcVar12[5]) {
      return;
    }
    uVar6 = (ushort)bVar2;
    pcVar12[(short)uVar6 + 4] = bVar3;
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
        pcVar12[0x10] = pcVar12[0x10] | '\x01' << (bVar2 & 7);
      }
    }
    pcVar12[3] = pcVar12[3] + '\x01';
    if (pcVar12[3] == '\x03') {
      o->field_0xce = o->field_0xce & 0x7f;
    }
    pcVar12[(short)uVar6 + 7] = '\0';
    if ((((bVar8 & 0x10) == 0) && (pcVar12[(short)uVar6 + 7] = '\x01', (bVar8 & 0x20) == 0)) &&
       (pcVar12[(short)uVar6 + 7] = '\x02', (bVar8 & 0x40) == 0)) {
      pcVar12[(short)uVar6 + 7] = '\x03';
    }
    if ((((bRam0010a849 & 1) != 0) && (bRam0010a849 != 7)) && (bRam0010a849 != 6)) {
      if ((bRam0010a7f2 & '\x01' << (*(byte *)(*(int *)&o->field_0x8c + 0x170) & 7)) != 0) {
        cVar4 = pcVar12[(short)uVar6 + 7];
        iVar10 = *(int *)(*(int *)&o->field_0x8c + 0xc6);
        sVar9 = 2;
        do {
          if (((char)uVar7 == *(char *)(iVar10 + 4 + (int)sVar9)) &&
             (cVar4 == *(char *)(iVar10 + 7 + (int)sVar9))) {
            cor_evita_repetida(o,p,in);
            uVar7 = extraout_D1;
            iVar10 = extraout_A1;
          }
          sVar9 = sVar9 + -1;
        } while (sVar9 != -1);
      }
      *(Rotina **)&o->field_0x36 = o->rotina;
      o->acao_a = 4;
      o->rotina = cursor_pisca;
      cursor_pisca(o,p,in);
      return;
    }
    bRam0010ebe7 = bRam0010ebe7 | '\x01' << ((byte)(o->cpu + 2) & 7);
    pcVar12[5] = pcVar12[4];
    pcVar12[6] = pcVar12[4];
    pcVar12[10] = '\0';
    pcVar12[0xb] = '\0';
    pcVar12[0xc] = '\0';
    if (bRam0010a849 == 7) {
      pcVar12[8] = pcVar12[7];
      pcVar12[9] = pcVar12[7];
    }
    pcVar12[3] = '\x03';
    p_00 = o->pai;
    *(u8 *)((int)&o->vel_empurrao + 2) = 0;
    bVar8 = *(byte *)(*(int *)&o->field_0x8c + 0x170);
    if ((((bRam0010a7f2 & '\x01' << (bVar8 & 7)) != 0) &&
        ((bRam0010ebe7 & '\x01' << ((byte)(bVar8 + 2) & 7)) != 0)) &&
       ((iVar10 = *(int *)(*(int *)&o->field_0x8c + 0xc6), pcVar12[4] == *(char *)(iVar10 + 4) &&
        (pcVar12[7] == *(char *)(iVar10 + 7))))) {
      cor_evita_repetida(o,(Param *)p_00,in);
      pcVar12 = extraout_A0;
    }
    *(char *)&p_00->acao_c = *(char *)&p_00->acao_c + -1;
    bVar8 = (byte)pcVar12[4] / 3;
    if ((0xb < bVar8) && (bVar8 = 0xe, *pcVar12 != '\x02')) {
      *pcVar12 = '\x01';
    }
    pcVar12[1] = bVar8;
    *(u32 *)((int)&o->vel_x + 2) = uRam000b4446;
    *(u32 *)&o->field_0x56 = uRam000b444a;
    *(u32 *)((int)&o->vel_y + 2) = uRam000b444e;
    texto_8x8(o,(Param *)p_00,in,&o->vel_x);
    if (bRam0010a849 == 7) {
      limpa_fix(o,(Param *)p_00,in);
    }
    o->rotina = cursor_parado;
    cursor_parado(o,(Param *)p_00,in);
    return;
  }
LAB_00028578:
  do {
    if ((bVar8 & 0xf) != 0) {
      play_sound(o,p,in,0x1c);
    }
    if ((((bVar8 & 2) != 0) &&
        (*(short *)&o->field_0x168 = *(short *)&o->field_0x168 + 1, 3 < *(short *)&o->field_0x168))
       && ((4 < *(short *)&o->field_0x168 ||
           ((*(short *)&o->field_0x164 < 3 || (5 < *(short *)&o->field_0x164)))))) {
      *(u16 *)&o->field_0x168 = 0;
    }
    if (((((bVar8 & 1) != 0) &&
         (*(short *)&o->field_0x168 = *(short *)&o->field_0x168 + -1, *(short *)&o->field_0x168 < 0)
         ) && (*(u16 *)&o->field_0x168 = 3, 2 < *(short *)&o->field_0x164)) &&
       (*(short *)&o->field_0x164 < 6)) {
      *(u16 *)&o->field_0x168 = 4;
    }
    if ((bVar8 & 8) != 0) {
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
    if ((bVar8 & 4) != 0) {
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
    grade_lutador_sob_o_cursor(o,p,in);
    o->est0 = o->field_0xca;
    o->est1 = o->field_0xcb;
    if (extraout_D0w == 0x26) {
      if ((bRam0010a849 == 7) || (bRam0010a849 == 6)) goto LAB_00028578;
      o->field_0xce = o->field_0xce | 0x40;
    }
    if (((char)extraout_D0w != *(char *)(*(int *)&o->field_0xc6 + 4)) &&
       ((char)extraout_D0w != *(char *)(*(int *)&o->field_0xc6 + 5))) {
      iVar10 = 0xb404e;
      if (o->cpu != 0) {
        iVar10 = 0xb424a;
      }
      sVar9 = 10;
      puVar11 = (u8 *)(*(short *)(iVar10 + (short)(extraout_D0w << 1)) + iVar10);
      puVar13 = (u8 *)((int)&o->vel_x + 2);
      do {
        *puVar13 = *puVar11;
        sVar9 = sVar9 + -1;
        puVar11 = puVar11 + 1;
        puVar13 = puVar13 + 1;
      } while (sVar9 != -1);
      *(u16 *)&o->x = *(u16 *)((short)(extraout_D0w * 2) + 0xb44c0);
      *(u16 *)&o->field_0x1c = *(u16 *)((short)(extraout_D0w * 2) + 0xb450e);
      texto_8x8(o,p,in,&o->vel_x);
      obj_mostra_sprite(o,p,in);
      return;
    }
  } while( true );
}

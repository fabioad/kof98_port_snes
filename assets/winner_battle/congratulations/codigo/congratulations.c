/* C do Ghidra para as rotinas de congratulations; na dúvida, vale o .asm. */
/* $08F464 */
void degrade_inicio(Obj *o,Param *p,Entrada *in)

{
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0x20;
  camada_apaga_tiles(o,p,in);
  *(u16 *)&o->field_0xc6 = 0xffc0;
  uRam0010d92e = *(u16 *)&o->field_0xc6;
  paletas_soma_brilho(o,p,in);
  o->rotina = degrade_monta;
  degrade_monta(o,p,in);
  return;
}

/* $08F4B6 */
void degrade_monta(Obj *o,Param *p,Entrada *in)

{
  o->pai = (Obj *)0xe6b72;
  camada_envia_tiles(o,p,in);
  o->rotina = degrade_sai_do_branco;
  degrade_sai_do_branco(o,p,in);
  return;
}

/* $08F4D6 */
void degrade_sai_do_branco(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->field_0xc6 = *(short *)&o->field_0xc6 + 1;
  if (*(short *)&o->field_0xc6 != 1) {
    uRam0010d92e = *(u16 *)&o->field_0xc6;
    paletas_soma_brilho(o,p,in);
    camada_desenha_2(o,p,in);
    return;
  }
  cRam001085d1 = cRam001085d1 + '\x01';
  o->rotina = camada_desenha_2;
  camada_desenha_2(o,p,in);
  return;
}

/* $08F502 */
void camada_desenha_2(Obj *o,Param *p,Entrada *in)

{
  camada_zoom(o,p,in);
  camada_posiciona(o,p,in);
  return;
}

/* $08F50E */
void letreiro_inicio(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0x20;
  camada_apaga_tiles(o,p,in);
  o->caixa0[0] = o->caixa0[0] | 0x20;
  *(u16 *)&o->x = 0xfeb0;
  *(u16 *)&o->field_0x1c = 0xffa8;
  o->vel_x = 0x48000;
  o->acao_e = 0;
  o->timer_c4 = -0x8000;
  o->pai = (Obj *)0xe6fd2;
  camada_envia_tiles(o,p,in);
  pOVar1 = spawn_object(o,p,in,cor_de_fundo_clareia,0x7500);
  pOVar1->pai = o;
  o->acao_a = 0x1e;
  paletas_carrega(o,p,in);
  o->rotina = letreiro_espera_30;
  camada_desenha_2(o,p,in);
  return;
}

/* $08F5A4 */
void cor_de_fundo_clareia(Obj *o,Param *p,Entrada *in)

{
  *(u8 *)&o->acao_e = 0x1f;
  o->acao_a = 0;
  o->rotina = cor_de_fundo_clareia_2;
  cor_de_fundo_clareia_2(o,p,in);
  return;
}

/* $08F5B4 */
void cor_de_fundo_clareia_2(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  ushort uVar2;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    return;
  }
  uRam0010d936 = *(u16 *)((short)((ushort)*(byte *)&o->acao_e * 2) + 0xbb1a0);
  bRam0010a78a = bRam0010a78a & 0xfd;
  bVar1 = *(char *)&o->acao_e - 1;
  *(byte *)&o->acao_e = bVar1;
  if (-1 < (short)((ushort)bVar1 << 8)) {
    o->acao_a = 2;
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $08F5EA */
void letreiro_espera_30(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    camada_desenha_2(o,p,in);
    return;
  }
  o->rotina = letreiro_entra;
  letreiro_entra(o,p,in);
  return;
}

/* $08F5F8 */
void letreiro_entra(Obj *o,Param *p,Entrada *in)

{
  o->vel_x = *(int *)&o->acao_e + o->vel_x;
  o->x = o->vel_x + o->x;
  if (*(short *)&o->x < -0xc) {
    camada_desenha_2(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0xfff4;
  o->field_0xce = 0;
  o->rotina = letreiro_balanca;
  letreiro_balanca(o,p,in);
  return;
}

/* $08F622 */
void letreiro_balanca(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sVar1 = *(short *)((short)((ushort)(byte)o->field_0xce * 2) + 0x8f66e);
  o->field_0xce = o->field_0xce + '\x01';
  if (sVar1 != -1) {
    *(short *)&o->x = sVar1;
    camada_desenha_2(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0xfff4;
  cRam001085d1 = cRam001085d1 + '\x01';
  o->rotina = letreiro_parado;
  letreiro_parado(o,p,in);
  return;
}

/* $08F656 */
void letreiro_parado(Obj *o,Param *p,Entrada *in)

{
  if (bRam001085d1 < 5) {
    camada_desenha_2(o,p,in);
    return;
  }
  o->field_0xce = 0;
  o->rotina = letreiro_fim;
  letreiro_fim(o,p,in);
  return;
}

/* $08F66A */
void letreiro_fim(Obj *o,Param *p,Entrada *in)

{
  camada_desenha_2(o,p,in);
  return;
}

/* $08F678 */
void winners_inicio(Obj *o,Param *p,Entrada *in)

{
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->x = 0;
  *(u16 *)&o->field_0x1c = 0;
  o->vel_x = 0x10000;
  *(u32 *)&o->freio_x = 0x10000;
  *(u16 *)&o->field_0x60 = 0x20;
  o->pai = (Obj *)0xe6772;
  camada_envia_tiles(o,p,in);
  camada_envia_tiles(o,p,in);
  camada_envia_tiles(o,p,in);
  camada_envia_tiles(o,p,in);
  o->rotina = winners_rolam;
  winners_rolam(o,p,in);
  return;
}

/* $08F706 */
void winners_rolam(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->freio_x + *(int *)&o->field_0x1c;
  o->x = o->vel_x + o->x;
  camada_zoom(o,p,in);
  camada_posiciona(o,p,in);
  return;
}

/* $08F862 */
void desafio_luta_espera(Obj *o,Param *p,Entrada *in)

{
  bool bVar1;
  
  sRam001085d2 = sRam001085d2 + -1;
  if (sRam001085d2 < 0) {
    uRam0010db9a = 1;
    uRam0010db9c = 0;
    uRam0010db9e = 1;
    uRam0010dba0 = 0x1b;
    bRam0010a788 = bRam0010a788 | 10;
    bRam0010a83e = bRam0010a83e | 0x80;
    pcRam00108500 = desafio_luta_fecha_cortina;
    bVar1 = false;
    cortina_fecha(o,p,in);
    if (!bVar1) {
      bRam0010a83f = bRam0010a83f | 0x40;
      paletas_carrega_lista(o,p,in);
      uRam0010a83a = 0;
      o->acao_a = 0x20;
      pcRam00108500 = desafio_luta_espera_32;
      desafio_luta_espera_32(o,p,in);
      return;
    }
  }
  if (-1 < cRam0010a841) {
    (*pcRam0010ec0c)();
    (*pcRam0010ec10)();
  }
  motor_030628((Obj *)0x108500,p,in);
  return;
}

/* $08F872 */
void desafio_luta_inicio(Obj *o,Param *p,Entrada *in)

{
  bool bVar1;
  
  uRam0010db9a = 1;
  uRam0010db9c = 0;
  uRam0010db9e = 1;
  uRam0010dba0 = 0x1b;
  bRam0010a788 = bRam0010a788 | 10;
  bRam0010a83e = bRam0010a83e | 0x80;
  pcRam00108500 = desafio_luta_fecha_cortina;
  bVar1 = false;
  cortina_fecha(o,p,in);
  if (!bVar1) {
    bRam0010a83f = bRam0010a83f | 0x40;
    paletas_carrega_lista(o,p,in);
    uRam0010a83a = 0;
    o->acao_a = 0x20;
    pcRam00108500 = desafio_luta_espera_32;
    desafio_luta_espera_32(o,p,in);
    return;
  }
  if (-1 < cRam0010a841) {
    (*pcRam0010ec0c)();
    (*pcRam0010ec10)();
  }
  motor_030628((Obj *)0x108500,p,in);
  return;
}

/* $08F89E */
void desafio_luta_fecha_cortina(Obj *o,Param *p,Entrada *in)

{
  u8 in_ZF;
  
  cortina_fecha(o,p,in);
  if (!(bool)in_ZF) {
    bRam0010a83f = bRam0010a83f | 0x40;
    paletas_carrega_lista(o,p,in);
    uRam0010a83a = 0;
    o->acao_a = 0x20;
    pcRam00108500 = desafio_luta_espera_32;
    desafio_luta_espera_32(o,p,in);
    return;
  }
  if (-1 < cRam0010a841) {
    (*pcRam0010ec0c)();
    (*pcRam0010ec10)();
  }
  motor_030628((Obj *)0x108500,p,in);
  return;
}

/* $08F8E8 */
void desafio_luta_espera_32(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int iVar2;
  bool bVar3;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    pcRam00108500 = desafio_luta_abre_cortina;
    bVar3 = false;
    cortina_abre(o,p,in);
    if (!bVar3) {
      ko_zera_estado_dos_lutadores(o,p,in);
      bRam0010a788 = bRam0010a788 & 0xf7;
      desafio_tempo_mostra(o,p,in);
      o->acao_a = 0x3c;
      pcRam00108500 = desafio_luta_espera_60;
      uVar1 = o->acao_a - 1;
      o->acao_a = uVar1;
      if ((short)uVar1 < 0) {
        uRam0010ec14 = 0;
        uRam0010ec20 = 0;
        uRam0010ec18 = 0;
        uRam0010ec24 = 0;
        uRam0010ec1c = 0;
        uRam0010ec28 = 0;
        uRam0010ed24 = 0;
        uRam0010ed28 = 0;
        uRam0010ec3e = 0;
        if (-1 < cRam00108270) {
          uRam0010daec = uRam001081fc;
        }
        if (-1 < cRam00108470) {
          uRam0010daf0 = uRam001083fc;
        }
        pcRam00108500 = (code *)0x2ef08;
        iVar2 = 0x10a85b;
        if ((bRam0010ec35 & 1) != 0) {
          iVar2 = 0x10a84a;
        }
        if ((*(char *)(iVar2 + 1) == '\r') &&
           (((bRam0010ebf2 & 1) == 0 || ((bRam0010ebf2 & 2) != 0)))) {
          pcRam00108500 = congra_entrada;
          congra_entrada(o,p,in);
          return;
        }
      }
    }
  }
  if (-1 < cRam0010a841) {
    (*pcRam0010ec0c)();
    (*pcRam0010ec10)();
  }
  motor_030628((Obj *)0x108500,p,in);
  return;
}

/* $08F8F8 */
void desafio_luta_abre_cortina(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int iVar2;
  u8 in_ZF;
  
  cortina_abre(o,p,in);
  if (!(bool)in_ZF) {
    ko_zera_estado_dos_lutadores(o,p,in);
    bRam0010a788 = bRam0010a788 & 0xf7;
    desafio_tempo_mostra(o,p,in);
    o->acao_a = 0x3c;
    pcRam00108500 = desafio_luta_espera_60;
    uVar1 = o->acao_a - 1;
    o->acao_a = uVar1;
    if ((short)uVar1 < 0) {
      uRam0010ec14 = 0;
      uRam0010ec20 = 0;
      uRam0010ec18 = 0;
      uRam0010ec24 = 0;
      uRam0010ec1c = 0;
      uRam0010ec28 = 0;
      uRam0010ed24 = 0;
      uRam0010ed28 = 0;
      uRam0010ec3e = 0;
      if (-1 < cRam00108270) {
        uRam0010daec = uRam001081fc;
      }
      if (-1 < cRam00108470) {
        uRam0010daf0 = uRam001083fc;
      }
      pcRam00108500 = (code *)0x2ef08;
      iVar2 = 0x10a85b;
      if ((bRam0010ec35 & 1) != 0) {
        iVar2 = 0x10a84a;
      }
      if ((*(char *)(iVar2 + 1) == '\r') && (((bRam0010ebf2 & 1) == 0 || ((bRam0010ebf2 & 2) != 0)))
         ) {
        pcRam00108500 = congra_entrada;
        congra_entrada(o,p,in);
        return;
      }
    }
  }
  if (-1 < cRam0010a841) {
    (*pcRam0010ec0c)();
    (*pcRam0010ec10)();
  }
  motor_030628((Obj *)0x108500,p,in);
  return;
}

/* $08F920 */
void desafio_luta_espera_60(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int iVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    uRam0010ec14 = 0;
    uRam0010ec20 = 0;
    uRam0010ec18 = 0;
    uRam0010ec24 = 0;
    uRam0010ec1c = 0;
    uRam0010ec28 = 0;
    uRam0010ed24 = 0;
    uRam0010ed28 = 0;
    uRam0010ec3e = 0;
    if (-1 < cRam00108270) {
      uRam0010daec = uRam001081fc;
    }
    if (-1 < cRam00108470) {
      uRam0010daf0 = uRam001083fc;
    }
    pcRam00108500 = (code *)0x2ef08;
    iVar2 = 0x10a85b;
    if ((bRam0010ec35 & 1) != 0) {
      iVar2 = 0x10a84a;
    }
    if ((*(char *)(iVar2 + 1) == '\r') && (((bRam0010ebf2 & 1) == 0 || ((bRam0010ebf2 & 2) != 0))))
    {
      pcRam00108500 = congra_entrada;
      congra_entrada(o,p,in);
      return;
    }
  }
  if (-1 < cRam0010a841) {
    (*pcRam0010ec0c)();
    (*pcRam0010ec10)();
  }
  motor_030628((Obj *)0x108500,p,in);
  return;
}

/* $08F9A4 */
void desafio_tempo_mostra(Obj *o,Param *p,Entrada *in)

{
  uRam0010e4fc = 1;
  texto_grande(o,p,in,(void *)0xbb03e);
  uRam0010e4fc = 10;
  texto_grande_em(o,p,in);
  texto_grande_em(o,p,in);
  desafio_tempo_desenha(o,p,in);
  return;
}

/* $08F9E8 */
void desafio_tempo_desenha(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  char cVar2;
  
  cVar2 = '\0';
  iVar1 = iRam0010ebfc;
  while (-1 < iVar1 + -6000) {
    cVar2 = cVar2 + '\x01';
    bcdAdjust(cVar2);
    iVar1 = iVar1 + -6000;
  }
  uRam0010e4fc = 10;
  desafio_tempo_dois_digitos(o,p,in);
  cVar2 = '\0';
  while (-1 < iVar1 + -100) {
    cVar2 = cVar2 + '\x01';
    bcdAdjust(cVar2);
    iVar1 = iVar1 + -100;
  }
  uRam0010e4fc = 10;
  desafio_tempo_dois_digitos(o,p,in);
  cVar2 = '\0';
  while (iVar1 = iVar1 + -1, -1 < iVar1) {
    cVar2 = cVar2 + '\x01';
    bcdAdjust(cVar2);
  }
  uRam0010e4fc = 10;
  desafio_tempo_dois_digitos(o,p,in);
  uRam0010e4fc = 0xff;
  return;
}

/* $08FA66 */
void desafio_tempo_dois_digitos(Obj *o,Param *p,Entrada *in)

{
  texto_grande_letra(o,p,in);
  texto_grande_letra(o,p,in);
  return;
}

/* $08FAA2 */
void desafio_bonus(Obj *o,Param *p,Entrada *in)

{
  u32 *puVar1;
  
  puVar1 = (u32 *)0x10ed24;
  if ((bRam0010ec35 & 1) != 0) {
    puVar1 = (u32 *)0x10ed28;
  }
  if (cRam0010ec3e != '\x03') {
    return;
  }
  *puVar1 = 0x20000;
  return;
}

/* $08FAC6 */
void sobra_bonus_enderecos(Obj *o,Param *p,Entrada *in)

{
  uRam0010ed2e = 0x10ec18;
  uRam0010ed32 = 0x10ec14;
  uRam0010ed36 = 0x10ec1c;
  uRam0010ed3a = 0x10ed24;
  uRam0010ed3e = 0x1081fc;
  if ((bRam0010ec35 & 1) != 0) {
    uRam0010ed2e = 0x10ec24;
    uRam0010ed32 = 0x10ec20;
    uRam0010ed36 = 0x10ec28;
    uRam0010ed3a = 0x10ed28;
    uRam0010ed3e = 0x1083fc;
  }
  return;
}

/* $08FB20 */
void congra_entrada(Obj *o,Param *p,Entrada *in)

{
  limpa_objetos(o,p,in);
  desliga_planos(o,p,in);
  func_0x00c004c8();
  uRam0010d936 = 0;
  congra_zera_variaveis(o,p,in);
  play_sound(o,p,in,0x10);
  play_music(o,p,in,0x28);
  pcRam00108500 = congra_cria_letreiro;
  return;
}

/* $08FB5C */
void congra_cria_letreiro(Obj *o,Param *p,Entrada *in)

{
  camada_cria(o,p,in);
  limpa_fix(o,p,in);
  bRam0010a788 = bRam0010a788 & 0xf7;
  pcRam00108500 = congra_espera_letreiro;
  return;
}

/* $08FB7E */
void congra_espera_letreiro(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (o->cont_flags == 0) {
    return;
  }
  o->acao_a = 2;
  pcRam00108500 = congra_pisca_1;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_pisca_2;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_pisca_3;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_pisca_4;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  play_sound(o,p,in,0x47e);
  o->acao_a = 0x1e;
  pcRam00108500 = congra_espera_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_e = 0;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  pcRam00108500 = congra_clareia;
  return;
}

/* $08FB94 */
void congra_pisca_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_pisca_2;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_pisca_3;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_pisca_4;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  play_sound(o,p,in,0x47e);
  o->acao_a = 0x1e;
  pcRam00108500 = congra_espera_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_e = 0;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  pcRam00108500 = congra_clareia;
  return;
}

/* $08FBBC */
void congra_pisca_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_pisca_3;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_pisca_4;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  play_sound(o,p,in,0x47e);
  o->acao_a = 0x1e;
  pcRam00108500 = congra_espera_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_e = 0;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  pcRam00108500 = congra_clareia;
  return;
}

/* $08FBE4 */
void congra_pisca_3(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  paletas_carrega(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_pisca_4;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  play_sound(o,p,in,0x47e);
  o->acao_a = 0x1e;
  pcRam00108500 = congra_espera_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_e = 0;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  pcRam00108500 = congra_clareia;
  return;
}

/* $08FC0C */
void congra_pisca_4(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  play_sound(o,p,in,0x47e);
  o->acao_a = 0x1e;
  pcRam00108500 = congra_espera_30;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_e = 0;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  pcRam00108500 = congra_clareia;
  return;
}

/* $08FC2A */
void congra_espera_30(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_e = 0;
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho(o,p,in);
  pcRam00108500 = congra_clareia;
  return;
}

/* $08FC58 */
void congra_clareia(Obj *o,Param *p,Entrada *in)

{
  o->acao_e = o->acao_e - 1;
  if (o->acao_e != 0xffbf) {
    uRam0010d92e = o->acao_e;
    paletas_soma_brilho(o,p,in);
    return;
  }
  uRam0010d936 = 0x7fff;
  pcRam00108500 = congra_apaga_letreiro;
  return;
}

/* $08FC88 */
void congra_apaga_letreiro(Obj *o,Param *p,Entrada *in)

{
  bRam0010b144 = bRam0010b144 | 1;
  pcRam00108500 = congra_apaga_letreiro_2;
  return;
}

/* $08FC98 */
void congra_apaga_letreiro_2(Obj *o,Param *p,Entrada *in)

{
  bRam0010b185 = bRam0010b185 & 0x7f;
  pcRam00108500 = congra_cria_fundo;
  return;
}

/* $08FCA8 */
void congra_cria_fundo(Obj *o,Param *p,Entrada *in)

{
  o->cont_flags = 0;
  o->acao_a = 0;
  camada_cria(o,p,in);
  camada_cria(o,p,in);
  pcRam00108500 = congra_espera_fundo;
  return;
}

/* $08FCD2 */
void congra_espera_fundo(Obj *o,Param *p,Entrada *in)

{
  pcRam00108500 = congra_espera_fundo_2;
  return;
}

/* $08FCDC */
void congra_espera_fundo_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  int extraout_A1;
  
  if (o->cont_flags == 0) {
    return;
  }
  o->acao_a = 10;
  pcRam00108500 = congra_escolhe_vencedor;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((bRam0010ebf2 & 1) == 0) {
    pOVar2 = spawn_object(o,p,in,lutador_inicio,0x3500);
    pOVar2->pai = o;
    pcRam00108500 = congra_cria_quadro;
    return;
  }
  camada_cria(o,p,in);
  camada_cria(o,p,in);
  camada_cria(o,p,in);
  *(Obj **)(extraout_A1 + 0x84) = o;
  pcRam00108500 = congra_espera_frase;
  if (o->cont_flags < 2) {
    return;
  }
  o->acao_a = 0x78;
  pcRam00108500 = congra_espera_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_painel_branco;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_painel_preto;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  bRam0010b644 = bRam0010b644 | 1;
  pcRam00108500 = congra_painel_fecha;
  uRam0010b520 = 0x2b6;
  cRam0010b4e3 = cRam0010b4e3 + -0x20;
  if (cRam0010b4e3 != -1) {
    return;
  }
  cRam0010b4e3 = 0;
  bRam0010b544 = bRam0010b544 | 1;
  pcRam00108500 = congra_painel_apaga;
  return;
}

/* $08FCF2 */
void congra_escolhe_vencedor(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  int extraout_A1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((bRam0010ebf2 & 1) == 0) {
    pOVar2 = spawn_object(o,p,in,lutador_inicio,0x3500);
    pOVar2->pai = o;
    pcRam00108500 = congra_cria_quadro;
    return;
  }
  camada_cria(o,p,in);
  camada_cria(o,p,in);
  camada_cria(o,p,in);
  *(Obj **)(extraout_A1 + 0x84) = o;
  pcRam00108500 = congra_espera_frase;
  if (o->cont_flags < 2) {
    return;
  }
  o->acao_a = 0x78;
  pcRam00108500 = congra_espera_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_painel_branco;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_painel_preto;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  bRam0010b644 = bRam0010b644 | 1;
  pcRam00108500 = congra_painel_fecha;
  uRam0010b520 = 0x2b6;
  cRam0010b4e3 = cRam0010b4e3 + -0x20;
  if (cRam0010b4e3 != -1) {
    return;
  }
  cRam0010b4e3 = 0;
  bRam0010b544 = bRam0010b544 | 1;
  pcRam00108500 = congra_painel_apaga;
  return;
}

/* $08FD20 */
void lutador_inicio(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  int iVar2;
  
  *(u16 *)&o->field_0x2e = 0xffff;
  o->char_id = 0x28;
  iVar1 = 0x108100;
  iVar2 = 0x10a84a;
  if ((bRam0010a7f2 & 1) == 0) {
    iVar1 = 0x108300;
    iVar2 = 0x10a85b;
  }
  o->acao = *(ushort *)(iVar1 + 0x70);
  *(u16 *)&o->field_0xca = *(u16 *)(iVar1 + 0x70);
  if (*(char *)(iVar1 + 0x1d6) != '\0') {
    o->ex = 1;
    if (o->acao == 0x24) {
      o->acao = o->acao + 5;
    }
    else if (((o->acao == 0x15) || (o->acao == 0x16)) || (o->acao == 0x17)) {
      o->acao = o->acao + 0x11;
    }
  }
  o->acao = o->acao + 0xf8;
  o->field_0x30 = 0xe0;
  o->field_0xda = *(u8 *)(iVar2 + 7);
  uRam0010d930 = 0;
  uRam0010d932 = 0;
  uRam0010d934 = 0;
  paleta_do_lutador(o,p,in);
  o->field_0x30 = 0;
  *(u16 *)&o->x = 0x220;
  *(u16 *)&o->field_0xca = 0x100;
  *(u16 *)&o->vel_x = 0xffee;
  *(u16 *)&o->field_0x1c = 0x90;
  o->rotina = lutador_entra;
  lutador_entra(o,p,in);
  return;
}

/* $08FDDA */
void lutador_entra(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  *(short *)&o->x = *(short *)&o->vel_x + *(short *)&o->x;
  if (*(short *)&o->x <= *(short *)&o->field_0xca) {
    *(short *)&o->x = *(short *)&o->field_0xca;
    o->field_0xce = 0;
    o->rotina = lutador_balanca;
    lutador_balanca(o,p,in);
    return;
  }
  anim_step(o,p,in);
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

/* $08FDFC */
void lutador_balanca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  short sVar3;
  byte *pbVar4;
  ushort uVar5;
  uint uVar6;
  
  sVar3 = *(short *)((short)((ushort)(byte)o->field_0xce * 2) + 0x8fe38);
  o->field_0xce = o->field_0xce + '\x01';
  if (sVar3 == -1) {
    *(u16 *)&o->x = 0x100;
    pbVar4 = &o->pai->cont_flags;
    *pbVar4 = *pbVar4 + 1;
    o->rotina = lutador_parado;
    lutador_parado(o,p,in);
    return;
  }
  *(short *)&o->x = sVar3;
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar1 = o->camada;
  uVar6 = (uint)o & 0xffff;
  uVar5 = (uVar1 & 0xff8) >> 2;
  while( true ) {
    uVar2 = *(ushort *)((short)uVar5 + 0x10a86c);
    if (uVar2 == 0) break;
    if (uVar1 <= *(ushort *)(uVar2 + 0x10002c)) {
      if (uVar5 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar5;
      }
      *(short *)((short)uVar5 + 0x10a86c) = (short)uVar6;
      uVar6 = (uint)uVar2;
    }
    uVar5 = uVar5 + 2;
  }
  if (uVar5 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar5;
  }
  *(short *)((short)uVar5 + 0x10a86c) = (short)uVar6;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $08FE34 */
void lutador_parado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  anim_step(o,p,in);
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

/* $08FE72 */
void congra_espera_frase(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (o->cont_flags < 2) {
    return;
  }
  o->acao_a = 0x78;
  pcRam00108500 = congra_espera_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_painel_branco;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_painel_preto;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  bRam0010b644 = bRam0010b644 | 1;
  pcRam00108500 = congra_painel_fecha;
  uRam0010b520 = 0x2b6;
  cRam0010b4e3 = cRam0010b4e3 + -0x20;
  if (cRam0010b4e3 != -1) {
    return;
  }
  cRam0010b4e3 = 0;
  bRam0010b544 = bRam0010b544 | 1;
  pcRam00108500 = congra_painel_apaga;
  return;
}

/* $08FE8A */
void congra_espera_120(Obj *o,Param *p,Entrada *in)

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
  pcRam00108500 = congra_painel_branco;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_painel_preto;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  bRam0010b644 = bRam0010b644 | 1;
  pcRam00108500 = congra_painel_fecha;
  uRam0010b520 = 0x2b6;
  cRam0010b4e3 = cRam0010b4e3 + -0x20;
  if (cRam0010b4e3 != -1) {
    return;
  }
  cRam0010b4e3 = 0;
  bRam0010b544 = bRam0010b544 | 1;
  pcRam00108500 = congra_painel_apaga;
  return;
}

/* $08FEB2 */
void congra_painel_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in);
  o->acao_a = 2;
  pcRam00108500 = congra_painel_preto;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  bRam0010b644 = bRam0010b644 | 1;
  pcRam00108500 = congra_painel_fecha;
  uRam0010b520 = 0x2b6;
  cRam0010b4e3 = cRam0010b4e3 + -0x20;
  if (cRam0010b4e3 != -1) {
    return;
  }
  cRam0010b4e3 = 0;
  bRam0010b544 = bRam0010b544 | 1;
  pcRam00108500 = congra_painel_apaga;
  return;
}

/* $08FEDC */
void congra_painel_preto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    return;
  }
  bRam0010b644 = bRam0010b644 | 1;
  pcRam00108500 = congra_painel_fecha;
  uRam0010b520 = 0x2b6;
  cRam0010b4e3 = cRam0010b4e3 + -0x20;
  if (cRam0010b4e3 != -1) {
    return;
  }
  cRam0010b4e3 = 0;
  bRam0010b544 = bRam0010b544 | 1;
  pcRam00108500 = congra_painel_apaga;
  return;
}

/* $08FEFA */
void congra_painel_fecha(Obj *o,Param *p,Entrada *in)

{
  sRam0010b520 = sRam0010b520 + -0x4a;
  cRam0010b4e3 = cRam0010b4e3 + -0x20;
  if (cRam0010b4e3 != -1) {
    return;
  }
  cRam0010b4e3 = 0;
  bRam0010b544 = bRam0010b544 | 1;
  pcRam00108500 = congra_painel_apaga;
  return;
}

/* $08FF26 */
void congra_painel_apaga(Obj *o,Param *p,Entrada *in)

{
  bRam0010b544 = bRam0010b544 & 0x7f;
  bRam0010b644 = bRam0010b644 & 0x7f;
  pcRam00108500 = congra_retrato_para_o_lado;
  return;
}

/* $08FF3C */
void congra_retrato_para_o_lado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u8 *puVar2;
  u8 *puVar3;
  
  o->cont_flags = o->cont_flags + 1;
  pcRam00108500 = congra_espera_retrato;
  if (o->cont_flags < 4) {
    return;
  }
  o->cont_flags = 2;
  if (o->cont_flags < 2) {
    return;
  }
  camada_cria(o,p,in);
  pcRam00108500 = congra_espera_quadro;
  if (o->cont_flags < 3) {
    return;
  }
  bonus_enderecos(o,p,in);
  o->acao_a = 0x3c;
  pcRam00108500 = congra_espera_60;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010e4fc = 2;
  if ((bRam0010a7f2 & 1) == 0) {
    uRam0010e4fc = 3;
  }
  texto_grande(o,p,in,(void *)0xbb046);
  uRam0010e4fc = 10;
  texto_grande_em(o,p,in);
  texto_grande_em(o,p,in);
  congra_tempo_desenha(o,p,in);
  o->acao_a = 0x78;
  pcRam00108500 = congra_mostra_tempo_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((iRam00100094 != 0) && (iRam00100094 <= iRam0010ebfc)) {
    congra_texto_final(o,p,in);
    return;
  }
  iRam00100094 = iRam0010ebfc;
  puVar2 = (u8 *)0x108171;
  puVar3 = (u8 *)0x1082d5;
  if ((bRam0010ec35 & 1) != 0) {
    puVar2 = (u8 *)0x108371;
    puVar3 = (u8 *)0x1084d5;
  }
  uRam0010009c = *puVar2;
  uRam0010009d = *puVar3;
  pcRam00108500 = recorde_limpa;
  limpa_fix(o,p,in);
  pcRam00108500 = recorde_escreve;
  return;
}

/* $08FF48 */
void congra_espera_retrato(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u8 *puVar2;
  u8 *puVar3;
  
  if (o->cont_flags < 4) {
    return;
  }
  o->cont_flags = 2;
  if (o->cont_flags < 2) {
    return;
  }
  camada_cria(o,p,in);
  pcRam00108500 = congra_espera_quadro;
  if (o->cont_flags < 3) {
    return;
  }
  bonus_enderecos(o,p,in);
  o->acao_a = 0x3c;
  pcRam00108500 = congra_espera_60;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010e4fc = 2;
  if ((bRam0010a7f2 & 1) == 0) {
    uRam0010e4fc = 3;
  }
  texto_grande(o,p,in,(void *)0xbb046);
  uRam0010e4fc = 10;
  texto_grande_em(o,p,in);
  texto_grande_em(o,p,in);
  congra_tempo_desenha(o,p,in);
  o->acao_a = 0x78;
  pcRam00108500 = congra_mostra_tempo_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((iRam00100094 != 0) && (iRam00100094 <= iRam0010ebfc)) {
    congra_texto_final(o,p,in);
    return;
  }
  iRam00100094 = iRam0010ebfc;
  puVar2 = (u8 *)0x108171;
  puVar3 = (u8 *)0x1082d5;
  if ((bRam0010ec35 & 1) != 0) {
    puVar2 = (u8 *)0x108371;
    puVar3 = (u8 *)0x1084d5;
  }
  uRam0010009c = *puVar2;
  uRam0010009d = *puVar3;
  pcRam00108500 = recorde_limpa;
  limpa_fix(o,p,in);
  pcRam00108500 = recorde_escreve;
  return;
}

/* $08FF58 */
void congra_cria_quadro(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u8 *puVar2;
  u8 *puVar3;
  
  if (o->cont_flags < 2) {
    return;
  }
  camada_cria(o,p,in);
  pcRam00108500 = congra_espera_quadro;
  if (o->cont_flags < 3) {
    return;
  }
  bonus_enderecos(o,p,in);
  o->acao_a = 0x3c;
  pcRam00108500 = congra_espera_60;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010e4fc = 2;
  if ((bRam0010a7f2 & 1) == 0) {
    uRam0010e4fc = 3;
  }
  texto_grande(o,p,in,(void *)0xbb046);
  uRam0010e4fc = 10;
  texto_grande_em(o,p,in);
  texto_grande_em(o,p,in);
  congra_tempo_desenha(o,p,in);
  o->acao_a = 0x78;
  pcRam00108500 = congra_mostra_tempo_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((iRam00100094 != 0) && (iRam00100094 <= iRam0010ebfc)) {
    congra_texto_final(o,p,in);
    return;
  }
  iRam00100094 = iRam0010ebfc;
  puVar2 = (u8 *)0x108171;
  puVar3 = (u8 *)0x1082d5;
  if ((bRam0010ec35 & 1) != 0) {
    puVar2 = (u8 *)0x108371;
    puVar3 = (u8 *)0x1084d5;
  }
  uRam0010009c = *puVar2;
  uRam0010009d = *puVar3;
  pcRam00108500 = recorde_limpa;
  limpa_fix(o,p,in);
  pcRam00108500 = recorde_escreve;
  return;
}

/* $08FF76 */
void congra_espera_quadro(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u8 *puVar2;
  u8 *puVar3;
  
  if (o->cont_flags < 3) {
    return;
  }
  bonus_enderecos(o,p,in);
  o->acao_a = 0x3c;
  pcRam00108500 = congra_espera_60;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010e4fc = 2;
  if ((bRam0010a7f2 & 1) == 0) {
    uRam0010e4fc = 3;
  }
  texto_grande(o,p,in,(void *)0xbb046);
  uRam0010e4fc = 10;
  texto_grande_em(o,p,in);
  texto_grande_em(o,p,in);
  congra_tempo_desenha(o,p,in);
  o->acao_a = 0x78;
  pcRam00108500 = congra_mostra_tempo_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((iRam00100094 != 0) && (iRam00100094 <= iRam0010ebfc)) {
    congra_texto_final(o,p,in);
    return;
  }
  iRam00100094 = iRam0010ebfc;
  puVar2 = (u8 *)0x108171;
  puVar3 = (u8 *)0x1082d5;
  if ((bRam0010ec35 & 1) != 0) {
    puVar2 = (u8 *)0x108371;
    puVar3 = (u8 *)0x1084d5;
  }
  uRam0010009c = *puVar2;
  uRam0010009d = *puVar3;
  pcRam00108500 = recorde_limpa;
  limpa_fix(o,p,in);
  pcRam00108500 = recorde_escreve;
  return;
}

/* $08FF92 */
void congra_espera_60(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u8 *puVar2;
  u8 *puVar3;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uRam0010e4fc = 2;
  if ((bRam0010a7f2 & 1) == 0) {
    uRam0010e4fc = 3;
  }
  texto_grande(o,p,in,(void *)0xbb046);
  uRam0010e4fc = 10;
  texto_grande_em(o,p,in);
  texto_grande_em(o,p,in);
  congra_tempo_desenha(o,p,in);
  o->acao_a = 0x78;
  pcRam00108500 = congra_mostra_tempo_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((iRam00100094 != 0) && (iRam00100094 <= iRam0010ebfc)) {
    congra_texto_final(o,p,in);
    return;
  }
  iRam00100094 = iRam0010ebfc;
  puVar2 = (u8 *)0x108171;
  puVar3 = (u8 *)0x1082d5;
  if ((bRam0010ec35 & 1) != 0) {
    puVar2 = (u8 *)0x108371;
    puVar3 = (u8 *)0x1084d5;
  }
  uRam0010009c = *puVar2;
  uRam0010009d = *puVar3;
  pcRam00108500 = recorde_limpa;
  limpa_fix(o,p,in);
  pcRam00108500 = recorde_escreve;
  return;
}

/* $08FFF8 */
void congra_mostra_tempo_120(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u8 *puVar2;
  u8 *puVar3;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if ((iRam00100094 != 0) && (iRam00100094 <= iRam0010ebfc)) {
    congra_texto_final(o,p,in);
    return;
  }
  iRam00100094 = iRam0010ebfc;
  puVar2 = (u8 *)0x108171;
  puVar3 = (u8 *)0x1082d5;
  if ((bRam0010ec35 & 1) != 0) {
    puVar2 = (u8 *)0x108371;
    puVar3 = (u8 *)0x1084d5;
  }
  uRam0010009c = *puVar2;
  uRam0010009d = *puVar3;
  pcRam00108500 = recorde_limpa;
  limpa_fix(o,p,in);
  pcRam00108500 = recorde_escreve;
  return;
}

/* $09003E */
void recorde_limpa(Obj *o,Param *p,Entrada *in)

{
  limpa_fix(o,p,in);
  pcRam00108500 = recorde_escreve;
  return;
}

/* $09004E */
void recorde_escreve(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  texto_grande(o,p,in,(void *)0xbb00c);
  uRam0010e4fc = 0xff;
  pOVar1 = spawn_object(o,p,in,recorde_pisca_enter_your_name,0x7500);
  pOVar1->pai = o;
  o->cont_flags = 1;
  pcRam00108500 = recorde_abre_nome;
  return;
}

/* $090084 */
void recorde_abre_nome(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  int iVar2;
  
  if (o->cont_flags == 0) {
    return;
  }
  iVar2 = 0x108100;
  if ((bRam0010a7f2 & 1) == 0) {
    iVar2 = 0x108300;
  }
  bVar1 = bRam0010a818 | '\x01' << (*(byte *)(iVar2 + 0x170) & 1) + 3;
  bRam0010a818 = bVar1 | 0x80;
  pcRam00108500 = recorde_espera_nome;
  if ((bVar1 & 0x18) != 0) {
    return;
  }
  o->rotina = recorde_fim;
  recorde_fim(o,p,in);
  return;
}

/* $0900BA */
void recorde_espera_nome(Obj *o,Param *p,Entrada *in)

{
  if ((bRam0010a818 & 0x18) != 0) {
    return;
  }
  o->rotina = recorde_fim;
  recorde_fim(o,p,in);
  return;
}

/* $0900CC */
void recorde_fim(Obj *o,Param *p,Entrada *in)

{
  o->cont_flags = o->cont_flags + 1;
  limpa_fix(o,p,in);
  o->rotina = recorde_grava;
  return;
}

/* $0900DE */
void recorde_pisca_enter_your_name(Obj *o,Param *p,Entrada *in)

{
  if (o->pai->cont_flags < 2) {
    texto_8x16_em(o,p,in);
    return;
  }
  texto_8x16_em(o,p,in);
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $090122 */
void recorde_grava(Obj *o,Param *p,Entrada *in)

{
  uRam001085d2 = 0x5a;
  motor_0021ee(o,p,in);
  pcRam00108500 = congra_texto_final;
  if (cRam0010dae6 < '\0') {
    congra_texto_final(o,p,in);
    return;
  }
  recorde_ficha(o,p,in);
  pcRam00108536 = congra_texto_final;
  pcRam00108500 = (code *)0x2798;
  return;
}

/* $09015A */
/* WARNING: Removing unreachable block (ram,0x00090170) */
/* WARNING: Removing unreachable block (ram,0x00090180) */
/* WARNING: Removing unreachable block (ram,0x000901a0) */
/* WARNING: Removing unreachable block (ram,0x000901a2) */
/* WARNING: Removing unreachable block (ram,0x000901cc) */
/* WARNING: Removing unreachable block (ram,0x000901ce) */
/* WARNING: Removing unreachable block (ram,0x000901da) */
/* WARNING: Removing unreachable block (ram,0x000901fa) */
/* WARNING: Removing unreachable block (ram,0x000901fc) */
/* WARNING: Removing unreachable block (ram,0x0009021c) */
/* WARNING: Removing unreachable block (ram,0x0009021e) */
/* WARNING: Removing unreachable block (ram,0x0009023e) */
/* WARNING: Removing unreachable block (ram,0x00090240) */
/* WARNING: Removing unreachable block (ram,0x00090260) */
/* WARNING: Removing unreachable block (ram,0x00090262) */
/* WARNING: Removing unreachable block (ram,0x00090282) */
/* WARNING: Removing unreachable block (ram,0x00090284) */
/* WARNING: Removing unreachable block (ram,0x000902a2) */
/* WARNING: Removing unreachable block (ram,0x000902a4) */


void congra_texto_final(Obj *o,Param *p,Entrada *in)

{
  pcRam00108500 = congra_texto_final_espera_90;
  uRam001085d2 = 0x59;
  return;
}

/* $090168 */
void congra_texto_final_espera_90(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  sRam001085d2 = sRam001085d2 + -1;
  if (-1 < sRam001085d2) {
    return;
  }
  limpa_fix(o,p,in);
  if ((bRam0010ebf2 & 1) == 0) {
    texto_grande(o,p,in,(void *)0xbb0cc);
    o->acao_a = 0xf;
    pcRam00108500 = another_survivor_espera_15;
    uVar1 = o->acao_a - 1;
    o->acao_a = uVar1;
    if (-1 < (short)uVar1) {
      return;
    }
    texto_grande(o,p,in,(void *)0xbb123);
    texto_8x16(o,p,in,(void *)0xbb142);
    o->acao_a = 0x78;
    pcRam00108500 = another_survivor_espera_120;
    uVar1 = o->acao_a - 1;
    o->acao_a = uVar1;
    if (-1 < (short)uVar1) {
      return;
    }
    pcRam00108500 = pose_inicio;
    pose_inicio(o,p,in);
    return;
  }
  texto_grande(o,p,in,(void *)0xbb0e4);
  o->acao_a = 8;
  pcRam00108500 = very_good_fight;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb0f1);
  o->acao_a = 0xf;
  pcRam00108500 = very_good_you_are;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb0fb);
  o->acao_a = 8;
  pcRam00108500 = very_good_a;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb106);
  o->acao_a = 8;
  pcRam00108500 = very_good_marvelous;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb10b);
  o->acao_a = 8;
  pcRam00108500 = very_good_player;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb118);
  o->acao_a = 0x78;
  pcRam00108500 = very_good_espera_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    pose_inicio(o,p,in);
    return;
  }
  return;
}

/* $09019A */
void another_survivor_espera_15(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb123);
  texto_8x16(o,p,in,(void *)0xbb142);
  o->acao_a = 0x78;
  pcRam00108500 = another_survivor_espera_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  pcRam00108500 = pose_inicio;
  pose_inicio(o,p,in);
  return;
}

/* $0901C6 */
void another_survivor_espera_120(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  pcRam00108500 = pose_inicio;
  pose_inicio(o,p,in);
  return;
}

/* $0901F4 */
void very_good_fight(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb0f1);
  o->acao_a = 0xf;
  pcRam00108500 = very_good_you_are;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb0fb);
  o->acao_a = 8;
  pcRam00108500 = very_good_a;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb106);
  o->acao_a = 8;
  pcRam00108500 = very_good_marvelous;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb10b);
  o->acao_a = 8;
  pcRam00108500 = very_good_player;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb118);
  o->acao_a = 0x78;
  pcRam00108500 = very_good_espera_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    pose_inicio(o,p,in);
    return;
  }
  return;
}

/* $090216 */
void very_good_you_are(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb0fb);
  o->acao_a = 8;
  pcRam00108500 = very_good_a;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb106);
  o->acao_a = 8;
  pcRam00108500 = very_good_marvelous;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb10b);
  o->acao_a = 8;
  pcRam00108500 = very_good_player;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb118);
  o->acao_a = 0x78;
  pcRam00108500 = very_good_espera_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    pose_inicio(o,p,in);
    return;
  }
  return;
}

/* $090238 */
void very_good_a(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb106);
  o->acao_a = 8;
  pcRam00108500 = very_good_marvelous;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb10b);
  o->acao_a = 8;
  pcRam00108500 = very_good_player;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb118);
  o->acao_a = 0x78;
  pcRam00108500 = very_good_espera_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    pose_inicio(o,p,in);
    return;
  }
  return;
}

/* $09025A */
void very_good_marvelous(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb10b);
  o->acao_a = 8;
  pcRam00108500 = very_good_player;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb118);
  o->acao_a = 0x78;
  pcRam00108500 = very_good_espera_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    pose_inicio(o,p,in);
    return;
  }
  return;
}

/* $09027C */
void very_good_player(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  texto_grande(o,p,in,(void *)0xbb118);
  o->acao_a = 0x78;
  pcRam00108500 = very_good_espera_120;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    pose_inicio(o,p,in);
    return;
  }
  return;
}

/* $09029E */
void very_good_espera_120(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    pose_inicio(o,p,in);
    return;
  }
  return;
}

/* $0902A6 */
/* WARNING: Control flow encountered bad instruction data */
/* WARNING: Removing unreachable block (ram,0x0009036a) */


void pose_inicio(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  bool bVar2;
  
  uRam0010db9a = 1;
  uRam0010db9c = 0;
  uRam0010db9e = 1;
  uRam0010dba0 = 0x1b;
  bRam0010a788 = bRam0010a788 | 10;
  pcRam00108500 = pose_fecha_cortina;
  bVar2 = false;
  cortina_fecha(o,p,in);
  if (bVar2) {
    return;
  }
  limpa_objetos(o,p,in);
  func_0x00c004c8();
  bRam0010b544 = bRam0010b544 | 1;
  pOVar1 = spawn_object(o,p,in,pose_lutador_inicio,0x3500);
  pOVar1->pai = o;
  pOVar1 = spawn_object(o,p,in,game_over_inicio,0x3500);
  pOVar1->pai = o;
  bRam0010b344 = bRam0010b344 | 1;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  o->cont_flags = 0;
  pcRam00108500 = pose_abre_cortina;
  bVar2 = false;
  cortina_abre(o,p,in);
  if (!bVar2) {
    bRam0010b344 = 0;
    bRam0010a788 = bRam0010a788 & 0xf7;
    o->cont_flags = 1;
    uRam001085d2 = 0x78;
    pcRam00108500 = pose_espera_game_over;
    if (o->cont_flags == 3) {
      pcRam00108500 = pose_espera;
      uRam001085d2 = 0x77;
      return;
    }
    return;
  }
  return;
}

/* $0902CC */
/* WARNING: Control flow encountered bad instruction data */
/* WARNING: Removing unreachable block (ram,0x0009036a) */


void pose_fecha_cortina(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  u8 in_ZF;
  bool bVar2;
  
  cortina_fecha(o,p,in);
  if ((bool)in_ZF) {
    return;
  }
  limpa_objetos(o,p,in);
  func_0x00c004c8();
  bRam0010b544 = bRam0010b544 | 1;
  pOVar1 = spawn_object(o,p,in,pose_lutador_inicio,0x3500);
  pOVar1->pai = o;
  pOVar1 = spawn_object(o,p,in,game_over_inicio,0x3500);
  pOVar1->pai = o;
  bRam0010b344 = bRam0010b344 | 1;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  o->cont_flags = 0;
  pcRam00108500 = pose_abre_cortina;
  bVar2 = false;
  cortina_abre(o,p,in);
  if (!bVar2) {
    bRam0010b344 = 0;
    bRam0010a788 = bRam0010a788 & 0xf7;
    o->cont_flags = 1;
    uRam001085d2 = 0x78;
    pcRam00108500 = pose_espera_game_over;
    if (o->cont_flags == 3) {
      pcRam00108500 = pose_espera;
      uRam001085d2 = 0x77;
      return;
    }
    return;
  }
  return;
}

/* $090328 */
/* WARNING: Control flow encountered bad instruction data */
/* WARNING: Removing unreachable block (ram,0x0009036a) */


void pose_abre_cortina(Obj *o,Param *p,Entrada *in)

{
  u8 in_ZF;
  
  cortina_abre(o,p,in);
  if ((bool)in_ZF) {
    return;
  }
  uRam0010b344 = 0;
  bRam0010a788 = bRam0010a788 & 0xf7;
  o->cont_flags = 1;
  uRam001085d2 = 0x78;
  pcRam00108500 = pose_espera_game_over;
  if (o->cont_flags == 3) {
    pcRam00108500 = pose_espera;
    uRam001085d2 = 0x77;
    return;
  }
  return;
}

/* $090350 */
/* WARNING: Control flow encountered bad instruction data */


void pose_espera_game_over(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags != 3) {
    return;
  }
  pcRam00108500 = pose_espera;
  sRam001085d2 = sRam001085d2 + -1;
  if (-1 < sRam001085d2) {
    return;
  }
  pcRam00108500 = pose_fim;
  limpa_objetos(o,p,in);
  desliga_planos(o,p,in);
  limpa_fix(o,p,in);
  func_0x00c004c8();
  DAT_0010fdb6 = 0;
  DAT_0010fdb7 = 0;
  DAT_0010fdaf = 1;
  uRam0010a790 = 0;
  uRam0010a791 = 0;
  motor_00358c(o,p,in);
  uRam0010a784 = 0;
                    /* WARNING: Bad instruction - Truncating control flow here */
  halt_baddata();
}

/* $090362 */
/* WARNING: Control flow encountered bad instruction data */


void pose_espera(Obj *o,Param *p,Entrada *in)

{
  sRam001085d2 = sRam001085d2 + -1;
  if (-1 < sRam001085d2) {
    return;
  }
  pcRam00108500 = pose_fim;
  limpa_objetos(o,p,in);
  desliga_planos(o,p,in);
  limpa_fix(o,p,in);
  func_0x00c004c8();
  DAT_0010fdb6 = 0;
  DAT_0010fdb7 = 0;
  DAT_0010fdaf = 1;
  uRam0010a790 = 0;
  uRam0010a791 = 0;
  motor_00358c(o,p,in);
  uRam0010a784 = 0;
                    /* WARNING: Bad instruction - Truncating control flow here */
  halt_baddata();
}

/* $090372 */
/* WARNING: Control flow encountered bad instruction data */


void pose_fim(Obj *o,Param *p,Entrada *in)

{
  limpa_objetos(o,p,in);
  desliga_planos(o,p,in);
  limpa_fix(o,p,in);
  func_0x00c004c8();
  DAT_0010fdb6 = 0;
  DAT_0010fdb7 = 0;
  DAT_0010fdaf = 1;
  uRam0010a790 = 0;
  uRam0010a791 = 0;
  motor_00358c(o,p,in);
  uRam0010a784 = 0;
                    /* WARNING: Bad instruction - Truncating control flow here */
  halt_baddata();
}

/* $0903C0 */
void recorde_ficha(Obj *o,Param *p,Entrada *in)

{
  uRam0010e4fc = 10;
  if ((bRam0010ebf2 & 1) != 0) {
    uRam0010e4fc = 0xc;
  }
  texto_8x16_em(o,p,in);
  uRam0010e4fc = 0xff;
  texto_8x16_em(o,p,in);
  texto_8x16_em(o,p,in);
  recorde_ficha_tempo(o,p,in);
  uRam0010e4fc = 10;
  if ((bRam0010ebf2 & 1) != 0) {
    uRam0010e4fc = 0xc;
  }
  recorde_ficha_lutador(o,p,in);
  recorde_ficha_nome(o,p,in);
  recorde_ficha_modo(o,p,in);
  uRam0010e4fc = 0xff;
  o->rotina = recorde_ficha_parada;
  recorde_ficha_parada(o,p,in);
  return;
}

/* $09044A */
void recorde_ficha_parada(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $09044C */
void recorde_ficha_modo(Obj *o,Param *p,Entrada *in)

{
  fix_texto_com_posicao(o,p,in);
  return;
}

/* $09047C */
void recorde_ficha_tempo(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  char cVar2;
  
  cVar2 = '\0';
  iVar1 = iRam00100094;
  while (-1 < iVar1 + -6000) {
    cVar2 = cVar2 + '\x01';
    bcdAdjust(cVar2);
    iVar1 = iVar1 + -6000;
  }
  recorde_ficha_dois_digitos(o,p,in);
  cVar2 = '\0';
  while (-1 < iVar1 + -100) {
    cVar2 = cVar2 + '\x01';
    bcdAdjust(cVar2);
    iVar1 = iVar1 + -100;
  }
  recorde_ficha_dois_digitos(o,p,in);
  cVar2 = '\0';
  while (iVar1 = iVar1 + -1, -1 < iVar1) {
    cVar2 = cVar2 + '\x01';
    bcdAdjust(cVar2);
  }
  recorde_ficha_dois_digitos(o,p,in);
  return;
}

/* $0904E2 */
void recorde_ficha_dois_digitos(Obj *o,Param *p,Entrada *in)

{
  short unaff_D2w;
  ushort unaff_D7w;
  
  motor_00764a(o,p,in,CONCAT31((int3)(CONCAT22(unaff_D2w,0xa930) >> 8),
                               (char)((unaff_D7w & 0xf0) >> 4) + '0'));
  motor_00764a(o,p,in,CONCAT31((int3)(CONCAT22(unaff_D2w + 0x20,0xa930) >> 8),
                               ((byte)unaff_D7w & 0xf) + 0x30));
  return;
}

/* $09051E */
void recorde_ficha_lutador(Obj *o,Param *p,Entrada *in)

{
  int unaff_A2;
  
  texto_8x16_em(o,p,in);
  uRam0010e4fc = 2;
  if (*(char *)(unaff_A2 + 0x170) != '\0') {
    uRam0010e4fc = 3;
  }
  texto_8x16_em(o,p,in);
  uRam0010e4fc = 0xff;
  return;
}

/* $090572 */
void recorde_ficha_nome(Obj *o,Param *p,Entrada *in)

{
  uint uVar1;
  undefined3 uVar2;
  ushort uVar3;
  short sVar4;
  u8 *puVar5;
  int unaff_A2;
  
  texto_8x16_em(o,p,in);
  uVar3 = 0x7152;
  sVar4 = 2;
  puVar5 = (u8 *)0x100098;
  do {
    uVar2 = 0x24;
    if (*(char *)(unaff_A2 + 0x170) != '\0') {
      uVar2 = 0x34;
    }
    uVar1 = (uint)uVar3 << 0x10 | CONCAT31(uVar2,*puVar5);
    Ram003c0000 = uVar1;
    Ram003c0000 = uVar1 + 0x10100;
    Ram003c0000 = &UNK_00200200 + uVar1;
    Ram003c0000 = &UNK_00210300 + uVar1;
    uVar3 = uVar3 + 0x60;
    sVar4 = sVar4 + -1;
    puVar5 = puVar5 + 1;
  } while (sVar4 != -1);
  return;
}

/* $0905E6 */
void game_over_inicio(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  char cVar2;
  ushort uVar3;
  short sVar4;
  Obj *pOVar5;
  
  if (o->pai->cont_flags == 2) {
    sVar1 = 0;
    cVar2 = '\0';
    uVar3 = 0;
    sVar4 = 7;
    do {
      pOVar5 = spawn_object(o,(Param *)0x9066c,in,game_over_letra_inicio,0xd000);
      pOVar5->pai = o;
      *(u16 *)&pOVar5->field_0x2e = 0xffff;
      pOVar5->char_id = 0x28;
      pOVar5->camada = uVar3;
      pOVar5->field_0x3b = pOVar5->field_0x3b | 0x10;
      *(u16 *)&pOVar5->field_0x26 = 0x32;
      pOVar5->acao = *(ushort *)(sVar1 + 0x9066c);
      *(u16 *)&pOVar5->field_0x24 = *(u16 *)(sVar1 + 0x9067c);
      pOVar5->acao_e = *(ushort *)(congratulations_09068c + sVar1);
      pOVar5->field_0xce = cVar2;
      sVar1 = sVar1 + 2;
      cVar2 = cVar2 + '\x01';
      uVar3 = uVar3 + 0x100;
      sVar4 = sVar4 + -1;
    } while (sVar4 != -1);
    o->rotina = game_over_espera_letras;
    game_over_espera_letras(o,(Param *)0x9066c,in);
    return;
  }
  return;
}

/* $09068C */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */


void congratulations_09068c(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  int in_A1;
  
  *(byte *)(in_A1 + -1) = *(byte *)(in_A1 + -1) | 0x43;
  _DAT_0000011c = _DAT_0000011c | 0xd800fb;
  if (o->cont_flags < 8) {
    return;
  }
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  o->rotina = game_over_parado;
  game_over_parado(o,p,in);
  return;
}

/* $09069C */
void game_over_espera_letras(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  if (o->cont_flags < 8) {
    return;
  }
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  o->rotina = game_over_parado;
  game_over_parado(o,p,in);
  return;
}

/* $0906B4 */
void game_over_parado(Obj *o,Param *p,Entrada *in)

{
  return;
}

/* $0906D6 */
void game_over_letra_inicio(Obj *o,Param *p,Entrada *in)

{
  if ((byte)o->field_0xce < 4) {
    o->vel_x = 0;
    *(u32 *)&o->field_0xca = 0x1e000;
  }
  else {
    o->vel_x = 0;
    *(u32 *)&o->field_0xca = 0xfffe2000;
  }
  o->acao_a = *(ushort *)((short)((ushort)(byte)o->field_0xce * 2) + 0x906c6);
  o->rotina = game_over_letra_espera;
  game_over_letra_espera(o,p,in);
  return;
}

/* $09071A */
void game_over_letra_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->rotina = game_over_letra_vira;
    game_over_letra_vira(o,p,in);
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

/* $090728 */
void game_over_letra_vira(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  o->vel_x = *(int *)&o->field_0xca + o->vel_x;
  *(short *)&o->field_0x24 = *(short *)&o->vel_x + *(short *)&o->field_0x24;
  uVar1 = o->acao_e;
  if ((byte)o->field_0xce < 4) {
    if (*(short *)&o->field_0x24 < (short)uVar1) {
LAB_0008d330:
      anim_step(o,p,in);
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
  }
  else if ((short)uVar1 < *(short *)&o->field_0x24) goto LAB_0008d330;
  *(ushort *)&o->field_0x24 = uVar1;
  o->field_0xc6 = 0;
  o->rotina = game_over_letra_balanca;
  game_over_letra_balanca(o,p,in);
  return;
}

/* $090764 */
void game_over_letra_balanca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  short sVar4;
  ushort uVar5;
  
  sVar4 = *(short *)((short)((ushort)(byte)o->field_0xc6 * 2) + 0x907e6);
  o->field_0xc6 = o->field_0xc6 + '\x01';
  if (sVar4 < 0) {
    *(ushort *)&o->field_0x24 = o->acao_e;
    o->field_0x3a = 0xfd;
    o->acao_a = 2;
    o->rotina = game_over_letra_branca;
    game_over_letra_branca(o,p,in);
    return;
  }
  if (3 < (byte)o->field_0xce) {
    sVar4 = -sVar4;
  }
  *(ushort *)&o->field_0x24 = o->acao_e + sVar4;
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar1 = o->camada;
  uVar5 = (ushort)o;
  uVar3 = (uVar1 & 0xff8) >> 2;
  while( true ) {
    uVar2 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar2 == 0) break;
    if (uVar1 <= *(ushort *)(uVar2 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(ushort *)((short)uVar3 + 0x10a86c) = uVar5;
      uVar5 = uVar2;
    }
    uVar3 = uVar3 + 2;
  }
  if (uVar3 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar3;
  }
  *(ushort *)((short)uVar3 + 0x10a86c) = uVar5;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $0907AC */
void game_over_letra_branca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->field_0x3a = 0xfe;
    o->acao_a = 2;
    o->rotina = game_over_letra_preta;
    game_over_letra_preta(o,p,in);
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

/* $0907C6 */
void game_over_letra_preta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    o->field_0x3a = 0x4c;
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = game_over_letra_parada;
    game_over_letra_parada(o,p,in);
    return;
  }
  anim_step(o,p,in);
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

/* $0907E2 */
void game_over_letra_parada(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  anim_step(o,p,in);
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

/* $0907F0 */
void sobra_letra_inicio(Obj *o,Param *p,Entrada *in)

{
  anim_step(o,p,in);
  o->rotina = sobra_letra_espera;
  sobra_letra_espera(o,p,in);
  return;
}

/* $0907FC */
void sobra_letra_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->rotina = sobra_letra_entra;
    sobra_letra_entra(o,p,in);
    return;
  }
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

/* $09080A */
void sobra_letra_entra(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  o->vel_x = *(int *)&o->freio_x + o->vel_x;
  o->x = o->vel_x + o->x;
  if (*(short *)&o->x <= *(short *)&o->field_0xca) {
    *(short *)&o->x = *(short *)&o->field_0xca;
    o->acao_a = 2;
    o->rotina = sobra_letra_estica;
    sobra_letra_estica(o,p,in);
    return;
  }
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

/* $090836 */
void sobra_letra_estica(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    *(short *)&o->x = *(short *)&o->x + -2;
    *(u16 *)&o->field_0x2e = 0xe0ff;
    o->field_0x3a = 0xfe;
    o->acao_a = 2;
    o->rotina = sobra_letra_volta;
    sobra_letra_volta(o,p,in);
    return;
  }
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

/* $09085C */
void sobra_letra_volta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    *(short *)&o->x = *(short *)&o->x + 2;
    o->field_0x3a = 0xfd;
    *(u16 *)&o->field_0x2e = 0xffff;
    o->acao_a = 2;
    o->rotina = sobra_letra_branca;
    sobra_letra_branca(o,p,in);
    return;
  }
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

/* $090882 */
void sobra_letra_branca(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->field_0x3a = 0x4c;
    o->acao_a = 2;
    o->rotina = sobra_letra_preta;
    sobra_letra_preta(o,p,in);
    return;
  }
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

/* $09089C */
void sobra_letra_preta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = sobra_letra_parada;
    sobra_letra_parada(o,p,in);
    return;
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

/* $0908B2 */
void sobra_letra_parada(Obj *o,Param *p,Entrada *in)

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

/* $0908B6 */
void pose_lutador_inicio(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = 0x108100;
  if ((bRam0010ec35 & 1) != 0) {
    iVar1 = 0x108300;
  }
  o->acao_e = (short)((uint)iVar1 >> 0x10);
  o->timer_c4 = (short)iVar1;
  o->char_id = *(ushort *)(iVar1 + 0x70);
  o->field_0x30 = 0;
  o->field_0xda = *(u8 *)(iVar1 + 0xda);
  o->ex = *(byte *)(iVar1 + 0x1d6);
  o->modo_extra = *(byte *)(iVar1 + 0x1d5);
  motor_00492c(o,p,in);
  motor_0048ce(o,p,in);
  o->lado = 1;
  *(u16 *)&o->field_0x2e = 0xffff;
  o->camada = 0x80;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0xc6;
  o->acao = 0;
  anim_step(o,p,in);
  o->rotina = pose_lutador_espera;
  pose_lutador_espera(o,p,in);
  return;
}

/* $090924 */
void pose_lutador_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte bVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  if (o->pai->cont_flags == 1) {
    bVar2 = (byte)o->char_id;
    uVar4 = (ushort)bVar2;
    if (o->ex != 0) {
      if (bVar2 == 0x24) {
        uVar4 = 0x29;
      }
      else if (((bVar2 == 0x15) || (bVar2 == 0x16)) || (bVar2 == 0x17)) {
        uVar4 = uVar4 + 0x11;
      }
    }
    o->acao = *(ushort *)((short)(uVar4 * 2) + 0xbb14c);
    *(u8 *)&o->acao_b = 0;
    o->acao_a = 300;
    o->rotina = pose_lutador;
    pose_lutador(o,p,in);
    return;
  }
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar4 = o->camada;
  uVar5 = (ushort)o;
  uVar3 = (uVar4 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar4 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(ushort *)((short)uVar3 + 0x10a86c) = uVar5;
      uVar5 = uVar1;
    }
    uVar3 = uVar3 + 2;
  }
  if (uVar3 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar3;
  }
  *(ushort *)((short)uVar3 + 0x10a86c) = uVar5;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $09097E */
void pose_lutador(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  ushort uVar2;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((-1 < (short)uVar2) && (-1 < (char)o->quadro_flags)) {
    pose_lutador_som(o,p,in);
    return;
  }
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  o->rotina = pose_lutador_som;
  pose_lutador_som(o,p,in);
  return;
}

/* $09099A */
void pose_lutador_som(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if ((((o->char_id == 0x15) && (o->ex != 0)) && ((o->quadro_flags & 0x20) != 0)) &&
     (*(char *)&o->acao_b == '\0')) {
    *(u8 *)&o->acao_b = 1;
    play_sound(o,p,in,0x14);
    play_sound(o,p,in,0x5dc);
  }
  anim_step(o,p,in);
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

/* $0909D8 */
void congra_tempo_desenha(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  char cVar2;
  
  cVar2 = '\0';
  iVar1 = iRam0010ebfc;
  while (-1 < iVar1 + -6000) {
    cVar2 = cVar2 + '\x01';
    bcdAdjust(cVar2);
    iVar1 = iVar1 + -6000;
  }
  uRam0010e4fc = 10;
  desafio_tempo_dois_digitos(o,p,in);
  cVar2 = '\0';
  while (-1 < iVar1 + -100) {
    cVar2 = cVar2 + '\x01';
    bcdAdjust(cVar2);
    iVar1 = iVar1 + -100;
  }
  uRam0010e4fc = 10;
  desafio_tempo_dois_digitos(o,p,in);
  cVar2 = '\0';
  while (iVar1 = iVar1 + -1, -1 < iVar1) {
    cVar2 = cVar2 + '\x01';
    bcdAdjust(cVar2);
  }
  uRam0010e4fc = 10;
  desafio_tempo_dois_digitos(o,p,in);
  uRam0010e4fc = 0xff;
  return;
}

/* $090A56 */
void quadro_inicio(Obj *o,Param *p,Entrada *in)

{
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0xe;
  *(u16 *)&o->x = 0xfff0;
  *(u16 *)&o->field_0x1c = 0xf8;
  *(u32 *)&o->freio_x = 0;
  *(u32 *)&o->field_0xc6 = 0xfffe4000;
  camada_apaga_tiles(o,p,in);
  o->pai = (Obj *)0xe7102;
  camada_envia_tiles(o,p,in);
  o->rotina = quadro_desce;
  quadro_desce(o,p,in);
  return;
}

/* $090AB8 */
void quadro_desce(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->freio_x = *(int *)&o->field_0xc6 + *(int *)&o->freio_x;
  *(int *)&o->field_0x1c = *(int *)&o->freio_x + *(int *)&o->field_0x1c;
  if (0 < *(short *)&o->field_0x1c) {
    camada_desenha_2(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0;
  o->field_0xce = 0;
  o->rotina = quadro_balanca;
  quadro_balanca(o,p,in);
  return;
}

/* $090AE2 */
void quadro_balanca(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sVar1 = *(short *)((short)((ushort)(byte)o->field_0xce * 2) + 0x90b1a);
  o->field_0xce = o->field_0xce + '\x01';
  if (sVar1 != -1) {
    *(short *)&o->field_0x1c = sVar1;
    camada_desenha_2(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0;
  cRam001085d1 = cRam001085d1 + '\x01';
  o->rotina = camada_desenha_2;
  camada_desenha_2(o,p,in);
  return;
}

/* $090B24 */
void retrato_congra_inicio(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0xe;
  o->caixa0[0] = o->caixa0[0] | 0x20;
  camada_apaga_tiles(o,p,in);
  iVar1 = 0x108100;
  if ((bRam0010a7f2 & 1) == 0) {
    iVar1 = 0x108300;
  }
  o->acao_e = *(ushort *)(iVar1 + 0x70);
  *(u8 *)&o->timer_c4 = *(u8 *)(iVar1 + 0x1d6);
  o->field_0xda = *(u8 *)(iVar1 + 0xda);
  retrato_paletas(o,p,in);
  o->rotina = retrato_congra_acha_posicao;
  retrato_congra_acha_posicao(o,p,in);
  return;
}

/* $090B84 */
void retrato_congra_acha_posicao(Obj *o,Param *p,Entrada *in)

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
  o->rotina = retrato_congra_entra;
  retrato_congra_entra(o,p,in);
  return;
}

/* $090BF6 */
void retrato_congra_entra(Obj *o,Param *p,Entrada *in)

{
  o->vel_x = *(int *)&o->field_0xc6 + o->vel_x;
  o->x = o->vel_x + o->x;
  if (*(short *)&o->x < *(short *)&o->field_0xcc) {
    camada_desenha(o,p,in);
    return;
  }
  *(u16 *)&o->x = *(u16 *)&o->field_0xcc;
  o->rotina = retrato_congra_chega_devagar;
  retrato_congra_chega_devagar(o,p,in);
  return;
}

/* $090C1E */
void retrato_congra_chega_devagar(Obj *o,Param *p,Entrada *in)

{
  o->x = o->vel_x + o->x;
  if (*(short *)&o->x < *(short *)&o->field_0xca) {
    camada_desenha(o,p,in);
    return;
  }
  *(short *)&o->x = *(short *)&o->field_0xca;
  uRam0010b504 = 1;
  o->rotina = retrato_congra_espera;
  retrato_congra_espera(o,p,in);
  return;
}

/* $090C42 */
void retrato_congra_espera(Obj *o,Param *p,Entrada *in)

{
  if (bRam001085d1 < 3) {
    camada_desenha(o,p,in);
    return;
  }
  *(short *)&o->field_0xca = *(short *)&o->field_0xca + -0x50;
  o->vel_x = -0x40000;
  o->rotina = retrato_congra_vai_para_o_lado;
  retrato_congra_vai_para_o_lado(o,p,in);
  return;
}

/* $090C60 */
void retrato_congra_vai_para_o_lado(Obj *o,Param *p,Entrada *in)

{
  o->x = o->vel_x + o->x;
  if (*(short *)&o->field_0xca < *(short *)&o->x) {
    camada_desenha(o,p,in);
    return;
  }
  *(short *)&o->x = *(short *)&o->field_0xca;
  cRam001085d1 = cRam001085d1 + '\x01';
  o->rotina = retrato_congra_parado;
  retrato_congra_parado(o,p,in);
  return;
}

/* $090C82 */
void retrato_congra_parado(Obj *o,Param *p,Entrada *in)

{
  camada_desenha(o,p,in);
  return;
}

/* $090C86 */
void sobra_fundo(Obj *o,Param *p,Entrada *in)

{
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0xe;
  camada_apaga_tiles(o,p,in);
  o->pai = (Obj *)0xe4b62;
  camada_envia_tiles(o,p,in);
  o->rotina = camada_desenha;
  camada_desenha(o,p,in);
  return;
}

/* $090CD0 */
void sobra_fundo_rola(Obj *o,Param *p,Entrada *in)

{
  camada_reserva_sprites(o,p,in);
  *(u16 *)&o->field_0x60 = 0x20;
  o->vel_x = 0x10000;
  *(u32 *)&o->freio_x = 0x10000;
  camada_envia_tiles(o,p,in);
  camada_envia_tiles(o,p,in);
  camada_envia_tiles(o,p,in);
  camada_envia_tiles(o,p,in);
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  o->rotina = sobra_fundo_rola_2;
  sobra_fundo_rola_2(o,p,in);
  return;
}

/* $090D54 */
void sobra_fundo_rola_2(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->freio_x + *(int *)&o->field_0x1c;
  o->x = o->vel_x + o->x;
  camada_desenha(o,p,in);
  return;
}

/* $090D68 */
void congra_zera_variaveis(Obj *o,Param *p,Entrada *in)

{
  uRam0010b070 = 0x2e80;
  uRam0010b072 = 0x3d80;
  uRam0010b074 = 0x3c;
  uRam0010b07a = 0x80;
  uRam0010b07c = 0x1080;
  uRam0010b07e = 0x40;
  uRam0010a789 = 3;
  paletas_carrega(o,p,in);
  paletas_carrega(o,p,in);
  paletas_carrega(o,p,in);
  paletas_carrega(o,p,in);
  uRam0010b084 = 0;
  uRam0010b094 = 0;
  uRam0010b0a4 = 0xff00;
  uRam0010b0ac = 0xff00;
  uRam001085c2 = 0;
  uRam001085c6 = 0;
  uRam001085ca = 0;
  uRam001085ce = 0;
  uRam0010ed2c = 0;
  uRam0010ed42 = 0;
  uRam0010ec2c = 0;
  uRam0010ed2d = 0;
  return;
}

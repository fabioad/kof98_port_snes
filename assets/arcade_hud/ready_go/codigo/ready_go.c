/* C do Ghidra para as rotinas de ready_go; na dúvida, vale o .asm. */
/* $030EAE */
void ready_cria_letras(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  short sVar2;
  char cVar3;
  short sVar4;
  int extraout_A1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    comum_confere_memoria(o,p,in);
    sVar2 = 0;
    cVar3 = '\0';
    sVar4 = 4;
    do {
      spawn_object(o,(Param *)0x30f02,in,ready_letra_inicio,0xd000);
      letreiro_prepara_sprite(o,(Param *)0x30f02,in);
      *(byte *)(extraout_A1 + 0x3b) = *(byte *)(extraout_A1 + 0x3b) | 0x10;
      *(u16 *)(extraout_A1 + 0x72) = *(u16 *)(sVar2 + 0x30f02);
      *(char *)(extraout_A1 + 0xce) = cVar3;
      sVar2 = sVar2 + 2;
      cVar3 = cVar3 + '\x01';
      sVar4 = sVar4 + -1;
    } while (sVar4 != -1);
    o->field_0x3a = 0;
    o->rotina = ready_espera_letras;
    return;
  }
  return;
}

/* $030F0C */
void ready_espera_letras(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 5) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = ready_clarao;
  ready_clarao(o,p,in);
  return;
}

/* $030F20 */
void ready_clarao(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (o->cont_flags < 0xb) {
    return;
  }
  play_sound(o,p,in,0x49e);
  pOVar1 = spawn_object(o,p,in,paletas_ciclo_inicio,0x3500);
  pOVar1->pai = o;
  pOVar1->acao_b = 1;
  pOVar1->acao_e = 0xe80;
  pOVar1->timer_c4 = 0x74;
  *(u16 *)&pOVar1->field_0xc6 = 0;
  *(u16 *)&pOVar1->field_0xc8 = 0xe88;
  o->rotina = ready_segura;
  ready_segura(o,p,in);
  return;
}

/* $030F6A */
void ready_segura(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 0xc) {
    return;
  }
  o->acao_a = 10;
  o->rotina = ready_solta;
  ready_solta(o,p,in);
  return;
}

/* $030F80 */
void ready_solta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = ready_espera_saida;
  ready_espera_saida(o,p,in);
  return;
}

/* $030F92 */
void ready_espera_saida(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 0x12) {
    return;
  }
  o->acao_a = 10;
  o->rotina = go_cria_pecas;
  go_cria_pecas(o,p,in);
  return;
}

/* $030FA8 */
void go_cria_pecas(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  short sVar2;
  short sVar3;
  int extraout_A1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    sVar2 = 0;
    sVar3 = 1;
    do {
      spawn_object(o,p,in,go_peca_inicio,0xd000);
      letreiro_prepara_sprite(o,p,in);
      *(byte *)(extraout_A1 + 0x3b) = *(byte *)(extraout_A1 + 0x3b) | 0x10;
      *(u16 *)(extraout_A1 + 0x2e) = 0xff;
      *(u16 *)(extraout_A1 + 0x24) = 0xa0;
      *(u16 *)(extraout_A1 + 0x26) = 0x6f;
      *(short *)(extraout_A1 + 0x72) = sVar2;
      *(short *)(extraout_A1 + 0x72) = *(short *)(extraout_A1 + 0x72) + 0xb7;
      *(char *)(extraout_A1 + 0xd1) = (char)sVar2;
      sVar2 = sVar2 + 1;
      sVar3 = sVar3 + -1;
    } while (sVar3 != -1);
    o->rotina = go_clarao;
    go_clarao(o,p,in);
    return;
  }
  return;
}

/* $031004 */
void go_clarao(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (o->cont_flags < 0x16) {
    return;
  }
  pOVar1 = spawn_object(o,p,in,paletas_ciclo_inicio,0x3500);
  pOVar1->pai = o;
  pOVar1->acao_b = 1;
  pOVar1->acao_e = 0xe88;
  pOVar1->timer_c4 = 0x75;
  *(u16 *)&pOVar1->field_0xc6 = 0;
  *(u16 *)&pOVar1->field_0xc8 = 0xe90;
  o->rotina = go_locutor;
  go_locutor(o,p,in);
  return;
}

/* $031046 */
void go_locutor(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 0x17) {
    return;
  }
  play_sound(o,p,in,0x49f);
  o->acao_a = 0;
  o->rotina = go_solta;
  go_solta(o,p,in);
  return;
}

/* $031064 */
void go_solta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = go_fim;
  go_fim(o,p,in);
  return;
}

/* $031076 */
void go_fim(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 0x1c) {
    return;
  }
  o->pai->cont_flags = 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $03108E */
void ready_letra_inicio(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  o->field_0x3a = 0x74;
  sVar1 = (ushort)(byte)o->field_0xce * 2;
  o->acao_a = *(ushort *)(sVar1 + 0x31234);
  *(u16 *)&o->field_0x26 = 0x68;
  *(u16 *)&o->field_0x24 = *(u16 *)(sVar1 + 0x31248);
  anim_step(o,p,in);
  o->rotina = ready_letra_atraso;
  ready_letra_atraso(o,p,in);
  return;
}

/* $0310C6 */
void ready_letra_atraso(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = ready_letra_atraso_2;
  ready_letra_atraso_2(o,p,in);
  return;
}

/* $0310D4 */
void ready_letra_atraso_2(Obj *o,Param *p,Entrada *in)

{
  o->field_0x3a = 0xfe;
  o->acao_a = 2;
  o->rotina = ready_letra_contorno;
  ready_letra_contorno(o,p,in);
  return;
}

/* $0310E6 */
void ready_letra_contorno(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->field_0x3a = 0xfd;
    o->acao_a = 2;
    o->rotina = ready_letra_contorno_2;
    ready_letra_contorno_2(o,p,in);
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

/* $031100 */
void ready_letra_contorno_2(Obj *o,Param *p,Entrada *in)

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
    o->field_0x3a = 0x74;
    o->rotina = ready_letra_cheia;
    anim_step(o,p,in);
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

/* $031120 */
void ready_letra_cheia(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (5 < o->pai->cont_flags) {
    o->field_0x3a = 0xfe;
    o->acao_a = 2;
    o->rotina = ready_letra_clarao;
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

/* $031144 */
void ready_letra_clarao(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->field_0x3a = 0xfd;
    o->acao_a = 2;
    o->rotina = ready_letra_cor;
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

/* $031162 */
void ready_letra_cor(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    o->field_0x3a = 0x74;
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = ready_letra_parada;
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

/* $031182 */
void ready_letra_parada(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (0xc < o->pai->cont_flags) {
    o->vel_x = -0x280000;
    *(u32 *)&o->field_0xca = 0x1000;
    o->acao_a = *(ushort *)((short)((ushort)(byte)o->field_0xce * 2) + 0x3123e);
    o->rotina = ready_letra_estica;
    ready_letra_estica(o,p,in);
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

/* $0311BA */
void ready_letra_estica(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->rotina = ready_letra_sai;
    ready_letra_sai(o,p,in);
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

/* $0311C8 */
void ready_letra_sai(Obj *o,Param *p,Entrada *in)

{
  if ((byte)o->field_0xce < 3) {
    if (o->field_0xce == '\x02') {
      o->vel_x = 0;
      *(u32 *)&o->field_0xca = 0;
    }
    else {
      o->vel_x = 0;
      *(u32 *)&o->field_0xca = 0xfffee000;
    }
  }
  else {
    o->vel_x = 0;
    *(u32 *)&o->field_0xca = 0x12000;
  }
  o->rotina = ready_letra_some;
  ready_letra_some(o,p,in);
  return;
}

/* $03120A */
void ready_letra_some(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  short extraout_D1w;
  
  o->vel_x = *(int *)&o->field_0xca + o->vel_x;
  *(short *)&o->field_0x24 = *(short *)&o->vel_x + *(short *)&o->field_0x24;
  zoom_x_subtrai(o,p,in);
  uVar5 = (ushort)o;
  if (extraout_D1w != 0) {
    pbVar3 = &o->pai->cont_flags;
    *pbVar3 = *pbVar3 + 1;
    sRam0010a780 = sRam0010a780 + 2;
    *(ushort *)(sRam0010a780 + 0x10a700) = uVar5;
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

/* $031252 */
void go_peca_inicio(Obj *o,Param *p,Entrada *in)

{
  anim_step(o,p,in);
  o->acao_e = 0xa0;
  o->vel_x = (int)&UNK_00280000;
  *(u32 *)&o->field_0xc6 = 0xfffff000;
  *(u16 *)&o->field_0x24 = 0xffa0;
  if (o->cont_flags != 0) {
    o->vel_x = -0x280000;
    *(u32 *)&o->field_0xc6 = 0x1000;
    *(u16 *)&o->field_0x24 = 0x1a0;
  }
  o->rotina = go_peca_cresce;
  go_peca_cresce(o,p,in);
  return;
}

/* $031296 */
void go_peca_cresce(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  short extraout_D0w;
  ushort uVar5;
  
  zoom_x_soma(o,p,in);
  ko_peca_acelera_ate_alvo(o,p,in);
  if (extraout_D0w != 0) {
    o->field_0x2e = 0xff;
    pbVar3 = &o->pai->cont_flags;
    *pbVar3 = *pbVar3 + 1;
    o->rotina = go_peca_cresce_2;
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

/* $0312C0 */
void go_peca_cresce_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (0x11 < o->pai->cont_flags) {
    o->rotina = go_peca_espera;
    go_peca_espera(o,p,in);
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

/* $0312D4 */
void go_peca_espera(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->field_0x2e = 0xe7e7;
  o->acao_a = 2;
  o->rotina = go_peca_treme_0;
  go_peca_treme_0(o,p,in);
  return;
}

/* $0312E6 */
void go_peca_treme_0(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    *(u16 *)&o->field_0x2e = 0xcdcd;
    o->acao_a = 2;
    o->rotina = go_peca_treme_1;
    go_peca_treme_1(o,p,in);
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

/* $031300 */
void go_peca_treme_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    *(u16 *)&o->field_0x2e = 0xffff;
    o->field_0x3a = 0xfe;
    o->acao_a = 2;
    o->rotina = go_peca_treme_2;
    go_peca_treme_2(o,p,in);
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

/* $031320 */
void go_peca_treme_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->field_0x3a = 0xfd;
    o->acao_a = 2;
    o->rotina = go_peca_treme_3;
    go_peca_treme_3(o,p,in);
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

/* $03133A */
void go_peca_treme_3(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    o->field_0x3a = 0x75;
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = go_peca_parada;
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

/* $03135A */
void go_peca_parada(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (0x17 < o->pai->cont_flags) {
    o->acao_e = 0xb0;
    o->vel_x = 0xe0000;
    *(u32 *)&o->field_0xc6 = 0xfffe0000;
    if (o->cont_flags != 0) {
      o->acao_e = 0x90;
      o->vel_x = -0xe0000;
      *(u32 *)&o->field_0xc6 = 0x20000;
    }
    o->rotina = go_peca_segura;
    go_peca_segura(o,p,in);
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

/* $0313A0 */
void go_peca_segura(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  short extraout_D0w;
  ushort uVar5;
  
  ko_peca_acelera_ate_alvo(o,p,in);
  if (extraout_D0w != 0) {
    pbVar3 = &o->pai->cont_flags;
    *pbVar3 = *pbVar3 + 1;
    o->rotina = go_peca_estica_0;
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

/* $0313BC */
void go_peca_estica_0(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (o->pai->cont_flags == 0x1a) {
    o->rotina = go_peca_estica_1;
    go_peca_estica_1(o,p,in);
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

/* $0313D0 */
void go_peca_estica_1(Obj *o,Param *p,Entrada *in)

{
  o->field_0x3a = 0xfe;
  o->acao_a = 2;
  anim_step(o,p,in);
  o->rotina = go_peca_estica_2;
  go_peca_estica_2(o,p,in);
  return;
}

/* $0313E8 */
void go_peca_estica_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->field_0x3a = 0xfd;
    o->acao_a = 2;
    o->rotina = go_peca_estica_3;
    go_peca_estica_3(o,p,in);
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

/* $031402 */
void go_peca_estica_3(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->field_0x3a = 0x75;
    paletas_carrega_seguidas(o,p,in);
    o->rotina = go_peca_estica_4;
    go_peca_estica_4(o,p,in);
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

/* $031428 */
void go_peca_estica_4(Obj *o,Param *p,Entrada *in)

{
  o->acao_e = 0xffd0;
  o->vel_x = -0x100000;
  *(u32 *)&o->field_0xc6 = 0xfffe0000;
  if (o->cont_flags != 0) {
    o->acao_e = 0x16f;
    o->vel_x = 0x100000;
    *(u32 *)&o->field_0xc6 = 0x20000;
  }
  o->acao_a = 5;
  o->rotina = go_peca_sai;
  go_peca_sai(o,p,in);
  return;
}

/* $031466 */
void go_peca_sai(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->rotina = go_peca_some;
    go_peca_some(o,p,in);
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

/* $031474 */
void go_peca_some(Obj *o,Param *p,Entrada *in)

{
  zoom_x_subtrai(o,p,in);
  ko_peca_some(o,p,in);
  return;
}

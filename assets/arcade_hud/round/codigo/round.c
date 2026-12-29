/* C do Ghidra para as rotinas de round; na dúvida, vale o .asm. */
/* $02F79C */
void round_diretor(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (cRam0010a849 == '\a') {
    o->cont_flags = 1;
    o->rotina = round_entrada_inicio;
    round_entrada_inicio(o,p,in);
    return;
  }
  pOVar1 = spawn_object(o,p,in,round_pular_com_botao,0x4500);
  pOVar1->pai = o;
  o->acao_b = 10;
  o->rotina = round_cria_letreiro;
  round_cria_letreiro(o,p,in);
  return;
}

/* $02F7D4 */
void round_cria_letreiro(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_b - 1;
  o->acao_b = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  pOVar2 = spawn_object(o,p,in,round_letreiro_cria,0x3500);
  pOVar2->pai = o;
  *(u32 *)&pOVar2->field_0x10 = 0x524f554e;
  *(u32 *)&pOVar2->field_0x14 = 0x44535953;
  o->cont_flags = 0;
  o->rotina = round_espera_letreiro;
  round_espera_letreiro(o,p,in);
  return;
}

/* $02F808 */
void round_espera_letreiro(Obj *o,Param *p,Entrada *in)

{
  short extraout_D1w;
  Obj *pOVar1;
  
  if (o->cont_flags == 0) {
    return;
  }
  if (cRam0010a7f1 == '\0') {
    round_entrada_inicio(o,p,in);
    return;
  }
  if ((bRam0010a849 & 1) != 0) {
    motor_02feba(o,p,in);
    if (extraout_D1w == 0) {
      o->field_0xd0 = 2;
      pOVar1 = spawn_object(o,p,in,vs_oval_quadro_0,0x4500);
      pOVar1->pai = o;
      pOVar1->cont_flags = 0;
      pOVar1->acao_a = 8;
      o->rotina = round_entrada_rola;
      round_entrada_rola(o,p,in);
      return;
    }
  }
  bRam0010a83e = bRam0010a83e & 0xfb;
  o->rotina = round_entrada_limpa_nomes;
  return;
}

/* $02F82A */
void round_entrada_inicio(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  o->field_0xd0 = 2;
  pOVar1 = spawn_object(o,p,in,vs_oval_quadro_0,0x4500);
  pOVar1->pai = o;
  pOVar1->cont_flags = 0;
  pOVar1->acao_a = 8;
  o->rotina = round_entrada_rola;
  round_entrada_rola(o,p,in);
  return;
}

/* $02F854 */
void round_entrada_rola(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if (((char)o->field_0xd0 < '\0') || (uVar1 = o->acao_e + 2, o->acao_e = uVar1, -1 < (short)uVar1))
  {
    o->acao_e = 0;
    o->rotina = round_entrada_espera_vs;
  }
  uRam0010d92e = o->acao_e;
  paletas_soma_brilho_faixas(o,p,in,(void *)0x2f910);
  return;
}

/* $02F87E */
void round_entrada_espera_vs(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 2) {
    return;
  }
  o->acao_a = 0;
  o->rotina = round_entrada_pausa;
  round_entrada_pausa(o,p,in);
  return;
}

/* $02F894 */
void round_entrada_pausa(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam0010a83e = bRam0010a83e & 0xfb;
  o->rotina = round_entrada_limpa_nomes;
  return;
}

/* $02F8AA */
void round_entrada_limpa_nomes(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  u32 unaff_D2;
  
  if ((iRam00108500 != 0x2e3c4) && ((bRam0010a840 & 8) == 0)) {
    if ((bRam0010a83f & 0x18) != 0x18) {
      return;
    }
    uVar1 = (u16)((uint)unaff_D2 >> 0x10);
    fix_texto_grande(o,p,in,(void *)0xb4c38,CONCAT22(uVar1,0x70f8));
    fix_texto_grande(o,p,in,(void *)0xb4c38,CONCAT22(uVar1,0x7338));
    vs_oval_apaga(o,p,in);
  }
  o->cont_flags = o->cont_flags + 1;
  motor_004d7e(o,p,in,(void *)0x2fbd2,(void *)0x2fbda);
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $02F91A */
void round_pular_com_botao(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (o->pai->field_0xd0 != '\x02') {
    pOVar1 = o->pai;
    pOVar1->field_0xd0 = 0;
    if ((bRam0010da83 & 0x10) == 0) {
      return;
    }
    pOVar1->field_0xd0 = 0xff;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $030A28 */
void round_letreiro_cria(Obj *o,Param *p,Entrada *in)

{
  bool bVar1;
  short sVar2;
  short sVar3;
  int extraout_A1;
  int extraout_A1_00;
  
  o->cont_flags = 0;
  bVar1 = false;
  if ((bRam0010a849 & 1) == 0) {
    p = (Param *)0x10a85b;
    if ((bRam0010a7f1 < (byte)((cRam001000db + '\x01') * '\x02' + 1U)) &&
       ((bRam0010a868 != bRam0010a857 ||
        (p = (Param *)0x10a85b, bRam0010a857 < (byte)(cRam001000db + 1U))))) goto LAB_00030a72;
  }
  else if (bRam0010a7f1 < 5) goto LAB_00030a72;
  bVar1 = true;
LAB_00030a72:
  *(bool *)&o->acao_e = bVar1;
  if (bVar1) {
    round_cria_peca(o,p,in);
    *(u16 *)(extraout_A1_00 + 0x26) = 0x67;
    *(u8 *)(extraout_A1_00 + 0x73) = 0xd7;
    *(u16 *)(extraout_A1_00 + 0x24) = 0xa0;
    *(u8 *)(extraout_A1_00 + 0xd1) = 2;
    o->rotina = final_sincronismo_0;
    final_sincronismo_0(o,p,in);
    return;
  }
  sVar3 = 1;
  sVar2 = 0;
  do {
    round_cria_peca(o,(Param *)0x30b32,in);
    *(u16 *)(extraout_A1 + 0x26) = 0x67;
    *(u8 *)(extraout_A1 + 0x73) = *(u8 *)(sVar2 + 0x30b30);
    *(u16 *)(extraout_A1 + 0x24) = *(u16 *)((short)(sVar2 * 2) + 0x30b32);
    *(char *)(extraout_A1 + 0xd1) = (char)sVar2;
    *(u8 *)(extraout_A1 + 0xd6) = 7;
    sVar2 = sVar2 + 1;
    sVar3 = sVar3 + -1;
  } while (sVar3 != -1);
  o->rotina = round_sincronismo_0;
  round_sincronismo_0(o,(Param *)0x30b32,in);
  return;
}

/* $030AEC */
void round_letreiro_objeto(Obj *o,Param *p,Entrada *in)

{
  (*(code *)(*(short *)((short)((ushort)o->cont_flags * 2) + 0x30b04) + 0x30b04))();
  return;
}

/* $030B0A */
void round_cria_peca(Obj *o,Param *p,Entrada *in)

{
  int extraout_A1;
  
  spawn_object(o,p,in,round_letreiro_objeto,0xd000);
  letreiro_prepara_sprite(o,p,in);
  *(byte *)(extraout_A1 + 0x3b) = *(byte *)(extraout_A1 + 0x3b) | 0x10;
  *(u16 *)(extraout_A1 + 0x24) = 0xa0;
  *(u16 *)(extraout_A1 + 0x26) = 0x67;
  return;
}

/* $030B6C */
void round_sincronismo_0(Obj *o,Param *p,Entrada *in)

{
  play_sound(o,p,in,0x4a0);
  o->rotina = round_sincronismo_1;
  round_sincronismo_1(o,p,in);
  return;
}

/* $030B7A */
void round_sincronismo_1(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 2) {
    return;
  }
  o->acao_a = 0x1e;
  o->rotina = round_locutor;
  round_locutor(o,p,in);
  return;
}

/* $030B90 */
void round_locutor(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  play_sound(o,p,in,*(ushort *)((short)((ushort)bRam0010a7f1 * 2) + 0x30b5a));
  o->acao_a = 0x1e;
  o->rotina = round_sincronismo_2;
  round_sincronismo_2(o,p,in);
  return;
}

/* $030BBA */
void round_sincronismo_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = round_fim;
  round_fim(o,p,in);
  return;
}

/* $030BCC */
void round_fim(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  if (o->cont_flags < 5) {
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

/* $030BE2 */
void final_sincronismo_0(Obj *o,Param *p,Entrada *in)

{
  play_sound(o,p,in,0x4ad);
  o->rotina = final_locutor;
  final_locutor(o,p,in);
  return;
}

/* $030BF0 */
void final_locutor(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags == 0) {
    return;
  }
  o->acao_a = 0x3c;
  o->rotina = final_espera;
  final_espera(o,p,in);
  return;
}

/* $030C06 */
void final_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->cont_flags = o->cont_flags + 1;
  o->rotina = final_fim;
  final_fim(o,p,in);
  return;
}

/* $030C18 */
void final_fim(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  if (o->cont_flags < 3) {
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

/* $030C46 */
void final_abre_0(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    *(u16 *)&o->field_0x2e = 0xe7e7;
    o->acao_a = 2;
    o->rotina = final_abre_1;
    final_abre_1(o,p,in);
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

/* $030C60 */
void final_abre_1(Obj *o,Param *p,Entrada *in)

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
    o->rotina = final_abre_2;
    final_abre_2(o,p,in);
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

/* $030C7A */
void final_abre_2(Obj *o,Param *p,Entrada *in)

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
    o->rotina = final_abre_3;
    final_abre_3(o,p,in);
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

/* $030C9A */
void final_abre_3(Obj *o,Param *p,Entrada *in)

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
    o->rotina = final_abre_4;
    final_abre_4(o,p,in);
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

/* $030CB4 */
void final_abre_4(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    o->field_0x3a = 0x7c;
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = final_parado;
    final_parado(o,p,in);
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

/* $030CD0 */
void final_parado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (1 < o->pai->cont_flags) {
    o->rotina = final_fecha;
    final_fecha(o,p,in);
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

/* $030CE4 */
void final_fecha(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  short extraout_D1w;
  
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

/* $030CFE */
void round_peca_inicio(Obj *o,Param *p,Entrada *in)

{
  o->field_0x3a = 0x72;
  if (o->acao != 0xc0) {
    o->field_0x3a = 0x73;
  }
  o->acao_a = 1;
  anim_step(o,p,in);
  o->rotina = round_abre_0;
  round_abre_0(o,p,in);
  return;
}

/* $030D24 */
void round_abre_0(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    *(u16 *)&o->field_0x2e = 0xe7e7;
    o->acao_a = 2;
    o->rotina = round_abre_1;
    round_abre_1(o,p,in);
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

/* $030D3E */
void round_abre_1(Obj *o,Param *p,Entrada *in)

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
    o->rotina = round_abre_2;
    round_abre_2(o,p,in);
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

/* $030D58 */
void round_abre_2(Obj *o,Param *p,Entrada *in)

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
    o->rotina = round_abre_3;
    round_abre_3(o,p,in);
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

/* $030D78 */
void round_abre_3(Obj *o,Param *p,Entrada *in)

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
    o->rotina = round_abre_4;
    round_abre_4(o,p,in);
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

/* $030D92 */
void round_abre_4(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    o->field_0x3a = 0x7b;
    if (o->acao != 0xc0) {
      o->field_0x3a = 0x7c;
    }
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = round_parado;
    round_parado(o,p,in);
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

/* $030DBC */
void round_parado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (2 < o->pai->cont_flags) {
    o->rotina = round_fecha;
    round_fecha(o,p,in);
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

/* $030DD0 */
void round_fecha(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  short extraout_D1w;
  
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

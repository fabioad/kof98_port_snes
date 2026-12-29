/* C do Ghidra para as rotinas de perfect; na dúvida, vale o .asm. */
/* $0320FE */
void perfect_cria(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  pOVar1 = spawn_object(o,p,in,perfect_diretor_inicio,0x3500);
  pOVar1->pai = o;
  return;
}

/* $032114 */
void perfect_diretor_inicio(Obj *o,Param *p,Entrada *in)

{
  int extraout_A1;
  
  spawn_object(o,p,in,perfect_peca_abre,0x3500);
  letreiro_prepara_sprite(o,p,in);
  *(u16 *)(extraout_A1 + 0x72) = 0xcc;
  *(u16 *)(extraout_A1 + 0x24) = 0xa0;
  *(u16 *)(extraout_A1 + 0x26) = 0x8c;
  if (*(short *)&o->field_0x26 != 0) {
    *(u16 *)(extraout_A1 + 0x26) = *(u16 *)&o->field_0x26;
  }
  *(u32 *)(extraout_A1 + 0xc2) = 0xffffff;
  *(u8 *)(extraout_A1 + 0xd1) = 0;
  *(byte *)(extraout_A1 + 0x3b) = *(byte *)(extraout_A1 + 0x3b) | 0x10;
  o->acao_a = 0;
  *(u8 *)&o->acao_e = 0x7a;
  o->cont_flags = 0;
  o->rotina = perfect_clarao;
  return;
}

/* $032170 */
void perfect_clarao(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  if (o->cont_flags == 0) {
    *(u8 *)&o->acao_e = 0xfe;
    o->acao_a = 3;
  }
  else {
    *(u8 *)&o->acao_e = 0xfd;
    o->acao_a = 3;
  }
  o->cont_flags = o->cont_flags + 1;
  if (o->cont_flags != 3) {
    return;
  }
  o->acao_a = 10;
  o->rotina = perfect_locutor;
  perfect_locutor(o,p,in);
  return;
}

/* $0321B2 */
void perfect_locutor(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  play_sound(o,p,in,0x4a9);
  o->rotina = perfect_espera;
  perfect_espera(o,p,in);
  return;
}

/* $0321C8 */
void perfect_espera(Obj *o,Param *p,Entrada *in)

{
  if (o->pai->field_0xce == '\0') {
    return;
  }
  o->rotina = perfect_fim;
  return;
}

/* $0321DC */
void perfect_fim(Obj *o,Param *p,Entrada *in)

{
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $0321E0 */
void perfect_peca_abre(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  o->field_0x3a = *(u8 *)&o->pai->acao_e;
  if (o->pai->cont_flags == 3) {
    o->field_0x3a = 0x7a;
    o->acao_e = 0xff;
    o->field_0xca = 1;
    o->acao_a = 0x50;
    o->rotina = perfect_peca_parada;
    perfect_peca_parada(o,p,in);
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

/* $032212 */
void perfect_peca_parada(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->rotina = perfect_peca_fecha;
    perfect_peca_fecha(o,p,in);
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

/* $032220 */
void perfect_peca_fecha(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  short extraout_D0w;
  ushort uVar4;
  
  letreiro_encolhe_x(o,p,in);
  uVar4 = (ushort)o;
  if (extraout_D0w != 0) {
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

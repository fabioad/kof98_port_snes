/* C do Ghidra para as rotinas de rush_hits; na dúvida, vale o .asm. */
/* $01A4E0 */
void hits_soma_1_bcd(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  bVar1 = o->hits + 1;
  bcdAdjust(bVar1);
  o->hits = bVar1;
  return;
}

/* $01A4F2 */
void hits_subtrai_1_bcd(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  bVar1 = bcdAdjust(o->hits - 1);
  o->hits = bVar1;
  return;
}

/* $01A504 */
void rush_atualiza(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  char cVar2;
  u16 extraout_D0u;
  u16 extraout_D1u;
  
  if (cRam0010a83e < '\0') {
    return;
  }
  if (o->field_0x1cf == '\0') {
    if (o->hits < 2) {
      bVar1 = o->est4;
      o->est4 = bVar1 & 0xdf;
      if ((bVar1 & 0x20) != 0) {
        o->field_0x1d2 = o->field_0x1ce;
        o->field_0x1ce = 0;
        o->field_0x1cf = 0xd;
        return;
      }
    }
    else {
      o->est4 = o->est4 | 0x20;
      if (o->hits != o->field_0x1ce) {
        o->field_0x1ce = o->hits;
        *(u16 *)&o->field_0x1d0 = 0x1600;
        rush_desenha(o,p,in);
        return;
      }
    }
  }
  else {
    *(u16 *)&o->field_0x1d0 = 0x1600;
    if ((o->field_0x1d3 & 2) != 0) {
      *(u16 *)&o->field_0x1d0 = 0xf600;
    }
    rush_desenha(o,p,in);
    cVar2 = o->field_0x1cf + -1;
    o->field_0x1cf = cVar2;
    if (cVar2 == '\0') {
      fix_apaga_bloco(o,p,in,CONCAT22(extraout_D0u,*(u16 *)&o->field_0x1ca),
                      CONCAT22(extraout_D1u,*(short *)&o->field_0x1cc + -1),10,2);
    }
  }
  return;
}

/* $01A5A4 */
void rush_desenha(Obj *o,Param *p,Entrada *in)

{
  u32 in_D0;
  ushort d0;
  byte unaff_D7b;
  bool bVar1;
  
  fix_escreve_bloco(o,p,in,(void *)0x1a76a,
                    CONCAT22((short)((uint)in_D0 >> 0x10),*(u16 *)&o->field_0x1ca),
                    *(ushort *)&o->field_0x1cc,*(ushort *)&o->field_0x1d0,1);
  fix_posicao_para_vram(o,p,in,*(short *)&o->field_0x1ca + 4,*(short *)&o->field_0x1cc - 1);
  bVar1 = unaff_D7b >> 4 != 0;
  if (bVar1) {
    rush_digito_2x3(o,p,in);
  }
  d0 = *(short *)&o->field_0x1ca + 5;
  if (bVar1) {
    d0 = *(short *)&o->field_0x1ca + 6;
  }
  fix_posicao_para_vram(o,p,in,d0,*(short *)&o->field_0x1cc - 1);
  rush_digito_2x3(o,p,in);
  return;
}

/* $01A62E */
void rush_objeto_inicio(Obj *o,Param *p,Entrada *in)

{
  *(u8 *)&o->acao_a = 0;
  o->acao_b = 2;
  if ((o->cpu & 1) == 0) {
    o->acao_b = 0x1b;
  }
  o->acao_c = 8;
  o->rotina = rush_objeto_mostra;
  rush_objeto_mostra(o,p,in);
  return;
}

/* $01A654 */
void rush_objeto_mostra(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  u32 in_D0;
  ushort d0;
  bool bVar2;
  
  bVar1 = o->pai->hits;
  if (bVar1 == 0) {
    o->acao_a = 8;
    o->rotina = rush_objeto_apaga;
    rush_objeto_apaga(o,p,in);
    return;
  }
  if (bVar1 != *(byte *)&o->acao_a) {
    *(byte *)&o->acao_a = bVar1;
    fix_escreve_bloco(o,p,in,(void *)0x1a76a,CONCAT22((short)((uint)in_D0 >> 0x10),o->acao_b),
                      o->acao_c,0x1600,1);
    fix_posicao_para_vram(o,p,in,o->acao_b + 4,o->acao_c - 1);
    bVar2 = *(byte *)&o->acao_a >> 4 != 0;
    if (bVar2) {
      rush_digito_2x3(o,p,in);
    }
    d0 = o->acao_b + 5;
    if (bVar2) {
      d0 = o->acao_b + 6;
    }
    fix_posicao_para_vram(o,p,in,d0,o->acao_c - 1);
    rush_digito_2x3(o,p,in);
    return;
  }
  return;
}

/* $01A706 */
void rush_objeto_apaga(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u32 in_D0;
  u32 in_D1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    fix_apaga_bloco(o,p,in,CONCAT22((short)((uint)in_D0 >> 0x10),o->acao_b),
                    CONCAT22((short)((uint)in_D1 >> 0x10),o->acao_c - 1),10,2);
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  return;
}

/* $01A72C */
void rush_digito_2x3(Obj *o,Param *p,Entrada *in)

{
  u32 in_D0;
  int iVar1;
  u8 *in_A0;
  
  iVar1 = CONCAT31((int3)((uint)in_D0 >> 8),*in_A0);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT31((int3)((uint)(iVar1 + 0x200000) >> 8),in_A0[1]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT31((int3)((uint)(iVar1 + -0x1f0000) >> 8),in_A0[2]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT31((int3)((uint)(iVar1 + 0x200000) >> 8),in_A0[3]);
  Ram003c0000 = iVar1;
  iVar1 = CONCAT31((int3)((uint)(iVar1 + -0x1f0000) >> 8),in_A0[4]);
  Ram003c0000 = iVar1;
  Ram003c0000 = CONCAT31((int3)((uint)(iVar1 + 0x200000) >> 8),in_A0[5]);
  return;
}

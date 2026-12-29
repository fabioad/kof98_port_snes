/* C do Ghidra para as rotinas de counter_critical; na dúvida, vale o .asm. */
/* $01A92A */
void aviso_cria(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (-1 < cRam0010a83e) {
    pOVar1 = spawn_object(o,p,in,aviso_inicio_branco,0x3000);
    pOVar1->pai = o;
    pOVar1->cpu = o->cpu;
    return;
  }
  return;
}

/* $01A954 */
void aviso_inicio_branco(Obj *o,Param *p,Entrada *in)

{
  u32 uVar1;
  int iVar2;
  ushort uVar3;
  
  uVar1 = *(u32 *)((short)(o->acao_a * 4) + 0x1aa6c);
  o->acao_e = (short)((uint)uVar1 >> 0x10);
  o->timer_c4 = (short)uVar1;
  uVar3 = 0x1b;
  o->acao_d = 0x20;
  if ((o->cpu & 1) != 0) {
    uVar3 = 2;
    o->acao_d = -o->acao_d;
  }
  iVar2 = fix_posicao_para_vram(o,p,in,uVar3,10);
  uVar3 = (ushort)((uint)iVar2 >> 0x10);
  o->acao_b = uVar3;
  uRam0010e4fc = 0xe;
  fix_desenha_mapa(o,p,in,*(void **)&o->acao_e,uVar3);
  *(u16 *)&o->field_0x32 = 2;
  o->rotina = aviso_cor_f;
  aviso_cor_f(o,p,in);
  return;
}

/* $01A9B0 */
void aviso_cor_f(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  if (cRam0010a83e < '\0') {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  sVar1 = *(short *)&o->field_0x32 + -1;
  *(short *)&o->field_0x32 = sVar1;
  if (sVar1 < 0) {
    uRam0010e4fc = 0xf;
    fix_desenha_mapa(o,p,in,*(void **)&o->acao_e,o->acao_b);
    *(u16 *)&o->field_0x32 = 2;
    o->rotina = aviso_segura;
    aviso_segura(o,p,in);
    return;
  }
  return;
}

/* $01A9E0 */
void aviso_segura(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  if (cRam0010a83e < '\0') {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  sVar1 = *(short *)&o->field_0x32 + -1;
  *(short *)&o->field_0x32 = sVar1;
  if (sVar1 < 0) {
    *(u16 *)&o->field_0x32 = 0x30;
    o->rotina = aviso_mostra;
    aviso_mostra(o,p,in);
    return;
  }
  return;
}

/* $01A9FC */
void aviso_mostra(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  if (cRam0010a83e < '\0') {
    sRam0010a780 = sRam0010a780 + 2;
    *(short *)(sRam0010a780 + 0x10a700) = (short)o;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  uRam0010e4fc = 0xff;
  fix_desenha_mapa(o,p,in,*(void **)&o->acao_e,o->acao_b);
  sVar1 = *(short *)&o->field_0x32 + -1;
  *(short *)&o->field_0x32 = sVar1;
  if (sVar1 < 0) {
    *(u16 *)&o->field_0x32 = 0x10;
    o->rotina = aviso_desliza_para_fora;
    aviso_desliza_para_fora(o,p,in);
    return;
  }
  return;
}

/* $01AA2C */
void aviso_desliza_para_fora(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  u32 in_D0;
  
  if (-1 < cRam0010a83e) {
    fix_apaga_bloco_2(o,p,in,CONCAT22((short)((uint)in_D0 >> 0x10),o->acao_b),10,2);
    o->acao_b = o->acao_d + o->acao_b;
    uRam0010e4fc = 0xff;
    fix_desenha_mapa_2(o,p,in,*(void **)&o->acao_e,o->acao_b);
    sVar1 = *(short *)&o->field_0x32 + -1;
    *(short *)&o->field_0x32 = sVar1;
    if (-1 < sVar1) {
      return;
    }
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* C do Ghidra para as rotinas de special_rush; na dúvida, vale o .asm. */
/* $01A8AA */
void special_rush_desenha(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  o->acao_b = 3;
  if ((o->cpu & 1) == 0) {
    o->acao_b = 0x17;
  }
  o->acao_c = 0xe;
  iVar1 = fix_posicao_para_vram(o,p,in,o->acao_b,o->acao_c);
  fix_escreve_texto(o,p,in,(void *)0x1a91a,CONCAT22((short)((uint)iVar1 >> 0x10),0xf00),0x200000);
  o->acao_a = 0x30;
  o->rotina = special_rush_espera_e_apaga;
  special_rush_espera_e_apaga(o,p,in);
  return;
}

/* $01A8F6 */
void special_rush_espera_e_apaga(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u32 in_D0;
  u32 in_D1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if ((short)uVar1 < 0) {
    fix_apaga_bloco(o,p,in,CONCAT22((short)((uint)in_D0 >> 0x10),o->acao_b),
                    CONCAT22((short)((uint)in_D1 >> 0x10),o->acao_c),0xd,0);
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

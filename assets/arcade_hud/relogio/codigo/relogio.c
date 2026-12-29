/* C do Ghidra para as rotinas de relogio; na dúvida, vale o .asm. */
/* $02D808 */
void relogio_digitos_pequenos(Obj *o,Param *p,Entrada *in)

{
  byte in_D1b;
  
  relogio_digito_2x2(o,p,in);
  if (in_D1b >> 4 == 6) {
    relogio_ponta_do_6(o,p,in);
  }
  if (in_D1b >> 4 == 7) {
    relogio_ponta_do_7(o,p,in);
  }
  relogio_digito_2x2(o,p,in);
  if ((in_D1b & 0xf) == 6) {
    relogio_ponta_do_6(o,p,in);
  }
  if ((in_D1b & 0xf) == 7) {
    relogio_ponta_do_7(o,p,in);
  }
  return;
}

/* $02D880 */
void relogio_ponta_do_6(Obj *o,Param *p,Entrada *in)

{
  u16 in_D0w;
  
  Ram003c0000 = CONCAT22(in_D0w,0xa698);
  return;
}

/* $02D88E */
void relogio_ponta_do_7(Obj *o,Param *p,Entrada *in)

{
  u16 in_D0w;
  
  Ram003c0000 = CONCAT22(in_D0w,0xa699);
  return;
}

/* $02D89C */
void relogio_digito_2x2(Obj *o,Param *p,Entrada *in)

{
  int in_D0;
  int iVar1;
  char unaff_D4b;
  
  Ram003c0000 = in_D0;
  iVar1 = CONCAT22((short)((uint)(in_D0 + 0x200000) >> 0x10),(short)(in_D0 + 0x200000) + 1);
  Ram003c0000 = iVar1;
  iVar1 = iVar1 + 0x10000;
  iVar1 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + 0x10);
  if (unaff_D4b != '\x06') {
    Ram003c0000 = iVar1;
  }
  iVar1 = iVar1 + -0x200000;
  if (unaff_D4b != '\a') {
    Ram003c0000 = CONCAT22((short)((uint)iVar1 >> 0x10),(short)iVar1 + -1);
  }
  return;
}

/* $0305D0 */
void relogio_numero_bcd(Obj *o,Param *p,Entrada *in)

{
  uint unaff_D2;
  ushort unaff_D7w;
  
  fix_numero(o,p,in,(unaff_D7w & 0xf0) >> 4,unaff_D2);
  fix_numero(o,p,in,unaff_D7w & 0xf,unaff_D2 << 0x10 | unaff_D2 >> 0x10);
  return;
}

/* $0305F2 */
void relogio_reinicia(Obj *o,Param *p,Entrada *in)

{
  Ram003c0000 = CONCAT22(0x725d,(ushort)bRam0010e4fc << 0xc | 0x327);
  Ram003c0000 = CONCAT22(0x72bd,(ushort)bRam0010e4fc << 0xc | 0x322);
  return;
}

/* $030656 */
void relogio_conta(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  byte bVar2;
  u8 uVar3;
  char cVar4;
  
  if ((char)bRam0010a83d < '\0') {
    return;
  }
  if (((bRam0010a83d & 4) == 0) && ((bRam00100000 & 4) != 0)) {
    return;
  }
  cVar4 = cRam0010a83b == '\0';
  cRam0010a83b = cRam0010a83b + -1;
  if (cRam0010a83b != '\0') {
    return;
  }
  if (((bRam0010a83d & 4) != 0) && (cVar4 = bRam0010ecc8 < 5, bRam0010ecc8 != 5)) {
    play_sound(o,p,in,0x20);
  }
  uVar3 = bcdAdjust((cRam0010a83a + -1) - cVar4);
  if (-1 < cRam0010a83a) {
    cRam0010a83a = uVar3;
    cRam0010a83b = uRam0010a83c;
    if ((bRam0010a83d & 4) != 0) {
      cRam0010a83b = 1;
    }
    return;
  }
  bRam0010a840 = bRam0010a840 | 0x80;
  bRam0010a841 = bRam0010a841 | 3;
  bVar1 = bRam0010a83d | 0x80;
  cRam0010a83a = 0;
  bRam0010a786 = bRam0010a786 & 0xfd;
  if (sRam0010ecc2 == 0) {
    sRam0010ecc2 = 300;
  }
  bVar2 = bRam0010a83d & 4;
  bRam0010a83d = bVar1;
  if (bVar2 == 0) {
    play_sound(o,p,in,0x1b);
  }
  return;
}

/* $0306F0 */
void relogio_desenha(Obj *o,Param *p,Entrada *in)

{
  uint unaff_D2;
  u16 uVar1;
  
  if (cRam0010ecca != '\0') {
    if (cRam0010eccf == '\0') {
      Ram003c0000 = 0x72448c4d;
      Ram003c0000 = 0x72458c5d;
    }
    if (cRam0010ecd0 == '\0') {
      Ram003c0000 = 0x72a46b4d;
      Ram003c0000 = 0x72a56b5d;
    }
    return;
  }
  if (cRam0010ecc8 != '\x05') {
    uVar1 = 0xe800;
    if (((bRam0010a83d & 4) == 0) && (bRam0010a83a < 0x11)) {
      if ((bRam0010008f & 3) == 0) {
        bRam0010a83d = bRam0010a83d ^ 2;
      }
      if ((bRam0010a83d & 2) != 0) {
        uVar1 = 0x800;
      }
    }
    fix_digito_2x4(o,p,in,CONCAT31((int3)(CONCAT22(0x7243,uVar1) >> 8),
                                   *(u8 *)((short)((ushort)(unaff_D2 >> 4) & 0xf) + 0x307bc)
                                  ));
    fix_digito_2x4(o,p,in,CONCAT31((int3)(CONCAT22(0x7283,uVar1) >> 8),
                                   *(u8 *)((short)((ushort)unaff_D2 & 0xf) + 0x307c6)));
    return;
  }
  uRam0010e4fc = 0xff;
  fix_texto_com_posicao(o,p,in,(void *)0x307d0,CONCAT22((short)(unaff_D2 >> 0x10),0x7243));
  return;
}

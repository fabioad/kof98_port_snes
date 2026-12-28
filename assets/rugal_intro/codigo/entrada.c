/* Cena antes da luta contra o Omega Rugal (KOF'98): saída do Ghidra, só para leitura.
   Tipos em decomp/kof98/_motor/kof98.h; o objeto do diretor é $108500. */

/* $02B5AE */
void entrada_espera_escurecer(Obj *o,Param *p,Entrada *in)

{
  char extraout_D0b;
  byte bVar1;
  short extraout_D0w;
  short extraout_D1w;
  ushort uVar2;
  void *a0;
  int extraout_A0;
  bool bVar3;
  
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    return;
  }
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in,*(void **)&o->field_0x8c);
  play_music(o,p,in,0xe);
  uRam001035e4 = 0x20082;
  conta_vencidos(o,p,in);
  if (((extraout_D0b == '\x06') && (cRam0010a7f2 < '\x03')) && ((char)bRam0010a849 < '\x02')) {
    bVar1 = bRam0010ebe6 & 0x20;
    bRam0010ebe6 = bRam0010ebe6 | 0x20;
    if (bVar1 == 0) {
      bRam0010a786 = bRam0010a786 | 1;
      pcRam00108500 = diretor_inicio;
      return;
    }
  }
  uRam0010db9a = 1;
  uRam0010db9c = 0;
  uRam0010db9e = 1;
  uRam0010dba0 = 0x1b;
  bRam0010a788 = bRam0010a788 | 10;
  pcRam00108500 = (code *)0x2b63c;
  bVar3 = false;
  motor_002cc8(o,p,in);
  if (bVar3) {
    return;
  }
  if (cRam0010a7f2 == '\x03') {
    bVar1 = DAT_0010fd96;
    if ((bRam0010a849 & 2) == 0) {
      if (bRam0010ec35 == 0) {
        a0 = (void *)0x10a84a;
        if (cRam0010ebfb != '\0') {
          a0 = (void *)0x10a85b;
          bVar1 = DAT_0010fd9c;
        }
      }
      else {
        a0 = (void *)0x10a85b;
        bVar1 = DAT_0010fd9c;
        if ((bRam0010ec35 & 2) == 0) {
          a0 = (void *)0x10a84a;
          bVar1 = DAT_0010fd96;
        }
      }
    }
    else {
      a0 = (void *)0x10a84a;
      if (sRam0010daf8 != 0) {
        a0 = (void *)0x10a85b;
        bVar1 = DAT_0010fd9c;
      }
    }
    uVar2 = (ushort)((bVar1 & 0x20) != 0);
    if ((bVar1 & 0x40) != 0) {
      uVar2 = 2;
    }
    bVar1 = *(byte *)((int)a0 + (short)uVar2 + 10);
    motor_02cbbe(o,p,in,a0,(ushort)*(byte *)((int)a0 + (short)(ushort)bVar1 + 4),(uint)bVar1);
    uRam0010ed5f = *(u8 *)(extraout_D0w + 0xb3c00);
    if ((extraout_D1w == 0) && ((*(byte *)(extraout_A0 + 0x10) & '\x01' << (bVar1 & 7)) != 0)) {
      uRam0010ed5f = 0x11;
    }
    if (*(char *)(extraout_A0 + 1) == '&') {
      uRam0010ed5f = 0x15;
    }
  }
  uRam0010a84d = 0;
  uRam0010a857 = 0;
  uRam0010a858 = 0;
  uRam0010a859 = 0;
  uRam0010a85e = 0;
  uRam0010a868 = 0;
  uRam0010a869 = 0;
  uRam0010a86a = 0;
  uRam0010a7f1 = 0;
  bRam0010ec35 = 0;
  bRam0010a83e = bRam0010a83e & 0xfb;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  desliga_planos(o,p,in);
  limpa_objetos(o,p,in);
  func_0x00c004c8();
  if ((bRam0010a788 & 4) == 0) {
    motor_001bc8(o,p,in);
    o->acao_a = 0x3c;
    pcRam00108500 = (code *)0x2b76c;
    return;
  }
  bRam0010ebe6 = bRam0010ebe6 & 0xef;
  pcRam00108500 = (code *)0x2e52c;
  random(o,p,in);
  return;
}


/* $02B5E4 */
void entrada_decide(Obj *o,Param *p,Entrada *in)

{
  char extraout_D0b;
  byte bVar1;
  short extraout_D0w;
  short extraout_D1w;
  ushort uVar2;
  void *a0;
  int extraout_A0;
  bool bVar3;
  
  conta_vencidos(o,p,in);
  if (((extraout_D0b == '\x06') && (cRam0010a7f2 < '\x03')) && ((char)bRam0010a849 < '\x02')) {
    bVar1 = bRam0010ebe6 & 0x20;
    bRam0010ebe6 = bRam0010ebe6 | 0x20;
    if (bVar1 == 0) {
      bRam0010a786 = bRam0010a786 | 1;
      pcRam00108500 = diretor_inicio;
      return;
    }
  }
  uRam0010db9a = 1;
  uRam0010db9c = 0;
  uRam0010db9e = 1;
  uRam0010dba0 = 0x1b;
  bRam0010a788 = bRam0010a788 | 10;
  pcRam00108500 = (code *)0x2b63c;
  bVar3 = false;
  motor_002cc8(o,p,in);
  if (bVar3) {
    return;
  }
  if (cRam0010a7f2 == '\x03') {
    bVar1 = DAT_0010fd96;
    if ((bRam0010a849 & 2) == 0) {
      if (bRam0010ec35 == 0) {
        a0 = (void *)0x10a84a;
        if (cRam0010ebfb != '\0') {
          a0 = (void *)0x10a85b;
          bVar1 = DAT_0010fd9c;
        }
      }
      else {
        a0 = (void *)0x10a85b;
        bVar1 = DAT_0010fd9c;
        if ((bRam0010ec35 & 2) == 0) {
          a0 = (void *)0x10a84a;
          bVar1 = DAT_0010fd96;
        }
      }
    }
    else {
      a0 = (void *)0x10a84a;
      if (sRam0010daf8 != 0) {
        a0 = (void *)0x10a85b;
        bVar1 = DAT_0010fd9c;
      }
    }
    uVar2 = (ushort)((bVar1 & 0x20) != 0);
    if ((bVar1 & 0x40) != 0) {
      uVar2 = 2;
    }
    bVar1 = *(byte *)((int)a0 + (short)uVar2 + 10);
    motor_02cbbe(o,p,in,a0,(ushort)*(byte *)((int)a0 + (short)(ushort)bVar1 + 4),(uint)bVar1);
    uRam0010ed5f = *(u8 *)(extraout_D0w + 0xb3c00);
    if ((extraout_D1w == 0) && ((*(byte *)(extraout_A0 + 0x10) & '\x01' << (bVar1 & 7)) != 0)) {
      uRam0010ed5f = 0x11;
    }
    if (*(char *)(extraout_A0 + 1) == '&') {
      uRam0010ed5f = 0x15;
    }
  }
  uRam0010a84d = 0;
  uRam0010a857 = 0;
  uRam0010a858 = 0;
  uRam0010a859 = 0;
  uRam0010a85e = 0;
  uRam0010a868 = 0;
  uRam0010a869 = 0;
  uRam0010a86a = 0;
  uRam0010a7f1 = 0;
  bRam0010ec35 = 0;
  bRam0010a83e = bRam0010a83e & 0xfb;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  desliga_planos(o,p,in);
  limpa_objetos(o,p,in);
  func_0x00c004c8();
  if ((bRam0010a788 & 4) == 0) {
    motor_001bc8(o,p,in);
    o->acao_a = 0x3c;
    pcRam00108500 = (code *)0x2b76c;
    return;
  }
  bRam0010ebe6 = bRam0010ebe6 & 0xef;
  pcRam00108500 = (code *)0x2e52c;
  random(o,p,in);
  return;
}


/* $02DA20 */
void conta_vencidos(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sVar1 = 0x1f;
  do {
    sVar1 = sVar1 + -1;
  } while (sVar1 != -1);
  return;
}


/* C do Ghidra para as rotinas de winner; na dúvida, vale o .asm. */
/* $03262E */
void winner_cria(Obj *o,Param *p,Entrada *in)

{
  Param *p_00;
  int extraout_A1;
  
  acha_lutador_do_lado(o,p,in);
  spawn_object(o,p_00,in,winner_cria_6_letras,0x3500);
  letreiro_prepara_sprite(o,p_00,in);
  *(u16 *)(extraout_A1 + 0xc6) = 0x44;
  if ((p_00->field_0x170 & 1) != 0) {
    *(u16 *)(extraout_A1 + 0xc6) = 0xf8;
  }
  *(u16 *)(extraout_A1 + 200) = 0x52;
  *(u8 *)(extraout_A1 + 0x170) = p_00->field_0x170;
  *(u16 *)(extraout_A1 + 0x72) = 0xc;
  *(u16 *)(extraout_A1 + 0x24) = 0xa0;
  *(u16 *)(extraout_A1 + 0x26) = 0x68;
  *(u8 *)(extraout_A1 + 0x3b) = 0x10;
  *(u8 *)(extraout_A1 + 0x3a) = 0x79;
  *(u16 *)(extraout_A1 + 0xd2) = 0xf;
  *(u16 *)(extraout_A1 + 0xd4) = 0x1e;
  o->cont_flags = 0;
  o->rotina = winner_espera;
  winner_espera(o,p_00,in);
  return;
}

/* $03269C */
void winner_espera(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags == 0) {
    return;
  }
  o->rotina = winner_fim;
  winner_fim(o,p,in);
  return;
}

/* $0326AA */
void winner_fim(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $0326B6 */
void winner_cria_6_letras(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  char cVar2;
  short sVar3;
  int extraout_A1;
  
  sVar1 = 0;
  cVar2 = '\0';
  sVar3 = 5;
  do {
    spawn_object(o,(Param *)0x32716,in,winner_letra_inicio,0xd000);
    letreiro_prepara_sprite(o,(Param *)0x32716,in);
    *(byte *)(extraout_A1 + 0x3b) = *(byte *)(extraout_A1 + 0x3b) | 0x10;
    *(u16 *)(extraout_A1 + 0x26) = 0x68;
    *(u16 *)(extraout_A1 + 0x72) = *(u16 *)(sVar1 + 0x32716);
    *(u16 *)(extraout_A1 + 0x24) = *(u16 *)(sVar1 + 0x32722);
    *(u16 *)(extraout_A1 + 0xc2) = *(u16 *)(sVar1 + 0x3272e);
    *(char *)(extraout_A1 + 0xce) = cVar2;
    sVar1 = sVar1 + 2;
    cVar2 = cVar2 + '\x01';
    sVar3 = sVar3 + -1;
  } while (sVar3 != -1);
  o->rotina = winner_grande_espera;
  winner_grande_espera(o,(Param *)0x32716,in);
  return;
}

/* $03273A */
void winner_grande_espera(Obj *o,Param *p,Entrada *in)

{
  if (o->cont_flags < 6) {
    return;
  }
  if ((bRam0010a83f & 0x40) != 0) {
    winner_grande_acende(o,p,in);
    return;
  }
  o->field_0x3a = 0xfe;
  o->acao_a = 2;
  o->rotina = winner_grande_acende;
  winner_grande_acende(o,p,in);
  return;
}

/* $032760 */
void winner_grande_acende(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if ((bRam0010a83f & 0x40) == 0) {
    uVar2 = o->acao_a - 1;
    o->acao_a = uVar2;
    if (-1 < (short)uVar2) {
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
    o->field_0x3a = 0xfd;
    o->acao_a = 2;
  }
  o->rotina = winner_grande_clarao;
  winner_grande_clarao(o,p,in);
  return;
}

/* $032784 */
void winner_grande_clarao(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  Obj *pOVar5;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->field_0x3a = 0x7e;
    pOVar5 = spawn_object(o,p,in,paletas_ciclo_inicio,0x3500);
    pOVar5->pai = o;
    pOVar5->acao_b = 1;
    if ((bRam0010a83f & 0x40) != 0) {
      pOVar5->acao_b = 0;
    }
    pOVar5->acao_e = 0xf58;
    pOVar5->timer_c4 = 0x7e;
    *(u16 *)&pOVar5->field_0xc6 = 0;
    *(u16 *)&pOVar5->field_0xc8 = 0xf60;
    play_sound(o,p,in,0x4a8);
    o->rotina = winner_grande_segura;
    winner_grande_segura(o,p,in);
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

/* $0327E0 */
void winner_grande_segura(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (6 < o->cont_flags) {
    if ((bRam0010a83d & 1) == 0) {
      bRam0010a841 = bRam0010a841 | 1;
    }
    if ((bRam0010a83f & 0x40) == 0) {
      o->acao_a = 0x1e;
    }
    o->rotina = winner_grande_solta;
    winner_grande_solta(o,p,in);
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

/* $032810 */
void winner_grande_solta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort extraout_D0w;
  uint uVar4;
  u32 extraout_D1;
  int unaff_D4;
  u32 unaff_D5;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    motor_003822(o,p,in,(uint)*(ushort *)&o->field_0x24 << 0x10,
                 (uint)*(ushort *)&o->field_0x26 << 0x10,(uint)*(ushort *)&o->field_0xc6 << 0x10,
                 (uint)*(ushort *)&o->field_0xc8 << 0x10);
    o->acao_e = extraout_D0w;
    o->acao_b = (ushort)((uint)extraout_D1 >> 0x10);
    polar_to_xy(o,p,in,0xc0000,CONCAT22((short)extraout_D1,o->acao_e));
    o->vel_x = unaff_D4;
    *(u32 *)&o->freio_x = unaff_D5;
    o->rotina = winner_grande_encolhe;
    winner_grande_encolhe(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar2 = o->camada;
  uVar4 = (uint)o & 0xffff;
  uVar3 = (uVar2 & 0xff8) >> 2;
  while( true ) {
    uVar1 = *(ushort *)((short)uVar3 + 0x10a86c);
    if (uVar1 == 0) break;
    if (uVar2 <= *(ushort *)(uVar1 + 0x10002c)) {
      if (uVar3 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar3;
      }
      *(short *)((short)uVar3 + 0x10a86c) = (short)uVar4;
      uVar4 = (uint)uVar1;
    }
    uVar3 = uVar3 + 2;
  }
  if (uVar3 <= uRam0010e4d6) {
    uRam0010e4d6 = uVar3;
  }
  *(short *)((short)uVar3 + 0x10a86c) = (short)uVar4;
  sRam0010ae6e = sRam0010ae6e + 1;
  sRam0010e4d2 = sRam0010e4d2 + 1;
  return;
}

/* $032864 */
void winner_grande_encolhe(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  uint uVar4;
  short sVar5;
  Obj *pOVar6;
  
  if ((bRam0010a83f & 0x40) != 0) {
    o->acao_b = 0;
    o->cont_flags = 0;
    if ((cRam0010ecc6 != '\0') && (cRam0010a849 != '\a')) {
      pOVar6 = spawn_object(o,p,in,lost_escolhe_lado,0x3500);
      pOVar6->pai = o;
      pOVar6 = spawn_object(o,p,in,lost_escolhe_lado,0x3500);
      pOVar6->pai = o;
      pOVar6->cpu = 1;
    }
    o->rotina = winner_pequeno_clarao;
    winner_pequeno_clarao(o,p,in);
    return;
  }
  *(short *)&o->field_0x24 = *(short *)&o->vel_x + *(short *)&o->field_0x24;
  *(short *)&o->field_0x26 = o->freio_x + *(short *)&o->field_0x26;
  zoom_x_subtrai(o,p,in);
  sVar5 = (byte)o->field_0x2f - 0x12;
  if (sVar5 < 0x67) {
    sVar5 = 0x67;
  }
  o->field_0x2f = (char)sVar5;
  sVar5 = *(short *)&o->field_0xc6;
  if ((o->cpu & 1) == 0) {
    if (sVar5 < *(short *)&o->field_0x24) {
LAB_00031860:
      anim_step(o,p,in);
      if ((bRam0010a787 & 0x40) == 0) {
        uVar1 = o->camada;
        uVar4 = (uint)o & 0xffff;
        uVar3 = (uVar1 & 0xff8) >> 2;
        while( true ) {
          uVar2 = *(ushort *)((short)uVar3 + 0x10a86c);
          if (uVar2 == 0) break;
          if (uVar1 <= *(ushort *)(uVar2 + 0x10002c)) {
            if (uVar3 <= uRam0010e4d6) {
              uRam0010e4d6 = uVar3;
            }
            *(short *)((short)uVar3 + 0x10a86c) = (short)uVar4;
            uVar4 = (uint)uVar2;
          }
          uVar3 = uVar3 + 2;
        }
        if (uVar3 <= uRam0010e4d6) {
          uRam0010e4d6 = uVar3;
        }
        *(short *)((short)uVar3 + 0x10a86c) = (short)uVar4;
        sRam0010ae6e = sRam0010ae6e + 1;
        sRam0010e4d2 = sRam0010e4d2 + 1;
        return;
      }
      return;
    }
  }
  else if (*(short *)&o->field_0x24 < sVar5) goto LAB_00031860;
  *(short *)&o->field_0x24 = sVar5;
  o->rotina = winner_troca_espera;
  winner_troca_espera(o,p,in);
  return;
}

/* $0328C4 */
void winner_troca_espera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  short extraout_D1w;
  Obj *pOVar5;
  
  if ((bRam0010a83f & 0x40) != 0) {
    o->acao_b = 0;
    o->cont_flags = 0;
    if ((cRam0010ecc6 != '\0') && (cRam0010a849 != '\a')) {
      pOVar5 = spawn_object(o,p,in,lost_escolhe_lado,0x3500);
      pOVar5->pai = o;
      pOVar5 = spawn_object(o,p,in,lost_escolhe_lado,0x3500);
      pOVar5->pai = o;
      pOVar5->cpu = 1;
    }
    o->rotina = winner_pequeno_clarao;
    winner_pequeno_clarao(o,p,in);
    return;
  }
  zoom_x_subtrai(o,p,in);
  if (extraout_D1w != 0) {
    o->acao_a = 3;
    o->acao_a = 0;
    o->rotina = winner_vira_pequeno;
    winner_vira_pequeno(o,p,in);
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

/* $0328EC */
void winner_vira_pequeno(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  Obj *pOVar5;
  
  if ((bRam0010a83f & 0x40) != 0) {
    o->acao_b = 0;
    o->cont_flags = 0;
    if ((cRam0010ecc6 != '\0') && (cRam0010a849 != '\a')) {
      pOVar5 = spawn_object(o,p,in,lost_escolhe_lado,0x3500);
      pOVar5->pai = o;
      pOVar5 = spawn_object(o,p,in,lost_escolhe_lado,0x3500);
      pOVar5->pai = o;
      pOVar5->cpu = 1;
    }
    o->rotina = winner_pequeno_clarao;
    winner_pequeno_clarao(o,p,in);
    return;
  }
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if ((short)uVar2 < 0) {
    o->acao = 0xcb;
    o->field_0x3a = 0x79;
    o->field_0x2f = 0xff;
    o->rotina = winner_pequeno_vai_ao_canto;
    winner_pequeno_vai_ao_canto(o,p,in);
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

/* $032916 */
void winner_pequeno_vai_ao_canto(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  short extraout_D1w;
  Obj *pOVar5;
  
  if ((bRam0010a83f & 0x40) != 0) {
    o->acao_b = 0;
    o->cont_flags = 0;
    if ((cRam0010ecc6 != '\0') && (cRam0010a849 != '\a')) {
      pOVar5 = spawn_object(o,p,in,lost_escolhe_lado,0x3500);
      pOVar5->pai = o;
      pOVar5 = spawn_object(o,p,in,lost_escolhe_lado,0x3500);
      pOVar5->pai = o;
      pOVar5->cpu = 1;
    }
    o->rotina = winner_pequeno_clarao;
    winner_pequeno_clarao(o,p,in);
    return;
  }
  zoom_x_soma(o,p,in);
  if (extraout_D1w != 0) {
    o->field_0xce = 0;
    o->rotina = winner_pequeno_cresce;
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

/* $03293C */
void winner_pequeno_cresce(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  Obj *pOVar5;
  
  if ((bRam0010a83f & 0x40) == 0) {
    o->field_0x3a = *(u8 *)((short)(ushort)(byte)o->field_0xce + 0x329ae);
    o->field_0xce = o->field_0xce + '\x01';
    if (o->field_0x3a != 'y') {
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
  }
  o->acao_b = 0;
  o->cont_flags = 0;
  if ((cRam0010ecc6 != '\0') && (cRam0010a849 != '\a')) {
    pOVar5 = spawn_object(o,p,in,lost_escolhe_lado,0x3500);
    pOVar5->pai = o;
    pOVar5 = spawn_object(o,p,in,lost_escolhe_lado,0x3500);
    pOVar5->pai = o;
    pOVar5->cpu = 1;
  }
  o->rotina = winner_pequeno_clarao;
  winner_pequeno_clarao(o,p,in);
  return;
}

/* $0329B4 */
void winner_pequeno_clarao(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  Obj *pOVar5;
  
  uVar2 = o->acao_b - 1;
  o->acao_b = uVar2;
  if ((short)uVar2 < 0) {
    pOVar5 = spawn_object(o,p,in,paletas_ciclo_inicio,0x3500);
    pOVar5->pai = o;
    pOVar5->acao_b = 1;
    if ((bRam0010a83f & 0x40) != 0) {
      pOVar5->acao_b = 0;
    }
    pOVar5->timer_c4 = 0x79;
    *(u16 *)&pOVar5->field_0xc6 = 0;
    pOVar5->acao_e = 0xea0;
    *(u16 *)&pOVar5->field_0xc8 = 0xea8;
    if ((o->cpu & 1) != 0) {
      pOVar5->acao_e = 0xea8;
      *(u16 *)&pOVar5->field_0xc8 = 0xeb0;
    }
    o->rotina = winner_pequeno_parado;
    winner_pequeno_parado(o,p,in);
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

/* $032A16 */
void winner_pequeno_parado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  if (o->cont_flags == 0) {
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
  if ((bRam0010a83f & 0x40) != 0) {
    winner_pequeno_segura(o,p,in);
    return;
  }
  o->acao_a = 0x1e;
  o->rotina = winner_pequeno_segura;
  winner_pequeno_segura(o,p,in);
  return;
}

/* $032A34 */
void winner_pequeno_segura(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  uVar5 = (ushort)o;
  if ((bRam0010a83f & 0x40) != 0) {
    sRam0010a780 = sRam0010a780 + 2;
    *(ushort *)(sRam0010a780 + 0x10a700) = uVar5;
    *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox
    ;
    *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2)
    ;
    *(u16 *)((int)&o->prox + 2) = 0xffff;
    return;
  }
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = winner_pequeno_some;
    winner_pequeno_some(o,p,in);
    return;
  }
  anim_step(o,p,in);
  if ((bRam0010a787 & 0x40) != 0) {
    return;
  }
  uVar3 = o->camada;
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

/* $032A54 */
void winner_pequeno_some(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  short extraout_D1w;
  
  zoom_x_subtrai(o,p,in);
  uVar4 = (ushort)o;
  if (extraout_D1w != 0) {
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

/* $032D0E */
void winner_letra_inicio(Obj *o,Param *p,Entrada *in)

{
  byte *pbVar1;
  
  if ((bRam0010a83f & 0x40) == 0) {
    if ((byte)o->field_0xce < 3) {
      o->vel_x = 0;
      *(u32 *)&o->field_0xca = 0x1e000;
    }
    else {
      o->vel_x = 0;
      *(u32 *)&o->field_0xca = 0xfffe2000;
    }
    o->acao_a = *(ushort *)((short)((ushort)(byte)o->field_0xce * 2) + 0x32a68);
    o->rotina = winner_letra_atraso;
    winner_letra_atraso(o,p,in);
    return;
  }
  *(ushort *)&o->field_0x24 = o->acao_e;
  pbVar1 = &o->pai->cont_flags;
  *pbVar1 = *pbVar1 + 1;
  o->rotina = winner_letra_some;
  winner_letra_some(o,p,in);
  return;
}

/* $032D5C */
void winner_letra_atraso(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  byte *pbVar2;
  ushort uVar3;
  ushort uVar4;
  ushort uVar5;
  
  if ((bRam0010a83f & 0x40) != 0) {
    *(ushort *)&o->field_0x24 = o->acao_e;
    pbVar2 = &o->pai->cont_flags;
    *pbVar2 = *pbVar2 + 1;
    o->rotina = winner_letra_some;
    winner_letra_some(o,p,in);
    return;
  }
  uVar3 = o->acao_a - 1;
  o->acao_a = uVar3;
  if ((short)uVar3 < 0) {
    o->rotina = winner_letra_voa;
    winner_letra_voa(o,p,in);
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

/* $032D74 */
void winner_letra_voa(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  ushort uVar5;
  
  if ((bRam0010a83f & 0x40) != 0) {
    *(ushort *)&o->field_0x24 = o->acao_e;
    pbVar3 = &o->pai->cont_flags;
    *pbVar3 = *pbVar3 + 1;
    o->rotina = winner_letra_some;
    winner_letra_some(o,p,in);
    return;
  }
  o->vel_x = *(int *)&o->field_0xca + o->vel_x;
  *(short *)&o->field_0x24 = *(short *)&o->vel_x + *(short *)&o->field_0x24;
  uVar1 = o->acao_e;
  if ((byte)o->field_0xce < 3) {
    if (*(short *)&o->field_0x24 < (short)uVar1) {
LAB_00031860:
      anim_step(o,p,in);
      if ((bRam0010a787 & 0x40) == 0) {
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
      return;
    }
  }
  else if ((short)uVar1 < *(short *)&o->field_0x24) goto LAB_00031860;
  *(ushort *)&o->field_0x24 = uVar1;
  o->field_0xc6 = 0;
  o->rotina = winner_letra_chega;
  winner_letra_chega(o,p,in);
  return;
}

/* $032DBA */
void winner_letra_chega(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  byte *pbVar3;
  ushort uVar4;
  short sVar5;
  ushort uVar6;
  
  if ((bRam0010a83f & 0x40) == 0) {
    sVar5 = *(short *)((short)((ushort)(byte)o->field_0xc6 * 2) + 0x32e1c);
    o->field_0xc6 = o->field_0xc6 + '\x01';
    if (-1 < sVar5) {
      if (2 < (byte)o->field_0xce) {
        sVar5 = -sVar5;
      }
      *(ushort *)&o->field_0x24 = o->acao_e + sVar5;
      anim_step(o,p,in);
      if ((bRam0010a787 & 0x40) != 0) {
        return;
      }
      uVar1 = o->camada;
      uVar6 = (ushort)o;
      uVar4 = (uVar1 & 0xff8) >> 2;
      while( true ) {
        uVar2 = *(ushort *)((short)uVar4 + 0x10a86c);
        if (uVar2 == 0) break;
        if (uVar1 <= *(ushort *)(uVar2 + 0x10002c)) {
          if (uVar4 <= uRam0010e4d6) {
            uRam0010e4d6 = uVar4;
          }
          *(ushort *)((short)uVar4 + 0x10a86c) = uVar6;
          uVar6 = uVar2;
        }
        uVar4 = uVar4 + 2;
      }
      if (uVar4 <= uRam0010e4d6) {
        uRam0010e4d6 = uVar4;
      }
      *(ushort *)((short)uVar4 + 0x10a86c) = uVar6;
      sRam0010ae6e = sRam0010ae6e + 1;
      sRam0010e4d2 = sRam0010e4d2 + 1;
      return;
    }
  }
  *(ushort *)&o->field_0x24 = o->acao_e;
  pbVar3 = &o->pai->cont_flags;
  *pbVar3 = *pbVar3 + 1;
  o->rotina = winner_letra_some;
  winner_letra_some(o,p,in);
  return;
}

/* $032E08 */
void winner_letra_some(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  ushort uVar2;
  ushort uVar3;
  ushort uVar4;
  
  uVar4 = (ushort)o;
  if (5 < o->pai->cont_flags) {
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

/* C do Ghidra para as rotinas de the_king_of_fighters; na dúvida, vale o .asm. */
/* $02732E */
void kof_mostra_sprite(Obj *o,Param *p,Entrada *in)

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

/* $027338 */
void kof_cria_camada(Obj *o,Param *p,Entrada *in)

{
  ushort in_D0w;
  u16 in_D1w;
  u16 unaff_D2w;
  u16 unaff_D3w;
  u16 unaff_D4w;
  u16 unaff_D5w;
  int extraout_A1;
  u32 unaff_A2;
  
  plano_cria(o,p,in,camada_inicio,in_D0w);
  *(u32 *)(extraout_A1 + 0xc2) = unaff_A2;
  *(u16 *)(extraout_A1 + 0xd2) = in_D1w;
  *(u16 *)(extraout_A1 + 0xd4) = unaff_D2w;
  *(u16 *)(extraout_A1 + 0xd6) = unaff_D3w;
  *(u16 *)(extraout_A1 + 0xd8) = unaff_D4w;
  *(u16 *)(extraout_A1 + 0xca) = unaff_D5w;
  return;
}

/* $027366 */
void kof_cria_objeto(Obj *o,Param *p,Entrada *in)

{
  void *in_A0;
  Obj *pOVar1;
  
  pOVar1 = spawn_object(o,p,in,in_A0,0x5000);
  pOVar1->char_id = 0x28;
  pOVar1->camada = 0x100;
  *(u16 *)&pOVar1->field_0x2e = 0xffff;
  pOVar1->pai = o;
  return;
}

/* $02736A */
void motor_02736a(Obj *o,Param *p,Entrada *in,void *a0,ushort d0)

{
  Obj *pOVar1;
  
  pOVar1 = spawn_object(o,p,in,a0,d0);
  pOVar1->char_id = 0x28;
  pOVar1->camada = 0x100;
  *(u16 *)&pOVar1->field_0x2e = 0xffff;
  pOVar1->pai = o;
  return;
}

/* $027596 */
void selecao_prepara_e_cria_kof(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int iVar2;
  char extraout_D0b;
  short extraout_D0w;
  short extraout_D0w_00;
  short extraout_D0w_01;
  uint uVar3;
  byte bVar4;
  int extraout_A1;
  Obj *pOVar5;
  Obj *pOVar6;
  int extraout_A1_00;
  int extraout_A1_01;
  int extraout_A1_02;
  Param *pPVar7;
  
  limpa_fix(o,p,in);
  if (bRam0010a7f2 == 3) {
LAB_000275b8:
    if ((sRam0010d93a != 0x23) && (sRam0010d93a != 0x25)) {
      motor_02da20(o,p,in);
      if ((extraout_D0b < '\x06') || ('\x02' < (char)bRam0010a7f2)) {
        play_sound(o,p,in,0x10);
        play_music(o,p,in,0x23);
      }
      else {
        play_sound(o,p,in,0x10);
        play_music(o,p,in,0x4a);
      }
    }
    paletas_carrega_lista(o,p,in);
    if (((((bRam0010a7f2 & 3) != 3) && ((bRam0010a788 & 4) == 0)) && (iRam0010a796 == 0)) &&
       (cRam0010a849 != '\a')) {
      kof_cria_camada(o,p,in);
      *(u8 *)(extraout_A1 + 0x30) = 0xf0;
      kof_cria_objeto(o,p,in);
      pcRam00108500 = selecao_espera_kof_e_monta;
      return;
    }
    kof_cria_camada(o,p,in);
    kof_cria_camada(o,p,in);
    kof_cria_camada(o,p,in);
    kof_cria_camada(o,p,in);
    kof_cria_camada(o,p,in);
    kof_cria_objeto(o,p,in);
    uRam0010d92e = 0;
    paletas_soma_brilho(o,p,in,(void *)0xb3c2a);
    uRam0010d936 = 0;
    pOVar5 = spawn_object(o,p,in,motor_02833c,0x2000);
    pOVar5->pai = o;
    pOVar5->cpu = 0;
    *(u32 *)&pOVar5->field_0xc6 = 0x10a84e;
    pOVar6 = spawn_object(o,p,in,motor_02833c,0x2000);
    pOVar6->pai = o;
    pOVar6->cpu = 1;
    *(u32 *)&pOVar6->field_0xc6 = 0x10a85f;
    *(Obj **)&pOVar6->field_0x8c = pOVar5;
    *(Obj **)&pOVar5->field_0x8c = pOVar6;
    pcRam00108500 = (code *)0x277a2;
    o->acao_a = 0x30;
    o->acao_b = 0x3c;
    *(u8 *)&o->acao_c = 2;
    if (DAT_0010fd82 != '\0') {
      texto_8x8(o,p,in,(void *)0xb3cec);
      relogio_digitos_pequenos(o,p,in);
    }
    return;
  }
  iVar2 = 2;
  if ((bRam0010a7f2 & 1) == 0) {
    iVar2 = 3;
  }
  if ((bRam0010ebe7 & '\x01' << iVar2) == 0) goto LAB_000275b8;
  if (cRam0010a849 != '\a') {
    motor_02da20(o,p,in);
    if (extraout_D0w < 6) {
      play_sound(o,p,in,0x10);
      play_music(o,p,in,0x23);
    }
    uRam0010a784 = 0;
    bRam0010ebe6 = bRam0010ebe6 | 0x10;
    uRam001085c2 = 0;
    uRam001085c6 = 0;
    uRam001085ca = 0;
    uRam001085ce = 0;
    uRam001085d2 = 0;
    uRam001085d6 = 0;
    uRam0010a84d = 0;
    uRam0010a85e = 0;
    motor_02736a(o,p,in,(void *)0x29c56,0x2000);
    kof_cria_objeto(o,p,in);
    pPVar7 = (Param *)0x10a84a;
    if ((bRam0010a7f2 & 1) == 0) {
      pPVar7 = (Param *)0x10a85b;
    }
    *(int *)(extraout_A1_00 + 0x8c) = extraout_A1_01;
    *(int *)(extraout_A1_01 + 0x8c) = extraout_A1_00;
    *(Param **)(extraout_A1_01 + 0xc6) = pPVar7;
    *(Param **)&o->field_0x88 = pPVar7;
    pcRam00108500 = (code *)0x29bb4;
    if ((bRam0010ebe6 & 0x80) != 0) {
      uRam0010a84d = 0;
      uRam0010a85e = 0;
      bRam0010b644 = bRam0010b644 | 1;
      kof_cria_objeto(o,pPVar7,in);
      bRam0010b544 = 0x80;
      *(u32 *)(extraout_A1_02 + 0x88) = *(u32 *)&o->field_0x88;
      pcRam00108500 = (code *)0x29bea;
      if ((uRam001085ce & 0x20000) != 0) {
        bRam0010b544 = bRam0010b544 & 0x7f;
        bRam0010b644 = bRam0010b644 & 0x7f;
        bRam0010b144 = bRam0010b144 | 1;
        bRam0010b244 = bRam0010b244 | 1;
        pcRam00108500 = (code *)0x29c16;
        return;
      }
      return;
    }
    return;
  }
  limpa_objetos(o,p,in);
  limpa_fix(o,p,in);
  func_0x00c004c8();
  desliga_planos(o,p,in);
  limpa_sprites(o,p,in);
  uRam0010d930 = 0;
  uRam0010d932 = 0;
  uRam0010d934 = 0;
  uRam001085c2 = 0;
  uRam001085c6 = 0;
  uRam001085ca = 0;
  uRam001085ce = 0;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  uRam0010a84d = 0;
  uRam0010a85e = 0;
  pOVar5 = spawn_object(o,p,in,motor_029d4a,0x2000);
  pOVar5->pai = o;
  pOVar5->pai = o;
  pOVar6 = spawn_object(o,p,in,motor_029d48,0x2100);
  pPVar7 = (Param *)0x10a84a;
  if ((bRam0010a7f2 & 1) == 0) {
    pPVar7 = (Param *)0x10a85b;
  }
  *(Obj **)&pOVar5->field_0x8c = pOVar6;
  *(Obj **)&pOVar6->field_0x8c = pOVar5;
  *(Param **)&pOVar6->field_0xc6 = pPVar7;
  *(Param **)&o->field_0x88 = pPVar7;
  pcRam00108500 = (code *)0x27a56;
  if ((bRam0010ebe6 & 0x80) == 0) {
    return;
  }
  uRam0010a84d = 0;
  uRam0010a85e = 0;
  play_music(o,pPVar7,in,0xe);
  pcRam00108500 = (code *)0x2b616;
  switch(bRam0010a7f2 & 3) {
  case 0:
    uVar3 = random(o,pPVar7,in);
    bRam0010a7ea = (char)(uVar3 % 7);
    return;
  case 1:
    if (cRam0010a849 == '\a') {
      comum_conta_bits(o,pPVar7,in);
      if (extraout_D0w_00 == 0) {
        uVar3 = random(o,pPVar7,in);
        bRam0010a7ea = (byte)(uVar3 % 7);
      }
      else if (cRam0010a85c == '\r') {
        bRam0010a7ea = 8;
      }
      else {
        bRam0010a7ea = bRam0010a7ea + 1;
        if (7 < bRam0010a7ea) {
          bRam0010a7ea = 0;
        }
      }
    }
    else {
      if (cRam0010a85c == '\t') {
        uRam0010ebf0 = 0x1f;
      }
      else if (cRam0010a85c == '\n') {
        uRam0010ebf0 = 0x3f;
      }
      else if (cRam0010a85c == '\v') {
        uRam0010ebf0 = 0x7f;
      }
      else {
        if (cRam0010a85c != '\r') {
          if ((char)bRam0010ebf9 < '\0') {
            if (cRam0010ebf8 == '\0') {
              uVar3 = random(o,pPVar7,in);
              uVar3 = uVar3 % 4;
              while (((uint)uRam0010ebf0 & 1 << (uVar3 & 0x1f)) != 0) {
                uVar1 = (short)uVar3 + 1;
                uVar3 = (uint)uVar1;
                if (4 < (byte)uVar1) {
                  uVar3 = 0;
                }
              }
              bRam0010a7ea = (byte)uVar3;
            }
            else {
              cRam0010ebf8 = '\0';
            }
          }
          else {
            bRam0010a7ea = bRam0010ebf9;
            bRam0010ebf9 = 0xff;
          }
          goto code_r0x0009633e;
        }
        uRam0010ebf0 = 0xff;
      }
      bRam0010a7ea = func_0x000964c8();
    }
code_r0x0009633e:
    if ((cRam0010a85c != '\f') || (cRam0010ed44 == '\0')) {
      uRam0010a7ed = uRam0010a85f;
      uRam0010a7ee = uRam0010a860;
      uRam0010a7ef = uRam0010a861;
      uRam0010a7f0 = uRam0010a86b;
    }
    uRam0010ebf7 = uRam0010ebf6;
    return;
  case 2:
    if (cRam0010a849 == '\a') {
      comum_conta_bits(o,pPVar7,in);
      if (extraout_D0w_01 == 0) {
        uVar3 = random(o,pPVar7,in);
        bRam0010a7ea = (byte)(uVar3 % 7);
      }
      else if (cRam0010a84b == '\r') {
        bRam0010a7ea = 8;
      }
      else {
        bRam0010a7ea = bRam0010a7ea + 1;
        if (7 < bRam0010a7ea) {
          bRam0010a7ea = 0;
        }
      }
    }
    else {
      if (cRam0010a84b == '\t') {
        uRam0010ebf0 = 0x1f;
      }
      else if (cRam0010a84b == '\n') {
        uRam0010ebf0 = 0x3f;
      }
      else if (cRam0010a84b == '\v') {
        uRam0010ebf0 = 0x7f;
      }
      else {
        if (cRam0010a84b != '\r') {
          if ((char)bRam0010ebf9 < '\0') {
            if (cRam0010ebf8 == '\0') {
              uVar3 = random(o,pPVar7,in);
              uVar3 = uVar3 % 4;
              while (((uint)uRam0010ebf0 & 1 << (uVar3 & 0x1f)) != 0) {
                uVar1 = (short)uVar3 + 1;
                uVar3 = (uint)uVar1;
                if (4 < (byte)uVar1) {
                  uVar3 = 0;
                }
              }
              bRam0010a7ea = (byte)uVar3;
            }
            else {
              cRam0010ebf8 = '\0';
            }
          }
          else {
            bRam0010a7ea = bRam0010ebf9;
            bRam0010ebf9 = 0xff;
          }
          goto code_r0x00096456;
        }
        uRam0010ebf0 = 0xff;
      }
      bRam0010a7ea = func_0x000964c8();
    }
code_r0x00096456:
    if ((cRam0010a84b != '\f') || (cRam0010ed44 == '\0')) {
      uRam0010a7ed = uRam0010a84e;
      uRam0010a7ee = uRam0010a84f;
      uRam0010a7ef = uRam0010a850;
      uRam0010a7f0 = uRam0010a85a;
    }
    uRam0010ebf7 = uRam0010ebf6;
    return;
  }
  if (cRam001000cc != '\0') {
    cRam0010ebf4 = 2;
    bRam0010a7ea = cRam001000cc + -1;
    return;
  }
  if (cRam0010ebf4 < '\0') {
    uVar3 = random(o,pPVar7,in);
    if ((uVar3 & 1) != 0) goto code_r0x00096512;
  }
  else if (cRam0010ebf4 != '\0') {
code_r0x00096512:
    cRam0010ebf4 = 1;
    uVar3 = random(o,pPVar7,in);
    bVar4 = (byte)(uVar3 % 8);
    goto code_r0x00096524;
  }
  cRam0010ebf4 = 0;
  uVar3 = random(o,pPVar7,in);
  bVar4 = (byte)(uVar3 % 8);
code_r0x00096524:
  if ((bVar4 == bRam0010a7ea) && (bVar4 = bVar4 + 1, 7 < bVar4)) {
    bVar4 = 0;
  }
  bRam0010a7ea = bVar4;
  return;
}

/* $027676 */
void selecao_espera_kof_e_monta(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  Obj *pOVar2;
  
  if ((bRam001085ce & 1) == 0) {
    return;
  }
  kof_cria_camada(o,p,in);
  kof_cria_camada(o,p,in);
  kof_cria_camada(o,p,in);
  kof_cria_camada(o,p,in);
  kof_cria_camada(o,p,in);
  kof_cria_objeto(o,p,in);
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in,(void *)0xb3c2a);
  uRam0010d936 = 0;
  pOVar1 = spawn_object(o,p,in,motor_02833c,0x2000);
  pOVar1->pai = o;
  pOVar1->cpu = 0;
  *(u32 *)&pOVar1->field_0xc6 = 0x10a84e;
  pOVar2 = spawn_object(o,p,in,motor_02833c,0x2000);
  pOVar2->pai = o;
  pOVar2->cpu = 1;
  *(u32 *)&pOVar2->field_0xc6 = 0x10a85f;
  *(Obj **)&pOVar2->field_0x8c = pOVar1;
  *(Obj **)&pOVar1->field_0x8c = pOVar2;
  uRam00108500 = 0x277a2;
  o->acao_a = 0x30;
  o->acao_b = 0x3c;
  *(u8 *)&o->acao_c = 2;
  if (DAT_0010fd82 != '\0') {
    texto_8x8(o,p,in,(void *)0xb3cec);
    relogio_digitos_pequenos(o,p,in);
  }
  return;
}

/* $027A98 */
void motor_027a98(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  u32 unaff_D2;
  void *pvVar3;
  uint uVar2;
  
  uVar1 = (u16)((uint)unaff_D2 >> 0x10);
  uVar2 = CONCAT22(uVar1,0x7055);
  if (o->cpu != 0) {
    uVar2 = CONCAT22(uVar1,0x7375);
  }
  fix_texto_com_posicao(o,p,in,(void *)0xb3cf4,uVar2);
  uVar1 = (u16)(uVar2 >> 0x10);
  uVar2 = CONCAT22(uVar1,0x70f6);
  if (o->cpu != 0) {
    uVar2 = CONCAT22(uVar1,0x7416);
  }
  pvVar3 = (void *)0xb3d19;
  if ((bRam0010ebf2 & 1) != 0) {
    pvVar3 = (void *)0xb3d23;
  }
  fix_texto_com_posicao(o,p,in,pvVar3,uVar2);
  uVar1 = (u16)(uVar2 >> 0x10);
  uVar2 = CONCAT22(uVar1,0x7156);
  if (o->cpu != 0) {
    uVar2 = CONCAT22(uVar1,0x7476);
  }
  pvVar3 = (void *)0xb3d14;
  if ((bRam0010ebf2 & 1) != 0) {
    pvVar3 = (void *)0xb3d1e;
  }
  fix_texto_com_posicao(o,p,in,pvVar3,uVar2);
  motor_027c18(o,p,in);
  motor_027b12(o,p,in);
  motor_027b72(o,p,in);
  motor_027bd4(o,p,in);
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $027B12 */
void motor_027b12(Obj *o,Param *p,Entrada *in)

{
  u16 uVar1;
  u32 unaff_D2;
  uint uVar2;
  
  uVar1 = (u16)((uint)unaff_D2 >> 0x10);
  uVar2 = CONCAT22(uVar1,0x7058);
  if (o->cpu != 0) {
    uVar2 = CONCAT22(uVar1,0x7378);
  }
  fix_texto_com_posicao(o,p,in,(void *)0xb3d04,uVar2);
  uVar1 = (u16)(uVar2 >> 0x10);
  uVar2 = CONCAT22(uVar1,0x70b9);
  uRam0010e4fc = 2;
  if (o->cpu != 0) {
    uVar2 = CONCAT22(uVar1,0x73d9);
    uRam0010e4fc = 3;
  }
  fix_texto_com_posicao
            (o,p,in,(void *)(*(short *)((short)((ushort)bRam0010009c * 2) + 0xb404e) + 0xb404c),
             uVar2);
  uRam0010e4fc = 0xff;
  return;
}

/* $027B72 */
void motor_027b72(Obj *o,Param *p,Entrada *in)

{
  uint uVar1;
  undefined3 uVar2;
  ushort uVar3;
  short sVar4;
  u8 *puVar5;
  
  uVar3 = 0x70fb;
  if (o->cpu != 0) {
    uVar3 = 0x741b;
  }
  sVar4 = 2;
  puVar5 = (u8 *)0x100098;
  do {
    uVar2 = 0x24;
    if (o->cpu != 0) {
      uVar2 = 0x34;
    }
    uVar1 = (uint)uVar3 << 0x10 | CONCAT31(uVar2,*puVar5);
    Ram003c0000 = uVar1;
    Ram003c0000 = uVar1 + 0x10100;
    Ram003c0000 = &UNK_00200200 + uVar1;
    Ram003c0000 = &UNK_00210300 + uVar1;
    uVar3 = uVar3 + 0x40;
    sVar4 = sVar4 + -1;
    puVar5 = puVar5 + 1;
  } while (sVar4 != -1);
  return;
}

/* $027BD4 */
void motor_027bd4(Obj *o,Param *p,Entrada *in)

{
  uint d2;
  
  d2 = 0x705b;
  if (o->cpu != 0) {
    d2 = 0x737b;
  }
  uRam0010e4fc = 2;
  if (o->cpu != 0) {
    uRam0010e4fc = 3;
  }
  fix_texto_com_posicao(o,p,in,*(void **)((short)((ushort)bRam0010009d << 2) + 0xb4d48),d2);
  uRam0010e4fc = 0xff;
  return;
}

/* $027C18 */
void motor_027c18(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  u16 uVar2;
  u32 unaff_D2;
  int iVar4;
  ushort uVar5;
  uint uVar3;
  
  uVar5 = 0;
  iVar4 = iRam00100094;
  while (-1 < iVar4 + -6000) {
    bVar1 = (char)uVar5 + 1;
    uVar5 = (ushort)bVar1;
    bcdAdjust(bVar1);
    iVar4 = iVar4 + -6000;
  }
  uVar2 = (u16)((uint)unaff_D2 >> 0x10);
  uVar3 = CONCAT22(uVar2,0x70b6);
  if (o->cpu != 0) {
    uVar3 = CONCAT22(uVar2,0x73d6);
  }
  motor_027c9c(o,p,in,uVar3,uVar5);
  uVar5 = 0;
  while (-1 < iVar4 + -100) {
    bVar1 = (char)uVar5 + 1;
    uVar5 = (ushort)bVar1;
    bcdAdjust(bVar1);
    iVar4 = iVar4 + -100;
  }
  uVar2 = (u16)(uVar3 >> 0x10);
  uVar3 = CONCAT22(uVar2,0x7116);
  if (o->cpu != 0) {
    uVar3 = CONCAT22(uVar2,0x7436);
  }
  motor_027c9c(o,p,in,uVar3,uVar5);
  uVar5 = 0;
  while (iVar4 = iVar4 + -1, -1 < iVar4) {
    bVar1 = (char)uVar5 + 1;
    uVar5 = (ushort)bVar1;
    bcdAdjust(bVar1);
  }
  uVar2 = (u16)(uVar3 >> 0x10);
  uVar3 = CONCAT22(uVar2,0x7176);
  if (o->cpu != 0) {
    uVar3 = CONCAT22(uVar2,0x7496);
  }
  motor_027c9c(o,p,in,uVar3,uVar5);
  return;
}

/* $027C9C */
void motor_027c9c(Obj *o,Param *p,Entrada *in,uint d2,ushort d7)

{
  motor_00716a(o,p,in,d7,0x200000);
  return;
}

/* $027CC8 */
void kof_inicio(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  play_sound(o,p,in,0x4af);
  pOVar1 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar1->pai = o;
  pOVar1->acao_e = 2;
  pOVar1->timer_c4 = -0x6036;
  pOVar1->acao_a = 6;
  pOVar1->acao_b = 0;
  pOVar1->acao_c = 0x3f;
  pOVar1->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = kof_espera_fundo_clarear;
  return;
}

/* $027D12 */
void kof_espera_fundo_clarear(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    return;
  }
  o->acao_a = 1;
  o->rotina = kof_cria_metade_1;
  kof_cria_metade_1(o,p,in);
  return;
}

/* $027D2C */
void kof_cria_metade_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int extraout_A1;
  int extraout_A1_00;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  kof_cria_objeto(o,p,in);
  kof_cria_camada(o,p,in);
  *(byte *)(extraout_A1 + 0x90) = *(byte *)(extraout_A1 + 0x90) | 0x20;
  kof_cria_camada(o,p,in);
  *(byte *)(extraout_A1_00 + 0x90) = *(byte *)(extraout_A1_00 + 0x90) | 0x20;
  o->acao_a = 2;
  o->rotina = kof_metade_1_entra;
  kof_pular_com_botao_a(o,p,in);
  return;
}

/* $027D94 */
void kof_metade_1_entra(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int extraout_A1;
  int extraout_A1_00;
  
  sRam0010b0cc = sRam0010b0cc + -0x14;
  sRam0010b2cc = sRam0010b2cc + 0x14;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  kof_cria_camada(o,p,in);
  *(byte *)(extraout_A1 + 0x90) = *(byte *)(extraout_A1 + 0x90) | 0x20;
  kof_cria_camada(o,p,in);
  *(byte *)(extraout_A1_00 + 0x90) = *(byte *)(extraout_A1_00 + 0x90) | 0x20;
  o->acao_a = 8;
  o->rotina = kof_duas_metades_entram;
  kof_pular_com_botao_a(o,p,in);
  return;
}

/* $027DFE */
void kof_duas_metades_entram(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  sRam0010b0cc = sRam0010b0cc + -0x14;
  sRam0010b1cc = sRam0010b1cc + -0x14;
  sRam0010b2cc = sRam0010b2cc + 0x14;
  sRam0010b3cc = sRam0010b3cc + 0x14;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  sRam0010b0cc = 0xfff0;
  sRam0010b1cc = 0xff60;
  sRam0010b2cc = 0xfff0;
  sRam0010b3cc = 0xff60;
  o->acao_a = 6;
  o->rotina = kof_parado;
  kof_parado(o,p,in);
  return;
}

/* $027E44 */
void kof_parado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  o->acao_a = 2;
  o->rotina = kof_parado_2;
  kof_parado_2(o,p,in);
  return;
}

/* $027E5A */
void kof_parado_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  short sVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  o->rotina = kof_encolhe;
  uRam0010b120 = 0xec;
  uRam0010b220 = 0xec;
  uRam0010b320 = 0xec;
  uRam0010b420 = 0xec;
  sRam0010b0e2 = sRam0010b0e2 + -0x808;
  sRam0010b1e2 = sRam0010b1e2 + -0x808;
  sRam0010b2e2 = sRam0010b2e2 + -0x808;
  sVar2 = sRam0010b3e2 + -0x808;
  sRam0010b3e2._0_1_ = (char)((ushort)sVar2 >> 8);
  sRam0010b3e2 = sVar2;
  if (sRam0010b3e2._0_1_ != -0x51) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  o->rotina = kof_encolhe_rapido;
  kof_encolhe_rapido(o,p,in);
  return;
}

/* $027E7E */
void kof_encolhe(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sRam0010b120 = sRam0010b120 + -0x10;
  sRam0010b220 = sRam0010b220 + -0x10;
  sRam0010b320 = sRam0010b320 + -0x10;
  sRam0010b420 = sRam0010b420 + -0x10;
  sRam0010b0e2 = sRam0010b0e2 + -0x808;
  sRam0010b1e2 = sRam0010b1e2 + -0x808;
  sRam0010b2e2 = sRam0010b2e2 + -0x808;
  sVar1 = sRam0010b3e2 + -0x808;
  sRam0010b3e2._0_1_ = (char)((ushort)sVar1 >> 8);
  sRam0010b3e2 = sVar1;
  if (sRam0010b3e2._0_1_ != -0x51) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  o->rotina = kof_encolhe_rapido;
  kof_encolhe_rapido(o,p,in);
  return;
}

/* $027EBC */
void kof_encolhe_rapido(Obj *o,Param *p,Entrada *in)

{
  short sVar1;
  
  sRam0010b120 = sRam0010b120 + -0x20;
  sRam0010b220 = sRam0010b220 + -0x20;
  sRam0010b320 = sRam0010b320 + -0x20;
  sRam0010b420 = sRam0010b420 + -0x20;
  sRam0010b0e2 = sRam0010b0e2 + -0x1010;
  sRam0010b1e2 = sRam0010b1e2 + -0x1010;
  sRam0010b2e2 = sRam0010b2e2 + -0x1010;
  sVar1 = sRam0010b3e2 + -0x1010;
  sRam0010b3e2._0_1_ = (char)((ushort)sVar1 >> 8);
  sRam0010b3e2 = sVar1;
  if (sRam0010b3e2._0_1_ != '\x7f') {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  o->rotina = kof_estreita;
  kof_estreita(o,p,in);
  return;
}

/* $027EFA */
void kof_estreita(Obj *o,Param *p,Entrada *in)

{
  cRam0010b0e2 = cRam0010b0e2 + -0x10;
  cRam0010b1e2 = cRam0010b1e2 + -0x10;
  cRam0010b2e2 = cRam0010b2e2 + -0x10;
  cRam0010b3e2 = cRam0010b3e2 + -0x10;
  if ('\x1f' < cRam0010b0e2) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  cRam0010b0e2 = 1;
  cRam0010b1e2 = 1;
  cRam0010b2e2 = 1;
  cRam0010b3e2 = 1;
  o->rotina = kof_estreita_fim;
  kof_pular_com_botao_a(o,p,in);
  return;
}

/* $027F40 */
void kof_estreita_fim(Obj *o,Param *p,Entrada *in)

{
  uRam0010b0e2 = 0;
  uRam0010b1e2 = 0;
  uRam0010b2e2 = 0;
  uRam0010b3e2 = 0;
  o->rotina = kof_apaga_letras;
  kof_pular_com_botao_a(o,p,in);
  return;
}

/* $027F5A */
void kof_apaga_letras(Obj *o,Param *p,Entrada *in)

{
  bRam0010b144 = bRam0010b144 | 1;
  bRam0010b244 = bRam0010b244 | 1;
  bRam0010b344 = bRam0010b344 | 1;
  bRam0010b444 = bRam0010b444 | 1;
  o->rotina = kof_cria_grade;
  kof_pular_com_botao_a(o,p,in);
  return;
}

/* $027F7C */
void kof_cria_grade(Obj *o,Param *p,Entrada *in)

{
  kof_cria_objeto(o,p,in);
  kof_cria_objeto(o,p,in);
  kof_cria_objeto(o,p,in);
  kof_cria_objeto(o,p,in);
  kof_cria_objeto(o,p,in);
  o->rotina = kof_espera_grade_crescer;
  kof_espera_grade_crescer(o,p,in);
  return;
}

/* $027FB4 */
void kof_espera_grade_crescer(Obj *o,Param *p,Entrada *in)

{
  if ((o->field_0xce & 1) == 0) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  bRam0010b144 = bRam0010b144 & 0x7f;
  bRam0010b244 = bRam0010b244 & 0x7f;
  bRam0010b344 = bRam0010b344 & 0x7f;
  bRam0010b444 = bRam0010b444 & 0x7f;
  o->acao_a = 4;
  o->rotina = kof_espera_escurecer;
  kof_espera_escurecer(o,p,in);
  return;
}

/* $027FE2 */
void kof_espera_escurecer(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in,(void *)0xb3c2a);
  o->acao_a = 2;
  o->rotina = kof_grade_preta;
  kof_grade_preta(o,p,in);
  return;
}

/* $02800A */
void kof_grade_preta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  bRam0010b544 = bRam0010b544 | 1;
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in,(void *)0xb3c2a);
  o->acao_a = 2;
  o->rotina = kof_grade_branca_e_clarao;
  kof_grade_branca_e_clarao(o,p,in);
  return;
}

/* $028038 */
void kof_grade_branca_e_clarao(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    kof_pular_com_botao_a(o,p,in);
    return;
  }
  uRam0010d936 = 0x7fff;
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in,(void *)0xb3c2a);
  kof_cria_camada(o,p,in);
  kof_cria_camada(o,p,in);
  bRam0010b344 = bRam0010b344 | 1;
  bRam001085ce = bRam001085ce | 0x10;
  bRam0010b444 = bRam0010b444 | 1;
  o->rotina = kof_fim;
  return;
}

/* $028092 */
void kof_pular_com_botao_a(Obj *o,Param *p,Entrada *in)

{
  if ((bRam0010da83 & 0x10) == 0) {
    return;
  }
  bRam0010b144 = bRam0010b144 | 1;
  bRam0010b244 = bRam0010b244 | 1;
  bRam0010b344 = bRam0010b344 | 1;
  bRam001085ce = bRam001085ce | 0x10;
  bRam0010b444 = bRam0010b444 | 1;
  o->rotina = kof_fim;
  return;
}

/* $0280C4 */
void kof_fim(Obj *o,Param *p,Entrada *in)

{
  uRam0010b344 = 1;
  uRam0010b444 = 1;
  bRam001085ce = bRam001085ce | 1;
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $028116 */
void grade_parte_f5(Obj *o,Param *p,Entrada *in)

{
  o->acao = 0xf5;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x6d;
  *(u16 *)&o->field_0x2e = 0x1783;
  o->rotina = grade_cresce;
  grade_mostra(o,p,in);
  return;
}

/* $028136 */
void grade_cresce(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->field_0x2e = *(short *)&o->field_0x2e + 0x804;
  if (o->field_0x2e != '\x7f') {
    grade_mostra(o,p,in);
    return;
  }
  o->rotina = grade_cresce_rapido;
  grade_cresce_rapido(o,p,in);
  return;
}

/* $02814A */
void grade_cresce_rapido(Obj *o,Param *p,Entrada *in)

{
  u8 *puVar1;
  
  *(short *)&o->field_0x2e = *(short *)&o->field_0x2e + 0x200c;
  if (o->field_0x2e != -1) {
    grade_mostra(o,p,in);
    return;
  }
  o->rotina = grade_mostra;
  puVar1 = &o->pai->field_0xce;
  *puVar1 = *puVar1 | 1;
  if ((bRam001085ce & 0x10) == 0) {
    kof_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $028168 */
void grade_mostra(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x10) == 0) {
    kof_mostra_sprite(o,p,in);
    return;
  }
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $028178 */
void grade_parte_f4(Obj *o,Param *p,Entrada *in)

{
  o->acao = 0xf4;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x6d;
  *(u16 *)&o->field_0x2e = 0x1783;
  *(u8 *)&o->acao_b = 1;
  o->rotina = grade_cresce;
  grade_mostra(o,p,in);
  return;
}

/* $02819E */
void grade_parte_f6(Obj *o,Param *p,Entrada *in)

{
  o->acao = 0xf6;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x6d;
  *(u16 *)&o->field_0x2e = 0x1783;
  *(u8 *)&o->acao_b = 2;
  o->rotina = grade_cresce;
  grade_mostra(o,p,in);
  return;
}

/* $0281C4 */
void grade_parte_f7(Obj *o,Param *p,Entrada *in)

{
  o->acao = 0xf7;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x69;
  *(u16 *)&o->field_0x2e = 0x1783;
  *(u8 *)&o->acao_b = 3;
  o->rotina = grade_cresce;
  grade_mostra(o,p,in);
  return;
}

/* $028292 */
void luz_passa_duas_vezes(Obj *o,Param *p,Entrada *in)

{
  paletas_carrega_seguidas(o,p,in);
  *(char *)&o->acao_a = *(char *)&o->acao_a + '\x01';
  if (*(char *)&o->acao_a != '\x0f') {
    return;
  }
  *(u8 *)&o->acao_a = 0;
  *(char *)&o->acao_b = *(char *)&o->acao_b + '\x01';
  if (*(char *)&o->acao_b < '\x02') {
    return;
  }
  paletas_carrega_seguidas(o,p,in);
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* $0282DE */
void luz_passa_duas_vezes_2(Obj *o,Param *p,Entrada *in)

{
  paletas_carrega_seguidas(o,p,in);
  *(char *)&o->acao_a = *(char *)&o->acao_a + '\x01';
  if (*(char *)&o->acao_a != '\x0f') {
    return;
  }
  *(u8 *)&o->acao_a = 0;
  *(char *)&o->acao_b = *(char *)&o->acao_b + '\x01';
  if (*(char *)&o->acao_b < '\x02') {
    return;
  }
  paletas_carrega_seguidas(o,p,in);
  sRam0010a780 = sRam0010a780 + 2;
  *(short *)(sRam0010a780 + 0x10a700) = (short)o;
  *(u16 *)(CONCAT22(0x10,*(u16 *)((int)&o->prox + 2)) + 4) = *(u16 *)&o->prox;
  *(u16 *)(CONCAT22(0x10,*(u16 *)&o->prox) + 6) = *(u16 *)((int)&o->prox + 2);
  *(u16 *)((int)&o->prox + 2) = 0xffff;
  return;
}

/* Cena do ending após o Omega Rugal (KOF'98): saída do Ghidra, só para leitura.
   Tipos em decomp/kof98/_motor/kof98.h; o objeto do diretor é $108500. */

/* $087F18 */
void diretor_inicio(Obj *o,Param *p,Entrada *in)

{
  char cVar1;
  u32 unaff_D2;
  uint unaff_D6;
  Obj *pOVar2;
  
  bRam0010a786 = bRam0010a786 | 1;
  paletas_carrega_faixa(o,p,in,0xef0,0x50,0x1f);
  paletas_carrega_faixa(o,p,in,0xfb0,0x70,0x1f);
  limpa_objetos(o,p,in);
  limpa_fix(o,p,in);
  limpa_sprites(o,p,in);
  desliga_planos(o,p,in);
  prepara_cena(o,p,in,CONCAT22((short)((uint)unaff_D2 >> 0x10),0x70),unaff_D6);
  play_sound(o,p,in,0x10);
  play_sound(o,p,in,0x2d);
  paletas_carrega_faixa(o,p,in,0xfe0,0,0xe);
  cria_objeto_da_cena(o,p,in,elenco_escreve);
  cria_plano_da_cena(o,p,in,(void *)0xf5cd2,0,0,0x10,0x13,0xe,0x5540);
  cVar1 = cRam0010a851;
  if ((bRam0010a7f2 & 1) != 0) {
    cVar1 = cRam0010a862;
  }
  if (cVar1 == '\x01') {
    uRam001085d8 = 1;
  }
  uRam0010d936 = 0x7fff;
  cria_objeto_da_cena(o,p,in,rugal_corpo);
  if (cRam0010a848 == '\0') {
    cria_objeto_da_cena(o,p,in,rugal_corpo_sangue);
  }
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 8;
  pOVar2->timer_c4 = -0x70c8;
  pOVar2->acao_a = 4;
  pOVar2->acao_b = 0;
  pOVar2->acao_c = 0xffc1;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_abre_do_branco;
  diretor_testa_pular(o,p,in);
  return;
}


/* $08801A */
void diretor_abre_do_branco(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085cb = bRam001085cb | 1;
  play_sound(o,p,in,0x82c);
  pOVar1 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar1->x = 0x55;
  *(u16 *)&pOVar1->field_0x1c = 0x20;
  pOVar1->acao = 0x143;
  pOVar1->camada = 0x80;
  *(u32 *)&pOVar1->field_0xce = 0x1000;
  pOVar1 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar1->x = 0x78;
  *(u16 *)&pOVar1->field_0x1c = 0;
  pOVar1->acao = 0x144;
  pOVar1->camada = 0x140;
  *(u32 *)&pOVar1->field_0xce = 0x1000;
  pOVar1 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar1->x = 0xcd;
  *(u16 *)&pOVar1->field_0x1c = 0x10;
  pOVar1->acao = 0x144;
  pOVar1->camada = 0x140;
  *(u32 *)&pOVar1->field_0xce = 0x1000;
  o->rotina = diretor_espera_rugal_aparecer;
  diretor_espera_rugal_aparecer(o,p,in);
  return;
}


/* $0880BC */
void diretor_espera_rugal_aparecer(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 1) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 0x14;
  o->rotina = diretor_pausa_1;
  diretor_pausa_1(o,p,in);
  return;
}


/* $0880D4 */
void diretor_pausa_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 2;
  o->acao_a = 0x14;
  o->rotina = diretor_destrocos_1;
  diretor_destrocos_1(o,p,in);
  return;
}


/* $0880F2 */
void diretor_destrocos_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0x82c);
  pOVar2 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar2->x = 100;
  *(u16 *)&pOVar2->field_0x1c = 0;
  pOVar2->acao = 0x144;
  pOVar2->camada = 0x140;
  *(u32 *)&pOVar2->field_0xce = 0x2800;
  pOVar2 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar2->x = 0xcd;
  *(u16 *)&pOVar2->field_0x1c = 0x14;
  pOVar2->acao = 0x178;
  pOVar2->camada = 0x140;
  *(u32 *)&pOVar2->field_0xce = 0x3800;
  o->rotina = diretor_espera_rugal_subir;
  diretor_espera_rugal_subir(o,p,in);
  return;
}


/* $088160 */
void diretor_espera_rugal_subir(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 4) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 0x3c;
  o->rotina = diretor_destrocos_2;
  diretor_destrocos_2(o,p,in);
  return;
}


/* $088178 */
void diretor_destrocos_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0x82c);
  cria_objeto_da_cena(o,p,in,destroco_a);
  cria_objeto_da_cena(o,p,in,destroco_b);
  cria_objeto_da_cena(o,p,in,destroco_f);
  cria_objeto_da_cena(o,p,in,destroco_c);
  cria_objeto_da_cena(o,p,in,destroco_e);
  cria_objeto_da_cena(o,p,in,destroco_d);
  cria_objeto_da_cena(o,p,in,destroco_mangueira);
  o->acao_a = 0xa0;
  o->rotina = diretor_troca_para_close;
  diretor_troca_para_close(o,p,in);
  return;
}


/* $0881DC */
void diretor_troca_para_close(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 8;
  cria_objeto_da_cena(o,p,in,rugal_close);
  if (cRam0010a848 == '\0') {
    cria_objeto_da_cena(o,p,in,rugal_close_sangue);
  }
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 8;
  pOVar2->timer_c4 = -0x7658;
  pOVar2->acao_a = 4;
  pOVar2->acao_b = 0;
  pOVar2->acao_c = 0xffc1;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_close;
  diretor_testa_pular(o,p,in);
  return;
}


/* $088246 */
void diretor_close(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 0x3c;
  o->rotina = diretor_mostra_detonador;
  diretor_mostra_detonador(o,p,in);
  return;
}


/* $088262 */
void diretor_mostra_detonador(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  cria_objeto_da_cena(o,p,in,detonador);
  o->rotina = diretor_espera_detonador;
  diretor_espera_detonador(o,p,in);
  return;
}


/* $08827C */
void diretor_espera_detonador(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ca & 8) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  cria_objeto_da_cena(o,p,in,rugal_grito);
  if (cRam0010a848 == '\0') {
    cria_objeto_da_cena(o,p,in,rugal_grito_sangue);
  }
  o->acao_a = 0x23;
  o->rotina = diretor_grito;
  diretor_grito(o,p,in);
  return;
}


/* $0882AE */
void diretor_grito(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ca = bRam001085ca | 0x80;
  o->acao_a = 0x3c;
  o->rotina = diretor_aperta;
  diretor_aperta(o,p,in);
  return;
}


/* $0882CC */
void diretor_aperta(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar2 = cria_plano_da_cena(o,p,in,(void *)0xeff3a,2,0,0xffe0,0x13,6,0xa40);
  pOVar2->field_0x30 = 0xf0;
  paletas_carrega_lista(o,p,in,(void *)0x88a06);
  o->acao_a = 1;
  o->rotina = diretor_pisca_som;
  diretor_pisca_som(o,p,in);
  return;
}


/* $08830C */
void diretor_pisca_som(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  void *a2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_b = 3;
  play_sound(o,p,in,0x82e);
  a2 = (void *)0x8738a;
  if (cRam001085d8 != '\0') {
    a2 = (void *)0x8739c;
  }
  pOVar2 = cria_transicao_de_paletas(o,(Param *)0x87380,in,a2,1);
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_pisca_vai;
  diretor_testa_pular(o,(Param *)0x87380,in);
  return;
}


/* $08834E */
void diretor_pisca_vai(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0x20) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 2;
  o->rotina = diretor_pisca_segura;
  diretor_pisca_segura(o,p,in);
  return;
}


/* $088368 */
void diretor_pisca_segura(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  void *a2;
  Param *p_00;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  a2 = (void *)0x873ae;
  p_00 = (Param *)0x873d2;
  if (cRam001085d8 != '\0') {
    a2 = (void *)0x873c0;
    p_00 = (Param *)0x873dc;
  }
  pOVar2 = cria_transicao_de_paletas(o,p_00,in,a2,5);
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_pisca_volta;
  diretor_testa_pular(o,p_00,in);
  return;
}


/* $0883A0 */
void diretor_pisca_volta(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0x20) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 2;
  o->rotina = diretor_pisca_repete;
  diretor_pisca_repete(o,p,in);
  return;
}


/* $0883BA */
void diretor_pisca_repete(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  void *a2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  uVar1 = o->acao_b - 1;
  o->acao_b = uVar1;
  if ((short)uVar1 < 0) {
    o->rotina = diretor_espera_aperto;
    diretor_espera_aperto(o,p,in);
    return;
  }
  play_sound(o,p,in,0x82e);
  a2 = (void *)0x8738a;
  if (cRam001085d8 != '\0') {
    a2 = (void *)0x8739c;
  }
  pOVar2 = cria_transicao_de_paletas(o,(Param *)0x87380,in,a2,1);
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_pisca_vai;
  diretor_testa_pular(o,(Param *)0x87380,in);
  return;
}


/* $0883D6 */
void diretor_espera_aperto(Obj *o,Param *p,Entrada *in)

{
  void *a0;
  
  if ((bRam001085ca & 4) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  a0 = (void *)0x8738a;
  if (cRam001085d8 != '\0') {
    a0 = (void *)0x8739c;
  }
  paletas_carrega_lista(o,p,in,a0);
  bRam0010b344 = bRam0010b344 | 1;
  o->acao_a = 0x1e;
  o->rotina = diretor_riscos_1;
  diretor_riscos_1(o,p,in);
  return;
}


/* $088408 */
void diretor_riscos_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 0x20;
  bRam0010b344 = bRam0010b344 & 0x7f;
  cria_objeto_da_cena(o,p,in,riscos_fundo);
  cria_objeto_da_cena(o,p,in,riscos_frente);
  o->acao_a = 0xf;
  o->rotina = diretor_cronometro_1;
  diretor_cronometro_1(o,p,in);
  return;
}


/* $08843E */
void diretor_cronometro_1(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0x2e);
  cria_objeto_da_cena(o,p,in,cronometro_1_minutos);
  cria_objeto_da_cena(o,p,in,cronometro_1_decimos);
  cria_objeto_da_cena(o,p,in,cronometro_1_centesimos);
  o->rotina = diretor_corta_para_rugal_longe;
  diretor_corta_para_rugal_longe(o,p,in);
  return;
}


/* $088476 */
void diretor_corta_para_rugal_longe(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if ((bRam001085ce & 0x40) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  cria_objeto_da_cena(o,p,in,rugal_longe);
  if (cRam0010a848 == '\0') {
    cria_objeto_da_cena(o,p,in,rugal_longe_sangue);
  }
  cria_objeto_da_cena(o,p,in,cenario_vermelho_treme);
  pOVar1 = cria_plano_da_cena(o,p,in,(void *)0xeff3a,2,0,0xffe0,0x13,6,0xa40);
  pOVar1->field_0x30 = 0xf0;
  cria_plano_da_cena(o,p,in,(void *)0xf5bb2,1,0xffb0,0xff88,9,6,0x4b40);
  cria_objeto_da_cena(o,p,in,alarme_pisca);
  paletas_carrega_lista(o,p,in,(void *)0x8899a);
  cria_objeto_da_cena(o,p,in,camera_treme_e_sobe);
  play_sound(o,p,in,0x82f);
  o->acao_a = 0x4b;
  o->rotina = diretor_som_alarme;
  diretor_som_alarme(o,p,in);
  return;
}


/* $088510 */
void diretor_som_alarme(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0x7fb);
  o->rotina = diretor_espera_camera;
  diretor_espera_camera(o,p,in);
  return;
}


/* $08852A */
void diretor_espera_camera(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ca & 0x20) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 1;
  o->rotina = diretor_fim_camera;
  diretor_fim_camera(o,p,in);
  return;
}


/* $088540 */
void diretor_fim_camera(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ca = bRam001085ca | 0x40;
  o->rotina = diretor_espera_sumir;
  diretor_espera_sumir(o,p,in);
  return;
}


/* $088558 */
void diretor_espera_sumir(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 1) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 10;
  o->rotina = diretor_apaga;
  diretor_apaga(o,p,in);
  return;
}


/* $088570 */
void diretor_apaga(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam0010b244 = bRam0010b244 | 1;
  bRam0010b344 = bRam0010b344 | 1;
  uRam0010d936 = 0;
  o->rotina = diretor_escuro;
  diretor_escuro(o,p,in);
  return;
}


/* $088592 */
void diretor_escuro(Obj *o,Param *p,Entrada *in)

{
  bRam0010b244 = bRam0010b244 & 0x7f;
  bRam0010b344 = bRam0010b344 & 0x7f;
  o->acao_a = 0xb4;
  o->rotina = diretor_riscos_2;
  diretor_riscos_2(o,p,in);
  return;
}


/* $0885AC */
void diretor_riscos_2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce & 0xbf;
  cria_objeto_da_cena(o,p,in,riscos_fundo);
  cria_objeto_da_cena(o,p,in,riscos_frente);
  play_sound(o,p,in,0x56);
  cria_objeto_da_cena(o,p,in,cronometro_2_minutos);
  cria_objeto_da_cena(o,p,in,cronometro_2_decimos);
  cria_objeto_da_cena(o,p,in,cronometro_2_centesimos);
  o->rotina = diretor_espera_zerar;
  diretor_espera_zerar(o,p,in);
  return;
}


/* $0885FE */
void diretor_espera_zerar(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 8) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 0x5a;
  o->rotina = diretor_zerou;
  diretor_zerou(o,p,in);
  return;
}


/* $088616 */
void diretor_zerou(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar2 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 8;
  pOVar2->timer_c4 = -0x764a;
  pOVar2->acao_a = 4;
  pOVar2->acao_b = 0xffc1;
  pOVar2->acao_c = 0;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_branco;
  diretor_testa_pular(o,p,in);
  return;
}


/* $088660 */
void diretor_branco(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 0x40;
  bRam001085cf = bRam001085cf | 0x10;
  pOVar1 = cria_plano_da_cena(o,p,in,(void *)0xeff3a,2,0,0xffe0,0x13,6,0xa40);
  pOVar1->field_0x30 = 0xf0;
  o->acao_a = 0x14;
  o->rotina = diretor_branco_segura;
  diretor_branco_segura(o,p,in);
  return;
}


/* $0886A6 */
void diretor_branco_segura(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 8;
  pOVar2->timer_c4 = -0x7638;
  pOVar2->acao_a = 1;
  pOVar2->acao_b = 0;
  pOVar2->acao_c = 0xffc1;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_preto;
  diretor_testa_pular(o,p,in);
  return;
}


/* $0886F0 */
void diretor_preto(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam0010b344 = bRam0010b344 | 1;
  uRam0010d92e = 0x3f;
  paletas_soma_brilho(o,p,in,(void *)0x889ce);
  o->acao_a = 0x5a;
  o->rotina = diretor_som_explosao;
  diretor_som_explosao(o,p,in);
  return;
}


/* $088724 */
void diretor_som_explosao(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0x830);
  o->acao_a = 0xb4;
  o->rotina = diretor_nuvens;
  diretor_nuvens(o,p,in);
  return;
}


/* $088744 */
void diretor_nuvens(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam0010b344 = bRam0010b344 & 0x7f;
  cria_objeto_da_cena(o,p,in,nuvens);
  pOVar2 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 8;
  pOVar2->timer_c4 = 0x79ec;
  pOVar2->acao_a = 1;
  pOVar2->acao_b = 0;
  pOVar2->acao_c = 0x3f;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_nuvens_musica;
  diretor_testa_pular(o,p,in);
  return;
}


/* $08879E */
void diretor_nuvens_musica(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0x826);
  o->acao_a = 0xbc;
  o->rotina = diretor_nuvens_para_branco;
  diretor_nuvens_para_branco(o,p,in);
  return;
}


/* $0887C2 */
void diretor_nuvens_para_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar2 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 8;
  pOVar2->timer_c4 = 0x79ec;
  pOVar2->acao_a = 1;
  pOVar2->acao_b = 0xffc1;
  pOVar2->acao_c = 0;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_navio;
  diretor_testa_pular(o,p,in);
  return;
}


/* $08880C */
void diretor_navio(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 0x20;
  cria_objeto_da_cena(o,p,in,navio);
  cria_objeto_da_cena(o,p,in,helicoptero);
  play_sound(o,p,in,0x10);
  play_music(o,p,in,0x2a);
  pOVar1 = cria_plano_da_cena(o,p,in,(void *)0xeff3a,2,0,0xffe0,0x13,6,0xa40);
  pOVar1->field_0x30 = 0xf0;
  pOVar1 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar1->pai = o;
  pOVar1->acao_e = 8;
  pOVar1->timer_c4 = -0x7614;
  pOVar1->acao_a = 1;
  pOVar1->acao_b = 0;
  pOVar1->acao_c = 0xffc1;
  pOVar1->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = diretor_navio_aberto;
  diretor_testa_pular(o,p,in);
  return;
}


/* $0888AA */
void diretor_navio_aberto(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in,(void *)0x889ec);
  bRam001085cf = bRam001085cf | 0x40;
  o->acao_a = 0x33;
  o->rotina = diretor_navio_desliza;
  diretor_navio_desliza(o,p,in);
  return;
}


/* $0888DA */
void diretor_navio_desliza(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 0x80;
  play_sound(o,p,in,0x831);
  o->rotina = diretor_helicoptero;
  diretor_helicoptero(o,p,in);
  return;
}


/* $0888FA */
void diretor_helicoptero(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ca & 1) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 0xf;
  o->rotina = diretor_sepia;
  diretor_sepia(o,p,in);
  return;
}


/* $088912 */
void diretor_sepia(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar2 = cria_transicao_de_paletas(o,(Param *)0x889fe,in,(void *)0x889f0,1);
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_sepia_segura;
  diretor_testa_pular(o,(Param *)0x889fe,in);
  return;
}


/* $08893E */
void diretor_sepia_segura(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0x20) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 0xb4;
  o->rotina = diretor_fim;
  diretor_fim(o,p,in);
  return;
}


/* $088958 */
void diretor_fim(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,8);
  bRam001085d0 = bRam001085d0 | 0x10;
  uRam0010d936 = 0;
  bRam0010a78a = bRam0010a78a & 0xfd | 4;
  o->rotina = staff_inicio;
  return;
}


/* $088A0C */
void destroco_mangueira(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x82;
  *(u16 *)&o->field_0x1c = 0x23;
  o->acao = 0x1b7;
  o->camada = 0x160;
  o->rotina = destroco_mangueira_088a2e;
  anima_e_desenha(o,p,in);
  return;
}


/* $088A2E */
void destroco_mangueira_088a2e(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->x = *(short *)&o->x + -1;
  *(int *)&o->freio_x = *(int *)&o->freio_x + 0x2400;
  *(int *)&o->field_0x1c = *(int *)&o->freio_x + *(int *)&o->field_0x1c;
  if (0x4c < *(short *)&o->x) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $088A54 */
void alarme_pisca(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  pOVar1 = cria_transicao_de_paletas(o,(Param *)0x889a4,in,(void *)0x8899a,1);
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = alarme_pisca_088a70;
  return;
}


/* $088A70 */
void alarme_pisca_088a70(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0x20) != -1) {
    return;
  }
  if ((bRam001085ca & 0x40) != 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = alarme_pisca_088a94;
  return;
}


/* $088A94 */
void alarme_pisca_088a94(Obj *o,Param *p,Entrada *in)

{
  o->rotina = alarme_pisca;
  return;
}


/* $088A9C */
void elenco_escreve(Obj *o,Param *p,Entrada *in)

{
  void *a0;
  
  o->rotina = elenco_escreve_088ace;
  a0 = *(void **)((short)(o->acao_d << 2) + 0xb9dfc);
  if (*(char *)((short)o->acao_d + 0xb9e24) == '\0') {
    texto_8x8(o,p,in,a0);
    return;
  }
  texto_8x16(o,p,in,a0);
  return;
}


/* $088ACE */
void elenco_escreve_088ace(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 0x14f;
  o->rotina = elenco_escreve_088ada;
  elenco_escreve_088ada(o,p,in);
  return;
}


/* $088ADA */
void elenco_escreve_088ada(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  u32 in_D0;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = elenco_escreve;
  o->acao_d = o->acao_d + 1;
  if (9 < (short)o->acao_d) {
    destroy(o,p,in);
    return;
  }
  texto_apaga(o,p,in,CONCAT22((short)((uint)in_D0 >> 0x10),0x7022),0x27,0x19);
  return;
}


/* $088B0C */
void navio(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x30;
  *(u16 *)&o->field_0x1c = 0x92;
  o->acao = 0x1c8;
  o->rotina = navio_088b24;
  navio_088b24(o,p,in);
  return;
}


/* $088B24 */
void navio_088b24(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x40) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = navio_088b34;
  navio_088b34(o,p,in);
  return;
}


/* $088B34 */
void navio_088b34(Obj *o,Param *p,Entrada *in)

{
  o->x = o->x + 0x4000;
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x4000;
  if (*(short *)&o->field_0x1c < 0xaf) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = navio_088b54;
  navio_088b54(o,p,in);
  return;
}


/* $088B54 */
void navio_088b54(Obj *o,Param *p,Entrada *in)

{
  anima_e_desenha(o,p,in);
  return;
}


/* $088B58 */
void helicoptero(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x89;
  *(u16 *)&o->field_0x1c = 0x1f;
  o->acao = 0x170;
  o->camada = 0x220;
  o->field_0x3a = 0x5c;
  o->rotina = helicoptero_088b7c;
  helicoptero_088b7c(o,p,in);
  return;
}


/* $088B7C */
void helicoptero_088b7c(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = helicoptero_088b8c;
  helicoptero_088b8c(o,p,in);
  return;
}


/* $088B8C */
void helicoptero_088b8c(Obj *o,Param *p,Entrada *in)

{
  o->x = o->x + -0x1333;
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x4000;
  if (*(short *)&o->field_0x1c < 0x6f) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = helicoptero_088bc4;
  *(u16 *)&o->x = 0x71;
  *(u16 *)&o->field_0x1c = 0x6f;
  bRam001085ca = bRam001085ca | 1;
  o->acao = 0x171;
  anima_e_desenha(o,p,in);
  return;
}


/* $088BC4 */
void helicoptero_088bc4(Obj *o,Param *p,Entrada *in)

{
  anima_e_desenha(o,p,in);
  return;
}


/* $088BC8 */
void nuvens(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0xa0;
  o->acao = 0x1ee;
  o->rotina = nuvens_088be0;
  nuvens_088be0(o,p,in);
  return;
}


/* $088BE0 */
void nuvens_088be0(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0xa000;
  if (*(short *)&o->field_0x1c < 0x160) {
    anima_e_desenha(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0x160;
  o->rotina = nuvens_088bfe;
  nuvens_088bfe(o,p,in);
  return;
}


/* $088BFE */
void nuvens_088bfe(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x20) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $088C0E */
void diretor_testa_pular(Obj *o,Param *p,Entrada *in)

{
  if ((bRam0010da83 & 0x10) == 0) {
    return;
  }
  uRam0010d936 = 0;
  bRam0010b344 = bRam0010b344 | 1;
  play_sound(o,p,in,5);
  play_sound(o,p,in,5);
  o->rotina = staff_inicio;
  limpa_objetos(o,p,in);
  bRam0010a78a = bRam0010a78a | 4;
  paletas_carrega_faixa(o,p,in,0,0,0xf);
  return;
}


/* $088C56 */
void rugal_corpo(Obj *o,Param *p,Entrada *in)

{
  o->acao = 0x163;
  o->field_0x30 = uRam001085d8;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x8f;
  o->rotina = rugal_corpo_088c74;
  rugal_corpo_088c74(o,p,in);
  return;
}


/* $088C74 */
void rugal_corpo_088c74(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cb & 1) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->acao_a = 0x3c;
  o->rotina = rugal_corpo_088c8a;
  rugal_corpo_088c8a(o,p,in);
  return;
}


/* $088C8A */
void rugal_corpo_088c8a(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->acao_b = 1;
  o->acao_a = 2;
  o->rotina = rugal_corpo_088ca6;
  rugal_corpo_088ca6(o,p,in);
  return;
}


/* $088CA6 */
void rugal_corpo_088ca6(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->acao_a = 2;
  o->rotina = rugal_corpo_088cbc;
  rugal_corpo_088cbc(o,p,in);
  return;
}


/* $088CBC */
void rugal_corpo_088cbc(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = rugal_corpo_088d0e;
  if (*(char *)&o->acao_d != '\0') {
    anima_e_desenha(o,p,in);
    return;
  }
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 8;
  pOVar2->timer_c4 = -0x70c8;
  pOVar2->acao_a = 4;
  pOVar2->acao_b = 0;
  pOVar2->acao_c = 0xffc1;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  anima_e_desenha(o,p,in);
  return;
}


/* $088D0E */
void rugal_corpo_088d0e(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  if (*(char *)&o->acao_d == '\0') {
    if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
      anima_e_desenha(o,p,in);
      return;
    }
    o->rotina = rugal_corpo_088d40;
    bRam001085ca = bRam001085ca | 2;
    anima_e_desenha(o,p,in);
    return;
  }
  bVar1 = bRam001085ca & 2;
  bRam001085ca = bRam001085ca & 0xfd;
  if (bVar1 == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  rugal_corpo_088d40(o,p,in);
  return;
}


/* $088D40 */
void rugal_corpo_088d40(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 0xf;
  o->rotina = rugal_corpo_088d4c;
  rugal_corpo_088d4c(o,p,in);
  return;
}


/* $088D4C */
void rugal_corpo_088d4c(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  uVar1 = o->acao_b - 1;
  o->acao_b = uVar1;
  if ((short)uVar1 < 0) {
    bRam001085ce = bRam001085ce | 1;
    o->rotina = rugal_corpo_088d6c;
    rugal_corpo_088d6c(o,p,in);
    return;
  }
  o->acao_a = 2;
  o->rotina = rugal_corpo_088ca6;
  rugal_corpo_088ca6(o,p,in);
  return;
}


/* $088D6C */
void rugal_corpo_088d6c(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 2) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = rugal_corpo_088d7c;
  rugal_corpo_088d7c(o,p,in);
  return;
}


/* $088D7C */
void rugal_corpo_088d7c(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x8000;
  if (*(short *)&o->field_0x1c < 0xb4) {
    anima_e_desenha(o,p,in);
    return;
  }
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + -0x8000;
  o->acao_a = 5;
  o->rotina = rugal_corpo_088da2;
  rugal_corpo_088da2(o,p,in);
  return;
}


/* $088DA2 */
void rugal_corpo_088da2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x8000;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = rugal_corpo_088dfc;
  if (*(char *)&o->acao_d != '\0') {
    anima_e_desenha(o,p,in);
    return;
  }
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 8;
  pOVar2->timer_c4 = -0x70c8;
  pOVar2->acao_a = 4;
  pOVar2->acao_b = 0;
  pOVar2->acao_c = 0xffc1;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  anima_e_desenha(o,p,in);
  return;
}


/* $088DFC */
void rugal_corpo_088dfc(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x8000;
  if (*(char *)&o->acao_d == '\0') {
    if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
      anima_e_desenha(o,p,in);
      return;
    }
    o->rotina = rugal_corpo_088e3c;
    bRam001085ca = bRam001085ca | 2;
    anima_e_desenha(o,p,in);
    return;
  }
  bVar1 = bRam001085ca & 2;
  bRam001085ca = bRam001085ca & 0xfd;
  if (bVar1 == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = rugal_corpo_088e42;
  anima_e_desenha(o,p,in);
  return;
}


/* $088E3C */
void rugal_corpo_088e3c(Obj *o,Param *p,Entrada *in)

{
  o->rotina = rugal_corpo_088e42;
  rugal_corpo_088e42(o,p,in);
  return;
}


/* $088E42 */
void rugal_corpo_088e42(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x8000;
  if (*(short *)&o->field_0x1c < 0xdf) {
    anima_e_desenha(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0xdf;
  o->acao_a = 0x14;
  o->rotina = rugal_corpo_088e66;
  rugal_corpo_088e66(o,p,in);
  return;
}


/* $088E66 */
void rugal_corpo_088e66(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->acao_a = 3;
  o->rotina = rugal_corpo_088e7c;
  rugal_corpo_088e7c(o,p,in);
  return;
}


/* $088E7C */
void rugal_corpo_088e7c(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = rugal_corpo_088ece;
  if (*(char *)&o->acao_d != '\0') {
    anima_e_desenha(o,p,in);
    return;
  }
  pOVar2 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar2->pai = o;
  pOVar2->acao_e = 8;
  pOVar2->timer_c4 = -0x70c8;
  pOVar2->acao_a = 4;
  pOVar2->acao_b = 0;
  pOVar2->acao_c = 0xffc1;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  anima_e_desenha(o,p,in);
  return;
}


/* $088ECE */
void rugal_corpo_088ece(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  if (*(char *)&o->acao_d == '\0') {
    if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
      anima_e_desenha(o,p,in);
      return;
    }
    o->rotina = rugal_corpo_088f00;
    bRam001085ca = bRam001085ca | 2;
    anima_e_desenha(o,p,in);
    return;
  }
  bVar1 = bRam001085ca & 2;
  bRam001085ca = bRam001085ca & 0xfd;
  if (bVar1 == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  rugal_corpo_088f00(o,p,in);
  return;
}


/* $088F00 */
void rugal_corpo_088f00(Obj *o,Param *p,Entrada *in)

{
  bRam001085ce = bRam001085ce | 4;
  o->rotina = rugal_corpo_088f0c;
  rugal_corpo_088f0c(o,p,in);
  return;
}


/* $088F0C */
void rugal_corpo_088f0c(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 8) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $088F1C */
void rugal_corpo_sangue(Obj *o,Param *p,Entrada *in)

{
  o->acao = 0x164;
  o->camada = 0x130;
  *(u16 *)&o->ant = 0x5100;
  *(u8 *)&o->acao_d = 0xff;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x8f;
  o->rotina = rugal_corpo_088c74;
  rugal_corpo_088c74(o,p,in);
  return;
}


/* $088F46 */
void destroco_a(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x82;
  *(u16 *)&o->field_0x1c = 0x1e;
  o->acao = 0x143;
  o->camada = 0x140;
  *(u32 *)&o->field_0xce = 0x1800;
  o->rotina = destroco_cai_088f6c;
  destroco_cai_088f6c(o,p,in);
  return;
}


/* $088F66 */
void destroco_cai(Obj *o,Param *p,Entrada *in)

{
  o->rotina = destroco_cai_088f6c;
  destroco_cai_088f6c(o,p,in);
  return;
}


/* $088F6C */
void destroco_cai_088f6c(Obj *o,Param *p,Entrada *in)

{
  o->gravidade = *(int *)&o->field_0xce + o->gravidade;
  *(int *)&o->field_0x1c = o->gravidade + *(int *)&o->field_0x1c;
  if (*(short *)&o->field_0x1c < 0xfa) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $088F8C */
void destroco_b(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x9e;
  *(u16 *)&o->field_0x1c = 0xffc4;
  o->acao = 0x144;
  o->camada = 0x80;
  *(u32 *)&o->field_0xce = 0x1800;
  destroco_cai(o,p,in);
  return;
}


/* $088FAE */
void destroco_c(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0xb4;
  *(u16 *)&o->field_0x1c = 0x10;
  o->acao = 0x145;
  o->camada = 0x80;
  *(u32 *)&o->field_0xce = 0x1000;
  destroco_cai(o,p,in);
  return;
}


/* $088FD0 */
void destroco_d(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x5a;
  *(u16 *)&o->field_0x1c = 8;
  o->acao = 0x178;
  o->camada = 0x140;
  *(u32 *)&o->field_0xce = 0x1000;
  destroco_cai(o,p,in);
  return;
}


/* $088FF4 */
void destroco_e(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0xcd;
  *(u16 *)&o->field_0x1c = 0xffb0;
  o->acao = 0x177;
  o->camada = 0x140;
  *(u32 *)&o->field_0xce = 0x1400;
  destroco_cai(o,p,in);
  return;
}


/* $089018 */
void destroco_f(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x8c;
  *(u16 *)&o->field_0x1c = 0xffec;
  o->acao = 0x176;
  o->camada = 0x140;
  *(u32 *)&o->field_0xce = 0x1800;
  destroco_cai(o,p,in);
  return;
}


/* $08903C */
void rugal_close(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x8f;
  o->acao = 0x165;
  o->field_0x30 = uRam001085d8;
  o->rotina = rugal_close_08905a;
  rugal_close_08905a(o,p,in);
  return;
}


/* $08905A */
void rugal_close_08905a(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x10) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = rugal_close_08906a;
  rugal_close_08906a(o,p,in);
  return;
}


/* $08906A */
void rugal_close_08906a(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x20) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $08907A */
void rugal_close_sangue(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x8f;
  o->acao = 0x166;
  o->camada = 0x120;
  o->rotina = rugal_close_sangue_089098;
  rugal_close_sangue_089098(o,p,in);
  return;
}


/* $089098 */
void rugal_close_sangue_089098(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x10) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = rugal_close_sangue_0890a8;
  rugal_close_sangue_0890a8(o,p,in);
  return;
}


/* $0890A8 */
void rugal_close_sangue_0890a8(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x20) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $0890B8 */
void detonador(Obj *o,Param *p,Entrada *in)

{
  o->field_0x30 = uRam001085d8;
  *(u16 *)&o->ant = 0x4f00;
  *(u16 *)&o->x = 0xaf;
  *(u16 *)&o->field_0x1c = 0xd7;
  o->acao = 0x172;
  o->camada = 0x180;
  *(u16 *)&o->ant = 0x6000;
  o->rotina = detonador_0890ec;
  anima_e_desenha(o,p,in);
  return;
}


/* $0890EC */
void detonador_0890ec(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + -1;
  if (*(short *)&o->field_0x1c < 0x90) {
    o->acao_a = 0x1e;
    o->rotina = detonador_089108;
    detonador_089108(o,p,in);
    return;
  }
  draw(o,p,in);
  return;
}


/* $089108 */
void detonador_089108(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  ushort uVar2;
  byte bVar3;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (((short)uVar2 < 0) &&
     (bVar1 = bRam001085ca | 8, bVar3 = bRam001085ca & 0x80, bRam001085ca = bVar1, bVar3 != 0)) {
    play_sound(o,p,in,0x82d);
    o->acao_a = 0x3c;
    o->rotina = detonador_089136;
    detonador_089136(o,p,in);
    return;
  }
  draw(o,p,in);
  return;
}


/* $089136 */
void detonador_089136(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 0x10;
  o->rotina = detonador_089156;
  bRam001085ca = bRam001085ca | 4;
  anima_e_desenha(o,p,in);
  return;
}


/* $089156 */
void detonador_089156(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x20) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $089166 */
void rugal_grito(Obj *o,Param *p,Entrada *in)

{
  o->field_0x30 = uRam001085d8;
  *(u16 *)&o->x = 0x70;
  *(u16 *)&o->field_0x1c = 0x5f;
  o->acao = 0x167;
  o->camada = 0x160;
  o->rotina = rugal_close_08905a;
  anima_e_desenha(o,p,in);
  return;
}


/* $08918E */
void rugal_grito_sangue(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x70;
  *(u16 *)&o->field_0x1c = 0x5f;
  o->acao = 0x168;
  o->camada = 0x170;
  o->rotina = rugal_close_sangue_089098;
  anima_e_desenha(o,p,in);
  return;
}


/* $0891B0 */
void riscos_fundo(Obj *o,Param *p,Entrada *in)

{
  o->camada = 0x90;
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x8f;
  o->acao = 0xba;
  o->field_0x3a = 0x7b;
  o->rotina = riscos_fundo_0891d4;
  riscos_fundo_0891d4(o,p,in);
  return;
}


/* $0891D4 */
void riscos_fundo_0891d4(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  bVar1 = o->quadro_flags;
  o->quadro_flags = bVar1 & 0x7f;
  if ((bVar1 & 0x80) == 0) {
    cronometro_desenha(o,p,in);
    return;
  }
  o->acao_ant = 0;
  cronometro_desenha(o,p,in);
  return;
}


/* $0891E6 */
void riscos_frente(Obj *o,Param *p,Entrada *in)

{
  uint in_D0;
  int iVar1;
  
  o->camada = 0x150;
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x8f;
  o->acao = 0xbb;
  o->field_0x3a = 0x7b;
  iVar1 = sorteia_ate(o,p,in,in_D0,0x15);
  o->acao_a = (short)iVar1 + 8;
  o->rotina = riscos_frente_089218;
  riscos_frente_089218(o,p,in);
  return;
}


/* $089218 */
void riscos_frente_089218(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  ushort uVar2;
  int iVar3;
  uint in_D0;
  
  uVar2 = o->acao_a - 1;
  o->acao_a = uVar2;
  if (-1 < (short)uVar2) {
    return;
  }
  o->rotina = riscos_frente_08922e;
  o->acao_a = 6;
  bVar1 = *(char *)&o->acao_a - 1;
  *(byte *)&o->acao_a = bVar1;
  if (-1 < (short)((ushort)bVar1 << 8)) {
    if ((bRam001085ce & 0x40) == 0) {
      anima_e_desenha(o,p,in);
      return;
    }
    destroy(o,p,in);
    return;
  }
  iVar3 = sorteia_ate(o,p,in,in_D0,0x15);
  o->acao_a = (short)iVar3 + 8;
  o->rotina = riscos_frente_089218;
  riscos_frente_089218(o,p,in);
  return;
}


/* $08922E */
void riscos_frente_08922e(Obj *o,Param *p,Entrada *in)

{
  char cVar1;
  int iVar2;
  uint in_D0;
  
  cVar1 = *(char *)&o->acao_a + -1;
  *(char *)&o->acao_a = cVar1;
  if (cVar1 < '\0') {
    iVar2 = sorteia_ate(o,p,in,in_D0,0x15);
    o->acao_a = (short)iVar2 + 8;
    o->rotina = riscos_frente_089218;
    riscos_frente_089218(o,p,in);
    return;
  }
  if ((bRam001085ce & 0x40) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $089236 */
void cronometro_desenha(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x40) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $089246 */
void cronometro_1_minutos(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x93;
  *(u16 *)&o->field_0x1c = 0x8e;
  o->acao = 0x169;
  o->rotina = cronometro_1_minutos_08925e;
  cronometro_1_minutos_08925e(o,p,in);
  return;
}


/* $08925E */
void cronometro_1_minutos_08925e(Obj *o,Param *p,Entrada *in)

{
  if ((o->quadro_flags & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 2;
  o->rotina = cronometro_1_minutos_089274;
  cronometro_1_minutos_089274(o,p,in);
  return;
}


/* $089274 */
void cronometro_1_minutos_089274(Obj *o,Param *p,Entrada *in)

{
  cronometro_desenha(o,p,in);
  return;
}


/* $089276 */
void cronometro_1_decimos(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0xd7;
  o->acao = 0x16b;
  *(u16 *)&o->field_0x1c = 0x8a;
  o->rotina = cronometro_1_decimos_08928e;
  cronometro_1_decimos_08928e(o,p,in);
  return;
}


/* $08928E */
void cronometro_1_decimos_08928e(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  if ((bRam001085cf & 2) != 0) {
    o->acao_a = 0x19;
    o->rotina = cronometro_1_decimos_0892b4;
    cronometro_1_decimos_0892b4(o,p,in);
    return;
  }
  bVar1 = o->quadro_flags;
  o->quadro_flags = bVar1 & 0x7f;
  if ((bVar1 & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->acao_ant = 0;
  anima_e_desenha(o,p,in);
  return;
}


/* $0892B4 */
void cronometro_1_decimos_0892b4(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (uVar1 == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 0x40;
  destroy(o,p,in);
  return;
}


/* $0892CA */
void cronometro_1_centesimos(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0xe3;
  o->acao = 0x16c;
  *(u16 *)&o->field_0x1c = 0x8a;
  o->rotina = cronometro_1_centesimos_0892e2;
  cronometro_1_centesimos_0892e2(o,p,in);
  return;
}


/* $0892E2 */
void cronometro_1_centesimos_0892e2(Obj *o,Param *p,Entrada *in)

{
  cronometro_desenha(o,p,in);
  return;
}


/* $0892E6 */
void cronometro_2_minutos(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x93;
  *(u16 *)&o->field_0x1c = 0x8e;
  o->acao = 0x16a;
  o->rotina = cronometro_2_minutos_0892fe;
  cronometro_2_minutos_0892fe(o,p,in);
  return;
}


/* $0892FE */
void cronometro_2_minutos_0892fe(Obj *o,Param *p,Entrada *in)

{
  if ((o->quadro_flags & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 4;
  o->rotina = cronometro_2_minutos_089314;
  cronometro_2_minutos_089314(o,p,in);
  return;
}


/* $089314 */
void cronometro_2_minutos_089314(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x10) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $089324 */
void cronometro_2_decimos(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0xd7;
  o->acao = 0x16b;
  *(u16 *)&o->field_0x1c = 0x8a;
  o->rotina = cronometro_2_decimos_08933c;
  cronometro_2_decimos_08933c(o,p,in);
  return;
}


/* $08933C */
void cronometro_2_decimos_08933c(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  if ((bRam001085cf & 4) != 0) {
    o->rotina = cronometro_2_decimos_08935c;
    cronometro_2_decimos_08935c(o,p,in);
    return;
  }
  bVar1 = o->quadro_flags;
  o->quadro_flags = bVar1 & 0x7f;
  if ((bVar1 & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->acao_ant = 0;
  anima_e_desenha(o,p,in);
  return;
}


/* $08935C */
void cronometro_2_decimos_08935c(Obj *o,Param *p,Entrada *in)

{
  if ((o->quadro_flags & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 8;
  o->rotina = cronometro_2_decimos_089372;
  cronometro_2_decimos_089372(o,p,in);
  return;
}


/* $089372 */
void cronometro_2_decimos_089372(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x10) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $089382 */
void cronometro_2_centesimos(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0xe3;
  o->acao = 0x16c;
  *(u16 *)&o->field_0x1c = 0x8a;
  o->rotina = cronometro_2_centesimos_08939a;
  cronometro_2_centesimos_08939a(o,p,in);
  return;
}


/* $08939A */
void cronometro_2_centesimos_08939a(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 8) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->acao = 0x16b;
  *(u16 *)&o->x = 0xe0;
  o->rotina = cronometro_2_centesimos_0893b6;
  cronometro_2_centesimos_0893b6(o,p,in);
  return;
}


/* $0893B6 */
void cronometro_2_centesimos_0893b6(Obj *o,Param *p,Entrada *in)

{
  if ((o->quadro_flags & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  play_sound(o,p,in,0x10);
  o->rotina = cronometro_2_centesimos_0893ce;
  cronometro_2_centesimos_0893ce(o,p,in);
  return;
}


/* $0893CE */
void cronometro_2_centesimos_0893ce(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x10) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $0893DE */
void rugal_longe(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x99;
  *(u16 *)&o->field_0x1c = 0x67;
  o->acao = 0x16d;
  o->camada = 0x110;
  o->field_0x30 = uRam001085d8;
  o->rotina = rugal_longe_089402;
  rugal_longe_089402(o,p,in);
  return;
}


/* $089402 */
void rugal_longe_089402(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ca & 0x10) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = rugal_longe_089412;
  rugal_longe_089412(o,p,in);
  return;
}


/* $089412 */
void rugal_longe_089412(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x3000;
  if (((bRam001085ca & 0x40) == 0) && (*(short *)&o->field_0x1c < 0xb8)) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 1;
  destroy(o,p,in);
  return;
}


/* $089438 */
void camera_treme_e_sobe(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 8;
  o->rotina = camera_treme_e_sobe_089444;
  camera_treme_e_sobe_089444(o,p,in);
  return;
}


/* $089444 */
void camera_treme_e_sobe_089444(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  sRam0010b1d0 = sRam0010b1d0 + 2;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->acao_a = 10;
  o->rotina = camera_treme_e_sobe_089460;
  camera_treme_e_sobe_089460(o,p,in);
  return;
}


/* $089460 */
void camera_treme_e_sobe_089460(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam001085ca = bRam001085ca | 0x10;
  o->rotina = camera_treme_e_sobe_089476;
  camera_treme_e_sobe_089476(o,p,in);
  return;
}


/* $089476 */
void camera_treme_e_sobe_089476(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = iRam0010b1d0 + 0x3000;
  iRam0010b1d0 = iVar1;
  iVar1 = iRam0010b1d0;
  iRam0010b1d0._0_2_ = (short)((uint)iVar1 >> 0x10);
  if (iRam0010b1d0._0_2_ != -0x30) {
    iRam0010b1d0 = iVar1;
    return;
  }
  bRam001085ca = bRam001085ca | 0x20;
  destroy(o,p,in);
  return;
}


/* $089494 */
void rugal_longe_sangue(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x99;
  *(u16 *)&o->field_0x1c = 0x67;
  o->acao = 0x16e;
  o->camada = 0x120;
  o->rotina = rugal_longe_sangue_0894b2;
  rugal_longe_sangue_0894b2(o,p,in);
  return;
}


/* $0894B2 */
void rugal_longe_sangue_0894b2(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ca & 0x10) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = rugal_longe_sangue_0894c2;
  rugal_longe_sangue_0894c2(o,p,in);
  return;
}


/* $0894C2 */
void rugal_longe_sangue_0894c2(Obj *o,Param *p,Entrada *in)

{
  if (((bRam001085ca & 0x40) == 0) &&
     (*(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0x3000, *(short *)&o->field_0x1c < 0xb8)
     ) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $0894E0 */
void cenario_vermelho_treme(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x6b;
  o->acao = 0x16f;
  o->rotina = cenario_vermelho_treme_0894f8;
  cenario_vermelho_treme_0894f8(o,p,in);
  return;
}


/* $0894F8 */
void cenario_vermelho_treme_0894f8(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0x18;
  o->rotina = cenario_vermelho_treme_089508;
  anima_e_desenha(o,p,in);
  return;
}


/* $089508 */
void cenario_vermelho_treme_089508(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + -0x18;
  o->rotina = cenario_vermelho_treme_089518;
  anima_e_desenha(o,p,in);
  return;
}


/* $089518 */
void cenario_vermelho_treme_089518(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0xc;
  o->rotina = cenario_vermelho_treme_089528;
  anima_e_desenha(o,p,in);
  return;
}


/* $089528 */
void cenario_vermelho_treme_089528(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + -0xc;
  o->rotina = cenario_vermelho_treme_089538;
  anima_e_desenha(o,p,in);
  return;
}


/* $089538 */
void cenario_vermelho_treme_089538(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 0x18;
  o->rotina = cenario_vermelho_treme_089548;
  anima_e_desenha(o,p,in);
  return;
}


/* $089548 */
void cenario_vermelho_treme_089548(Obj *o,Param *p,Entrada *in)

{
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + -0x18;
  o->rotina = cenario_vermelho_treme_089558;
  anima_e_desenha(o,p,in);
  return;
}


/* $089558 */
void cenario_vermelho_treme_089558(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ca & 0x20) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* Cena antes da luta contra o Omega Rugal (KOF'98): saída do Ghidra, só para leitura.
   Tipos em decomp/kof98/_motor/kof98.h; o objeto do diretor é $108500. */

/* $0868E8 */
void diretor_inicio(Obj *o,Param *p,Entrada *in)

{
  char cVar1;
  u32 unaff_D2;
  uint unaff_D6;
  
  paletas_carrega_faixa(o,p,in,0xf70,0x50,0x1f);
  paletas_carrega_faixa(o,p,in,0xfb0,0x70,0x1f);
  bRam0010a786 = bRam0010a786 | 1;
  limpa_objetos(o,p,in);
  limpa_fix(o,p,in);
  limpa_sprites(o,p,in);
  desliga_planos(o,p,in);
  prepara_cena(o,p,in,CONCAT22((short)((uint)unaff_D2 >> 0x10),0x70),unaff_D6);
  play_sound(o,p,in,8);
  play_sound(o,p,in,8);
  cVar1 = cRam0010a851;
  if ((bRam0010a7f2 & 1) != 0) {
    cVar1 = cRam0010a862;
  }
  if (cVar1 == '\x01') {
    uRam001085d8 = 1;
  }
  uRam0010d936 = 0;
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in,(void *)0x879e6);
  o->rotina = diretor_liquido;
  return;
}


/* $08697E */
void diretor_liquido(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  pOVar1 = cria_plano_da_cena(o,p,in,(void *)0xf5cd2,0,0,0,0x13,0xe,0x5a40);
  pOVar1->field_0x30 = 0xf1;
  cria_objeto_da_cena(o,p,in,liquido);
  pOVar1 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar1->pai = o;
  pOVar1->acao_e = 8;
  pOVar1->timer_c4 = 0x79d0;
  pOVar1->acao_a = 2;
  pOVar1->acao_b = 0;
  pOVar1->acao_c = 0xffc1;
  pOVar1->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = diretor_espera_abrir;
  diretor_testa_pular(o,p,in);
  return;
}


/* $0869E6 */
void diretor_espera_abrir(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in,(void *)0x879d0);
  o->acao_a = 0x1e;
  o->rotina = diretor_solta_bolhas;
  diretor_solta_bolhas(o,p,in);
  return;
}


/* $086A10 */
void diretor_solta_bolhas(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0x826);
  pOVar2 = cria_objeto_da_cena(o,p,in,bolha);
  *(u16 *)&pOVar2->x = 100;
  *(u16 *)&pOVar2->field_0x1c = 0xbe;
  pOVar2->acao = 0x13c;
  pOVar2 = cria_objeto_da_cena(o,p,in,bolha);
  *(u16 *)&pOVar2->x = 0x84;
  *(u16 *)&pOVar2->field_0x1c = 0xd8;
  pOVar2->acao = 0x13c;
  pOVar2 = cria_objeto_da_cena(o,p,in,bolha);
  *(u16 *)&pOVar2->x = 0xa2;
  *(u16 *)&pOVar2->field_0x1c = 0xe2;
  pOVar2->acao = 0x13c;
  pOVar2 = cria_objeto_da_cena(o,p,in,bolha);
  *(u16 *)&pOVar2->x = 0xc0;
  *(u16 *)&pOVar2->field_0x1c = 0xbe;
  pOVar2->acao = 0x13c;
  pOVar2 = cria_objeto_da_cena(o,p,in,bolha);
  *(u16 *)&pOVar2->x = 0xde;
  *(u16 *)&pOVar2->field_0x1c = 0xd8;
  pOVar2->acao = 0x13c;
  o->acao_a = 0xb2;
  o->rotina = diretor_liquido_desce;
  diretor_liquido_desce(o,p,in);
  return;
}


/* $086ABA */
void diretor_liquido_desce(Obj *o,Param *p,Entrada *in)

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
  pOVar2->timer_c4 = 0x79e0;
  pOVar2->acao_a = 1;
  pOVar2->acao_b = 0x3f;
  pOVar2->acao_c = 0;
  pOVar2->acao_d = 0x201;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_espera_escurecer;
  diretor_testa_pular(o,p,in);
  return;
}


/* $086B04 */
void diretor_espera_escurecer(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 8;
  play_sound(o,p,in,0x2f);
  cria_objeto_da_cena(o,p,in,luz_vermelha);
  cria_objeto_da_cena(o,p,in,caveiras_sobem);
  pOVar1 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar1->pai = o;
  pOVar1->acao_e = 8;
  pOVar1->timer_c4 = 0x7aca;
  pOVar1->acao_a = 1;
  pOVar1->acao_b = 0;
  pOVar1->acao_c = 0x3f;
  pOVar1->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = diretor_espera_luz;
  diretor_testa_pular(o,p,in);
  return;
}


/* $086B74 */
void diretor_espera_luz(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 0x96;
  o->rotina = diretor_luz_parada;
  diretor_luz_parada(o,p,in);
  return;
}


/* $086B90 */
void diretor_luz_parada(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 2;
  o->rotina = diretor_caveiras_sobem;
  diretor_caveiras_sobem(o,p,in);
  return;
}


/* $086BA6 */
void diretor_caveiras_sobem(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x10) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  cria_objeto_da_cena(o,p,in,chiado);
  cria_objeto_da_cena(o,p,in,chiado_pisca);
  o->acao_a = 0x28;
  o->rotina = diretor_chiado;
  diretor_chiado(o,p,in);
  return;
}


/* $086BD2 */
void diretor_chiado(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 0x20;
  o->rotina = diretor_espera_chiado;
  diretor_espera_chiado(o,p,in);
  return;
}


/* $086BEA */
void diretor_espera_chiado(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x40) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 2;
  o->rotina = diretor_corta_para_trono;
  diretor_corta_para_trono(o,p,in);
  return;
}


/* $086C02 */
void diretor_corta_para_trono(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  cria_objeto_da_cena(o,p,in,chiado_com_trono);
  cria_objeto_da_cena(o,p,in,chiado_com_trono_cores);
  o->rotina = diretor_espera_trono;
  diretor_espera_trono(o,p,in);
  return;
}


/* $086C28 */
void diretor_espera_trono(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x80) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 2;
  o->rotina = diretor_volta_caveiras;
  diretor_volta_caveiras(o,p,in);
  return;
}


/* $086C40 */
void diretor_volta_caveiras(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0x10);
  cria_objeto_da_cena(o,p,in,caveiras);
  o->acao_a = 0x3c;
  o->rotina = diretor_solta_sangue;
  diretor_solta_sangue(o,p,in);
  return;
}


/* $086C6A */
void diretor_solta_sangue(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0x828);
  cria_objeto_da_cena(o,p,in,sangue_enchendo);
  o->rotina = diretor_espera_sangue;
  diretor_espera_sangue(o,p,in);
  return;
}


/* $086C8E */
void diretor_espera_sangue(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if ((bRam001085cf & 1) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar1 = cria_plano_da_cena(o,p,in,(void *)0xeff3a,2,0,0xffd0,0x13,6,0xa40);
  pOVar1->field_0x30 = 0xf0;
  paletas_carrega_lista(o,p,in,(void *)0x87372);
  o->rotina = diretor_sangue_cheio;
  diretor_testa_pular(o,p,in);
  return;
}


/* $086CCE */
void diretor_sangue_cheio(Obj *o,Param *p,Entrada *in)

{
  o->acao_a = 0x3c;
  o->rotina = diretor_sangue_segura;
  diretor_sangue_segura(o,p,in);
  return;
}


/* $086CDA */
void diretor_sangue_segura(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam0010b344 = bRam0010b344 | 1;
  bRam001085cf = bRam001085cf | 2;
  o->rotina = diretor_chiado_vermelho;
  diretor_testa_pular(o,p,in);
  return;
}


/* $086CFA */
void diretor_chiado_vermelho(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  bRam0010b344 = bRam0010b344 & 0x7f;
  o->acao_b = 0;
  bRam001085ce = bRam001085ce & 0x1f;
  pOVar1 = cria_objeto_da_cena(o,p,in,chiado);
  pOVar1->field_0x3a = 0x7b;
  o->acao_a = 0x1e;
  o->rotina = diretor_chiado_vermelho_segura;
  diretor_chiado_vermelho_segura(o,p,in);
  return;
}


/* $086D2A */
void diretor_chiado_vermelho_segura(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 0x20;
  o->rotina = diretor_trono_vermelho;
  diretor_trono_vermelho(o,p,in);
  return;
}


/* $086D42 */
void diretor_trono_vermelho(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if ((bRam001085ce & 0x40) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar1 = cria_objeto_da_cena(o,p,in,chiado_com_trono);
  pOVar1->field_0x3a = 0x7b;
  o->acao_a = 0x2d;
  o->rotina = diretor_trono_vermelho_segura;
  diretor_trono_vermelho_segura(o,p,in);
  return;
}


/* $086D6A */
void diretor_trono_vermelho_segura(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 0x80;
  o->rotina = diretor_volta_sangue;
  diretor_testa_pular(o,p,in);
  return;
}


/* $086D86 */
void diretor_volta_sangue(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  Obj *pOVar2;
  
  uVar1 = o->acao_b - 1;
  o->acao_b = uVar1;
  if ((short)uVar1 < 0) {
    play_sound(o,p,in,0x10);
    bRam001085ce = bRam001085ce | 0xe0;
    uRam0010d92e = 0;
    paletas_carrega_lista(o,p,in,(void *)0x87372);
    cria_objeto_da_cena(o,p,in,caveiras_descem);
    cria_objeto_da_cena(o,p,in,sangue_desce);
    play_sound(o,p,in,0x842);
    o->acao_a = 0x43;
    o->rotina = diretor_sangue_parado;
    diretor_sangue_parado(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce & 0x1f;
  pOVar2 = cria_objeto_da_cena(o,p,in,chiado);
  pOVar2->field_0x3a = 0x7b;
  o->acao_a = 0x1e;
  o->rotina = diretor_chiado_vermelho_segura;
  diretor_chiado_vermelho_segura(o,p,in);
  return;
}


/* $086DD8 */
void diretor_sangue_parado(Obj *o,Param *p,Entrada *in)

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
  pOVar2->timer_c4 = 0x7372;
  pOVar2->acao_a = 1;
  pOVar2->acao_b = 0x18;
  pOVar2->acao_c = 0;
  pOVar2->acao_d = 0x201;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_espera_penumbra;
  diretor_testa_pular(o,p,in);
  return;
}


/* $086E22 */
void diretor_espera_penumbra(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->rotina = diretor_espera_caveiras_descerem;
  diretor_espera_caveiras_descerem(o,p,in);
  return;
}


/* $086E36 */
void diretor_espera_caveiras_descerem(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if ((bRam001085cf & 4) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  cria_plano_da_cena(o,p,in,(void *)0xf5482,2,0xffb0,0x60,9,0xf,0x540);
  cria_plano_da_cena(o,p,in,(void *)0xf5702,1,0xffb0,0x60,9,0xf,0x40);
  cria_objeto_da_cena(o,p,in,circuito_acende);
  play_sound(o,p,in,0x829);
  pOVar1 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar1->pai = o;
  pOVar1->acao_e = 8;
  pOVar1->timer_c4 = 0x740c;
  pOVar1->acao_a = 2;
  pOVar1->acao_b = 0;
  pOVar1->acao_c = 0x3f;
  pOVar1->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = diretor_circuito;
  diretor_testa_pular(o,p,in);
  return;
}


/* $086EC8 */
void diretor_circuito(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0x10);
  play_music(o,p,in,0x29);
  cria_objeto_da_cena(o,p,in,circuito_linhas_brilham);
  o->acao_a = 0x3c;
  o->rotina = diretor_circuito_pausa;
  diretor_circuito_pausa(o,p,in);
  return;
}


/* $086F06 */
void diretor_circuito_pausa(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 8;
  o->rotina = diretor_espera_circuito_acender;
  diretor_espera_circuito_acender(o,p,in);
  return;
}


/* $086F1E */
void diretor_espera_circuito_acender(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x10) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  cria_objeto_da_cena(o,p,in,camera_circuito);
  cria_objeto_da_cena(o,p,in,nucleo);
  o->rotina = diretor_sobe_pelo_circuito;
  diretor_sobe_pelo_circuito(o,p,in);
  return;
}


/* $086F44 */
void diretor_sobe_pelo_circuito(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x20) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->rotina = diretor_nucleo;
  diretor_nucleo(o,p,in);
  return;
}


/* $086F56 */
void diretor_nucleo(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if ((bRam001085cf & 0x40) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar1 = spawn_object(o,p,in,brilho_desce,0xe500);
  pOVar1->pai = o;
  pOVar1->acao_e = 8;
  pOVar1->timer_c4 = 0x73f0;
  pOVar1->acao_a = 5;
  pOVar1->acao_b = 0xffc1;
  pOVar1->acao_c = 0;
  pOVar1->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = diretor_nucleo_para_branco;
  diretor_testa_pular(o,p,in);
  return;
}


/* $086FA2 */
void diretor_nucleo_para_branco(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 0x80;
  bRam0010b344 = bRam0010b344 | 1;
  bRam0010b244 = bRam0010b244 | 1;
  uRam0010d936 = 0x7fff;
  o->acao_a = 0x1e;
  o->rotina = diretor_branco;
  diretor_testa_pular(o,p,in);
  return;
}


/* $086FDA */
void diretor_branco(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  uRam0010d936 = 0;
  bRam0010b244 = bRam0010b244 & 0x3f;
  bRam0010b344 = bRam0010b344 & 0x3f;
  o->rotina = diretor_mao;
  diretor_testa_pular(o,p,in);
  return;
}


/* $087000 */
void diretor_mao(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  cria_objeto_da_cena(o,p,in,mao);
  play_sound(o,p,in,0x82b);
  pOVar1 = cria_plano_da_cena(o,p,in,(void *)0xeff3a,2,0,0xffd0,0x13,6,0xa40);
  pOVar1->field_0x30 = 0xf0;
  pOVar1 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar1->pai = o;
  pOVar1->acao_e = 8;
  pOVar1->timer_c4 = 0x7416;
  pOVar1->acao_a = 1;
  pOVar1->acao_b = 0;
  pOVar1->acao_c = 0xffc1;
  pOVar1->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = diretor_mao_aparece;
  diretor_testa_pular(o,p,in);
  return;
}


/* $087070 */
void diretor_mao_aparece(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->rotina = diretor_espera_destrocos;
  diretor_espera_destrocos(o,p,in);
  return;
}


/* $087086 */
void diretor_espera_destrocos(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if ((bRam001085ca & 2) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar1 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar1->pai = o;
  pOVar1->acao_e = 8;
  pOVar1->timer_c4 = 0x7416;
  pOVar1->acao_a = 2;
  pOVar1->acao_b = 0x3f;
  pOVar1->acao_c = 0;
  pOVar1->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = diretor_mao_apaga;
  diretor_testa_pular(o,p,in);
  return;
}


/* $0870D2 */
void diretor_mao_apaga(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam001085ca = bRam001085ca | 0x40;
  uRam0010d936 = 0x7fff;
  cria_plano_da_cena(o,p,in,(void *)0xeff3a,1,0,0,0x13,6,0x5540);
  cria_plano_da_cena(o,p,in,(void *)0xeff3a,2,0,0xff94,0x13,6,0x5040);
  o->acao_a = 0x3c;
  o->rotina = diretor_escuro;
  diretor_escuro(o,p,in);
  return;
}


/* $08712C */
void diretor_escuro(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  cria_objeto_da_cena(o,p,in,silhueta);
  uRam0010d92e = 0xffc1;
  paletas_soma_brilho(o,p,in,(void *)0x87436);
  cria_objeto_da_cena(o,p,in,cortina_preta_abre);
  o->acao_a = 2;
  o->rotina = diretor_silhueta;
  diretor_silhueta(o,p,in);
  return;
}


/* $08716A */
void diretor_silhueta(Obj *o,Param *p,Entrada *in)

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
  pOVar2->timer_c4 = 0x7436;
  pOVar2->acao_a = 2;
  pOVar2->acao_b = 0;
  pOVar2->acao_c = 0xffc1;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_silhueta_aparece;
  diretor_testa_pular(o,p,in);
  return;
}


/* $0871B6 */
void diretor_silhueta_aparece(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar1 = spawn_object(o,p,in,brilho_sobe,0xe500);
  pOVar1->pai = o;
  pOVar1->acao_e = 8;
  pOVar1->timer_c4 = 0x7436;
  pOVar1->acao_a = 4;
  pOVar1->acao_b = 0x3f;
  pOVar1->acao_c = 0;
  pOVar1->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar1;
  o->rotina = diretor_silhueta_escurece;
  diretor_testa_pular(o,p,in);
  return;
}


/* $087206 */
void diretor_silhueta_escurece(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->rotina = diretor_espera_cortina;
  diretor_espera_cortina(o,p,in);
  return;
}


/* $08721C */
void diretor_espera_cortina(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  if ((bRam001085ca & 4) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  pOVar1 = cria_plano_da_cena(o,p,in,(void *)0xf5982,3,0xffb0,0x38,9,0xd,0x540);
  pOVar1->field_0x30 = uRam001085d8;
  uRam0010d92e = 0x14;
  paletas_soma_brilho(o,p,in,(void *)0x87448);
  o->acao_a = 0x3c;
  o->rotina = diretor_corpo;
  diretor_corpo(o,p,in);
  return;
}


/* $087268 */
void diretor_corpo(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  cria_objeto_da_cena(o,p,in,olho);
  cria_objeto_da_cena(o,p,in,camera_corpo);
  o->rotina = diretor_sobe_pelo_corpo;
  diretor_sobe_pelo_corpo(o,p,in);
  return;
}


/* $08728E */
void diretor_sobe_pelo_corpo(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ca & 8) == 0) {
    diretor_testa_pular(o,p,in);
    return;
  }
  o->acao_a = 0x1e;
  o->rotina = diretor_rosto;
  diretor_rosto(o,p,in);
  return;
}


/* $0872A6 */
void diretor_rosto(Obj *o,Param *p,Entrada *in)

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
  pOVar2->timer_c4 = 0x7440;
  pOVar2->acao_a = 1;
  pOVar2->acao_b = 0xffc1;
  pOVar2->acao_c = 0x14;
  pOVar2->acao_d = 0x101;
  *(Obj **)&o->field_0x88 = pOVar2;
  o->rotina = diretor_rosto_para_branco;
  diretor_testa_pular(o,p,in);
  return;
}


/* $0872F4 */
void diretor_rosto_para_branco(Obj *o,Param *p,Entrada *in)

{
  if (*(char *)(*(int *)&o->field_0x88 + 0xd8) != -1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam0010b444 = bRam0010b444 | 1;
  o->acao_a = 0x50;
  o->rotina = diretor_branco_final;
  diretor_branco_final(o,p,in);
  return;
}


/* $087314 */
void diretor_branco_final(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  bRam0010b444 = bRam0010b444 & 0x7f;
  play_sound(o,p,in,0xe);
  o->acao_a = 0x28;
  o->rotina = diretor_fim;
  diretor_fim(o,p,in);
  return;
}


/* $08733A */
void diretor_fim(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    diretor_testa_pular(o,p,in);
    return;
  }
  play_sound(o,p,in,0xe);
  bRam001085d0 = bRam001085d0 | 0x10;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  bRam001085ca = bRam001085ca | 0x80;
  bRam0010a786 = bRam0010a786 & 0xfe;
  o->rotina = (Rotina *)0x2b616;
  return;
}


/* $08745A */
void diretor_testa_pular(Obj *o,Param *p,Entrada *in)

{
  if ((bRam0010da83 & 0x10) == 0) {
    return;
  }
  uRam0010d936 = 0;
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in,(void *)0x879d0);
  play_sound(o,p,in,5);
  play_sound(o,p,in,5);
  play_sound(o,p,in,0xe);
  bRam001085d0 = bRam001085d0 | 0x10;
  bRam0010a78a = bRam0010a78a & 0xfd;
  uRam0010d936 = 0;
  bRam001085ca = bRam001085ca | 0x80;
  bRam0010a786 = bRam0010a786 & 0xfe;
  o->rotina = (Rotina *)0x2b616;
  return;
}


/* $08748E */
void camera_corpo(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iVar1 = iRam0010b3d0 + -0x8000;
  iRam0010b3d0 = iVar1;
  iVar1 = iRam0010b3d0;
  iRam0010b3d0._0_2_ = (short)((uint)iVar1 >> 0x10);
  if (iRam0010b3d0._0_2_ != -0x30) {
    iRam0010b3d0 = iVar1;
    return;
  }
  bRam001085ca = bRam001085ca | 8;
  destroy(o,p,in);
  return;
}


/* $0874AC */
void olho(Obj *o,Param *p,Entrada *in)

{
  o->field_0x30 = uRam001085d8;
  *(u16 *)&o->x = 0xd0;
  *(u16 *)&o->field_0x1c = 8;
  o->acao = 0x147;
  o->camada = 0x120;
  o->rotina = olho_0874d4;
  anima_e_desenha(o,p,in);
  return;
}


/* $0874D4 */
void olho_0874d4(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x8000;
  if ((bRam001085ca & 8) != 0) {
    *(u16 *)&o->field_0x1c = 0x6f;
    play_sound(o,p,in,0x82a);
    o->rotina = olho_0874fa;
    olho_0874fa(o,p,in);
    return;
  }
  draw(o,p,in);
  return;
}


/* $0874FA */
void olho_0874fa(Obj *o,Param *p,Entrada *in)

{
  if ((o->quadro_flags & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  uRam0010d92e = 0;
  paletas_soma_brilho(o,p,in,(void *)0x87448);
  o->rotina = olho_087518;
  olho_087518(o,p,in);
  return;
}


/* $087518 */
void olho_087518(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ca & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $087528 */
void cortina_preta_abre(Obj *o,Param *p,Entrada *in)

{
  sRam0010b1d0 = sRam0010b1d0 + 2;
  sRam0010b2d0 = sRam0010b2d0 + -2;
  o->acao_a = 3;
  o->rotina = cortina_preta_abre_087540;
  cortina_preta_abre_087540(o,p,in);
  return;
}


/* $087540 */
void cortina_preta_abre_087540(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  int iVar2;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (int)((uint)uVar1 << 0x10)) {
    return;
  }
  iRam0010b1d0 = iRam0010b1d0 + 0x8000;
  iVar2 = iRam0010b2d0 + -0x8000;
  iRam0010b2d0 = iVar2;
  iVar2 = iRam0010b2d0;
  iRam0010b2d0._0_2_ = (short)((uint)iVar2 >> 0x10);
  if (iRam0010b2d0._0_2_ != -0xa0) {
    iRam0010b2d0 = iVar2;
    return;
  }
  o->acao_a = 0x1e;
  o->rotina = cortina_preta_abre_087570;
  cortina_preta_abre_087570(o,p,in);
  return;
}


/* $087570 */
void cortina_preta_abre_087570(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  bRam001085ca = bRam001085ca | 4;
  bRam0010b244 = bRam0010b244 | 1;
  o->rotina = cortina_preta_abre_08758e;
  return;
}


/* $08758E */
void cortina_preta_abre_08758e(Obj *o,Param *p,Entrada *in)

{
  bRam0010b244 = bRam0010b244 & 0x3f;
  destroy(o,p,in);
  return;
}


/* $08759A */
void silhueta(Obj *o,Param *p,Entrada *in)

{
  o->field_0x30 = uRam001085d8;
  *(u16 *)&o->x = 0xa0;
  *(u16 *)&o->field_0x1c = 0x9f;
  o->acao = 0x146;
  o->rotina = silhueta_0875b8;
  silhueta_0875b8(o,p,in);
  return;
}


/* $0875B8 */
void silhueta_0875b8(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ca & 4) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = silhueta_0875cc;
  anima_e_desenha(o,p,in);
  return;
}


/* $0875CC */
void silhueta_0875cc(Obj *o,Param *p,Entrada *in)

{
  destroy(o,p,in);
  return;
}


/* $0875D2 */
void mao(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0xb8;
  *(u16 *)&o->field_0x1c = 0x100;
  o->acao = 0x142;
  o->field_0x30 = uRam001085d8;
  o->rotina = mao_0875f4;
  anima_e_desenha(o,p,in);
  return;
}


/* $0875F4 */
void mao_0875f4(Obj *o,Param *p,Entrada *in)

{
  Obj *pOVar1;
  
  *(short *)&o->x = *(short *)&o->x + -1;
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + -6;
  if (0xa8 < *(short *)&o->x) {
    anima_e_desenha(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0xa8;
  *(u16 *)&o->field_0x1c = 0x9f;
  o->rotina = mao_0876fa;
  pOVar1 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar1->x = 0x82;
  *(u16 *)&pOVar1->field_0x1c = 0x20;
  pOVar1->acao = 0x143;
  pOVar1 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar1->x = 0x96;
  *(u16 *)&pOVar1->field_0x1c = 0xffd8;
  pOVar1->acao = 0x144;
  pOVar1 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar1->x = 0xaf;
  *(u16 *)&pOVar1->field_0x1c = 0x10;
  pOVar1->acao = 0x145;
  pOVar1 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar1->x = 100;
  *(u16 *)&pOVar1->field_0x1c = 0;
  pOVar1->acao = 0x176;
  pOVar1 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar1->x = 0xbe;
  *(u16 *)&pOVar1->field_0x1c = 0xffb8;
  pOVar1->acao = 0x177;
  pOVar1 = cria_objeto_da_cena(o,p,in,destroco_cai);
  *(u16 *)&pOVar1->x = 0x87;
  *(u16 *)&pOVar1->field_0x1c = 0xffec;
  pOVar1->acao = 0x178;
  bRam001085ca = bRam001085ca | 2;
  o->acao_a = 0x1e;
  o->rotina = mao_0876d6;
  mao_0876d6(o,p,in);
  return;
}


/* $0876D6 */
void mao_0876d6(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  uRam0010d92e = 0x14;
  paletas_soma_brilho(o,p,in,(void *)0x87430);
  o->rotina = mao_0876fa;
  anima_e_desenha(o,p,in);
  return;
}


/* $0876FA */
void mao_0876fa(Obj *o,Param *p,Entrada *in)

{
  o->x = o->x + 0x1800;
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x9090;
  if (*(short *)&o->x < 0xb0) {
    anima_e_desenha(o,p,in);
    return;
  }
  *(u16 *)&o->x = 0xb0;
  *(u16 *)&o->field_0x1c = 0xcf;
  o->acao_a = 0x1e;
  o->rotina = mao_08772c;
  mao_08772c(o,p,in);
  return;
}


/* $08772C */
void mao_08772c(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ca & 0x40) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $08773C */
void destroco_cai(Obj *o,Param *p,Entrada *in)

{
  o->gravidade = o->gravidade + 0x2800;
  *(int *)&o->field_0x1c = o->gravidade + *(int *)&o->field_0x1c;
  if (0x90 < *(short *)&o->field_0x1c) {
    bRam001085ca = bRam001085ca | 1;
  }
  if (*(short *)&o->field_0x1c < 0xfa) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $08776A */
void circuito_linhas_brilham(Obj *o,Param *p,Entrada *in)

{
  o->acao_b = o->acao_b + 1;
  if (o->acao_b != 4) {
    return;
  }
  o->acao_b = 0;
  paletas_carrega_faixa(o,p,in,o->acao_a + 0xfc0,0x80,0);
  o->acao_a = o->acao_a + 1;
  if (o->acao_a != 6) {
    return;
  }
  o->acao_a = 0;
  if ((bRam001085cf & 0x80) == 0) {
    return;
  }
  paletas_carrega_faixa(o,p,in,0xfc0,0x80,0);
  destroy(o,p,in);
  return;
}


/* $0877C6 */
void circuito_acende(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x9f;
  o->camada = 0x130;
  o->acao = 0x148;
  o->field_0x3a = 0xfe;
  o->rotina = circuito_acende_0877ee;
  anima_e_desenha(o,p,in);
  return;
}


/* $0877EE */
void circuito_acende_0877ee(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 8) != 0) {
    o->field_0x3a = 0;
    o->rotina = circuito_acende_087802;
    circuito_acende_087802(o,p,in);
    return;
  }
  draw(o,p,in);
  return;
}


/* $087802 */
void circuito_acende_087802(Obj *o,Param *p,Entrada *in)

{
  if ((o->quadro_flags & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 0x10;
  destroy(o,p,in);
  return;
}


/* $087818 */
void nucleo(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x87;
  *(u16 *)&o->field_0x1c = 0xffc3;
  o->acao = 0x13d;
  o->rotina = nucleo_087830;
  nucleo_087830(o,p,in);
  return;
}


/* $087830 */
void nucleo_087830(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x8000;
  if (*(short *)&o->field_0x1c < 0x53) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->acao_d = 10;
  o->acao_a = 0x6e;
  o->rotina = nucleo_087854;
  nucleo_087854(o,p,in);
  return;
}


/* $087854 */
void nucleo_087854(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->acao_c = 1;
  o->acao_b = 1;
  o->acao_a = 1;
  uVar1 = o->acao_d;
  *(ushort *)&o->field_0x1c = uVar1 + *(short *)&o->field_0x1c;
  sRam0010b1d0 = sRam0010b1d0 - uVar1;
  sRam0010b2d0 = sRam0010b2d0 - uVar1;
  o->rotina = nucleo_087886;
  nucleo_087886(o,p,in);
  return;
}


/* $087886 */
void nucleo_087886(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  if ((bRam001085cf & 0x80) == 0) {
    o->acao_a = 1;
    uVar1 = o->acao_d;
    *(ushort *)&o->field_0x1c = *(short *)&o->field_0x1c - uVar1;
    sRam0010b1d0 = uVar1 + sRam0010b1d0;
    sRam0010b2d0 = uVar1 + sRam0010b2d0;
    o->rotina = nucleo_0878b6;
    nucleo_0878b6(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $0878B6 */
void nucleo_0878b6(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  if ((bRam001085cf & 0x80) == 0) {
    uVar1 = o->acao_b - 1;
    o->acao_b = uVar1;
    if ((short)uVar1 < 0) {
      o->acao_d = 0xf;
      o->acao = 0xcd;
      play_sound(o,p,in,0x82a);
      o->acao_b = 1;
      o->acao_a = 1;
      *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 2;
      sRam0010b1d0 = sRam0010b1d0 + -2;
      sRam0010b2d0 = sRam0010b2d0 + -2;
      o->rotina = nucleo_08790a;
      nucleo_08790a(o,p,in);
      return;
    }
    o->acao_a = 1;
    uVar1 = o->acao_d;
    *(ushort *)&o->field_0x1c = uVar1 + *(short *)&o->field_0x1c;
    sRam0010b1d0 = sRam0010b1d0 - uVar1;
    sRam0010b2d0 = sRam0010b2d0 - uVar1;
    o->rotina = nucleo_087886;
    nucleo_087886(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $08790A */
void nucleo_08790a(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  if ((bRam001085cf & 0x80) == 0) {
    o->acao_a = 1;
    *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + -2;
    sRam0010b1d0 = sRam0010b1d0 + 2;
    sRam0010b2d0 = sRam0010b2d0 + 2;
    o->rotina = nucleo_08793a;
    nucleo_08793a(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $08793A */
void nucleo_08793a(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  uVar1 = o->acao_b - 1;
  o->acao_b = uVar1;
  if ((short)uVar1 < 0) {
    o->acao_a = 100;
    if (o->acao_c == 0) {
      o->acao_a = 0x1e;
    }
    o->rotina = nucleo_087964;
    nucleo_087964(o,p,in);
    return;
  }
  o->acao_a = 1;
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + 2;
  sRam0010b1d0 = sRam0010b1d0 + -2;
  sRam0010b2d0 = sRam0010b2d0 + -2;
  o->rotina = nucleo_08790a;
  nucleo_08790a(o,p,in);
  return;
}


/* $087964 */
void nucleo_087964(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  if ((bRam001085cf & 0x80) == 0) {
    uVar1 = o->acao_a - 1;
    o->acao_a = uVar1;
    if (-1 < (short)uVar1) {
      anima_e_desenha(o,p,in);
      return;
    }
    if ((bRam001085cf & 0x80) == 0) {
      uVar1 = o->acao_c - 1;
      o->acao_c = uVar1;
      if ((short)uVar1 < 0) {
        bRam001085cf = bRam001085cf | 0x40;
        o->rotina = nucleo_08799a;
        nucleo_08799a(o,p,in);
        return;
      }
      o->acao_b = 1;
      o->acao_a = 1;
      uVar1 = o->acao_d;
      *(ushort *)&o->field_0x1c = uVar1 + *(short *)&o->field_0x1c;
      sRam0010b1d0 = sRam0010b1d0 - uVar1;
      sRam0010b2d0 = sRam0010b2d0 - uVar1;
      o->rotina = nucleo_087886;
      nucleo_087886(o,p,in);
      return;
    }
  }
  destroy(o,p,in);
  return;
}


/* $08799A */
void nucleo_08799a(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $0879AA */
void camera_circuito(Obj *o,Param *p,Entrada *in)

{
  int iVar1;
  
  iRam0010b1d0 = iRam0010b1d0 + -0x8000;
  iVar1 = iRam0010b2d0 + -0x8000;
  iRam0010b2d0 = iVar1;
  iVar1 = iRam0010b2d0;
  iRam0010b2d0._0_2_ = (short)((uint)iVar1 >> 0x10);
  if (iRam0010b2d0._0_2_ != -0x30) {
    iRam0010b2d0 = iVar1;
    return;
  }
  bRam001085cf = bRam001085cf | 0x20;
  destroy(o,p,in);
  return;
}


/* $0879F6 */
void liquido(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x160;
  o->acao = 0x1ee;
  o->rotina = liquido_087a0e;
  liquido_087a0e(o,p,in);
  return;
}


/* $087A0E */
void liquido_087a0e(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + -0xa000;
  if (0xa0 < *(short *)&o->field_0x1c) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = liquido_087a2c;
  *(u16 *)&o->field_0x1c = 0xa0;
  if ((bRam001085ce & 8) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $087A2C */
void liquido_087a2c(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 8) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $087A3C */
void bolha(Obj *o,Param *p,Entrada *in)

{
  uint in_D0;
  int iVar1;
  
  o->camada = 0x120;
  iVar1 = sorteia_ate(o,p,in,in_D0,0x1f);
  o->acao_a = (short)iVar1 << 1;
  o->rotina = bolha_087a56;
  bolha_087a56(o,p,in);
  return;
}


/* $087A56 */
void bolha_087a56(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(short *)&o->field_0x1c = *(short *)&o->field_0x1c + -4;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    return;
  }
  o->rotina = bolha_087a6c;
  bolha_087a6c(o,p,in);
  return;
}


/* $087A6C */
void bolha_087a6c(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  short sVar2;
  uint uVar3;
  ushort uVar4;
  char cVar5;
  
  bVar1 = o->field_0x2e;
  cVar5 = o->field_0x2f;
  uVar3 = random(o,p,in);
  if ((uVar3 & 1) == 0) {
    uVar4 = bVar1 - 0x10;
    cVar5 = cVar5 + -0x10;
    if ((short)uVar4 < 0) {
      uVar4 = 0x10;
      cVar5 = '\x10';
    }
  }
  else {
    uVar4 = bVar1 + 0x10;
    cVar5 = cVar5 + '\x10';
    if (0xff < uVar4) {
      uVar4 = 0xf8;
      cVar5 = -8;
    }
  }
  o->field_0x2e = (char)uVar4;
  o->field_0x2f = cVar5;
  sVar2 = *(short *)&o->field_0x1c + -2;
  *(short *)&o->field_0x1c = sVar2;
  if (-1 < sVar2) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $087AD4 */
void luz_vermelha(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x87;
  *(u16 *)&o->field_0x1c = 0x53;
  o->acao = 0x13d;
  o->rotina = luz_vermelha_087aec;
  luz_vermelha_087aec(o,p,in);
  return;
}


/* $087AEC */
void luz_vermelha_087aec(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 2) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = luz_vermelha_087afc;
  luz_vermelha_087afc(o,p,in);
  return;
}


/* $087AFC */
void luz_vermelha_087afc(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + -0x6000;
  if (0x4c < *(short *)&o->field_0x1c) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 4;
  o->rotina = luz_vermelha_087b1a;
  luz_vermelha_087b1a(o,p,in);
  return;
}


/* $087B1A */
void luz_vermelha_087b1a(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + -0x6000;
  if (0x14 < *(short *)&o->field_0x1c) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $087B32 */
void caveiras_sobem(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0xef;
  o->camada = 0x120;
  o->acao = 0x13e;
  o->rotina = caveiras_sobem_087b50;
  caveiras_sobem_087b50(o,p,in);
  return;
}


/* $087B50 */
void caveiras_sobem_087b50(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 4) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = caveiras_sobem_087b60;
  caveiras_sobem_087b60(o,p,in);
  return;
}


/* $087B60 */
void caveiras_sobem_087b60(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + -0x8000;
  if (0x9f < *(short *)&o->field_0x1c) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = caveiras_sobem_087b7e;
  o->acao_a = 0x3c;
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (int)((uint)uVar1 << 0x10)) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 0x10;
  o->rotina = caveiras_sobem_087b98;
  anima_e_desenha(o,p,in);
  return;
}


/* $087B7E */
void caveiras_sobem_087b7e(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 0x10;
  o->rotina = caveiras_sobem_087b98;
  anima_e_desenha(o,p,in);
  return;
}


/* $087B98 */
void caveiras_sobem_087b98(Obj *o,Param *p,Entrada *in)

{
  destroy(o,p,in);
  return;
}


/* $087B9E */
void chiado(Obj *o,Param *p,Entrada *in)

{
  play_sound(o,p,in,0x827);
  o->acao = 0xb9;
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0xa0;
  o->rotina = chiado_087bbe;
  chiado_087bbe(o,p,in);
  return;
}


/* $087BBE */
void chiado_087bbe(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x20) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085ce = bRam001085ce | 0x40;
  destroy(o,p,in);
  return;
}


/* $087BD4 */
void chiado_pisca(Obj *o,Param *p,Entrada *in)

{
  o->rotina = chiado_pisca_087be6;
  paletas_carrega_lista(o,p,in,(void *)0x87c50);
  return;
}


/* $087BE6 */
void chiado_pisca_087be6(Obj *o,Param *p,Entrada *in)

{
  uint uVar1;
  void *a0;
  
  o->rotina = chiado_pisca;
  paletas_carrega_lista(o,p,in,(void *)0x87c56);
  if ((bRam001085ce & 0x20) == 0) {
    return;
  }
  o->rotina = chiado_pisca_087c2e;
  uVar1 = random(o,p,in);
  a0 = (void *)0x87c50;
  if ((uVar1 & 1) == 0) {
    a0 = (void *)0x87c5c;
  }
  paletas_carrega_lista(o,p,in,a0);
  return;
}


/* $087C2E */
void chiado_pisca_087c2e(Obj *o,Param *p,Entrada *in)

{
  o->rotina = chiado_pisca;
  paletas_carrega_lista(o,p,in,(void *)0x87c56);
  if ((bRam001085ce & 0x40) == 0) {
    return;
  }
  destroy(o,p,in);
  return;
}


/* $087C62 */
void chiado_com_trono(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x9f;
  o->acao = 0x13f;
  o->rotina = chiado_com_trono_087c7a;
  chiado_com_trono_087c7a(o,p,in);
  return;
}


/* $087C7A */
void chiado_com_trono_087c7a(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085ce & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $087C8A */
void chiado_com_trono_cores(Obj *o,Param *p,Entrada *in)

{
  paletas_carrega_lista
            (o,p,in,*(void **)((short)(CONCAT11((char)(o->acao_a >> 8),
                                                *(u8 *)((short)o->acao_a + 0x87cca)) << 2) +
                              0x87d60));
  o->acao_a = o->acao_a + 1;
  if ((short)o->acao_a < 0x8d) {
    return;
  }
  bRam001085ce = bRam001085ce | 0x80;
  destroy(o,p,in);
  return;
}


/* $087D7E */
void caveiras(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x9f;
  o->acao = 0x13e;
  o->rotina = caveiras_087d96;
  caveiras_087d96(o,p,in);
  return;
}


/* $087D96 */
void caveiras_087d96(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 2) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $087DA6 */
void sangue_enchendo(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x9f;
  o->camada = 0x120;
  o->acao = 0x140;
  o->rotina = sangue_enchendo_087dc4;
  sangue_enchendo_087dc4(o,p,in);
  return;
}


/* $087DC4 */
void sangue_enchendo_087dc4(Obj *o,Param *p,Entrada *in)

{
  byte bVar1;
  
  bVar1 = o->quadro_flags;
  o->quadro_flags = bVar1 & 0x7f;
  if ((bVar1 & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 1;
  o->rotina = sangue_enchendo_087dda;
  sangue_enchendo_087dda(o,p,in);
  return;
}


/* $087DDA */
void sangue_enchendo_087dda(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 2) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $087DEA */
void caveiras_descem(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x9f;
  o->acao = 0x13e;
  o->acao_a = 0x40;
  o->rotina = caveiras_descem_087e08;
  caveiras_descem_087e08(o,p,in);
  return;
}


/* $087E08 */
void caveiras_descem_087e08(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = caveiras_descem_087e18;
  caveiras_descem_087e18(o,p,in);
  return;
}


/* $087E18 */
void caveiras_descem_087e18(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x6000;
  if (*(short *)&o->field_0x1c < 0xcf) {
    anima_e_desenha(o,p,in);
    return;
  }
  bRam001085cf = bRam001085cf | 4;
  o->rotina = caveiras_descem_087e36;
  caveiras_descem_087e36(o,p,in);
  return;
}


/* $087E36 */
void caveiras_descem_087e36(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x10) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = caveiras_descem_087e46;
  caveiras_descem_087e46(o,p,in);
  return;
}


/* $087E46 */
void caveiras_descem_087e46(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x8000;
  if (*(short *)&o->field_0x1c < 0xef) {
    anima_e_desenha(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0xef;
  o->rotina = caveiras_descem_087e64;
  caveiras_descem_087e64(o,p,in);
  return;
}


/* $087E64 */
void caveiras_descem_087e64(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


/* $087E74 */
void sangue_desce(Obj *o,Param *p,Entrada *in)

{
  *(u16 *)&o->x = 0x50;
  *(u16 *)&o->field_0x1c = 0x9f;
  o->acao = 0x141;
  o->camada = 0x140;
  o->acao_a = 0x3c;
  o->rotina = sangue_desce_087e9c;
  anima_e_desenha(o,p,in);
  return;
}


/* $087E9C */
void sangue_desce_087e9c(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->acao_a = 3;
  o->rotina = sangue_desce_087eb2;
  sangue_desce_087eb2(o,p,in);
  return;
}


/* $087EB2 */
void sangue_desce_087eb2(Obj *o,Param *p,Entrada *in)

{
  ushort uVar1;
  
  uVar1 = o->acao_a - 1;
  o->acao_a = uVar1;
  if (-1 < (short)uVar1) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = sangue_desce_087ec2;
  sangue_desce_087ec2(o,p,in);
  return;
}


/* $087EC2 */
void sangue_desce_087ec2(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x6000;
  if (*(short *)&o->field_0x1c < 0xcf) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = sangue_desce_087eda;
  sangue_desce_087eda(o,p,in);
  return;
}


/* $087EDA */
void sangue_desce_087eda(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x10) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  o->rotina = sangue_desce_087eea;
  sangue_desce_087eea(o,p,in);
  return;
}


/* $087EEA */
void sangue_desce_087eea(Obj *o,Param *p,Entrada *in)

{
  *(int *)&o->field_0x1c = *(int *)&o->field_0x1c + 0x8000;
  if (*(short *)&o->field_0x1c < 0xef) {
    anima_e_desenha(o,p,in);
    return;
  }
  *(u16 *)&o->field_0x1c = 0xef;
  o->rotina = sangue_desce_087f08;
  sangue_desce_087f08(o,p,in);
  return;
}


/* $087F08 */
void sangue_desce_087f08(Obj *o,Param *p,Entrada *in)

{
  if ((bRam001085cf & 0x80) == 0) {
    anima_e_desenha(o,p,in);
    return;
  }
  destroy(o,p,in);
  return;
}


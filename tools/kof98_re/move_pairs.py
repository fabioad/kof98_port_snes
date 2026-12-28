"""Que variação do arcade vai em cada sid do port.

O casamento automático (move_map) acerta a maioria; FIX corrige o resto.
  FIX[char][sid] = (golpe, botão, nível[, continuação])   ou None = não migrar
  golpe com "!" no fim = só a versão EX (time Extra)
"""
import re

DM, SDM = "DM", "SDM"
FIX = {
    "terry": {
        54: ("power_dunk", "B", None), 55: ("power_dunk", "D", None),
        63: None,
        85: ("power_geyser", "A", DM), 86: ("power_geyser", "C", DM),
        87: ("power_geyser", "A", SDM),
    },
    # voo e dardos já seguem o arcade em src/engine/choi_air.asm
    "choi": {s: None for s in (54, 55, 56, 57, 59, 66, 68, 98, 109)},
    "benimaru": {52: ("shinku_katategoma", "A", None),
                 53: ("shinku_katategoma", "C", None)},
    "joe": {48: ("bakuretsu_ken", None, None), 51: ("bakuretsu_ken", None, None),
            114: ("slash_kick", "D", None)},
    "ryo": {48: ("zanransetsu_ken_ex", "A", None), 49: ("zanransetsu_ken_ex", "C", None),
            89: ("ryuuko_ranbu", "C", DM),
            55: ("kohou!", "A", None), 56: ("kohou!", "C", None),
            107: ("ko_ou_ken_ex", "C", None),
            109: ("ko_ou_ken_ex_no_ar", "A", None), 110: ("ko_ou_ken_ex_no_ar", "C", None)},
    "robert": {107: ("kyokugen_ryu_ranbu_kyaku", "B", None)},
    "yuri": {56: ("hyaku_retsu_binta_ex", "B", None),
             52: ("hien_senpuu_kyaku", "B", None), 53: ("hien_senpuu_kyaku", "D", None),
             54: ("kuu_ga", "A", None), 55: ("kuu_ga", "C", None)},
    "leona": {50: ("voltaic_launcher", "A", None), 51: ("voltaic_launcher", "C", None),
              88: ("rebel_spark", "D", DM)},
    "ralf": {48: ("vulcan_punch", None, None), 49: ("vulcan_punch", None, None),
             50: ("gatling_attack", "A", None), 51: ("gatling_attack", "C", None),
             86: ("bari_bari_vulcan_punch", "C", DM)},
    "clark": {48: ("vulcan_punch", None, None), 49: ("vulcan_punch", None, None),
              50: None, 54: ("super_argentine_back_breaker", "B", None),
              58: ("napalm_stretch", "A", None)},
    "kensou": {85: ("shinryuu_tenbu_kyaku", "D", DM)},
    "chin": {48: None, 58: ("gou_en_shourai", "A", DM),
             63: ("kaiten_tekikuu_totsu_ken", "D", None),
             107: ("kisui_shuu", "A", None), 108: ("kisui_shuu", "C", None)},
    "chizuru": {52: ("100_katso_tenjin_no_kotowari", "A", None),
                56: ("212_katsu_otsu_shiki_choumon_no_isshin", None, None),
                86: ("ichimen_ikatsu_san_raino_fui_jin", "A", DM)},
    "mai": {48: ("sui_chou_no_mai", "A", DM), 87: None},
    "king": {50: ("trap_shot", "B", None), 51: ("trap_shot", "D", None),
             85: ("illusion_dance", "B", DM), 86: ("illusion_dance", "D", DM)},
    "kim": {59: ("hakki_kyaku", "D", DM)},
    "chang": {48: ("tekkyuu_dai_kaiten", None, None), 49: ("tekkyuu_dai_kaiten", None, None),
              51: ("tekkyuu_funsai_geki_c", "C", None),
              52: ("tekkyu_hi_en_zan", "B", None), 53: ("tekkyu_hi_en_zan", "D", None),
              54: ("dai_hakai_nage", "A", None),
              85: ("tekkyuu_dai_bousou", "A", DM)},
    "yashiro": {107: ("odoru_daichi_orochi", "B", None),
                111: ("araburu_daichi_orochi", "B", DM),
                112: ("ankoku_jigoku_gokuraku_otoshi_orochi", "A", DM),
                51: ("sledgehammer", "D", None),
                85: ("million_bash_stream", "A", DM), 86: ("million_bash_stream", "C", DM),
                110: ("final_impact", "A", DM)},
    "shermie": {85: ("shukumei_genei_shinshi_orochi", "B", SDM),
                111: ("shajitsu_no_odori_orochi", "B", None),
                112: ("mugetsu_no_raiun_orochi", None, None),
                113: ("shukumei_genei_shinshi_orochi", "B", DM),
                114: ("ankoku_raikou_ken_orochi", "A", DM),
                48: ("shermie_flash", "A", DM), 49: ("shermie_flash", "A", SDM),
                107: ("shermie_shoot", "B", None), 109: ("shermie_spiral", "A", None)},
    "chris": {60: ("kagami_o_hofuru_honoo_orochi", "A", None),
              61: ("kagami_o_hofuru_honoo_orochi", "C", None),
              85: ("ankoku_orochi_nagi_orochi", "A", DM),
              86: ("ankoku_orochi_nagi_orochi", "C", DM),
              111: ("taiyou_o_iru_honoo_orochi", "A", None),
              112: ("tsuki_o_tsumu_honoo_orochi", "A", None),
              114: ("daichi_o_harau_gouka_orochi", "A", DM),
              48: ("chain_slide_touch", "A", DM), 51: ("hunting_air", "D", None),
              55: ("twister_drive", "B", SDM),
              58: ("shooter_dancer_thrust_shooting_dancer_step", None, None),
              59: ("shooter_dancer_thrust_shooting_dancer_step", None, None),
              108: ("direction_change", "A", None), 109: None},
    "yamazaki": {107: ("badukan_pachiki", "A", None),
                 110: ("guillotine", "A", SDM)},
    "mary": {112: ("straight_slicer", "B", None), 113: ("straight_slicer", "D", None)},
    "billy": {49: ("karyuu_tsuigeki_kon_suiryuu_tsuigeki_kon", "D", None),
              54: ("senpuu_kon_shuuten_renha_kon", None, None),
              59: ("senpuu_kon_shuuten_renha_kon", None, None)},
    "mature": {49: ("death_row", "C", None), 50: ("metal_massacre", "B", None),
               51: ("metal_massacre", "D", None), 57: ("sacrilege", "C", None),
               88: ("nocturnal_lights", "C", DM)},
    "vice": {85: ("whitering_surface", "A", DM)},
    "takuma": {85: None, 86: None, 87: ("shin_kishin_geki", "A", SDM),
               107: ("mouko_buraigan", "A", None), 111: ("haoh_shokou_ken", "A", None),
               113: ("shin_kishin_geki", "A", DM)},
    "heavyd": {49: ("rolling_soul_diver", "C", None),
               58: ("shadow", "A", None), 59: ("shadow", "C", None)},
    "lucky": {66: ("death_shoot", None, None), 107: ("death_dunk", "A", None),
              110: ("lucky_driver", "D", DM), 86: ("lucky_driver", "B", SDM)},
    "brian": {52: ("rocket_tackle", "B", None),
              87: ("american_supernova", "A", SDM)},
    "rugal": {64: ("kaiser_wave", "A", None), 65: ("kaiser_wave", "C", None)},
    "shingo": {54: ("hiji_otoshi", "A", None), 55: ("hiji_otoshi", "C", None)},
    # versões Orochi e Omega (ver KIN em sprite_map.py)
    "orochichris": {
        48: ("taiyou_o_iru_honoo_orochi", "A", None), 49: ("taiyou_o_iru_honoo_orochi", "C", None),
        50: ("tsuki_o_tsumu_honoo_orochi", "A", None), 51: ("tsuki_o_tsumu_honoo_orochi", "C", None),
        52: ("kagami_o_hofuru_honoo_orochi", "A", None),
        53: ("kagami_o_hofuru_honoo_orochi", "C", None),
        54: ("shishi_o_kamu_honoo_orochi", "B", None), 55: ("shishi_o_kamu_honoo_orochi", "D", None),
        85: ("daichi_o_harau_gouka_orochi", "A", DM), 86: ("daichi_o_harau_gouka_orochi", "C", DM),
        87: ("ankoku_orochi_nagi_orochi", "A", DM), 88: ("ankoku_orochi_nagi_orochi", "A", SDM),
        89: None},
    "orochishermie": {
        48: ("yatanagi_no_muchi_orochi", "A", None), 49: ("yatanagi_no_muchi_orochi", "C", None),
        50: ("shajitsu_no_odori_orochi", "B", None), 51: ("shajitsu_no_odori_orochi", "D", None),
        52: ("mugetsu_no_raiun_orochi", None, None),
        53: ("mugetsu_no_raiun_orochi", None, None),
        54: ("mugetsu_no_raiun_orochi", None, None),
        55: ("mugetsu_no_raiun_orochi", None, None),
        56: None, 57: None, 58: None, 59: None, 60: None,
        85: ("ankoku_raikou_ken_orochi", "A", DM), 86: ("ankoku_raikou_ken_orochi", "C", DM),
        87: ("shukumei_genei_shinshi_orochi", "B", DM),
        88: ("shukumei_genei_shinshi_orochi", "D", DM),
        89: ("ankoku_raikou_ken_orochi", "A", SDM)},
    "orochiyashiro": {
        48: ("niragu_daichi_orochi", "A", None), 49: ("niragu_daichi_orochi", "C", None),
        50: ("odoru_daichi_orochi", "B", None),
        51: ("kujiku_daichi_orochi", "A", None), 53: ("kujiku_daichi_orochi", "C", None),
        55: ("musebu_daichi_orochi", "A", None),
        52: None, 54: None, 56: None, 57: None, 58: None, 59: None, 60: None, 89: None,
        85: ("ankoku_jigoku_gokuraku_otoshi_orochi", "A", DM),
        86: ("ankoku_jigoku_gokuraku_otoshi_orochi", "C", DM),
        87: ("hoeru_daichi_orochi", "A", DM), 88: ("araburu_daichi_orochi", "B", DM)},
    "omegarugal": {
        48: ("genocide_cutter_omega", "B", None), 49: ("genocide_cutter_omega", "D", None),
        50: ("vanishing_rush_omega", "A", None), 51: ("vanishing_rush_omega", "C", None),
        52: ("gravity_smash_omega", "A", None), 53: ("gravity_smash_omega", "C", None),
        54: ("dark_barrier", "B", None), 55: ("dark_barrier", "D", None),
        59: ("gigatech_pressure_omega", "A", DM), 60: ("gigatech_pressure_omega", "C", DM),
        61: ("gigatech_pressure_omega", "A", SDM),
        62: ("destruction_omega_omega", "B", DM), 63: ("destruction_omega_omega", "B", SDM),
        64: ("rugal_execution_omega", "A", DM), 65: ("rugal_execution_omega", "A", SDM),
        57: None, 82: None, 83: None, 87: None, 104: None},
}

# Golpes que o port não tem: (variação, sid modelo, nome na lista).  A versão
# do outro botão de um golpe já ligado entra sozinha (ver pairs).
NEW = {
    "andy": [("gen_ei_shiranui_no_ar", "B", None, 59, "GEN'EI SHIRANUI"),
             ("gen_ei_shiranui_no_ar", "D", None, 59, "GEN'EI SHIRANUI")],
    "iori": [("kin_1211_shiki_ya_otome", "A", SDM, 85, "YA OTOME MAX")],
    "leona": [("ground_saber", "B", None, 56, "GROUND SABER"),
              ("ground_saber", "D", None, 57, "GROUND SABER"),
              ("x_calibur", "B", None, 48, "X-CALIBUR"),
              ("x_calibur", "D", None, 49, "X-CALIBUR")],
    "ralf": [("kyukoka_bakudan_punch", "A", None, 54, "BAKUDAN PUNCH"),
             ("kyukoka_bakudan_punch", "C", None, 54, "BAKUDAN PUNCH"),
             ("ralf_kick", "B", None, 50, "RALF KICK"),
             ("ralf_kick", "D", None, 51, "RALF KICK")],
    "athena": [("shining_crystal_bit_no_ar", "A", DM, 85, "SHINING CRYSTAL BIT")],
    "kensou": [("shinryuu_seiou_kyaku", "B", DM, 85, "SHINRYUU SEIOU KYAKU"),
               ("shinryuu_tenbu_kyaku", "D", SDM, 85, "SHINRYUU TENBU MAX")],
    "chizuru": [("212_katsu_shinsokuno_noroti_chute", "B", None, 54, "NOROTI CHUTEN"),
                ("212_katsu_shinsokuno_noroti_chute", "D", None, 55, "NOROTI CHUTEN")],
    "mai": [("hou_ou_no_mai", "A", DM, 50, "HOU'OU NO MAI"),
            ("sui_chou_no_mai", "A", SDM, 48, "SUICHOU NO MAI MAX")],
    "kim": [("hou_ou_kyaku_no_ar", "B", DM, 107, "HOU'OU KYAKU (AR)")],
    "yashiro": [("missile_might_bash", "A", None, 48, "MISSILE MIGHT BASH"),
                ("missile_might_bash", "C", None, 49, "MISSILE MIGHT BASH"),
                ("final_impact", "A", SDM, 110, "FINAL IMPACT MAX")],
    "yamazaki": [("sabaki_no_aikushi", "A", None, 57, "SABAKI NO AIKUCHI"),
                 ("sabaki_no_aikushi", "C", None, 57, "SABAKI NO AIKUCHI")],
    "billy": [("chou_kaen_senpuu_kon", "A", SDM, 64, "CHOU KAEN SENPUU KON MAX"),
              ("dai_senpuu", "A", SDM, 108, "DAI SENPUU MAX")],
    "mature": [("ebony", "A", None, 48, "EBONY TEARS"), ("ebony", "C", None, 49, "EBONY TEARS"),
               ("nocturnal_lights", "A", SDM, 87, "NOCTURNAL LIGHTS MAX"),
               ("heaven_s_gate", "B", SDM, 85, "HEAVEN'S GATE MAX")],
    "vice": [("outrage_ravenous", "B", None, 50, "OUTRAGE"),
             ("outrage_ravenous", "D", None, 51, "OUTRAGE"),
             ("outrage_ravenous_no_ar", "B", None, 50, "RAVENOUS"),
             ("outrage_ravenous_no_ar", "D", None, 51, "RAVENOUS")],
    "saisyu": [("427_shiki_shin_ken", "B", None, 54, "SHINKEN"),
               ("427_shiki_shin_ken", "D", None, 55, "SHINKEN"),
               ("1207_shiki_tsumugari", "A", SDM, 88, "TSUMUGARI MAX")],
    "heavyd": [("d_magnum", "A", SDM, 87, "D. MAGNUM MAX")],
    "lucky": [("hell_bound", "A", SDM, 88, "HELL BOUND MAX")],
    "joe": [("screw_upper", "A", SDM, 107, "SCREW UPPER MAX")],
    "brian": [("big_bang_tackle", "B", SDM, 88, "BIG BANG TACKLE MAX")],
    "orochichris": [("daichi_o_harau_gouka_orochi", "A", SDM, 85, "EARTH FLAME MAX")],
    "orochishermie": [("shukumei_genei_shinshi_orochi", "B", SDM, 87, "SHUKUMEI MAX"),
                      ("raijin_no_tsue_orochi_no_ar", "B", None, 50, "RAIJIN NO TSUE")],
    "orochiyashiro": [("hoeru_daichi_orochi", "A", SDM, 87, "HOERU DAICHI MAX"),
                      ("araburu_daichi_orochi", "B", SDM, 88, "ARABURU DAICHI MAX"),
                      ("ankoku_jigoku_gokuraku_otoshi_orochi", "A", SDM, 85, "JIGOKU GOKURAKU MAX")],
    "omegarugal": [("gravity_smash_omega_no_ar", "A", None, 52, "GRAVITY SMASH (AR)")],
    "shingo": [("tsuki_hiji_63214", "A", None, 54, "TSUKI HIJI"),
               ("tsuki_hiji_63214", "C", None, 55, "TSUKI HIJI")],
}
C_THROWS = {("choi", "zujou_sashi"), ("orochichris", "step_turn"),
            ("orochiyashiro", "liver_blow")}
# Golpes de comando que o port não tinha: o normal modelo dá estado, som e
# HitDef; desenho, tempo e acertos são do arcade.  Recebem sid por último,
# para não mudar os dos outros.
LATE = {}
for _c, _g, _m, _l in (
        ("athena", "phoenix_bomb_no_ar", 26, "PHOENIX BOMB"),
        ("billy", "dai_kaiten_geri", 6, "DAI KAITEN GERI"),
        ("chang", "hiki_nige", 6, "HIKI NIGE"),
        ("chin", "sui_hohyoutan", 6, "SUI HOHYOUTAN"),
        ("chizuru", "jo_katsu_cang_cang", 8, "JO KATSU CANG"),
        ("chizuru", "jo_katsu_cong_cong", 8, "JO KATSU CONG"),
        ("chris", "carry_off_kick_setsudan_no_koto_carry_off_kick", 8, "CARRY OFF KICK"),
        ("daimon", "takra_tsubushi", 6, "TAKRA TSUBUSHI"),
        ("heidern", "shooter_narnagel", 8, "SHOOTER NARNAGEL"),
        ("kensou", "ko_bokute", 6, "KO BOKUTE"),
        ("kensou", "gosen_tai", 8, "GOSEN TAI"),
        ("lucky", "lucky_kick", 8, "LUCKY KICK"),
        ("lucky", "dunk_otoshi_no_ar", 24, "DUNK OTOSHI"),
        ("mai", "benitsuru_no_mai", 8, "BENITSURU NO MAI"),
        ("mai", "daiwa_fuusha_otoshi_no_ar", 24, "DAIWA FUUSHA"),
        ("mary", "hammer_arc", 6, "HAMMER ARC"),
        ("mary", "climbing_arrow", 8, "CLIMBING ARROW"),
        ("mature", "crematory", 8, "CREMATORY"),
        ("saisyu", "ge_shiki_zu_tsui", 8, "ZU TSUI")):
    LATE.setdefault(_c, []).append((_g, None, None, _m, _l))
LATE["vice"] = [("black_end", "A", None, 6, "BLACK END"),
                ("black_end", "C", None, 6, "BLACK END")]
# Sids de continuações que passaram a morar no golpe de origem.
FREED = {"kyo": (62, 64, 68, 115, 116, 63), "iori": (62, 63, 64, 68)}
# Variações que não entram sozinhas.
SKIP = {("choi", "senpuu_hien_shitotsu"), ("choi", "hishou_kuuretsu_zan")}


def command(c):
    """Comando de continuação que o port sabe ouvir?"""
    if c.startswith("segurar "):
        return c[8:] in "ABCD"
    m, _, b = c.rpartition("+")
    return m.isdigit() and set(b) <= set("ABCD/") or not m and "/" in b


def find(gs, spec):
    golpe, btn, niv = spec[:3]
    cont = spec[3] if len(spec) > 3 else None
    exs = (1,) if golpe.endswith("!") else (0, 1)
    golpe = golpe.rstrip("!")
    for ex in exs:
        for g in gs:
            if (g["golpe"], g["btn"], g["nivel"], g["cont"]) == (golpe, btn, niv, cont) \
                    and g["ex"] == ex:
                return g
    raise SystemExit(f"variação não encontrada: {spec}")


def label(g):
    return "/".join(str(x) for x in (g["golpe"], g["btn"], g["nivel"], g["cont"]) if x)


def bare(m):
    """Movimento sem as diagonais, como o port o reconhece."""
    out = ""
    for c in m:
        if c in "2468" and (not out or out[-1] != c):
            out += c
    return out


def arcade_command(g):
    """[movimento, botão, no ar] da variação, ou None.  Movimento "*" =
    bater o botão sem parar; botão "" = qualquer soco ou chute do golpe."""
    v = next((v for v in g["versoes"] if not v["ex"]), None) if g.get("versoes") else None
    m, _, b = (v or {"comando": ""})["comando"].partition("+")
    if g["ex"]:                         # a versão EX fica com o comando do port
        return None
    if g["cat"] not in ("especiais", "dm"):
        return None
    if m == "repetir":
        return ["*", g["btn"] or "", 0]
    if not re.sub(r"[][]", "", m).isdigit():
        return None
    if "(2|4),4,(2|4),6" in v["raw"]:
        m = "246"                       # 2,1/4,6: o Power Geyser
    btn = g["btn"] or ""
    if g["nivel"] == "SDM":
        btn = {"A": "AC", "C": "AC", "B": "BD", "D": "BD"}.get(btn, "")
    return [m, btn, int("só no ar" in v["condicoes"] or "_no_ar" in g["golpe"])]


def grabs(g):
    return any(b[0] == 55 for t in ("whiff", "hit") for r in (g.get(t) or {}).get("atk", ())
               for x in r[1:] if x for b in x)


# Sistemas: rolamento para trás e para a frente, ativação do MAX, esquiva.
SYSTEM = {94: "rolamento_tras", 95: "rolamento_frente", 96: "modo_max", 69: "esquiva"}


def pairs(char, dump, gs, move_map):
    """[(sid, variação, rótulo, ligação)]; ligação = comando e, nos golpes
    novos, o sid modelo."""
    fix = FIX.get(char, {})
    best = {}
    for g, sid, note in move_map.match(dump, gs, char)[0]:
        if sid is None or g["ex"] or g["cont"] or sid in fix or sid < 48:
            continue
        # um sid para várias variações: fica a de melhor nota
        if sid not in best or note[0] > best[sid][0]:
            best[sid] = (note[0], g)
    out = {s: g for s, (_, g) in best.items()}
    for s, spec in fix.items():
        if spec:
            out[s] = find(gs, spec)
    # golpes novos: os da lista e o outro botão dos que já têm sid
    key = lambda g: (g["golpe"], g["btn"], g["nivel"])
    have = {key(g): s for s, g in out.items()}
    new = [(find(gs, r[:3]), r[3], r[4]) for r in NEW.get(char, ()) if r[:3] not in have]
    have.update({key(g): m for g, m, _l in new})
    for g in gs:
        if g["ex"] or g["cont"] or g["cat"] not in ("especiais", "dm") or key(g) in have \
                or (char, g["golpe"]) in SKIP or g["nivel"] == "SDM" or grabs(g) \
                or not (g.get("whiff") or g.get("hit")):
            continue
        twin = next((have[k] for k in have if k[0] == g["golpe"] and k[2] == g["nivel"]), None)
        if twin is not None:
            new.append((g, twin, None))
            have[key(g)] = twin
    late = [(find(gs, r[:3]), r[3], r[4]) for r in LATE.get(char, ())]
    # o segundo arremesso (D) e o aéreo: o port só tem o do C (sid 74)
    for g in gs:
        if g["cat"] == "arremessos" and not g["ex"] and not g["cont"]:
            b = g["versoes"][0]["comando"]
            if b.endswith(("+D", "no ar")):
                late.append((g, 24 if b.endswith("no ar") else 6,
                             g["nome"].upper()[:20]))
    # C do arcade no lugar do arremesso do port: Choi sobe nas costas do rival;
    # os pacotes dos dois Orochi não têm um arremesso que funcione
    late += [(g, 6, g["nome"].upper()[:20]) for g in gs
             if (char, g["golpe"]) in C_THROWS and not g["ex"]
             and not g["cont"]]
    new += late
    used = {int(s) for s, x in dump["sids"].items() if x["state"] is not None}
    free = [s for s in (*range(48, 67), 68, 98, *range(103, 122))
            if s not in used] + [*range(122, 126)] * (char in ("choi", "kyo")) + [s for s in FREED.get(char, ()) if s not in out]
    model = {}
    for g, m, lab in new:
        pool = [s for s in free if s >= 103] if g["cat"] == "dm" else free
        if not (pool or free):
            print(f"{char}: sem sid para {label(g)}")
            continue
        s = (pool or free)[0]
        free.remove(s)
        out[s] = g
        model[s] = (m, lab)
    res = []
    for s, g in sorted(out.items()):
        w = {}
        if s in model:
            w["model"], lab = model[s]
            if lab:
                w["label"] = lab
        if g["cat"] == "comando" and s in model:
            v = next(v for v in g["versoes"] if not v["ex"])
            m, _, b = v["comando"].partition("+")
            w["segura"] = [m, b, int("no_ar" in g["golpe"])]
        if g["cat"] == "arremessos":
            w["arremesso"] = int(g["versoes"][0]["comando"].endswith("no ar"))
            if g["versoes"][0]["comando"].endswith("+C"):
                w["btn"] = "C"
        c = arcade_command(g)
        if c:
            w["cmd"] = c
            w["custo"] = {"DM": -1000, "SDM": -3000}.get(g["nivel"], 0)
        res.append((s, g, label(g), w))
    for s, sl in SYSTEM.items():
        g = next((g for g in gs if g["golpe"] == sl and not g["cont"]), None)
        if g and str(s) in dump["sids"]:
            res.append((s, g, sl, {}))
    return res

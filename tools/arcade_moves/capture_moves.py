#!/usr/bin/env python3
"""Captura no MAME cada golpe de Kyo (P1) e Iori (P2), um processo por golpe.

Uso: python3 tools/mame/capture_moves.py [nome ...]

Parte do estado salvo build_tmp/mame/sta/kof98/fight.sta e grava, em
build_tmp/mame/moves/<nome>/, os dumps de VRAM (a cada 2 quadros), o registro
de estado dos dois lutadores (state.bin, todo quadro) e o log de som.
Endereços do 68k usados: X do lutador 0x108118/0x108318, vida
0x108239/0x108439, medidor 0x1081E8/0x1083E8, estoques 0x1082E3/0x1084E3.
Os comandos usam notação numérica (6 = para a frente) e são espelhados para P2.
"""
from concurrent.futures import ThreadPoolExecutor
import os, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MAME = ROOT / 'build_tmp/mame'
START = 30     # quadro do primeiro comando
DIR = {'1': 'Down Back', '2': 'Down', '3': 'Down Fwd', '4': 'Back', '6': 'Fwd',
       '7': 'Up Back', '8': 'Up', '9': 'Up Fwd', '5': ''}

# nome: (comando, distância inicial, quadros a gravar[, extras])
# comando: lista de (direções, botões, duração); dist None = a do estado salvo
def seq(dirs, btn='', hold=2, last=4):
    s = [(d, '', hold) for d in dirs[:-1]]
    return s + [(dirs[-1], btn, last)]

def wait(n): return [('5', '', n)]

QCF, QCB, DP, RDP, HCB, HCF = '236', '214', '623', '421', '63214', '41236'
COMMON = {
    'far_a': (seq('5', 'A'), 110, 50), 'far_b': (seq('5', 'B'), 110, 50),
    'far_c': (seq('5', 'C'), 110, 60), 'far_d': (seq('5', 'D'), 110, 60),
    'close_a': (seq('5', 'A'), 40, 50), 'close_b': (seq('5', 'B'), 40, 50),
    'close_c': (seq('5', 'C'), 40, 60), 'close_d': (seq('5', 'D'), 40, 60),
    'crouch_a': ([('2', '', 12), ('2', 'A', 4), ('2', '', 40)], 60, 56),
    'crouch_b': ([('2', '', 12), ('2', 'B', 4), ('2', '', 40)], 60, 56),
    'crouch_c': ([('2', '', 12), ('2', 'C', 4), ('2', '', 50)], 60, 66),
    'crouch_d': ([('2', '', 12), ('2', 'D', 4), ('2', '', 50)], 60, 170),
    'blow_cd': (seq('5', 'CD'), 70, 110),
    'jump_a': ([('9', '', 14)] + wait(3) + [('5', 'A', 4)], 120, 80),
    'jump_b': ([('9', '', 14)] + wait(3) + [('5', 'B', 4)], 120, 80),
    'jump_c': ([('9', '', 14)] + wait(3) + [('5', 'C', 4)], 120, 80),
    'jump_d': ([('9', '', 14)] + wait(3) + [('5', 'D', 4)], 120, 80),
    'jump_cd': ([('9', '', 14)] + wait(3) + [('5', 'CD', 4)], 120, 110),
    # o botão só é lido ~3 quadros depois da direção: segura a frente até lá
    'throw_c': ([('6', '', 10), ('6', 'C', 4), ('6', '', 8)], 40, 170),
    'throw_d': ([('6', '', 10), ('6', 'D', 4), ('6', '', 8)], 40, 170),
    'taunt': (seq('5', 'S'), 160, 90), 'block': ([('5', '', 60)], 60, 60),
    'roll': ([('6', '', 8), ('6', 'AB', 5), ('5', '', 20)], 160, 60),
    'roll_back': ([('4', '', 8), ('4', 'AB', 5), ('5', '', 20)], 160, 60), 'run': ([('6', '', 3), ('5', '', 3), ('6', '', 40)], 220, 60),
    'backdash': ([('4', '', 3), ('5', '', 3), ('4', '', 4)], 80, 50),
    'max': (seq('5', 'ABC'), 120, 70, {'stock': 3}),
}
SUPER = {'stock': 1}
SDM = {'stock': 3, 'max': True}
KYO = {
    'cmd_goufu': (seq('6', 'B'), 60, 60), 'cmd_88': (seq('3', 'D'), 70, 70),
    'cmd_naraku': ([('9', '', 14)] + wait(3) + [('2', 'C', 4)], 120, 90),
    'aragami_a': (seq(QCF, 'A'), 60, 80),
    'aragami_kono': (seq(QCF, 'A') + wait(14) + seq(QCF, 'A'), 60, 110),
    'aragami_kono_yano': (seq(QCF, 'A') + wait(14) + seq(QCF, 'A') + wait(10) + seq('5', 'A'), 60, 170),
    'aragami_kono_nanase': (seq(QCF, 'A') + wait(14) + seq(QCF, 'A') + wait(10) + seq('5', 'B'), 60, 190),
    'aragami_yano': (seq(QCF, 'A') + wait(14) + seq(HCB, 'A'), 60, 120),
    'aragami_yano_migiri': (seq(QCF, 'A') + wait(14) + seq(HCB, 'A') + wait(10) + seq('5', 'A'), 60, 170),
    'dokugami_c': (seq(QCF, 'C'), 80, 90),
    'dokugami_tsumi': (seq(QCF, 'C') + wait(18) + seq(HCB, 'C'), 80, 120),
    'dokugami_tsumi_batsu': (seq(QCF, 'C') + wait(18) + seq(HCB, 'C') + wait(22) + [('6', '', 4), ('6', 'C', 4), ('6', '', 6)], 80, 190),
    'oniyaki_a': (seq(DP, 'A'), 50, 100), 'oniyaki_c': (seq(DP, 'C'), 50, 120),
    'kai75_b': (seq(QCF, 'B') + wait(12) + seq('5', 'B'), 60, 110),
    'kai75_d': (seq(QCF, 'D') + wait(12) + seq('5', 'D'), 60, 120),
    'nue_a': (seq(QCB, 'A'), 60, 90), 'nue_c': (seq(QCB, 'C'), 60, 90),
    'red_b': (seq(RDP, 'B'), 110, 100), 'red_d': (seq(RDP, 'D'), 130, 110),
    'kototsuki_b': (seq(HCB, 'B'), 100, 120), 'kototsuki_d': (seq(HCB, 'D'), 120, 120),
    'orochinagi': (seq(QCB + HCF, 'A'), 110, 190, SUPER),
    'orochinagi_max': (seq(QCB + HCF, 'C'), 110, 230, SDM),
    'mushiki': (seq(QCF + QCF, 'A'), 90, 220, SUPER),
    'mushiki_max': (seq(QCF + QCF, 'C'), 90, 260, SDM),
}
IORI = {
    'cmd_yumebiki': ([('6', 'A', 4), ('6', '', 4), ('6', 'A', 4), ('6', '', 8)], 50, 90),
    'cmd_goufu': (seq('6', 'B'), 60, 70),
    'cmd_yuriori': ([('9', '', 14)] + wait(3) + [('4', 'B', 4)], 60, 80),
    'yamibarai_a': (seq(QCF, 'A'), 150, 120), 'yamibarai_c': (seq(QCF, 'C'), 150, 120),
    'oniyaki_a': (seq(DP, 'A'), 50, 100), 'oniyaki_c': (seq(DP, 'C'), 50, 120),
    'aoihana_1': (seq(QCB, 'A'), 60, 70),
    'aoihana_3': (seq(QCB, 'A') + wait(14) + seq(QCB, 'A') + wait(10) + seq(QCB, 'A'), 60, 150),
    'tsumagushi_b': (seq(DP, 'B'), 90, 100), 'tsumagushi_d': (seq(DP, 'D'), 90, 100),
    'kototsuki_b': (seq(HCB, 'B'), 100, 130), 'kototsuki_d': (seq(HCB, 'D'), 120, 130),
    'kuzukaze': (seq(HCB + '6', 'A'), 30, 90),
    'yaotome': (seq(QCF + HCB, 'A'), 90, 280, SUPER),
    'yaotome_max': (seq(QCF + HCB, 'C'), 90, 320, SDM),
    'yasakazuki': (seq(QCB + HCF, 'A'), 130, 420, SUPER),
    'yasakazuki_max': (seq(QCB + HCF, 'C'), 130, 460, SDM),
}
# versões sem acertar: sufixo _w. A altura do adversário (palavra 0x20 da
# estrutura) é forçada para -200, abaixo da tela, e nada o atinge.
WHIFF, GHOST = 150, -200
for n, m in list(COMMON.items()):
    if n.startswith(('crouch_', 'jump_', 'blow_', 'far_', 'close_')):
        COMMON[n + '_w'] = (m[0], m[1] if n[:5] == 'close' else WHIFF, *m[2:])
for table in (KYO, IORI):
    for n, m in list(table.items()):
        if n not in ('kuzukaze',):
            table[n + '_w'] = (m[0], WHIFF, *m[2:])
KYO['dokugami_tsumi_batsu_w'] = (seq(QCF, 'C') + wait(18) + seq(HCB, 'C') + wait(10) + [('6', '', 4), ('6', 'C', 4), ('6', '', 6)], WHIFF, 190)
KYO['guarded'] = (seq('5', 'C'), 60, 60, {'guard': True})
KYO['far_b_hit'] = (seq('5', 'B'), 70, 60)
IORI['guarded'] = (seq('5', 'C'), 60, 60, {'guard': True})
MOVES = {f'kyo_{n}': m for n, m in (COMMON | KYO).items()} | {f'iori_{n}': m for n, m in (COMMON | IORI).items()}


def plan(name, mv, out):
    who = 0 if name.startswith('kyo') else 1
    cmd, dist, length = mv[:3]
    opt = mv[3] if len(mv) > 3 else {}
    port, pl = f':edge:joy:JOY{who+1}', f'P{who+1}'
    fwd, back = (('Right', 'Left'), ('Left', 'Right'))[who]
    ins, f = [], START
    if opt.get('max'):
        for b in 'ABC': ins.append((f, port, f'{pl} {b}', 4))
        f += 60
    first = f
    # segura uma direção contínua como um único acionamento (evita soltar entre passos)
    held = {}
    for d, btn, n in cmd:
        want = {fwd if t == 'Fwd' else back if t == 'Back' else t for t in DIR[d].split()}
        for k in list(held):
            if k not in want: ins.append((held[k], port, f'{pl} {k}', f - held.pop(k)))
        for k in want: held.setdefault(k, f)
        for b in btn:
            if b == 'S': ins.append((f, ':edge:joy:START', ('1 Player Start', '2 Players Start')[who], n))
            else: ins.append((f, port, f'{pl} {b}', n))
        f += n
    for k, s in held.items(): ins.append((s, port, f'{pl} {k}', f - s))
    stop = first + length + 8
    if opt.get('guard'):        # o adversário segura para trás
        ins.append((first - 6, f':edge:joy:JOY{2 - who}', f'P{2 - who} {fwd}', length))
    pokes = []
    for a in (0x108239, 0x108439): pokes.append((a, 0x67, 1, first))
    if dist is not None:
        c = opt.get('center', 0x1C0)   # meio da arena
        xs = (c - dist // 2, c + dist - dist // 2)
        for a, x in zip((0x108118, 0x108318), xs):
            pokes += [(a, x >> 8, 8, 12), (a + 1, x & 255, 8, 12)]
    if name.endswith('_w'):
        a = (0x108320, 0x108120)[who]
        pokes += [(a, GHOST >> 8 & 255, 8, 9999), (a + 1, GHOST & 255, 8, 9999)]
    if opt.get('stock'):
        pokes.append(((0x1082E3, 0x1084E3)[who], opt['stock'], 10, START))
    lua = 'return {load="fight",out="%s",stop=%d,inputs={%s},pokes={%s},dumps={%s},soundlog="%s/sound.log",statelog="%s/state.bin"}\n' % (
        out, stop, ','.join('{%d,"%s","%s",%d}' % i for i in ins),
        ','.join('{%d,%d,%d,%d}' % p for p in pokes),
        ','.join(str(q) for q in range(first - 2, stop, 2)), out, out)
    (out / 'plan.lua').write_text(lua)
    (out / 'first.txt').write_text(str(first))


def capture(name):
    out = MAME / 'moves' / name
    shutil.rmtree(out, ignore_errors=True); out.mkdir(parents=True)
    plan(name, MOVES[name], out)
    shutil.copytree(MAME / 'nvram', out / 'nvram')
    r = subprocess.run(['mame', 'kof98', '-rompath', str(ROOT.parent / 'usf2-snes-source-20261206e'),
                        '-cfg_directory', str(out / 'cfg'), '-nvram_directory', str(out / 'nvram'),
                        '-state_directory', 'sta', '-snapshot_directory', str(out), '-diff_directory', str(out / 'diff'),
                        '-video', 'none', '-sound', 'none', '-nothrottle', '-skip_gameinfo',
                        '-autoboot_script', str(ROOT / 'tools/arcade_moves/driver.lua'), '-seconds_to_run', '400'],
                       cwd=MAME, env=os.environ | {'KOF_PLAN': str(out / 'plan.lua')}, capture_output=True, text=True, timeout=600)
    n = len(list(out.glob('dump_*.bin')))
    ok = (out / 'state.bin').exists() and n > 0
    return name, n, ok, '' if ok else (r.stderr + r.stdout)[-300:]


if __name__ == '__main__':
    names = sys.argv[1:] or list(MOVES)
    with ThreadPoolExecutor(10) as ex:
        for r in ex.map(capture, names): print(*r)

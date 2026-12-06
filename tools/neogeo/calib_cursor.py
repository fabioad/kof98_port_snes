#!/usr/bin/env python3
"""Calibrate KOF98 select-screen cursor topology by probing movements and
analyzing which portrait is highlighted (brightness saturation analysis).

The 1P cursor is a blinking white/blue frame around the highlighted portrait.
Detection: sample frames in a window, the portrait whose border pixels show
high-frequency oscillation (blinking) is the cursor position.

Output: tools/neogeo/cursor_map.json — for a sequence of probe moves, the
observed cursor grid positions, letting us infer topology + start position.
"""
import subprocess, os, sys, json
import numpy as np

WORK = '/tmp/opencode/kof98arc/calib'
os.makedirs(WORK, exist_ok=True)
ROOT = '/run/media/fabio/Dados/Fabio/kof98_port_snes'

def run_probe(moves, out_avi, extra_env=None):
    """moves: list of (gameframe, direction field). Records avi."""
    lua = os.path.join(WORK, 'probe.lua')
    mv = '\n'.join(f' if f=={fr} then press("P1 {d}",4) end' for fr, d in moves)
    with open(lua, 'w') as fh:
        fh.write(f'''
local machine=manager.machine
local ports=machine.ioport.ports
local J1=ports[':edge:joy:JOY1']
local ST=ports[':edge:joy:START']
local COIN=ports[':AUDIO_COIN']
local DSW=ports[':DSW']
local f=0
local releases={{}}
local function press(name,h)
  local field=J1.fields[name]; field:set_value(1)
  releases[#releases+1]={{f=field,left=h or 5}}
end
local function pressP(port,name,h)
  local field=port.fields[name]; field:set_value(1)
  releases[#releases+1]={{f=field,left=h or 5}}
end
local function kof_tick()
 f=f+1
 for i=#releases,1,-1 do
   local r=releases[i]
   r.left=r.left-1
   if r.left<=0 then r.f:set_value(0); table.remove(releases,i) end
 end
 if f==2 then DSW.fields["Free Play"]:set_value(1) end
 if f==5 then machine.video:begin_recording('{out_avi}','avi') end
 if f==400 then pressP(COIN,'Coin 1',6) end
 if f==500 then pressP(COIN,'Coin 1',6) end
 if f==600 then pressP(ST,"1 Player Start",8) end
{mv}
 if f==2600 then machine.video:end_recording() machine:exit() end
end
emu.register_frame_done(kof_tick,"frame")
print('SCRIPT LOADED')
''')
    env = dict(os.environ)
    env['SDL_VIDEODRIVER'] = 'dummy'
    if extra_env: env.update(extra_env)
    subprocess.run(['timeout','120','mame','kof98','-rompath',ROOT,'-bios','us',
        '-plugin','dummy','-autoboot_script',lua,'-video','none','-sound','none',
        '-nothrottle','-nvram_directory','/tmp/opencode/kof98arc/nvram',
        '-cfg_directory','/tmp/opencode/kof98arc/cfg'],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, env=env, cwd=ROOT)
    return os.path.exists(out_avi)

if __name__ == '__main__':
    # probe: no inputs at all first — just confirm when select screen appears
    # and where initial highlight is. Inputs: none.
    ok = run_probe([], os.path.join(WORK,'base.avi'))
    print('base probe recorded:', ok)

-- cap2.lua — production KOF98 arcade capture driver (closed-loop cursor nav).
-- Env:
--   KOF_COL, KOF_ROW   target grid cell (0-based, row0 top)
--   KOF_CMD            digit-notation command e.g. "236236+A"
--   KOF_MODE           "adv" (default) or "ext"
--   KOF_OUT            output basename (no ext)
--   KOF_HOLD           frames to hold final button (default 5)
--   KOF_CLOSE          "1" walk toward opponent before firing
--   KOF_EXTRA_WAIT     extra idle frames after control before firing
--   KOF_MAXT           max frames after firing before stop (default 300)
local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local screen = machine.screens[':screen']
local ports = machine.ioport.ports
local J1 = ports[':edge:joy:JOY1']
local ST = ports[':edge:joy:START']
local COIN = ports[':AUDIO_COIN']
local DSW = ports[':DSW']

local COL = tonumber(os.getenv('KOF_COL') or '0')
local ROW = tonumber(os.getenv('KOF_ROW') or '0')
local CMD = os.getenv('KOF_CMD') or '236236+A'
local MODE = os.getenv('KOF_MODE') or 'adv'
local OUT = os.getenv('KOF_OUT') or '/tmp/opencode/kof98arc/cap'
local HOLD = tonumber(os.getenv('KOF_HOLD') or '5')
local CLOSE = os.getenv('KOF_CLOSE') == '1'
local XWAIT = tonumber(os.getenv('KOF_EXTRA_WAIT') or '0')
local MAXT = tonumber(os.getenv('KOF_MAXT') or '300')
local STEP = tonumber(os.getenv('KOF_STEP') or '3')
local AIR = os.getenv('KOF_AIR') == '1'
local SNAP = os.getenv('KOF_SNAP') == '1'
local JUMPF = tonumber(os.getenv('KOF_JUMPF') or '10')

local f = 0
local releases = {}
local function press(name, hold)
  local field = J1.fields[name]; field:set_value(1)
  releases[#releases+1] = {f=field, left=hold or 5}
end
local function pressP(port, name, hold)
  local field = port.fields[name]; field:set_value(1)
  releases[#releases+1] = {f=field, left=hold or 5}
end

local steps = {}
local function add_step(frame, fields, hold)
  steps[#steps+1] = {frame=frame, fields=fields, hold=hold or 4, done=false}
end

local DIG = {
  ['1']={'P1 Down','P1 Left'}, ['2']={'P1 Down'}, ['3']={'P1 Down','P1 Right'},
  ['4']={'P1 Left'},           ['5']={},          ['6']={'P1 Right'},
  ['7']={'P1 Up','P1 Left'},   ['8']={'P1 Up'},   ['9']={'P1 Up','P1 Right'},
}
local BTN = {A='P1 A', B='P1 B', C='P1 C', D='P1 D'}

local function schedule_motion(str, base)
  local dirs, btn = str:match('^([0-9]+)%+?([ABCD]?)')
  if not dirs then return nil end
  local fr = base
  for c in dirs:gmatch('.') do
    local fields = DIG[c]
    if #fields > 0 then add_step(fr, fields, 4) end
    fr = fr + STEP
  end
  if btn ~= '' then
    add_step(fr, {BTN[btn]}, HOLD)
    fr = fr + STEP
  end
  return fr
end

-- resolve A/C style: pick first
CMD = (CMD:gsub('([ABCD])/([ABCD])', '%1'))

-- state machine
local st = 'boot'
local navcheck = 0
local pick_count = 0
local fightf = nil
local ctrl_t = nil
local x_before = 0
local motion_base = nil
local rec_started = false
local baseline_h = nil
local min_h = 103
local walk_end = nil
local walking = nil
local walk_done = nil

local function cur() return ram:read_u16(0x100e64), ram:read_u16(0x100e68) end

-- navigation state: computed on the fly
local navstep = 0
local function nav_tick()
  -- called every frame during charsel; issues corrective moves
  if navstep == 0 then
    local c, r = cur()
    if r < ROW then press('P1 Down', 4); navstep = 6; return
    elseif r > ROW then press('P1 Up', 4); navstep = 6; return end
    if c < COL then press('P1 Right', 4); navstep = 6; return
    elseif c > COL then press('P1 Left', 4); navstep = 6; return end
    -- arrived
    st = 'pick1'
  else navstep = navstep - 1 end
end

local pick_frames = {}
local function kof_tick()
  f = f + 1
  for i=#releases,1,-1 do
    local r = releases[i]
    r.left = r.left - 1
    if r.left <= 0 then r.f:set_value(0); table.remove(releases,i) end
  end
  for _,s in ipairs(steps) do
    if not s.done and f >= s.frame then
      s.done = true
      for _,n in ipairs(s.fields) do press(n, s.hold) end
    end
  end

  if f == 2 then DSW.fields["Free Play"]:set_value(1) end
  if f == 400 then pressP(COIN, 'Coin 1', 6) end
  if f == 600 then pressP(ST, "1 Player Start", 8) end
  if f == 640 then pressP(ST, "2 Players Start", 8) end
  if f == 730 then press('P1 A', 6) end          -- skip HOW TO PLAY (1P mode)
  -- mode select: directions toggle; confirm with A. default ADV.
  if MODE == 'ext' and f == 830 then press('P1 Down', 4) end
  if f == 850 then press('P1 A', 6) end          -- confirm mode -> cursor on Kyo

  -- open-loop versus nav: cursor spawns (0,0). compute delta moves.
  if st == 'boot' and f == 900 then
    st = 'nav'
    local nf = 950
    -- vertical first then horizontal; rows wrap 0-3 via D, plus row 4 (bottom) reachable by extra D from row3
    local drow = ROW  -- steps down from row 0
    for i=1,drow do add_step(nf, {'P1 Down'}, 4) nf = nf + 40 end
    for i=1,COL do add_step(nf, {'P1 Right'}, 4) nf = nf + 40 end
    -- pick target char 3 times, correcting for auto-advance (+1 col each pick)
    for p=1,3 do
      nf = nf + 20
      add_step(nf, {'P1 A'}, 6)
      nf = nf + 60
      if p < 3 then add_step(nf, {'P1 Left'}, 4) nf = nf + 40 end
    end
    -- mash A through order select
    for tf=nf+100,nf+100+1700,90 do add_step(tf, {'P1 A'}, 6) end
  end

  local ph = ram:read_u8(0x10B094)
  if ph == 1 and fightf == nil and ram:read_u16(0x108438) == 103 and f > 1500 then
    fightf = f
    print('round start f='..f..' p1cid='..ram:read_u16(0x108100+0x182))
  end

  if fightf then
    local t = f - fightf
    if ctrl_t == nil and t % 60 == 20 then
      x_before = ram:read_u16(0x108118)
      add_step(f, {'P1 Right'}, 25)
    end
    if ctrl_t == nil and t % 60 == 50 then
      if ram:read_u16(0x108118) ~= x_before then
        ctrl_t = f
        print('control at t='..t..' p1cid='..ram:read_u16(0x108100+0x182)..' x='..ram:read_u16(0x108118))
      end
    end
    if ctrl_t and CLOSE and motion_base == nil then
      -- closed-loop approach: hold Right while far, stop when within 52px (or timeout)
      local p1x = ram:read_u16(0x108118)
      local p2x = ram:read_u16(0x108318)
      local dist = math.abs(p2x - p1x)
      if walking == nil and f - ctrl_t == 10 then walking = true end
      if walking and not walk_done then
        if dist > 52 and (f - ctrl_t) < 240 then
          press('P1 Right', 2)
        else
          walk_done = f
        end
      end
    end
    if ctrl_t and motion_base == nil then
      local ready = (CLOSE and walk_done and f == walk_done + 12) or (not CLOSE and f - ctrl_t == 30 + XWAIT)
      if ready then
        machine.video:begin_recording(OUT..'.avi', 'avi')
        machine.sound:start_recording(OUT..'.wav')
        rec_started = true
        motion_base = f + 30
        if AIR then
          -- jump first, run motion in the air
          add_step(f + 2, {'P1 Up'}, 4)
          motion_base = f + 40
        end
        schedule_motion(CMD, motion_base)
        print('FIRE f='..f..' base='..motion_base..' cmd='..CMD..' p1x='..ram:read_u16(0x108118)..' p2x='..ram:read_u16(0x108318)..' dist='..math.abs(ram:read_u16(0x108318)-ram:read_u16(0x108118)))
        if SNAP then add_step(motion_base + 20, {'__snap__'}, 1) end
      end
    end
    if SNAP and motion_base and f == motion_base + 20 then
      screen:snapshot(OUT..'_pre.png')
    end
    if SNAP and fightf and f == ctrl_t + 15 then
      screen:snapshot(OUT..'_fight.png')
    end
    if motion_base and f >= motion_base - 10 and f <= motion_base + 200 then
      ram:write_u16(0x108250, 0x0060)
      if baseline_h == nil then baseline_h = ram:read_u16(0x108438) end
    end
    if rec_started then
      local h = ram:read_u16(0x108438)
      if h < min_h then min_h = h end
    end
    if motion_base and f == motion_base + MAXT then
      machine.video:end_recording()
      machine.sound:stop_recording()
      local dmg = (baseline_h or 103) - min_h
      print('RESULT damage='..dmg..' baseline='..tostring(baseline_h)..' minh='..min_h)
      machine:exit()
    end
    if t > 1500 then print('TIMEOUT round'); machine:exit() end
  end
  if f > 12000 then print('TIMEOUT boot'); machine:exit() end
end
emu.register_frame_done(kof_tick, "frame")
print('LOADED col='..COL..' row='..ROW..' cmd='..CMD..' mode='..MODE)

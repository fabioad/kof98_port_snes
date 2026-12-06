-- cap5.lua — fast capture driver using a pre-made savestate of round start.
-- Env:
--   KOF_STATE          savestate name (fighter id), loaded via -state
--   KOF_CMD            digit-notation command e.g. "236236+A"
--   KOF_OUT            output basename (no ext)
--   KOF_HOLD           frames to hold final button (default 5)
--   KOF_CLOSE          "1" walk toward opponent before firing
--   KOF_EXTRA_WAIT     extra idle frames after control before firing
--   KOF_MAXT           max frames after motion base (default 300)
--   KOF_STEP           frames per motion digit (default 3)
--   KOF_AIR            "1" jump before firing (air supers)
--   KOF_MASH           "1" mash buttons after firing
--   KOF_THROW          "1" treat as throw: close in fully before firing
local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local ports = machine.ioport.ports
local J1 = ports[':edge:joy:JOY1']

local CMD = os.getenv('KOF_CMD') or '236236+A'
local OUT = os.getenv('KOF_OUT') or '/tmp/opencode/kof98arc/cap'
local HOLD = tonumber(os.getenv('KOF_HOLD') or '5')
local CLOSE = os.getenv('KOF_CLOSE') == '1'
local THROW = os.getenv('KOF_THROW') == '1'
local XWAIT = tonumber(os.getenv('KOF_EXTRA_WAIT') or '0')
local MAXT = tonumber(os.getenv('KOF_MAXT') or '300')
local STEP = tonumber(os.getenv('KOF_STEP') or '5')
local AIR = os.getenv('KOF_AIR') == '1'
local MASH = os.getenv('KOF_MASH') == '1'

-- disable rival AI
ram:write_u8(0x10E849, 0)

local f = 0
local releases = {}
local function press(name, hold)
  local field = J1.fields[name]; field:set_value(1)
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
  local diglist = {}
  for c in dirs:gmatch('.') do diglist[#diglist+1] = c end
  for i,c in ipairs(diglist) do
    local fields = DIG[c]
    local hold = STEP
    -- last digit: hold longer to overlap with button press
    if i == #diglist and btn ~= '' then hold = STEP + HOLD end
    if #fields > 0 then add_step(fr, fields, hold) end
    fr = fr + STEP
  end
  if btn ~= '' then
    -- button starts when last direction ends (overlapping)
    add_step(fr, {BTN[btn]}, HOLD)
    fr = fr + STEP
  end
  return fr
end

-- state loads at fightf+130 in round intro; wait for control then fire.
local ctrl_t = nil
local x_before = 0
local motion_base = nil
local rec_started = false
local baseline_h = nil
local min_h = 103
local walk_done = nil
local walking = nil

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
      if s.fields[1] == '__mash__' then
        press('P1 A', 2); press('P1 C', 2)
      else
        for _,n in ipairs(s.fields) do press(n, s.hold) end
      end
    end
  end

  -- control probe: tap right and confirm x moved
  if ctrl_t == nil and f % 40 == 20 then
    x_before = ram:read_u16(0x108118)
    press('P1 Right', 20)
  end
  if ctrl_t == nil and f % 40 == 39 then
    if ram:read_u16(0x108118) ~= x_before then
      ctrl_t = f
      print('control at f='..f)
    end
  end

  -- walk toward opponent for close/throw moves
  if ctrl_t and (CLOSE or THROW) and motion_base == nil then
    local p1x = ram:read_u16(0x108118)
    local p2x = ram:read_u16(0x108318)
    local dist = math.abs(p2x - p1x)
    if walking == nil and f - ctrl_t == 4 then walking = true end
    if walking and not walk_done then
      local mindist = THROW and 30 or 48
      if dist > mindist and (f - ctrl_t) < 300 then
        press('P1 Right', 2)
      else
        walk_done = f
        print('walk done dist='..dist..' f='..f)
      end
    end
  end

  if ctrl_t and motion_base == nil then
    local ready = ((CLOSE or THROW) and walk_done and f == walk_done + 10)
                  or (not CLOSE and not THROW and f - ctrl_t == 20 + XWAIT)
    if ready then
      machine.video:begin_recording(OUT..'.avi', 'avi')
      machine.sound:start_recording(OUT..'.wav')
      rec_started = true
      motion_base = f + 25
      if AIR then
        add_step(f + 2, {'P1 Up'}, 4)
        motion_base = f + 55
      end
      schedule_motion(CMD, motion_base)
      if MASH then
        for tf=motion_base+30,motion_base+200,14 do add_step(tf, {'__mash__'}, 1) end
      end
      print('FIRE f='..f..' base='..motion_base..' cmd='..CMD..' dist='..math.abs(ram:read_u16(0x108318)-ram:read_u16(0x108118)))
    end
  end

  -- meter pin: real addresses from cheat.dat for advanced mode
  -- 1081E8=A0, 1081EA=40, 10821F=08, 10824D=04 gives infinite power
  if motion_base and f >= motion_base - 60 and f <= motion_base + 200 then
    ram:write_u8(0x1081E8, 0xA0)
    ram:write_u8(0x1081EA, 0x40)
    ram:write_u8(0x10821F, 0x08)
    ram:write_u8(0x10824D, 0x04)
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
  if f > 2500 then print('TIMEOUT cap'); machine:exit() end
end
emu.register_frame_done(kof_tick, "frame")
print('LOADED cap5 cmd='..CMD)

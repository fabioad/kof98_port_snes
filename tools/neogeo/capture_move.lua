-- capture_move.lua — MAME Lua driver for capturing one KOF98 super/MAX move.
-- Parameters are passed via environment variables (os.getenv):
--   KOF_CMD     input string in numpad notation, e.g. "236236+A" or "2141236+C(hold)"
--   KOF_CHAR    character grid target: "col,row" absolute moves from top-left home position
--   KOF_MODE    "adv" or "ext" (Advanced/Extra)
--   KOF_OUT     output basename for .avi/.wav/.json
--   KOF_HOLD    "1" if button should be held 60 frames (Orochinagi etc.)
--   KOF_CLOSE   "1" for close-range throws: walk P2 toward P1 first / reposition
--   KOF_FOLLOW  optional second input string executed 40 frames after first (chains)
--
-- Output JSON lines printed to stdout with prefix RESULT: for the driver to parse.

local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local ports = machine.ioport.ports
local J1 = ports[':edge:joy:JOY1']
local ST = ports[':edge:joy:START']
local DSW = ports[':DSW']

local CMD   = os.getenv('KOF_CMD') or '236236+A'
local CHARMOVE = os.getenv('KOF_CHAR') or ''   -- e.g. "L3,U1" moves from home (Benimaru start)
local MODE  = os.getenv('KOF_MODE') or 'adv'
local OUT   = os.getenv('KOF_OUT') or '/tmp/opencode/kof98arc/cap'
local HOLD  = os.getenv('KOF_HOLD') == '1'
local CLOSE = os.getenv('KOF_CLOSE') == '1'
local FOLLOW = os.getenv('KOF_FOLLOW') or ''

local f = 0
local releases = {}
local function press(name, hold)
  local field = J1.fields[name]; field:set_value(1)
  releases[#releases+1] = {f=field, left=hold or 5}
end
local function pressS(port, name, hold)
  local field = port.fields[name]; field:set_value(1)
  releases[#releases+1] = {f=field, left=hold or 5}
end

-- scheduled input steps
local steps = {}
local function add_step(frame, fields, hold)
  steps[#steps+1] = {frame=frame, fields=fields, hold=hold or 4, done=false}
end

-- digit to direction fields (P1 facing right)
local DIG = {
  ['1']={'P1 Down','P1 Left'}, ['2']={'P1 Down'}, ['3']={'P1 Down','P1 Right'},
  ['4']={'P1 Left'},           ['5']={},          ['6']={'P1 Right'},
  ['7']={'P1 Up','P1 Left'},   ['8']={'P1 Up'},   ['9']={'P1 Up','P1 Right'},
}
local BTN = {A='P1 A', B='P1 B', C='P1 C', D='P1 D'}

-- parse input string "2141236+A/C" -> schedule at base frame; step=3 frames, hold=5 (2f overlap)
local function schedule_motion(str, base, holdbtn)
  local dirs, btn = str:match('^([0-9]+)%+?([ABCD]?)')
  if not dirs then return nil end
  local fr = base
  for c in dirs:gmatch('.') do
    local fields = DIG[c]
    if #fields > 0 then add_step(fr, fields, 5) end
    fr = fr + 3
  end
  if btn ~= '' then
    -- if A/C allow either: use first listed; caller passes resolved variant
    add_step(fr, {BTN[btn]}, holdbtn and 90 or 5)
    fr = fr + 3
  end
  return fr
end

-- resolve "A/C" style buttons: pick first char
local function resolve_cmd(cmd)
  -- e.g. "236236+A/C" -> "236236+A"; "2141236+C" stays
  return (cmd:gsub('([ABCD])/([ABCD])', '%1'))
end

CMD = resolve_cmd(CMD)
FOLLOW = resolve_cmd(FOLLOW)

-- phases
local phase = 'boot'
local fightf = nil
local ctrl_t = nil
local x_before = 0
local meterwrote = false
local rec_started = false
local motion_base = nil
local result = {damage=0, fired=false}
local baseline_h = nil
local min_h = 103
local t0_control = nil

local function home_cursor()
  -- move cursor to top-left home: press Left x15 Up x5 interleaved at 6-frame intervals
  for i=0,14 do add_step(f + i*6, {'P1 Left'}, 4) end
  for i=0,4  do add_step(f + 100 + i*6, {'P1 Up'}, 4) end
  return f + 140
end

local function parse_charmove(s)
  -- format "L2,D1" etc applied after homing
  local moves = {}
  for tok in s:gmatch('[^,]+') do
    local d,n = tok:match('^([UDLR])(%d+)$')
    if d then moves[#moves+1] = {dir=d, count=tonumber(n)} end
  end
  return moves
end

local DIRFIELD = {U='P1 Up', D='P1 Down', L='P1 Left', R='P1 Right'}

local charsel_done = false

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
  if f == 600 then pressS(ST, "1 Player Start", 6) end
  -- mode select screen appears ~f700: ADVANCED is left/top option; EXTRA is other.
  -- In KOF98 the mode select shows ADVANCED/EXTRA/EDIT? Actually it's a versus-style choice.
  -- A confirms default (Advanced). For EXTRA press Down then A.
  if MODE == 'ext' then
    if f == 715 then press('P1 Down', 5) end
  end
  if f == 725 then press('P1 A', 6) end

  -- character select navigation: starts when select screen visible ~f900
  if f == 860 and not charsel_done then
    charsel_done = true
    local base = home_cursor()  -- returns frame when homing is done
    -- apply character moves
    local moves = parse_charmove(CHARMOVE)
    local fr = base + 10
    for _,m in ipairs(moves) do
      for i=1,m.count do
        add_step(fr, {DIRFIELD[m.dir]}, 4)
        fr = fr + 8
      end
    end
    -- confirm with A
    add_step(fr + 8, {'P1 A'}, 5)
    -- pick remaining 2 team members quickly (any)
    add_step(fr + 50, {'P1 A'}, 5)
    add_step(fr + 80, {'P1 A'}, 5)
    -- order select: just confirm default order with A presses later
    add_step(fr + 140, {'P1 A'}, 5)
    add_step(fr + 170, {'P1 A'}, 5)
    add_step(fr + 200, {'P1 A'}, 5)
  end

  local ph = ram:read_u8(0x10B094)

  -- detect round start (health initialized)
  if ph == 2 and fightf == nil and ram:read_u16(0x108438) == 103 and f > 3800 then
    fightf = f
    print('round start f='..f)
  end

  if fightf then
    local t = f - fightf
    -- control detection: tap right periodically until x changes
    if ctrl_t == nil and t % 60 == 20 then
      x_before = ram:read_u16(0x108118)
      add_step(f, {'P1 Right'}, 25)
    end
    if ctrl_t == nil and t % 60 == 50 then
      if ram:read_u16(0x108118) ~= x_before then
        ctrl_t = f
        print('control at t='..t)
      end
    end
    -- once in control: start recording, write meter, schedule motion
    if ctrl_t and motion_base == nil and f - ctrl_t == 20 then
      machine.video:begin_recording(OUT..'.avi', 'avi')
      machine.sound:start_recording(OUT..'.wav')
      rec_started = true
      -- let recording settle 30 frames of idle, then motion
      motion_base = f + 30
      local endf = schedule_motion(CMD, motion_base, HOLD)
      if FOLLOW ~= '' then
        schedule_motion(FOLLOW, endf + 40, false)
      end
      print('motion scheduled base='..motion_base..' cmd='..CMD)
    end
    -- pin meter full during motion window
    if ctrl_t and motion_base and f >= motion_base - 5 and f <= motion_base + 120 then
      ram:write_u16(0x108250, 0x0060)
      if baseline_h == nil then baseline_h = ram:read_u16(0x108438) end
    end
    -- track damage
    if rec_started then
      local h = ram:read_u16(0x108438)
      if h < min_h then min_h = h end
    end
    -- end capture
    if motion_base and f == motion_base + 300 then
      machine.video:end_recording()
      machine.sound:stop_recording()
      result.damage = (baseline_h or 103) - min_h
      print('RESULT: damage='..result.damage..' baseline='..tostring(baseline_h)..' minh='..min_h)
      machine:exit()
    end
    if t > 1400 then
      print('TIMEOUT in round')
      machine:exit()
    end
  end
  if f > 16000 then print('TIMEOUT boot'); machine:exit() end
end

emu.register_frame_done(kof_tick, "frame")
print('SCRIPT LOADED cmd='..CMD..' mode='..MODE..' char='..CHARMOVE)

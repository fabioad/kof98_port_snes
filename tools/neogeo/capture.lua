-- capture.lua — production KOF98 capture driver.
-- Env params:
--   KOF_CMD       digit-notation command e.g. "236236+A" (slash variants resolve to first)
--   KOF_CHAR      target grid position "col,row" absolute (row0 top, col0 left)
--   KOF_HOLD      "1" = hold final button 90 frames (charge moves e.g. Orochinagi)
--   KOF_OUT       output basename
--   KOF_MODE      "adv" (default) or "ext" — Extra = down then A on mode select
--   KOF_FOLLOW    optional second command, chained 45 frames after first ends
--   KOF_CLOSE     "1" = walk toward opponent 60 frames first (throw/range-dependent moves)
--   KOF_DELAY     extra frames to wait after control before firing (default 0)
-- Prints RESULT json-ish lines to stdout.
--
-- Timeline facts (game frames, ~59.19fps):
--   f2 FreePlay dipswitch set; coins at f400/450/500; 1P Start f600
--   Title ~f900; HOW TO PLAY skip via start? mode select ~f1000-1100
--   character select visible ~f1150+; cursor starts center bottom "?"
--   order select after 3 picks; round fight begins ~f4300-4500; control ~500f after health up
--
-- Grid (col,row) measured from select screen, row0=top:
--   12 columns x 3 rows main + bottom singles row.
--   Layout clusters of 3 columns: [Japan][FatalFury][ArtOfFighting][Ikari] top row etc.
--   See kof98_grid.json — but empirically the cursor moves in a 2D grid that wraps.

local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local ports = machine.ioport.ports
local J1 = ports[':edge:joy:JOY1']
local ST = ports[':edge:joy:START']
local COIN = ports[':AUDIO_COIN']
local DSW = ports[':DSW']

local CMD    = os.getenv('KOF_CMD') or '236236+A'
local CHARP  = os.getenv('KOF_CHAR') or ''       -- "col,row"
local HOLD   = os.getenv('KOF_HOLD') == '1'
local OUT    = os.getenv('KOF_OUT') or '/tmp/opencode/kof98arc/cap'
local MODE   = os.getenv('KOF_MODE') or 'adv'
local FOLLOW = os.getenv('KOF_FOLLOW') or ''
local CLOSE  = os.getenv('KOF_CLOSE') == '1'
local DELAY  = tonumber(os.getenv('KOF_DELAY') or '0')
local TEAM3  = os.getenv('KOF_TEAM3') ~= '0'  -- pick 3 chars (default) vs 1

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

local function resolve_cmd(cmd)
  return (cmd:gsub('([ABCD])/([ABCD])', '%1'))
end

-- schedule motion; 3 frames per step, 5-frame hold (2-frame overlap)
-- returns end frame (frame after final button/direction)
local function schedule_motion(str, base, holdbtn)
  local dirs, btn = str:match('^([0-9]+)%+?([ABCD]?)')
  if not dirs then
    -- plain button only e.g. "A+B" unsupported; treat digits empty
    btn = str:match('^([ABCD])')
    dirs = ''
  end
  local fr = base
  for c in (dirs or ''):gmatch('.') do
    local fields = DIG[c]
    if fields and #fields > 0 then add_step(fr, fields, 5) end
    fr = fr + 3
  end
  if btn and btn ~= '' then
    add_step(fr, {BTN[btn]}, holdbtn and 90 or 5)
    fr = fr + 3
  end
  return fr
end

CMD = resolve_cmd(CMD)
FOLLOW = resolve_cmd(FOLLOW)

-- parse "col,row"
local target_col, target_row = nil, nil
if CHARP ~= '' then
  target_col, target_row = CHARP:match('^(%d+),(%d+)$')
  target_col = tonumber(target_col); target_row = tonumber(target_row)
end

-- states
local fightf = nil
local ctrl_t = nil
local x_before = 0
local motion_base = nil
local rec_started = false
local baseline_h = nil
local min_h = 103
local navstate = 0
local navlog = {}

-- Character select strategy:
--  cursor starts at center "?" position. In the grid, the "?" sits at bottom-center.
--  Empirically (from screenshots): moving up from "?" enters the main 12x3 grid bottom row.
--  We navigate: first press Up x1 to leave "?", then move within grid.
--  Since the exact topology is uncertain, simplest robust method:
--    1. press Left many times to clamp at left edge? -- NO: grid wraps horizontally in KOF98.
--  Better: cursor moves within a torus; measure feedback impossible without memory address.
--  So: we rely on deterministic move counts from a known start. Since start = "?",
--  and we don't know the exact grid stepping, we accept approximate positioning BUT
--  we verify the pick by reading the name/team slots in memory after selection.
--  Verification: after fight starts, read team character IDs at 0x101a38/101c38/101e38?
--  Those held small values — actually they are "member alive" flags or char ids.
--  Simplest end-to-end verification: the capture itself — wrong character = no damage
--  for the given command (usually). We log and let batch retry/alternate.

local function navigate_select()
  -- called once when select screen should be up (~f1150)
  -- steps: move cursor relative to start position
  if not target_col then return 0 end
  -- Start position is "?" at bottom center. Observed: pressing up once lands on
  -- row2 (bottom row of main grid), roughly center columns (col 4-7 region).
  -- We use a simple deterministic walk: up 1 (into grid), then move left/right and up/down.
  -- These counts are calibrated in calibration runs; see batch driver.
  -- For Kyo (0,0): from center we need left-heavy movement.
  -- Moves are scheduled with 10-frame gaps for registration.
  local seq = {}
  -- calibrated path: up1 to grid bottom-center area is column ~5,row2.
  -- we encode path as U/L/R/D counts computed by the batch driver (passed via env).
  -- KOF_CHAR format actually "U1,L5" style — parsed here.
  local fr = f + 20
  for tok in CHARP:gmatch('[^,]+') do
    local d, n = tok:match('^([UDLR])(%d+)$')
    if d then
      local field = ({U='P1 Up', D='P1 Down', L='P1 Left', R='P1 Right'})[d]
      for i=1,tonumber(n) do
        add_step(fr, {field}, 4)
        fr = fr + 9
      end
    end
  end
  -- confirm pick 1
  add_step(fr + 10, {'P1 A'}, 5)
  -- picks 2 and 3: just mash A where cursor sits (any filler)
  add_step(fr + 60, {'P1 A'}, 5)
  add_step(fr + 110, {'P1 A'}, 5)
  -- order select: confirm order with 3 A presses
  add_step(fr + 200, {'P1 A'}, 5)
  add_step(fr + 240, {'P1 A'}, 5)
  add_step(fr + 280, {'P1 A'}, 5)
  return fr
end

local nav_done = false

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
  if f == 450 then pressP(COIN, 'Coin 1', 6) end
  if f == 500 then pressP(COIN, 'Coin 1', 6) end
  if f == 600 then pressP(ST, "1 Player Start", 8) end
  -- skip HOW TO PLAY / title sequence: press start again at intervals to accelerate
  if f == 850 then pressP(ST, "1 Player Start", 8) end
  -- mode select: appears ~f1000-1100. Advanced is default(top). Extra = Down+A.
  if MODE == 'ext' then
    if f == 1055 then press('P1 Down', 4) end
    if f == 1075 then press('P1 A', 6) end
  else
    if f == 1075 then press('P1 A', 6) end
  end
  -- character select navigation once screen up (~f1200)
  if f == 1200 and not nav_done then
    nav_done = true
    navigate_select()
  end

  -- round start detection
  local h2 = ram:read_u16(0x108438)
  if fightf == nil and h2 == 103 and f > 3000 then
    fightf = f
    print('round start f='..f)
  end

  if fightf then
    local t = f - fightf
    -- control detection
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
    if ctrl_t and motion_base == nil and f - ctrl_t == 20 + DELAY then
      machine.video:begin_recording(OUT..'.avi', 'avi')
      machine.sound:start_recording(OUT..'.wav')
      rec_started = true
      motion_base = f + 30
      local startbase = motion_base
      if CLOSE then
        -- walk forward 60f first
        add_step(motion_base, {'P1 Right'}, 55)
        startbase = motion_base + 60
      end
      local endf = schedule_motion(CMD, startbase, HOLD)
      if FOLLOW ~= '' then
        schedule_motion(FOLLOW, endf + 45, false)
      end
      print('motion scheduled base='..startbase..' cmd='..CMD)
    end
    -- pin meter during motion window
    if ctrl_t and motion_base and f >= motion_base - 5 and f <= motion_base + 150 then
      ram:write_u16(0x108250, 0x0060)
      if baseline_h == nil then baseline_h = ram:read_u16(0x108438) end
    end
    if rec_started then
      local h = ram:read_u16(0x108438)
      if h < min_h then min_h = h end
    end
    if motion_base and f == motion_base + 320 then
      machine.video:end_recording()
      machine.sound:stop_recording()
      local dmg = (baseline_h or 103) - min_h
      print('RESULT damage='..dmg..' baseline='..tostring(baseline_h)..' minh='..min_h)
      machine:exit()
    end
    if t > 1500 then print('TIMEOUT round'); machine:exit() end
  end
  if f > 17000 then print('TIMEOUT boot'); machine:exit() end
end

emu.register_frame_done(kof_tick, "frame")
print('SCRIPT LOADED cmd='..CMD..' char='..CHARP..' mode='..MODE)

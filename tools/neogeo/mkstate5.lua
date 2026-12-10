-- mkstate5.lua — generate a verified round-start savestate for one fighter.
-- Env:
--   KOF_FID     fighter id (file name)
--   KOF_CID     expected canonical cid (verified at round start)
--   KOF_WC      cursor column to write (main grid)
--   KOF_WR      cursor row to write
--   KOF_BOTTOM  '' for grid fighters, 'rugal'/'shingo' for bottom-row specials
--   KOF_STADIR  directory where states are written (-state_directory target)
--
-- Flow: free play -> coin -> start -> skip demo/help -> select screen.
-- Cursor position is injected directly into RAM bytes col=0x100E65 row=0x100E69
-- during the pick windows, picks confirmed with A, filler characters are picked
-- for slots 2-3, then order select is auto-confirmed. When control begins the
-- active P1 cid is verified against KOF_CID before saving the state.

local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local ports = machine.ioport.ports
local J1 = ports[':edge:joy:JOY1']
local STARTP = ports[':edge:joy:START']
local COINP = ports[':AUDIO_COIN']
local DSW = ports[':DSW']

local FID = os.getenv('KOF_FID') or 'kyo'
local WANT = tonumber(os.getenv('KOF_CID') or '0')
local WC = tonumber(os.getenv('KOF_WC') or '0')
local WR = tonumber(os.getenv('KOF_WR') or '0')
local BOTTOM = os.getenv('KOF_BOTTOM') or ''

local f = 0
local releases = {}
local function pressport(port, name, hold)
  local field = port.fields[name]
  if field then field:set_value(1); releases[#releases+1] = {f=field, left=hold or 4} end
end
local function press(name, hold) pressport(J1, name, hold) end

-- bottom-row specials: rugal is bottom-left icon, shingo bottom-right.
-- reached by writing row byte to the bottom row index observed in probes (4).
-- col positions: rugal=0 (left), shingo=8 (right); middle is random select.
local function target_pos()
  if BOTTOM == 'rugal' then return 0, 4 end
  if BOTTOM == 'shingo' then return 8, 4 end
  return WC, WR
end

-- adjacent fillers for picks 2 and 3: horizontally adjacent grid cells in same
-- row, avoiding the target column. These make wrong-team picks detectable.
local function filler_cols(col)
  local a, b
  if col == 0 then a, b = 1, 2
  elseif col == 8 then a, b = 7, 6
  else a, b = col - 1, col + 1 end
  return a, b
end

local tcol, trow = target_pos()
local fc1, fc2 = filler_cols(WC)
-- for bottom-row specials fillers are plain grid chars of row 0
local frow = (WR >= 0) and WR or 0

local function write_cursor(c, r)
  ram:write_u8(0x100E65, c)
  ram:write_u8(0x100E69, r)
end

local ctrl_probe_x = 0
local ctrl_t = nil
local saved = false

local function tick()
  f = f + 1
  for i = #releases, 1, -1 do
    local r = releases[i]
    r.left = r.left - 1
    if r.left <= 0 then r.f:set_value(0); table.remove(releases, i) end
  end

  -- boot sequence
  if f == 2 then
    local ff = DSW.fields['Free Play']
    if ff then ff:set_value(1) end
  end
  if f == 400 then pressport(COINP, 'Coin 1', 4) end
  if f == 600 then pressport(STARTP, '1 Player Start', 4) end
  if f == 700 or f == 850 then press('P1 A', 4) end
  if f == 1000 or f == 1150 then pressport(STARTP, '1 Player Start', 4) end

  -- pick 1: continuous cursor write starting early (proven: writes must begin
  -- before the select screen is fully active and STOP ~15 frames before the A
  -- press, otherwise the game never registers the pick).
  if f >= 960 and f <= 1280 then
    write_cursor(tcol, trow)
  end
  if f == 1295 then press('P1 A', 4) end

  -- pick 2: filler 1
  if f >= 1360 and f <= 1445 then
    write_cursor(fc1, frow)
  end
  if f == 1460 then press('P1 A', 4) end

  -- pick 3: filler 2
  if f >= 1520 and f <= 1610 then
    write_cursor(fc2, frow)
  end
  if f == 1625 then press('P1 A', 4) end

  -- order select: confirm positions
  if f == 2140 or f == 2300 or f == 2450 then press('P1 A', 4) end

  -- control probe: tap right, check x movement
  if ctrl_t == nil and f >= 2500 and f % 40 == 20 then
    ctrl_probe_x = ram:read_u16(0x108118)
    press('P1 Right', 20)
  end
  if ctrl_t == nil and f >= 2500 and f % 40 == 39 then
    local x = ram:read_u16(0x108118)
    if x ~= ctrl_probe_x and x > 0 and x < 2048 then
      ctrl_t = f
    end
  end

  -- once in control, verify cid and save
  if ctrl_t and not saved and f == ctrl_t + 30 then
    local cid = ram:read_u16(0x108282)
    local h = ram:read_u16(0x108438)
    print(('PROBE cid=%d want=%d x=%d hp2=%d ctrl=%d'):format(cid, WANT, ram:read_u16(0x108118), h, ctrl_t))
    if cid == WANT then
      print('CIDOK')
      machine:save(FID)
      saved = true
    else
      print(('CIDMISMATCH got=%d want=%d'):format(cid, WANT))
      machine:exit()
    end
  end

  if saved and f == ctrl_t + 60 then
    print('STATE SAVED')
    machine:exit()
  end

  if f > 4200 then
    print('TIMEOUT frames')
    machine:exit()
  end
end

emu.register_frame_done(tick, 'frame')

-- umfe_probe.lua: frame data and collision boxes of the KOF '98 arcade.
--
-- Same RAM layout the kof-combo-hitboxes overlay reads in 98UM/98UMFE (the
-- Steam build runs the NeoGeo engine): four box slots at player+0x90/95/9A/9F
-- (id, x, y, half-w, half-h; active bit in status byte +0x7C), push box at
-- +0xA4.  Box ids: 1-9 hurt, 10-11 guard, 12-54 attack, 55-56 guard,
-- 57-62 projectile.
--
-- Env: UMFE_SCRIPT  one experiment per line:
--        name dist mode keys hold len
--        mode  = hit | block (crouching) | blockhigh | whiff | closewhiff | jump
--                | pose: P1 only performs the keys (no jump-out), P2 idle
--                | victim / victimcr / victimg / victimgc: P2 performs the
--                  keys against P1, who stands, crouches (2), guards (4)
--                  or crouch-guards (1) for the whole experiment; the row
--                  gets a fourth field '| p1stop p1life'
--        keys  = numpad direction + buttons (e.g. 2B, 6A, 5C, 5CD), or a
--                comma-separated motion (e.g. 2,3,6A; 4*40,6C holds 4 for
--                40 frames): 2 frames per step, 3 on the last; 'hold' is
--                ignored and set to the length of the motion
--        hold  = frames the input is held
--        resp  = optional 7th field, P1's answer in the victim modes:
--                keys@from:n presses keys (e.g. 4C, 5A) for n frames from
--                frame 'from' (throw-escape tests); several joined by '+'
--                (6@0:40+C@8:2 holds forward and taps C on frame 8)
--      UMFE_OUT  output log
--      UMFE_X1   optional P1 start X (default 0x140, mid-stage)
-- Each experiment logs one line per frame:
--   t p1x p1h p1st p2x p2h p2st p2life p1tmr p2tmr p2stop | p1 boxes | p2 boxes
-- and two markers: ACT1 t (P1 left the ground holding up = actionable)
--                  ACT2 t (P2 left the ground holding up = actionable).
local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local J1 = machine.ioport.ports[':edge:joy:JOY1']
local J2 = machine.ioport.ports[':edge:joy:JOY2']
local P1, P2 = 0x108100, 0x108300
local out = assert(io.open(os.getenv('UMFE_OUT'), 'w'))
local exps = {}
for line in io.lines(os.getenv('UMFE_SCRIPT')) do
  local name, dist, mode, keys, hold, len, resp =
    line:match('^(%S+) (%S+) (%S+) (%S+) (%S+) (%S+) ?(%S*)')
  if name then
    local e = {name = name, dist = tonumber(dist), mode = mode,
               keys = keys, hold = tonumber(hold), len = tonumber(len)}
    for rk, rf, rn in (resp or ''):gmatch('(%w+)@(%d+):(%d+)') do
      e.resp = e.resp or {}
      e.resp[#e.resp + 1] = {keys = rk, from = tonumber(rf), n = tonumber(rn)}
    end
    if keys:find(',') then
      e.seq, e.hold = {}, 0
      for step in keys:gmatch('[^,]+') do
        local k, n = step:match('^([^*]+)%*(%d+)$')
        e.seq[#e.seq + 1] = {keys = k or step, from = e.hold}
        e.hold = e.hold + (tonumber(n) or 2)
      end
      e.hold = e.hold + 1
    end
    exps[#exps + 1] = e
  end
end
local DIG = {['1'] = {'Down', 'Left'}, ['2'] = {'Down'}, ['3'] = {'Down', 'Right'},
  ['4'] = {'Left'}, ['5'] = {}, ['6'] = {'Right'}, ['7'] = {'Up', 'Left'},
  ['8'] = {'Up'}, ['9'] = {'Up', 'Right'}}
local PN = {'Up', 'Down', 'Left', 'Right', 'A', 'B', 'C', 'D'}
local held = {}
local function apply()
  for _, n in ipairs(PN) do
    J1.fields['P1 ' .. n]:set_value(held['P1 ' .. n] and 1 or 0)
    J2.fields['P2 ' .. n]:set_value(held['P2 ' .. n] and 1 or 0)
  end
end
local function press(who, keys)
  for c in keys:gmatch('.') do
    if DIG[c] then
      for _, n in ipairs(DIG[c]) do held[who .. ' ' .. n] = true end
    else
      held[who .. ' ' .. c] = true
    end
  end
end
local function rbs(a) local v = ram:read_u8(a); return v >= 0x80 and v - 0x100 or v end
local function boxes(base)
  local s = {}
  local st = ram:read_u8(base + 0x7C)
  for i, off in ipairs({0x90, 0x95, 0x9A, 0x9F}) do
    local id = ram:read_u8(base + off)
    local on = (st >> (i - 1)) & 1
    local rx, ry = ram:read_u8(base + off + 3), ram:read_u8(base + off + 4)
    if on == 1 and (rx > 0 or ry > 0) then
      s[#s + 1] = string.format('%d:%d,%d,%d,%d', id, rbs(base + off + 1),
                                rbs(base + off + 2), rx, ry)
    end
  end
  local pid = ram:read_u8(base + 0xA4)
  if pid ~= 0xFF then
    s[#s + 1] = string.format('P:%d,%d,%d,%d', rbs(base + 0xA5), rbs(base + 0xA6),
                              ram:read_u8(base + 0xA7), ram:read_u8(base + 0xA8))
  end
  return table.concat(s, ' ')
end

local f, ctrl, cur, t0, xb = 0, nil, 0, 0, 0
local act1, act2, contact, started, x2, idle1, moved
local function height(base) return ram:read_i16(base + 0x20) end
local function has_attack(base)
  local st = ram:read_u8(base + 0x7C)
  for i, off in ipairs({0x90, 0x9A, 0x9F}) do
    local bit = ({0, 2, 3})[i]
    local id = ram:read_u8(base + off)
    if (st >> bit) & 1 == 1 and id >= 12 and id <= 54 then return true end
  end
  return false
end
local waited = 0
local last_action, last_action2 = nil, nil
local function tick()
  f = f + 1
  if not os.getenv('UMFE_NOE849') then ram:write_u8(0x10E849, 0) end
  ram:write_u8(0x10A83A, 0x60)            -- round clock
  held = {}
  if not ctrl then
    if f % 40 < 20 then held['P1 Right'] = true end
    if f % 40 == 1 then xb = ram:read_u16(P1 + 0x18) end
    if f % 40 == 25 and ram:read_u16(P1 + 0x18) ~= xb then ctrl = f + 60; cur = 1; t0 = ctrl end
    if f > 900 then out:write('NOCONTROL\n'); out:close(); machine:exit() end
    apply(); return
  end
  local e = exps[cur]
  if not e then out:close(); machine:exit(); return end
  local t = f - t0
  if t < -1 then
    -- keep both fighters still and grounded between experiments
    apply(); return
  end
  -- motion experiments (specials) wait until both fighters are back in
  -- their idle state: a super or a knockdown outlasts the 90-frame gap
  if t == -1 and e.seq and waited < 600 and
     ((ram:read_u16(P1 + 0x7C) & 0xFF00) ~= 0x0600 or
      (ram:read_u16(P2 + 0x7C) & 0xFF00) ~= 0x0600 or
      height(P1) ~= 0 or height(P2) ~= 0) then
    waited = waited + 1; t0 = t0 + 1; apply(); return
  end
  if t == -1 then waited = 0 end
  if t == -1 and os.getenv('UMFE_DUMP') then
    local b = {}
    for a = 0, 0x3FF do b[#b + 1] = string.format('%02X', ram:read_u8(0x108000 + a + tonumber(os.getenv('UMFE_DUMP'), 16))) end
    out:write('DUMP ' .. table.concat(b) .. '\n')
  end
  -- UMFE_POKE="off=val,...": bytes written into P1 (+off, hex) before
  -- every experiment (the power gauge/stocks for supers)
  if t == -1 and os.getenv('UMFE_POKE') then
    for off, val in os.getenv('UMFE_POKE'):gmatch('(%x+)=(%x+)') do
      ram:write_u8(P1 + tonumber(off, 16), tonumber(val, 16))
    end
  end
  if t == -1 then
    -- UMFE_X1: P1's start X (default 0x140, mid-stage); the corner tests
    -- put P2 past the right bound (~736), where the game pins it
    local x1 = tonumber(os.getenv('UMFE_X1') or '') or 0x140
    ram:write_u16(P1 + 0x18, x1); ram:write_u16(P2 + 0x18, x1 + e.dist)
    ram:write_u16(0x108238, 103); ram:write_u16(0x108438, 103)
    if not os.getenv('UMFE_NOPOWER') then
      ram:write_u8(0x1081E8, 0xA0); ram:write_u8(0x1081EA, 0x40); ram:write_u8(0x10821F, 8)
    end
    out:write(string.format('EXP %s dist=%d mode=%s keys=%s\n', e.name, e.dist, e.mode, e.keys))
    last_action, last_action2 = nil, nil
    act1, act2, contact, started, moved = nil, nil, nil, nil, nil
    x2 = x1 + e.dist
  end
  local life2 = ram:read_u16(0x108438)
  -- P1: the move, then (once the attack is out) hold up: the first airborne
  -- frame marks the end of the recovery.  Up held earlier turns the input
  -- into a jump, since the arcade reads normals a few frames late.
  if t >= 0 and not started and has_attack(P1) then
    started = t; out:write('START ' .. t .. '\n')
  end
  -- the direction is held longer than the button: the arcade reads the
  -- button a few frames late and would see a released stick otherwise
  local dir = e.keys:match('^%d') or '5'
  if e.seq then dir = '5' end
  local victim = e.mode:sub(1, 6) == 'victim'
  local who = victim and 'P2' or 'P1'
  if victim and t >= 0 then
    local stance = ({victimcr = '2', victimg = '4', victimgc = '1'})[e.mode]
    if stance then press('P1', stance) end
    for _, r in ipairs(e.resp or {}) do
      if t >= r.from and t < r.from + r.n then press('P1', r.keys) end
    end
  end
  if victim or e.mode == 'pose' then
    if e.seq and t >= 0 and t < e.hold then
      local cur_step = e.seq[1]
      for _, st in ipairs(e.seq) do if t >= st.from then cur_step = st end end
      press(who, cur_step.keys)
    elseif not e.seq and t >= 0 and t < e.hold then press(who, e.keys) end
  elseif e.seq and t >= 0 and t < e.hold then
    local cur_step = e.seq[1]
    for _, st in ipairs(e.seq) do if t >= st.from then cur_step = st end end
    press('P1', cur_step.keys)
  elseif e.mode == 'jhit' or e.mode == 'jblock' then
    -- jump attack: neutral jump, then the button on frame 'hold'
    if t >= 0 and t < 3 then press('P1', '8')
    elseif t >= e.hold and t < e.hold + 3 then press('P1', e.keys:gsub('^%d', '')) end
  elseif t >= 0 and t < e.hold then press('P1', e.keys)
  elseif t >= 0 and t < e.hold + 10 and dir ~= '5' and not started then press('P1', dir)
  elseif (started or t >= 40) and t >= e.hold and e.mode ~= 'jump' then press('P1', '8')
  elseif e.mode == 'jump' and t >= e.hold then press('P1', '8') end
  -- P2: guard (back = right, P2 faces left) until contact, then hold up.
  -- crouch guard does not walk the victim out of range; 'blockhigh' stands
  if victim or e.mode == 'pose' then
    -- P2 is the attacker (victim modes) or stays idle (pose)
  elseif e.mode == 'jblock' and not contact then press('P2', '6')
  elseif e.mode == 'block' and not contact then press('P2', '3')
  elseif e.mode == 'blockhigh' and not contact then press('P2', '6')
  elseif e.mode == 'jump' then press('P2', '8')
  elseif contact then press('P2', '8') end
  apply()
  -- closewhiff: the close normal is chosen when the press is read; once
  -- P1's animation leaves the idle pose, move the victim out of reach so
  -- the boxes of the close normal can be logged without a contact.
  if t >= 0 and e.mode == 'closewhiff' then
    local b = boxes(P1)
    if t == 0 then idle1 = b
    elseif not moved and b ~= idle1 then
      moved = t
      ram:write_u16(P2 + 0x18, ram:read_i16(P1 + 0x18) + 230)
      out:write('MOVED ' .. t .. '\n')
    end
  end
  -- P1 action number (+0x72): the specials driver tells a special that
  -- came out from a normal the game read instead of the motion
  if t >= 0 and os.getenv('UMFE_ACTION') then
    local a = ram:read_u16(P1 + 0x72)
    if a ~= last_action then
      out:write(string.format('ACTION %d %04X\n', t, a)); last_action = a
    end
    local a2 = ram:read_u16(P2 + 0x72)
    if a2 ~= last_action2 then
      out:write(string.format('ACTION2 %d %04X\n', t, a2)); last_action2 = a2
    end
  end
  if t >= 0 then
    local p1y, p2y = height(P1), height(P2)
    local p2st = ram:read_u16(P2 + 0x7C)
    out:write(string.format('%d %d %d %04X %d %d %04X %d %04X %04X %d | %s | %s\n', t,
      ram:read_i16(P1 + 0x18), p1y, ram:read_u16(P1 + 0x7C),
      ram:read_i16(P2 + 0x18), p2y, p2st, life2,
      ram:read_u16(P1 + 0x7A), ram:read_u16(P2 + 0x7A), ram:read_u16(P2 + 0x148),
      boxes(P1), boxes(P2)))
    if victim then
      out:write(string.format('V %d %d %d\n', t, ram:read_u16(P1 + 0x148),
                              ram:read_u16(0x108238)))
    end
    -- contact: P2 lost life, or P2's hitstop counter (+0x148) was armed,
    -- which the arcade does on hit and on guard alike.
    local p2x = ram:read_i16(P2 + 0x18)
    if not contact and t > 0 then
      if life2 < 103 then contact = t
      elseif ram:read_u16(P2 + 0x148) > 0 then
        contact = t                       -- victim hitstop counter armed
      end
      if contact then out:write('CONTACT ' .. contact .. '\n') end
    end
    if not act1 and t > e.hold and p1y ~= 0 then act1 = t; out:write('ACT1 ' .. t .. '\n') end
    if not act2 and (contact or e.mode == 'jump') and p2y ~= 0 then act2 = t; out:write('ACT2 ' .. t .. '\n') end
  end
  if t >= e.len or (not victim and e.mode ~= 'pose' and
      act1 and act2 and t > (act1 > act2 and act1 or act2) + 2) or
     ((e.mode == 'whiff' or e.mode == 'closewhiff') and act1 and t > act1 + 2) then
    -- let both land before the next experiment
    cur = cur + 1; t0 = f + 90
  end
end
emu.register_frame_done(tick)

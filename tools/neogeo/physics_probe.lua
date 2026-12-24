-- physics_probe.lua: movement physics of the KOF '98 arcade, frame by frame.
--
-- Env: PHYS_SCRIPT  one experiment per line:
--          name x1 dist len p1keys p2keys [life]
--        keys = comma-separated steps, numpad direction + buttons, '*n' frames
--               (default 2), e.g. 9*3,5*60 or 6*2,5*2,6*20,9*3 ; '-' = nothing
--      PHYS_OUT     log: "EXP name", then one line per frame
--        t p1x p1y p1act p1face p2x p2y p2act p2face p2stop p2life cam
--        (x and y are 16.16 fixed point; y grows upwards)
--      PHYS_DUMP=1  also the 512 bytes of the P1 structure per frame
local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local J1 = machine.ioport.ports[':edge:joy:JOY1']
local J2 = machine.ioport.ports[':edge:joy:JOY2']
local P1, P2 = 0x108100, 0x108300
local out = assert(io.open(os.getenv('PHYS_OUT'), 'w'))
local DUMP = os.getenv('PHYS_DUMP')
local function steps(s)
  local r, at = {}, 0
  if s == '-' then return r end
  for st in s:gmatch('[^,]+') do
    local k, n = st:match('^([^*]+)%*(%d+)$')
    n = tonumber(n) or 2
    r[#r + 1] = {keys = k or st, from = at, to = at + n}
    at = at + n
  end
  return r
end
local exps = {}
for line in io.lines(os.getenv('PHYS_SCRIPT')) do
  local n, x, d, l, a, b, h = line:match('^(%S+) (%S+) (%S+) (%S+) (%S+) (%S+) ?(%d*)')
  if n then
    exps[#exps + 1] = {name = n, x1 = tonumber(x), dist = tonumber(d),
                       len = tonumber(l), p1 = steps(a), p2 = steps(b), life = tonumber(h)}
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
local function press(who, list, t)
  for _, s in ipairs(list) do
    if t >= s.from and t < s.to then
      for c in s.keys:gmatch('.') do
        if DIG[c] then
          for _, n in ipairs(DIG[c]) do held[who .. ' ' .. n] = true end
        else held[who .. ' ' .. c] = true end
      end
    end
  end
end
local function idle(b)
  return (ram:read_u16(b + 0x7C) & 0xFF00) == 0x0600 and ram:read_u32(b + 0x20) == 0
end
local f, cur, t, calm, waited, ctrl, xb = 0, 1, nil, 0, 0, false, 0
local function tick()
  f = f + 1
  ram:write_u8(0x10E849, 0)
  ram:write_u8(0x10A83A, 0x60)            -- round clock
  held = {}
  if not ctrl then
    if f % 40 < 20 then held['P1 Right'] = true end
    if f % 40 == 1 then xb = ram:read_u16(P1 + 0x18) end
    if f % 40 == 25 and ram:read_u16(P1 + 0x18) ~= xb then ctrl = true end
    if f > 900 then out:write('NOCONTROL\n'); out:close(); machine:exit() end
    apply(); return
  end
  local e = exps[cur]
  if not e then out:close(); machine:exit(); return end
  if not t then
    ram:write_u16(0x108238, 103); ram:write_u16(0x108438, 103)
    waited = waited + 1
    calm = (idle(P1) and idle(P2)) and calm + 1 or 0
    apply()
    if calm == 30 then
      ram:write_u16(P1 + 0x18, e.x1); ram:write_u16(P2 + 0x18, e.x1 + e.dist)
    end
    if calm >= 90 or waited > 900 then
      ram:write_u16(P1 + 0x18, e.x1); ram:write_u16(P2 + 0x18, e.x1 + e.dist)
      if e.life then
        ram:write_u16(0x108238, e.life); ram:write_u16(0x108438, e.life)
      end
      out:write('EXP ' .. e.name .. (waited > 900 and ' TIMEOUT' or '') .. '\n')
      t, waited, calm = 0, 0, 0
    end
    return
  end
  press('P1', e.p1, t); press('P2', e.p2, t); apply()
  out:write(string.format('%d %d %d %04X %d %d %d %04X %d %d %d %d\n', t,
    ram:read_i32(P1 + 0x18), ram:read_i32(P1 + 0x20), ram:read_u16(P1 + 0x72),
    ram:read_u8(P1 + 0x31), ram:read_i32(P2 + 0x18), ram:read_i32(P2 + 0x20),
    ram:read_u16(P2 + 0x72), ram:read_u8(P2 + 0x31), ram:read_u16(P2 + 0x148),
    ram:read_u16(0x108438), ram:read_u16(P1 + 0x7C)))
  if DUMP then
    local b = {}
    for a = 0, 0x1FF do b[#b + 1] = string.format('%02X', ram:read_u8(P1 + a)) end
    out:write('D ' .. table.concat(b) .. '\n')
  end
  t = t + 1
  if t > e.len then t = nil; cur = cur + 1 end
end
emu.register_frame_done(tick)

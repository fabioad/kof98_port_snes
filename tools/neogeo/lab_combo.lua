-- lab_combo.lua: tools/neogeo/lab.lua plus the arcade combo counter
-- (0x1084B0/0x1084E5, found by diffing RAM across a two-hit chain), a
-- power pin (LAB_POW) and an optional recording of one experiment
-- (LAB_REC = name, LAB_REC_FILE = path.avi).
-- lab.lua: measure the arcade.  Runs a list of scripted experiments from a
-- round-start savestate and logs one line per frame.
-- Env: LAB_SCRIPT = file with one experiment per line: "name dist steps"
--      steps = comma list of  frame:keys:hold  (keys = numpad dir + ABCD)
--      LAB_OUT = output log
--      LAB_CONTACT_TRACE=1 adds a T row per frame with object handlers,
--        animation pointers, vertical positions, health and combo counter.
--        This is observation only; the normal nine-column/C rows stay intact.
local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local J1 = machine.ioport.ports[':edge:joy:JOY1']
local J2 = machine.ioport.ports[':edge:joy:JOY2']
local P1, P2 = 0x108100, 0x108300
local contact_trace = os.getenv('LAB_CONTACT_TRACE') == '1'
local out = assert(io.open(os.getenv('LAB_OUT'), 'w'))
local exps = {}
for line in io.lines(os.getenv('LAB_SCRIPT')) do
  local name, dist, steps = line:match('^(%S+) (%S+) (%S+)')
  if name then
    local e = {name=name, dist=tonumber(dist), steps={}, len=tonumber(line:match(' len=(%d+)') or '110')}
    for fr, keys, hold in steps:gmatch('(%d+):(%w+):(%d+)') do
      e.steps[#e.steps+1] = {tonumber(fr), keys, tonumber(hold)}
    end
    exps[#exps+1] = e
  end
end
local DIG = {['1']={'P1 Down','P1 Left'}, ['2']={'P1 Down'}, ['3']={'P1 Down','P1 Right'},
  ['4']={'P1 Left'}, ['5']={}, ['6']={'P1 Right'}, ['7']={'P1 Up','P1 Left'}, ['8']={'P1 Up'}, ['9']={'P1 Up','P1 Right'}}
local f, ctrl, cur, t0, xb = 0, nil, 0, 0, 0
local held = {}
local rec = false
local PN = {'Up','Down','Left','Right','A','B','C','D'}
local function apply()
  for _, n in ipairs(PN) do
    J1.fields['P1 '..n]:set_value(held['P1 '..n] and 1 or 0)
    J2.fields['P2 '..n]:set_value(held['P2 '..n] and 1 or 0)
  end
end
local function tick()
  f = f + 1
  ram:write_u8(0x10E849, 0)
  ram:write_u8(0x10A83A, 0x60)            -- round clock
  held = {}
  if not ctrl then
    if f % 40 < 20 then held['P1 Right'] = true end
    if f % 40 == 1 then xb = ram:read_u16(P1+0x18) end
    if f % 40 == 25 and ram:read_u16(P1+0x18) ~= xb then ctrl = f + 60; cur = 1; t0 = ctrl end
    if f > 900 then out:write('NOCONTROL\n'); out:close(); machine:exit() end
    apply(); return
  end
  local e = exps[cur]
  if not e then out:close(); machine:exit(); return end
  local t = f - t0
  if t < -1 then apply(); return end
  if t == -1 then
    local x1 = tonumber(os.getenv('LAB_X1') or '') or 0x140
    ram:write_u16(P1+0x18, x1); ram:write_u16(P2+0x18, x1 + e.dist)
    ram:write_u16(0x108238, 103); ram:write_u16(0x108438, 103)
    for a,v in (os.getenv('LAB_POW') or ''):gmatch('(%x+)=(%x+)') do ram:write_u8(tonumber(a,16), tonumber(v,16)) end
    out:write('EXP '..e.name..' dist='..e.dist..'\n')
    if os.getenv('LAB_REC') == e.name then machine.video:begin_recording(os.getenv('LAB_REC_FILE'), 'avi'); machine.sound:start_recording(os.getenv('LAB_REC_FILE')..'.wav'); rec = true end
  end
  for _, s in ipairs(e.steps) do
    if t >= s[1] and t < s[1] + s[3] then
      local who = s[2]:sub(1, 1) == 'p' and 'P2' or 'P1'
      for c in s[2]:gmatch('[^p]') do
        if DIG[c] then for _, n in ipairs(DIG[c]) do held[(n:gsub('P1', who))] = true end
        else held[who..' '..c] = true end
      end
    end
  end
  apply()
  if t >= 0 then
    out:write(string.format('%d %d %d %04X %d %d %04X %d %d\n', t, ram:read_i16(P1+0x18), ram:read_i16(P1+0x26), ram:read_u16(P1+0x7C),
      ram:read_i16(P2+0x18), ram:read_i16(P2+0x26), ram:read_u16(P2+0x7C), ram:read_u16(0x108438), ram:read_u16(0x108238)))
    out:write(string.format('C %d %d\n', ram:read_u8(0x1084B0), ram:read_u8(0x1084E5)))
      if contact_trace then
      out:write(string.format('T %d %08X %08X %08X %08X %d %d %d %d %d %d\n',
        t, ram:read_u32(P1), ram:read_u32(P2),
        ram:read_u32(P1+0x28), ram:read_u32(P2+0x28),
        ram:read_i16(P1+0x26), ram:read_i16(P2+0x26),
        ram:read_u16(0x108438), ram:read_u8(0x1084B0),
        ram:read_i16(P1+0x18), ram:read_i16(P2+0x18)))
      if os.getenv('LAB_OBJDUMP') then
        -- "1" keeps the historical 0x70-0x8F block; "0x00-0x7F" dumps a range.
        local spec = os.getenv('LAB_OBJDUMP')
        local lo, hi = 0x70, 0x8F
        local a0, a1 = spec:match('^(0x%x+)-(0x%x+)$')
        if a0 then lo, hi = tonumber(a0), tonumber(a1) end
        local q = {}
        for a = lo, hi do q[#q+1] = string.format('%02X', ram:read_u8(P2+a)) end
        out:write('O '..t..' '..table.concat(q, ' ')..'\n')
      end
    end
  end
  if t == 76 and e.name:find('SDM') then ram:write_u8(0x1081E8, 0xA0); ram:write_u8(0x1081EA, 0x40); ram:write_u8(0x10821F, 8) end
  if false then local q='MEM '..t; for a=0x1081DC,0x108250 do q=q..string.format(' %02X',ram:read_u8(a)) end; out:write(q..'\n') end
  if t >= e.len and rec then machine.video:end_recording(); machine.sound:stop_recording(); rec = false end
  if t >= e.len then cur = cur + 1; t0 = f + 70 end
end
emu.register_frame_done(tick)

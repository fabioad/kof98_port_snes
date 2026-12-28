-- Despeja a região :cslot1:maincpu (programa do KOF'98 já decifrado pelo MAME).
-- Env: KOF_PROG = arquivo de saída.
local m = manager.machine
local n = 0
emu.register_frame_done(function()
  n = n + 1
  if n ~= 5 then return end
  local r = m.memory.regions[':cslot1:maincpu']
  local f, t = assert(io.open(os.getenv('KOF_PROG'), 'wb')), {}
  for a = 0, r.size - 1, 2 do
    t[#t + 1] = string.pack('>I2', r:read_u16(a))
    if #t == 4096 then f:write(table.concat(t)); t = {} end
  end
  f:write(table.concat(t)); f:close(); m:exit()
end, 'dump')

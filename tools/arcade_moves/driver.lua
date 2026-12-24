-- Driver genérico: lê o plano (tabela Lua) apontado por KOF_PLAN.
-- plano = { inputs = {{frame, port, field, hold}, ...}, snaps = {frames}, dumps = {frames}, out = dir }
local plan = dofile(os.getenv("KOF_PLAN"))
local ports = manager.machine.ioport.ports
local cpu = manager.machine.devices[":maincpu"].spaces["program"]
local f = 0
local active = {}
local function field(p, n) return ports[p].fields[n] end
local function dump(tag)
  local out = io.open(plan.out .. "/dump_" .. tag .. ".bin", "wb")
  local mod = cpu:read_u16(0x3c0004)
  local parts = {}
  for a = 0, 0x87ff do
    cpu:write_u16(0x3c0000, a)
    local v = cpu:read_u16(0x3c0002)
    parts[#parts + 1] = string.char(v >> 8, v & 255)
  end
  cpu:write_u16(0x3c0004, mod)
  for a = 0x400000, 0x401ffe, 2 do local v = cpu:read_u16(a); parts[#parts + 1] = string.char(v >> 8, v & 255) end
  for a = 0x100000, 0x10fffe, 2 do local v = cpu:read_u16(a); parts[#parts + 1] = string.char(v >> 8, v & 255) end
  -- extra (após a WRAM): REG_LSPCMODE lido (bits 0-2 = contador de auto-animação)
  local m = cpu:read_u16(0x3c0006); parts[#parts + 1] = string.char(m >> 8, m & 255)
  out:write(table.concat(parts)); out:close()
end
-- plan.wramdumps = {quadros}: grava só a WRAM (0x100000-0x10FFFF) em wram_<q>.bin
local wdumps = {}
for _, s in ipairs(plan.wramdumps or {}) do wdumps[s] = true end
local function wram_dump(tag)
  local out = io.open(plan.out .. "/wram_" .. tag .. ".bin", "wb")
  local parts = {}
  for a = 0x100000, 0x10fffe, 2 do local v = cpu:read_u16(a); parts[#parts + 1] = string.char(v >> 8, v & 255) end
  out:write(table.concat(parts)); out:close()
end
-- plan.writelog = {arquivo, de, até, quadro_inicial, quadro_final}: registra
-- "quadro pc endereço dado máscara" de cada escrita do 68k na faixa
local wlog, wtap
local maincpu = manager.machine.devices[":maincpu"]
local function start_writelog()
  local w = plan.writelog
  wlog = io.open(w[1], "w")
  wtap = cpu:install_write_tap(w[2], w[3], "wlog", function(off, data, mask)
    if f >= w[4] and f <= w[5] then
      wlog:write(string.format("%d %06x %06x %04x %04x\n", f, maincpu.state["CURPC"].value, off, data, mask))
    end
    return data end)
end
-- plan.memdumps = {{quadro, de, até, arquivo}}: grava a faixa do espaço do 68k
-- (palavras big-endian) como vista pela CPU naquele quadro
local function mem_dump(m)
  local out = io.open(m[4], "wb")
  local parts = {}
  for a = m[2], m[3], 2 do local v = cpu:read_u16(a); parts[#parts + 1] = string.char(v >> 8, v & 255) end
  out:write(table.concat(parts)); out:close()
end
-- plan.readlog = {arquivo, de, até, quadro_inicial, quadro_final}: registra
-- "quadro pc endereço" de cada leitura do 68k na faixa
local rlog, rtap
local function start_readlog()
  local r = plan.readlog
  rlog = io.open(r[1], "w")
  rtap = cpu:install_read_tap(r[2], r[3], "rlog", function(off, data, mask)
    if f >= r[4] and f <= r[5] then
      rlog:write(string.format("%d %06x %06x %04x\n", f, maincpu.state["CURPC"].value, off, mask))
    end
    return data end)
end
local snaps, dumps = {}, {}
for _, s in ipairs(plan.snaps or {}) do snaps[s] = true end
for _, s in ipairs(plan.dumps or {}) do dumps[s] = true end
local loaded = not plan.load
local stlog
-- Log de som opcional (plan.soundlog = arquivo): comando 68k->Z80 (0x320000)
-- e disparo de canais ADPCM-A do YM2610 (porta B: reg 0x00 key-on,
-- 0x10-0x15/0x18-0x1d endereço inicial em unidades de 256 bytes).
local slog, taps, ymreg, ymB, yaReg, ymA = nil, {}, 0, {}, 0, {}
local function start_soundlog()
  slog = io.open(plan.soundlog, "w")
  local z80io = manager.machine.devices[":audiocpu"].spaces["io"]
  taps[#taps + 1] = cpu:install_write_tap(0x320000, 0x320001, "sndcmd", function(off, data, mask)
    slog:write(string.format("%d cmd %04x %04x\n", f, data, mask)); return data end)
  taps[#taps + 1] = z80io:install_write_tap(0x0000, 0xffff, "ym2610", function(off, data, mask)
    local port = off & 0xff
    if port == 4 then yaReg = data & 0xff
    elseif port == 5 then
      -- porta A: ADPCM-B (reg 0x10 bit 7 = início; 0x12/0x13 início, 0x14/0x15 fim)
      ymA[yaReg] = data & 0xff
      if yaReg == 0x10 and (data & 0x80) ~= 0 then
        local start = ((ymA[0x13] or 0) << 8 | (ymA[0x12] or 0)) << 8
        local stop = ((ymA[0x15] or 0) << 8 | (ymA[0x14] or 0)) << 8
        slog:write(string.format("%d adpcmb chB %06x %06x vol%02x\n", f, start, stop, ymA[0x1b] or 0))
      end
    elseif port == 6 then ymreg = data & 0xff
    elseif port == 7 then
      ymB[ymreg] = data & 0xff
      if ymreg == 0 and (data & 0x80) == 0 then
        for ch = 0, 5 do
          if data & (1 << ch) ~= 0 then
            local start = ((ymB[0x18 + ch] or 0) << 8 | (ymB[0x10 + ch] or 0)) << 8
            local stop = ((ymB[0x28 + ch] or 0) << 8 | (ymB[0x20 + ch] or 0)) << 8
            slog:write(string.format("%d adpcma ch%d %06x %06x vol%02x\n", f, ch, start, stop, ymB[0x08 + ch] or 0))
          end
        end
      end
    end
    return data end)
end
emu.register_frame_done(function()
  if not loaded then
    loaded = true; manager.machine:load(plan.load); return
  end
  if plan.soundlog and not slog then start_soundlog() end
  if plan.writelog and wlog == nil then start_writelog() end
  if plan.readlog and rlog == nil then start_readlog() end
  f = f + 1
  for _, a in ipairs(plan.inputs) do
    if a[1] == f then field(a[2], a[3]):set_value(1); active[#active + 1] = {f + (a[4] or 4), a[2], a[3]} end
  end
  for i = #active, 1, -1 do
    if active[i][1] == f then field(active[i][2], active[i][3]):set_value(0); table.remove(active, i) end
  end
  -- plan.pokes = {{endereço, byte, quadro_inicial, quadro_final}}: força um
  -- byte da RAM do 68k (usado só para escolher o cenário na captura)
  for _, pk in ipairs(plan.pokes or {}) do
    if f >= pk[3] and f <= pk[4] then cpu:write_u8(pk[1], pk[2]) end
  end
  -- plan.statelog = arquivo: a cada quadro grava as estruturas dos lutadores
  -- (0x108100-0x1084FF) e as posições de tela (0x101120-0x10132F), em binário
  if plan.statelog then
    if not stlog then stlog = io.open(plan.statelog, "wb") end
    local t = {}
    for a = 0x108100, 0x1084fe, 2 do local v = cpu:read_u16(a); t[#t + 1] = string.char(v >> 8, v & 255) end
    for a = 0x101120, 0x10132e, 2 do local v = cpu:read_u16(a); t[#t + 1] = string.char(v >> 8, v & 255) end
    stlog:write(table.concat(t))
    if plan.stop == f then stlog:close() end
  end
  if snaps[f] then manager.machine.video:snapshot(); print("snap", f) end
  if plan.save and plan.save[1] == f then manager.machine:save(plan.save[2]); print("save", f) end
  if plan.stop and plan.stop == f then if slog then slog:close() end; manager.machine:exit() end
  if dumps[f] then dump(tostring(f)); print("dump", f) end
  if wdumps[f] then wram_dump(tostring(f)) end
  for _, m in ipairs(plan.memdumps or {}) do if m[1] == f then mem_dump(m) end end
  -- plan.trace = {arquivo, quadro_inicial, quadro_final}: trace do 68k (exige -debug)
  if plan.trace and f == plan.trace[2] then manager.machine.debugger:command("trace " .. plan.trace[1] .. ",maincpu,noloop") end
  if plan.trace and f == plan.trace[3] then manager.machine.debugger:command("trace off,maincpu") end
  if wlog and f == plan.writelog[5] + 1 then wlog:close(); wtap:remove(); wlog = false end
  if rlog and f == plan.readlog[5] + 1 then rlog:close(); rtap:remove(); rlog = false end
end)

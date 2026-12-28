-- hud_probe.lua: grava, quadro a quadro, o vídeo e a RAM da luta do KOF'98 e
-- quem escreve na VRAM, para achar os tiles e o código do HUD e dos letreiros.
-- Env: HP_OUT     pasta de saída
--      HP_LIM     quadros a gravar
--      HP_SCRIPT  arquivo com uma ação por linha:
--                   <quadro>[-<fim>] poke END=VAL [END=VAL...]   (bytes, hex)
--                   <quadro>[-<fim>] key P1 Left|P1 A|...        (segura no intervalo)
--                   <quadro>[-<fim>] edge ...                    (:edge:joy, start etc.)
--      HP_LE      END=VAL: toda leitura desse byte devolve VAL (ex.: 10EBC0=02)
--      HP_INI     só começa a gravar depois desse quadro (HP_LIM conta do início)
--      HP_PNG     n = snapshot a cada n quadros
--      HP_WR      1 = grava escritas em VRAM (quadro pc endereço valor)
-- Saída: vram.bin (0x8800 palavras LE/quadro), pal.bin (0x1000 palavras BE),
--        ram.bin (64 KiB BE), regs.txt, sons.txt, escritas.txt
if HP_JA then return end                -- o reinício do boot roda o script de novo
HP_JA = true
local m = manager.machine
local cpu = m.devices[':maincpu']
local s = cpu.spaces['program']
local out = os.getenv('HP_OUT')
local LIM = tonumber(os.getenv('HP_LIM') or 600)
local PNG = tonumber(os.getenv('HP_PNG') or 0)
local it = {}
for n, i in pairs(m.devices[':spritegen'].items) do it[n:gsub('^0/', '')] = emu.item(i) end
local function open(n) return assert(io.open(out .. '/' .. n, 'wb')) end
local vf, pf, rf, gf, sf = open 'vram.bin', open 'pal.bin', open 'ram.bin', open 'regs.txt', open 'sons.txt'
local fields = {}
for _, p in pairs(m.ioport.ports) do
  for n, fl in pairs(p.fields) do fields[n] = fl end
end
local acts = {}
if os.getenv('HP_SCRIPT') then
  for l in io.lines(os.getenv('HP_SCRIPT')) do
    local a, b, k, rest = l:match('^(%d+)%-?(%d*) (%w+) (.*)$')
    if a then
      local e = {tonumber(a), tonumber(b) or tonumber(a), k, {}}
      if k == 'poke' then
        for x, v in rest:gmatch('(%x+)=(%x+)') do e[4][#e[4] + 1] = {tonumber(x, 16), tonumber(v, 16)} end
      else
        for n in rest:gmatch('[^|]+') do
          assert(fields[n], 'sem campo ' .. n); e[4][#e[4] + 1] = fields[n]
        end
      end
      acts[#acts + 1] = e
    end
  end
end
local f = 0
local INI = tonumber(os.getenv('HP_INI') or 0)
if os.getenv('HP_LE') then
  local a, v = os.getenv('HP_LE'):match('(%x+)=(%x+)')
  a, v = tonumber(a, 16), tonumber(v, 16)
  local par = a & ~1
  HP_T3 = s:install_read_tap(par, par + 1, 'le', function(_, d, mask)
    if a & 1 == 0 then return (d & 0xFF) | v << 8 else return (d & 0xFF00) | v end
  end)
end
HP_T1 = s:install_write_tap(0x320000, 0x320001, 'som', function(_, v, mask)
  if mask & 0xFF00 ~= 0 then sf:write(string.format('%d %02X\n', f + 1, v >> 8 & 0xFF)) end
end)
local wf
if os.getenv('HP_WR') then
  wf = open 'escritas.txt'
  local va, mod = 0, 1
  HP_T2 = s:install_write_tap(0x3C0000, 0x3C0007, 'vram', function(a, v)
    a = a & 6
    if a == 0 then va = v
    elseif a == 4 then mod = v
    elseif a == 2 then
      wf:write(string.format('%d %06X %04X %04X\n', f + 1, cpu.state['CURPC'].value, va, v))
      va = (va & 0x8000) | ((va + mod) & 0x7FFF)
    end
  end)
end
emu.register_frame_done(function()
  f = f + 1
  local on = {}
  for _, e in ipairs(acts) do
    local now = f >= e[1] and f <= e[2]
    if e[3] == 'poke' then
      if now then for _, x in ipairs(e[4]) do s:write_u8(x[1], x[2]) end end
    else
      for _, fl in ipairs(e[4]) do on[fl] = on[fl] or now end
    end
  end
  for fl, v in pairs(on) do fl:set_value(v and 1 or 0) end
  if PNG > 0 and f % PNG == 0 and (PNG > 1 or f > INI) then m.video:snapshot() end
  if f >= LIM and f <= INI then m:exit() end
  if f <= INI then return end
  vf:write(it.m_videoram:read_block(0, 0x8800 * 2))
  pf:write(s:read_range(0x400000, 0x401FFF, 8))
  rf:write(s:read_range(0x100000, 0x10FFFF, 8))
  gf:write(string.format('%d %d %d %d %d\n', f, it.m_auto_animation_counter:read(0),
    it.m_auto_animation_disabled:read(0), it.m_auto_animation_speed:read(0), it.m_fixed_layer_source:read(0)))
  if f >= LIM then
    for _, h in ipairs {vf, pf, rf, gf, sf, wf} do if h then h:close() end end
    m:exit()
  end
end)

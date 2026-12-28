-- ending_probe.lua: grava, quadro a quadro, tudo o que o vídeo do Neo Geo usa
-- para desenhar o ending do KOF'98 (e a RAM e os sons, para achar o código).
-- Rodar com -state no quadro do KO do Omega Rugal; nenhum botão é apertado
-- (A/D pulam a cena).
-- Env: EP_OUT  pasta de saída
--      EP_LIM  quadros a gravar (padrão 2900)
--      EP_POKE bytes forçados a cada quadro, ex. "10A848=0 10A851=1"
--      EP_PNG  1 = snapshot de cada quadro (para conferir o redesenho)
-- Saída: vram.bin (0x8800 palavras LE por quadro), pal.bin (0x1000 palavras BE),
--        ram.bin (64 KiB BE), regs.txt, sons.txt
local m = manager.machine
local s = m.devices[':maincpu'].spaces['program']
local out = os.getenv('EP_OUT')
local LIM = tonumber(os.getenv('EP_LIM') or 2900)
local spr = m.devices[':spritegen']
local it = {}
for n, i in pairs(spr.items) do it[n:gsub('^0/', '')] = emu.item(i) end
local vf = assert(io.open(out .. '/vram.bin', 'wb'))
local pf = assert(io.open(out .. '/pal.bin', 'wb'))
local rf = assert(io.open(out .. '/ram.bin', 'wb'))
local gf = assert(io.open(out .. '/regs.txt', 'w'))
local sf = assert(io.open(out .. '/sons.txt', 'w'))
local poke = {}
for a, v in (os.getenv('EP_POKE') or ''):gmatch('(%x+)=(%x+)') do poke[tonumber(a, 16)] = tonumber(v, 16) end
local f = 0
EP_TAP = s:install_write_tap(0x320000, 0x320001, 'som', function(_, v, mask)
  if mask & 0xFF00 ~= 0 then sf:write(string.format('%d %02X\n', f + 1, v >> 8 & 0xFF)) end
end)
EP_TAP2 = s:install_write_tap(0x3A0000, 0x3A001F, 'latch', function(a, v, mask)
  sf:write(string.format('%d latch %06X\n', f + 1, a))
end)
emu.register_frame_done(function()
  f = f + 1
  if f == 1 then
    for _, p in pairs(m.ioport.ports) do
      for _, fl in pairs(p.fields) do
        if fl.type_class == 'controller' then fl:set_value(0) end
      end
    end
  end
  for a, v in pairs(poke) do s:write_u8(a, v) end
  vf:write(it.m_videoram:read_block(0, 0x8800 * 2))
  pf:write(s:read_range(0x400000, 0x401FFF, 8))
  rf:write(s:read_range(0x100000, 0x10FFFF, 8))
  gf:write(string.format('%d %d %d %d %d %d\n', f, it.m_auto_animation_counter:read(0),
    it.m_auto_animation_disabled:read(0), it.m_auto_animation_speed:read(0),
    it.m_fixed_layer_source:read(0), m.screens[':screen'].frame_number and m.screens[':screen']:frame_number() or 0))
  if os.getenv('EP_PNG') == '1' then m.video:snapshot() end
  if f >= LIM then
    for _, h in ipairs { vf, pf, rf, gf, sf } do h:close() end
    m:exit()
  end
end)

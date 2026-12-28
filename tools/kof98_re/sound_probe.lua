-- sound_probe.lua: toca no MAME cada código de som pedido, com o jogo mudo, e
-- grava o instante de cada um (o áudio sai por -wavwrite; o tempo da máquina é
-- o tempo do WAV, por isso não se usa estado salvo).
-- Env: SP_CODES arquivo com um código hex por linha; SP_OUT "código segundo"
local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local out = assert(io.open(os.getenv('SP_OUT'), 'w'))
local GAP = tonumber(os.getenv('SP_GAP') or 240)
local codes = {}
for l in io.lines(os.getenv('SP_CODES')) do codes[#codes + 1] = tonumber(l, 16) end
local f, k = 0, 0
local q = {}                      -- bytes a mandar ao driver, um por quadro
local function play(code)
  q[#q + 1] = code >> 8; q[#q + 1] = code & 0xFF
end
emu.register_frame_done(function()
  f = f + 1
  if f < 1500 then return end
  ram:write_u8(0x10D939, ram:read_u8(0x10D938))      -- descarta os sons do jogo
  if q[1] then local b = table.remove(q, 1); if b > 0 then ram:write_u8(0x320000, b) end end
  if f == 1500 then                       -- reinicia o driver e o destrava
    for c in (os.getenv('SP_STOP') or '0A2C'):gmatch('%x+') do play(tonumber(c, 16)) end
  end
  if f >= 1700 and (f - 1700) % GAP == 0 then
    k = k + 1
    if not codes[k] then out:write('END\n'); out:close(); machine:exit(); return end
    out:write(string.format('%04X %.5f\n', codes[k], machine.time:as_double()))
    play(codes[k])
  end
end)

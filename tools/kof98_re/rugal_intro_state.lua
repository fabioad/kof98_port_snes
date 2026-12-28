-- rugal_intro_state.lua: cria o save state "intro", logo antes da cena que o
-- KOF'98 mostra antes da luta contra o Omega Rugal. Rodar com -state no quadro
-- do KO do ending1 (work/kof98_re/ending/st). A cena só passa depois de seis
-- times vencidos e uma vez por partida; o estado já é da luta contra o Omega,
-- então no 1º quadro ele é levado de volta a cinco vitórias e um rival comum.
-- Sem apertar nada: tela de vitória, continue, mapa e VS passam sozinhos.
local m = manager.machine
local s = m.devices[':maincpu'].spaces['program']
local volta = {
  [0x10A7EB] = 0x07,                                                      -- rival vencido
  [0x10A796] = 0x00, [0x10A797] = 0x00, [0x10A798] = 0x04, [0x10A799] = 0x71, -- times vencidos (bits)
  [0x10EBE6] = 0x0C,                                                      -- bit 5: cena já vista
  [0x10EBE7] = 0x00,
}
local f, salvo = 0, false
emu.register_frame_done(function()
  f = f + 1
  if f == 1 then
    for _, p in pairs(m.ioport.ports) do
      for _, fl in pairs(p.fields) do
        if fl.type_class == 'controller' then fl:set_value(0) end
      end
    end
    for a, v in pairs(volta) do s:write_u8(a, v) end
  end
  local d = s:read_u32(0x108500)                -- rotina do diretor
  if d == 0x2B536 and not salvo then m:save('intro'); salvo = true end
  if d == 0x868E8 or f > 12000 then m:exit() end
end)

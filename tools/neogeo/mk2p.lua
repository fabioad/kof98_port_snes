-- From a 1P round-start state: coin, P2 joins, both mash A through the
-- selects; saves "2p_<name>" once the 2P round clock runs.
local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local ports = machine.ioport.ports
local J1, J2, ST, AC = ports[':edge:joy:JOY1'], ports[':edge:joy:JOY2'], ports[':edge:joy:START'], ports[':AUDIO_COIN']
local f, done = 0, nil
emu.register_frame_done(function()
  f = f + 1
  for _, n in ipairs({'Coin 1', 'Coin 2'}) do AC.fields[n]:set_value((f >= 10 and f < 130 and f % 20 < 6) and 1 or 0) end
  ST.fields['2 Players Start']:set_value((f > 100 and f < 900 and ram:read_u8(0x10B094) ~= 0 and f % 30 < 6) and 1 or 0)
  local mash = f > 500 and not done and f % 40 < 4
  J1.fields['P1 A']:set_value(mash and 1 or 0)
  J2.fields['P2 A']:set_value(mash and 1 or 0)
  if not done and f > 900 and ram:read_u8(0x10B094) ~= 0 and ram:read_u8(0x10A83A) < 0x60 then done = f end
  if done and f == done + 60 then machine:save('2p_' .. os.getenv('LAB_NAME')) end
  if done and f == done + 90 then print('SAVED', os.getenv('LAB_NAME'), f); machine:exit() end
  if f > 4000 then print('FAIL', os.getenv('LAB_NAME')); machine:exit() end
end)

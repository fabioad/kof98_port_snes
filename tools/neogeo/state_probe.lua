-- Read active P1 from a loaded round, without injecting inputs.
local ram = manager.machine.devices[':maincpu'].spaces['program']
local frames, stable, previous = 0, 0, nil
emu.register_frame_done(function()
  frames = frames + 1
  local cid = ram:read_u16(0x108282)
  local x = ram:read_u16(0x108118)
  local health = ram:read_u16(0x108438)
  if frames > 20 and cid <= 0xff and x > 0 and x < 2048 and health > 0 and health <= 103 then
    stable = cid == previous and stable + 1 or 1
    previous = cid
    if stable >= 12 then
      print(('AUDIT p1cid=%d x=%d'):format(cid, x))
      manager.machine:exit()
    end
  else
    stable, previous = 0, nil
  end
  if frames > 450 then manager.machine:exit() end
end, 'frame')

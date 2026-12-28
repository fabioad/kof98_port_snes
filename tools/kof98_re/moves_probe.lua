-- moves_probe.lua: executa golpes do KOF'98 no MAME e grava cada quadro.
--
-- Em vez de fazer o movimento no direcional, o bit do comando reconhecido
-- (0x10DA4A+) e o botão que o completou (0x10E7DF+2i) são forçados na leitura
-- até o golpe sair; assim todo golpe da lista de comandos é alcançável.
--
-- Env: KP_SCRIPT  uma experiência por linha, campos separados por ';':
--        nome;ex;sdm;ar;dist;modo;entradas
--        modo      whiff | hit | gs (defesa em pé) | gc (defesa agachado) | air |
--                  rDBtt (rival aperta direção D + botão B no quadro tt) | wall (canto)
--        entradas  etapas separadas por '>': cI:BB (comando I, botões BB hex)
--                  pTECLAS (aperta) kTECLAS (aperta repetido) hTECLAS (segura)
--      KP_E6      bits ligados em P1+$E6 antes do golpe (2 = Shadow do Heavy D!)
--      KP_SND     se definido, grava só os sons (S quadro código) em vez dos quadros
--      KP_OUT     arquivo de saída     KP_READY  nome do estado pronto
-- Saída por quadro: ver a função row().
local machine = manager.machine
local ram = machine.devices[':maincpu'].spaces['program']
local J1 = machine.ioport.ports[':edge:joy:JOY1']
local J2 = machine.ioport.ports[':edge:joy:JOY2']
local P1, P2, A6, A3 = 0x108100, 0x108300, 0x10DA46, 0x10E770
local out = assert(io.open(os.getenv('KP_OUT'), 'w'))
local READY = os.getenv('KP_READY')
local ALT = tonumber(os.getenv('KP_ALT') or 40)   -- altura mínima do golpe no pulo (Chang pula só 38 px)
local E6 = tonumber(os.getenv('KP_E6') or 0)
local exps = {}
for l in io.lines(os.getenv('KP_SCRIPT')) do
  local n, ex, sdm, air, dist, mode, ins = l:match('^([^;]*);(%d);(%d);(%d);(-?%d+);(%w+);(.*)$')
  if n then
    local e = {name = n, ex = tonumber(ex), sdm = tonumber(sdm), air = tonumber(air),
               dist = tonumber(dist), mode = mode, st = {}}
    for s in ins:gmatch('[^>]+') do
      local body, acts = s:match('^([^@]*)@?(.*)$')
      local i, b = body:match('^c(%d+):(%x+)$')
      local st = i and {cmd = tonumber(i), btn = tonumber(b, 16)} or
        {how = body:sub(1, 1), keys = body:sub(2)}
      st.acts = {}
      for x in acts:gmatch('%x+') do st.acts[tonumber(x, 16)] = true end
      e.st[#e.st + 1] = st
    end
    exps[#exps + 1] = e
  end
end
local r8, r16, r32 = function(a) return ram:read_u8(a) end,
  function(a) return ram:read_u16(a) end, function(a) return ram:read_u32(a) end
local i16 = function(a) return ram:read_i16(a) end

-- entradas forçadas
local inj = nil
local function force(offset, data, mask)
  if not inj then return end
  local hit = false
  local ca = A6 + 4 + (inj.cmd >> 2)
  local ba = A3 + 0x6F + 2 * inj.cmd
  if offset == (ca & ~1) then
    local bit = 1 << ((inj.cmd & 3) * 2)
    data = data | ((ca & 1) == 1 and bit or bit << 8); hit = true
  end
  if offset == (ba & ~1) then
    data = (ba & 1) == 1 and ((data & 0xFF00) | inj.btn) or ((data & 0xFF) | inj.btn << 8)
    hit = true
  end
  if hit then return data end
end
tap1 = ram:install_read_tap(A6 + 4, A6 + 9, 'cmd', force)
tap2 = ram:install_read_tap(0x10E7DE, 0x10E7DE + 0x31, 'btn', force)

-- modo whiff: o rival fica sem caixas vulneráveis
local ghost = false
tap3 = ram:install_read_tap(0x10837C, 0x10837D, 'ghost', function(o, d, m)
  if ghost then return d & 0xF0FF end
end)

local DIG = {['1'] = {'Down', 'Left'}, ['2'] = {'Down'}, ['3'] = {'Down', 'Right'},
  ['4'] = {'Left'}, ['5'] = {}, ['6'] = {'Right'}, ['7'] = {'Up', 'Left'},
  ['8'] = {'Up'}, ['9'] = {'Up', 'Right'}}
local PN, held = {'Up', 'Down', 'Left', 'Right', 'A', 'B', 'C', 'D'}, {}
local function press(who, keys)
  for c in keys:gmatch('.') do
    if DIG[c] then for _, n in ipairs(DIG[c]) do held[who .. ' ' .. n] = true end
    else held[who .. ' ' .. c] = true end
  end
end
local function apply()
  for _, n in ipairs(PN) do
    J1.fields['P1 ' .. n]:set_value(held['P1 ' .. n] and 1 or 0)
    J2.fields['P2 ' .. n]:set_value(held['P2 ' .. n] and 1 or 0)
  end
end
local function hex(a, n)
  local t = {}
  for i = 0, n - 1 do t[#t + 1] = string.format('%02X', r8(a + i)) end
  return table.concat(t)
end
local function boxes(b)
  local st, s = r8(b + 0x7C), {}
  for i = 0, 3 do
    if (st >> i) & 1 == 1 then s[#s + 1] = hex(b + 0x90 + 5 * i, 5) end
  end
  return table.concat(s, ',')
end
-- lista encadeada a partir de 0x100100; próximo = word em +4 (0x33D0, 0x3434)
local base = {}            -- objetos que já existiam antes do golpe (placar, sombras)
local function objs()
  local own, s, n = {[P1] = true, [P2] = false}, {}, 0
  local list, a = {}, 0x100000 | r16(0x100104)
  while a ~= 0x10FFFF and a ~= 0x100100 and n < 80 do
    list[#list + 1] = a; n = n + 1
    a = 0x100000 | r16(a + 4)
  end
  for _ = 1, 3 do
    for _, o in ipairs(list) do
      if own[o] == nil and own[r32(o + 0x84) & 0xFFFFFF] then own[o] = true end
    end
  end
  local hot = false
  for _, o in ipairs(list) do
    if own[o] and o ~= P1 and o ~= P2 and base[o] ~= r16(o + 0x70) then
      if r8(o + 0x7C) & 15 ~= 0 then hot = true end
      s[#s + 1] = string.format('%X:%X:%X:%X:%d:%02X%02X%02X:%d,%d:%s:%X', o, r32(o), r16(o + 0x70),
        r16(o + 0x72), r16(o + 0x80), r8(o + 0x7C), r8(o + 0x7D), r8(o + 0x7E),
        i16(o + 0x18), i16(o + 0x20), boxes(o), r8(o + 0xEF))
    end
  end
  return s, hot, list
end
-- KP_SND: em vez dos quadros, só os sons pedidos: "S <quadro> <código do som>"
local SND, now = os.getenv('KP_SND'), 0
if SND then
  tap4 = ram:install_write_tap(0x10D940, 0x10DA3F, 'snd', function(o, d, m)
    if m == 0xFFFF then out:write(string.format('S %d %04X\n', now, d)) end
  end)
end
local function row(t, ob)
  if SND then return end
  -- t fase ação elem 7C7D7E x y vida barra EF caixas empurrão E0-E6 | rival | objetos
  out:write(string.format('%d %X %X %d %02X%02X%02X %d %d %d %d %X %s %s %s|%X %X %d %d %d %d %d %d %02X%02X%02X %d %s|%s\n',
    t, r32(P1), r16(P1 + 0x72), r16(P1 + 0x80), r8(P1 + 0x7C), r8(P1 + 0x7D), r8(P1 + 0x7E),
    i16(P1 + 0x18), i16(P1 + 0x20), r16(P1 + 0x138), r16(P1 + 0xE8), r8(P1 + 0xEF),
    boxes(P1), hex(P1 + 0xA4, 5), hex(P1 + 0xE0, 7),
    r32(P2), r16(P2 + 0x72), i16(P2 + 0x18), i16(P2 + 0x20), r16(P2 + 0x138),
    r16(P2 + 0x13E), r16(P2 + 0x146), r16(P2 + 0x148), r8(P2 + 0x7C), r8(P2 + 0x7D),
    r8(P2 + 0x7E), r8(P1 + 0x1B0), hex(P2 + 0xE0, 4), table.concat(ob, ' ')))
end

local f, mode, cur, t, xb, wait = 0, 'boot', 0, 0, 0, 0
local idle = {}
local stage, since, ef0, act0, done, left, guard
local function isidle(p)
  local a = r32(p)
  return (a >= 0x13A00 and a < 0x13C40) and i16(p + 0x20) == 0
end
-- o rival defende segurando a direção: andando, agachado ou em guarda já conta
local function isfree(p)
  local a = r32(p)
  return a >= 0x13A00 and a < 0x15000 and i16(p + 0x20) == 0
end
local function tick()
  f = f + 1
  held = {}
  ram:write_u8(0x10A83A, 0x60)      -- relógio da luta
  if mode == 'boot' then
    if f % 40 < 20 then held['P1 Right'] = true end
    if f % 40 == 1 then xb = r16(P1 + 0x18) end
    if f % 40 == 25 and r16(P1 + 0x18) ~= xb then mode, wait = 'settle', 50 end
    if f > 1500 then out:write('NOCONTROL\n'); out:close(); machine:exit() end
  elseif mode == 'settle' then
    wait = wait - 1
    if wait == 20 then ram:write_u16(P1 + 0x18, 0x140); ram:write_u16(P2 + 0x18, 0x1A0) end
    if wait == 0 then machine:save(READY); mode, wait = 'next', 6 end
  elseif mode == 'next' then
    wait = wait - 1
    if wait == 0 then
      cur = cur + 1
      if not exps[cur] then out:write('END\n'); out:close(); machine:exit(); return end
      inj = nil; machine:load(READY); mode, wait = 'loaded', 4
    end
  elseif mode == 'loaded' then
    wait = wait - 1
    if wait == 2 then
      local e = exps[cur]
      ghost = e.mode == 'whiff'
      local x1 = e.mode == 'wall' and r16(0x10B084) + 0x40 or 0x140
      ram:write_u16(P1 + 0x18, x1); ram:write_u16(P2 + 0x18, x1 + e.dist)
      ram:write_u8(P1 + 0x1D6, e.ex)
      ram:write_u16(P1 + 0x138, 60)     -- para enxergar recuperação de vida
      ram:write_u8(P1 + 0x1D5, 0); ram:write_u8(P1 + 0x1E3, 3)
      if e.sdm >= 1 then ram:write_u8(P1 + 0xE0, r8(P1 + 0xE0) | 0x10) end
      if E6 > 0 then ram:write_u8(P1 + 0xE6, r8(P1 + 0xE6) | E6) end
    end
    if wait == 0 then
      local e = exps[cur]
      base = {}
      local _, _, li = objs()
      for _, o in ipairs(li) do base[o] = r16(o + 0x70) end
      out:write(string.format('EXP %s;%d;%d;%d;%d;%s\n', e.name, e.ex, e.sdm, e.air, e.dist, e.mode))
      mode, t, stage, since, done, left, guard = 'run', 0, 1, 0, 0, false, false
      now = 0
      ef0, act0 = r8(P1 + 0xEF), r16(P1 + 0x72)
    end
  end
  if mode == 'run' then
    local e = exps[cur]
    if e.sdm == 2 or e.sdm == 1 and not left then     -- 2: MAX até o fim
      ram:write_u8(P1 + 0xE0, r8(P1 + 0xE0) | 0x10) end
    local h = i16(P1 + 0x20)
    local ready = true
    if e.air > 0 and stage == 1 then
      local k, down = e.air % 4, e.air > 4
      if t < (k == 3 and 2 or 6) then press('P1', k == 2 and '9' or k == 3 and '9' or '8') end
      ready = h >= (k == 3 and 16 or ALT) and (not down or ram:read_i32(P1 + 0x58) < 0)
    end
    if e.mode == 'air' then
      if t < 6 then press('P2', '8') end
      if e.air == 0 and stage == 1 then ready = t > 14 end
    end
    if e.mode:sub(1, 2) == 'r9' then ready = t >= tonumber(e.mode:sub(4)) end
    -- P1: passa de etapa quando o golpe sai / muda o acerto ou a ação
    local s = e.st[stage]
    if s then
      local ph = r32(P1)
      if stage == 1 then
        if (ph >= 0x3B000 and ph < 0x90000) or
           (not s.cmd and since > (s.how == 'q' and 14 or 6)) then stage, since = 2, 0; left = true
          ef0, act0 = r8(P1 + 0xEF), r16(P1 + 0x72) end
      elseif since > 2 and (next(s.acts) and s.acts[r16(P1 + 0x72)] or
             not next(s.acts) and r8(P1 + 0xEF) ~= ef0) then
        stage, since = stage + 1, 0; ef0 = r8(P1 + 0xEF)
      end
      s = e.st[stage]
    end
    inj = nil
    if s and ready then
      since = since + 1
      if s.cmd then inj = s
      elseif s.how == 'q' then if since > 8 then press('P1', s.keys) else press('P1', s.keys:sub(1, 1)) end
      elseif s.how == 'p' then if since <= 6 then press('P1', s.keys) end
      elseif s.how == 'k' then      -- direção segurada, botão repetido
        press('P1', (s.keys:gsub('%a', '')))
        if since % 4 < 2 then press('P1', s.keys) end
      elseif s.how == 'h' then press('P1', s.keys) end
    end
    -- a defesa começa quando o golpe sai (antes disso o rival andaria para trás)
    local out1 = r16(P1 + 0x72) >= 0x50 or (r32(P1) >= 0x3B000 and r32(P1) < 0x90000)
    if out1 then guard = true end
    if e.mode == 'gs' and guard then press('P2', '6')
    elseif e.mode == 'gc' and t > 0 then press('P2', '3') end
    local rd, rb, rt = e.mode:match('^r(%d)(%a)(%d+)$')
    if rd then
      rt = tonumber(rt)
      if rd == '9' then      -- pulo do rival; P1 começa no quadro tt
        if t < 5 then press('P2', '7') elseif t >= 20 and t < 25 then press('P2', rb) end
      else
        if t >= rt - 3 and t < rt + 6 then press('P2', rd) end
        if t >= rt and t < rt + 5 then press('P2', rb) end
      end
    end
    if e.mode == 'wall' then
      if t < 6 then press('P1', '7') elseif t > 12 and t < 60 then press('P1', '9') end
      if t > 40 then stage = 2 end
    end
    local o, hot = objs()
    row(t, o)
    t = t + 1; now = t
    if t > 14 and stage > 1 and isidle(P1) and isfree(P2) and not hot then done = done + 1
    else done = 0 end
    if (done >= 2 and #o == 0) or done >= 30 or t > 520 or (stage == 1 and t > 90) then
      out:write(string.format('FIM %d %s\n', t, stage == 1 and 'NAOSAIU' or 'ok'))
      inj = nil; mode, wait = 'next', 1
    end
  end
  apply()
end
emu.register_frame_done(tick)

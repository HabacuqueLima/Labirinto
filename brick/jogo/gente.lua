-- Pessoas, cachorros e gatos da rua, sempre em movimento.
local U, C, T, D, BALOES = require 'util', require 'carga', require 'tela', require 'dados.gente', require('dados.baloes').BALOES
local g, sin, cos, abs, max, min, floor, ale = love.graphics, math.sin, math.cos, math.abs, math.max, math.min, math.floor, U.ale
local APONTAM = 15 -- quantas pessoas mostram o caminho em cada partida; as outras não apontam
local X, partes, nomes, bichos, fixos = {}, {}, {}, {}, 0
local function bicho(o) o.voz = -9e9; o.perto = false; bichos[#bichos + 1] = o return o end
local function grupo(x, y) local m, q = -1, 70 for i, b in ipairs(BALOES) do local k = math.sqrt((b.x - x) ^ 2 + ((b.y - y + 75) * .7) ^ 2) if k < q then q, m = k, i end end return m end
function X.abre()
  for n in pairs(D.GENTE) do local l, c = n:match 'l(%d+)%-c(%d+)' if tonumber(l) <= 3 and tonumber(c) <= 8 then nomes[#nomes + 1] = n end end table.sort(nomes)
  for _, n in ipairs(nomes) do local l, c = n:match 'l(%d+)%-c(%d+)'; local lista = { n = 'gente/' .. n .. '.png', x = (tonumber(c) - 1) * 1000, y = (tonumber(l) - 1) * 2000 }; partes[n] = lista
    for i, q in ipairs(D.GENTE[n]) do
      local x, y, tipo = q[5], q[6], q[9]; local o = { q = g.newQuad(q[1], q[2], q[3], q[4], C.GENTE[1], C.GENTE[2]), w = q[3], h = q[4], x = x, y = y, px = q[7], py = q[8], tipo = tipo:sub(1, 1), f = ale(x, y) * 40, rit = .8 + ale(y, x) * .6, balao = -1 }
      if o.tipo == 'c' or o.tipo == 'g' then o.r = tonumber(tipo:sub(2)); bicho(o)
      else
        if o.tipo == 'a' then o.braco = tipo:sub(2, 2); o.desenho = tonumber(tipo:sub(3)); o.tipo = 'p' end
        o.olha = o.desenho or tonumber(tipo:sub(2):match '^%-?%d+') or 0; if tipo:sub(-1) == 'b' then o.balao = grupo(x, y) end
        if o.olha ~= 0 and ale(x + 3, y + 7) < (o.tipo == 'k' and .6 or .45) then o.passeia = 15 + ale(y + 5, x) * 13 end
      end
      lista[i] = o
    end
  end
  fixos = #bichos
end
function X.monta(vaos, telhado, guia, semente)
  for i = #bichos, fixos + 1, -1 do bichos[i] = nil end
  for _, l in ipairs { D.GATOS, telhado } do for _, q in ipairs(l) do bicho { tipo = 'g', r = q[1], x = q[2] } end end
  local quem, livres, sim = {}, {}, {}
  local function vaga(o) o.fora = false for _, v in ipairs(vaos) do if abs(o.x - v.x) < v.vao and (not o.r and o.y > v.y - 60 and o.y < v.y + 40 or o.r and o.r == v.r and o.y) then o.fora = true end end end -- quem está na frente de uma cena dá lugar a ela
  for _, n in ipairs(nomes) do for _, o in ipairs(partes[n]) do vaga(o) if o.braco then quem[#quem + 1] = o if o.braco == 'n' and not o.fora then livres[#livres + 1] = o end end end end
  for _, o in ipairs(bichos) do vaga(o) end
  local n, pes = semente % 9973, {} -- sorteia quem aponta, de modo a ficarem espalhados
  while #sim < APONTAM and #livres > 0 do
    local m, mq for _ = 1, 6 do n = n + 1; local i, q = floor(ale(n, 7) * #livres) + 1, 1e9 for _, o in ipairs(sim) do q = min(q, math.sqrt((o.x - livres[i].x) ^ 2 + (o.y - livres[i].y) ^ 2)) end if not m or q > mq then m, mq = i, q end end
    sim[#sim + 1] = table.remove(livres, m)
  end
  for _, o in ipairs(sim) do pes[o.x .. '_' .. o.y] = true end
  for _, o in ipairs(quem) do local aponta, braco, lado = pes[o.x .. '_' .. o.y], 'n', nil if aponta then braco, lado = guia(o.x, o.y) end if braco ~= o.braco then o.fora = true elseif aponta then o.vira = lado * o.desenho end o.parado = aponta end
  X.apontam = sim
end
function X.chama(r, x, agora) -- bichos que a menina acabou de alcançar respondem uma vez por passagem
  local caes, gatos = 0, 0
  for _, c in ipairs(bichos) do if not c.fora then local perto = c.r == r and abs(c.x - x) < 85 if perto and not c.perto and agora - c.voz > 2500 then c.voz = agora if c.tipo == 'c' then caes = caes + 1 else gatos = gatos + 1 end end c.perto = perto end end
  return caes, gatos
end
local function um(o, img, ms, t, soltos)
  local u, giro, dx, dy, alto, vira = t * o.rit + o.f, 0, 0, 0, 1, 1
  if o.parado then vira = o.vira
  elseif o.tipo == 'm' then local c = t * 4.76 / 2 + o.f; giro = sin(c) * .065; dx = sin(c) * 2.5; alto = 1 + sin(c * 2) * .022 -- músico balança no compasso da valsa
  elseif o.tipo == 'c' then local b = (ms - o.voz) / 1000; alto = 1 + sin(u * 3) * .03; giro = sin(u * 1.3) * .03 if b >= 0 and b < .6 then dy = -abs(sin(b * 10.5)) * 8; giro = -sin(b * 21) * .05 end
  elseif o.tipo == 'g' then local b = (ms - o.voz) / 700; alto = 1 + sin(u * 1.7) * .025; giro = sin(u * .8) * .05 if b >= 0 and b < 1 then alto = alto + sin(b * math.pi) * .2 end
  elseif o.balao > 0 and not soltos[o.balao] then giro = sin(u * 1.15) * .017 + sin(u * .47) * .008; dx = sin(u * .47) * 1.4; alto = 1 + sin(u * 1.9) * .011
  else
    local crianca = o.tipo == 'k'
    if o.passeia then -- dá uns passos, para, vira-se e volta
      local w = u * (crianca and .75 or .5); local v = sin(w) * 1.7; local anda = abs(v) < 1 and cos(v * math.pi / 2) or 0; dx = o.passeia * sin(max(-1, min(1, v)) * math.pi / 2); vira = max(-1, min(1, cos(w) * 20)) * o.olha
      local p = u * (crianca and 9 or 6.5); dy = -abs(sin(p)) * 3.4 * anda; giro = sin(p) * .045 * anda + sin(u * 1.3) * .02
    else giro = sin(u * 1.35) * .036 + sin(u * .53) * .018; dx = sin(u * .53) * 4; alto = 1 + sin(u * 2.3) * .02 if o.olha ~= 0 then vira = max(-1, min(1, (sin(u * .31) + .45) * 26)) end end
    if crianca then dy = dy - max(0, sin(u * 3.2) - .4) * 15 * (o.passeia and .5 or 1) else alto = alto + max(0, sin(u * .9 + 2) - .93) * .5 end
  end
  if vira > -.12 and vira < .12 then vira = vira < 0 and -.12 or .12 end
  g.draw(img, o.q, o.x + dx, o.y + dy, giro, vira, alto, o.px, o.py)
end
function X.desenha(ms, soltos)
  U.imagens() T.programa 'LISO'; local t, x0, y0, x1, y1 = ms / 1000, T.x0, T.y0, T.x1, T.y1
  for _, n in ipairs(nomes) do local l = partes[n]
    if l.x < x1 + T.mx1 and l.x + 1000 > x0 - T.mx0 and l.y < y1 + T.my1 and l.y + 2000 > y0 - T.my0 then
      local img, chegou = C.pega(l.n)
      if img then
        U.tinta(min(1, max(.05, (ms - chegou) / 250)))
        for _, o in ipairs(l) do if not o.fora and o.x - o.w - 30 < x1 and o.x + o.w + 30 > x0 and o.y - o.py < y1 and o.y + 20 > y0 then um(o, img, ms, t, soltos) end end
      end
    end
  end
end
return X

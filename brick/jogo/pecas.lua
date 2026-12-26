-- Escadas, bloqueios, muros e portas da partida, por cima da imagem da cidade e atrás das pessoas.
local U, C, T, D = require 'util', require 'carga', require 'tela', require('dados.pecas').PECAS
local g, floor, max, min, ale = love.graphics, math.floor, math.max, math.min, U.ale
local X, pecas, obras = {}, {}, {}
local folha, mini, quads, quadsMini
function X.abre()
  folha, mini, quads, quadsMini = C.fixa 'pecas.png', C.fixa 'pecas-mini.png', {}, {}
  for _, l in pairs(D) do for _, f in ipairs(l) do quads[f] = g.newQuad(f[1], f[2], f[3], f[4], folha:getDimensions()); quadsMini[f] = g.newQuad(f[1] / 4, f[2] / 4, f[3] / 4, f[4] / 4, mini:getDimensions()) end end
end
function X.monta(M, alt, feitas)
  obras, pecas = feitas, {}
  local function poe(nome, x, y, o, v) local l = D[nome]; o.f = l[(v or 0) % #l + 1]; o.x = x; o.y = y; o.luz = o.luz or .9; pecas[#pecas + 1] = o end
  local function dois(nome, c, r) local n = r * 16 + c poe(nome .. 'E', (c + 1) * 500, alt[n] - 8, { n = n, tipo = nome, lado = -1, luz = .7 }) poe(nome .. 'D', (c + 1) * 500, alt[n + 1] - 8, { n = n, tipo = nome, lado = 1, luz = .7 }) end
  for _, e in ipairs(M.escadas) do local c, r, pe, topo = unpack(e); local y = alt[r * 16 + c]; poe((pe == topo and 'm' or 'l') .. (y - alt[(r - 1) * 16 + c]), pe, y, { vira = topo < pe }, c * 7 + r * 3) end
  for _, q in ipairs(M.grades) do dois(q[3] == 1 and 'grade' or 'cavalete', q[1], q[2]) end
  for _, q in ipairs(M.muros) do dois('cacos', q[1], q[2]) dois('muro', q[1], q[2]) end
  for i, q in ipairs(M.portas) do local n = q[2] * 16 + q[1] for _, t in ipairs { 'aberta', 'porta' } do poe(t .. (i - 1), (q[1] + 1) * 500, alt[n] - 6, { n = n, tipo = t, luz = .5 }) end end
end
local function visto(p, b) -- quanto da peça aparece b segundos depois de a porta abrir ou o muro ser atingido
  local t = p.tipo
  if t == 'porta' then return b < 0 and 1 or max(0, 1 - b / .45) elseif t == 'aberta' then return b < 0 and 0 or min(1, b / .3) elseif t == 'cacos' then return b < .35 and 0 or min(1, (b - .35) / .3) elseif t == 'muro' then return b < 0 and 1 or 0 end
  return 1
end
local function queda(p, b) -- cada metade do muro tomba para dentro do vão e se desfaz
  local f = p.f; local q, l = min(1, b / .6), p.lado; local a, px, op = -l * q * q * 1.5, l * 34, max(0, 1 - max(0, b - .5) / .3)
  if op > 0 then T.programa 'PECA' g.setColor(p.luz, 1, 1, op) g.draw(folha, quads[f], p.x + px, p.y, a, 1, 1, f[5] + px, f[6]) end
  if l < 0 then return end
  T.programa 'LISO'
  for k = 0, 15 do local v, u = ale(k, p.n), ale(p.n, k + 3); local dx, dy = (v - .5) * 100 + (v - .5) * 190 * b, -60 * u - 190 * u * b + 520 * b * b
    if dy <= 4 then g.push() g.translate(p.x + dx, p.y + dy) g.rotate(b * 9 * (v - .5)) g.setColor(U.cor '#2b1b15') g.rectangle('fill', -9, -6, 18, 12) g.setColor(U.cor(k % 3 > 0 and '#b5603c' or '#e0cfa2')) g.rectangle('fill', -7, -4, 14, 8) g.pop() end
  end
  local r, gg, bb = U.cor '#d9c6a8'
  for k = 0, 8 do local v = ale(k + 7, p.n) U.tinta(.5 * max(0, 1 - b / 1.1) * min(1, b * 5), r, gg, bb) g.circle('fill', p.x + (k - 4) * (12 + b * 16), p.y - 8 - v * 50 * b - 10 * v, 14 + b * 26 * (.5 + v), 20) end
end
function X.desenha(ms)
  U.imagens() T.programa 'PECA'
  for _, p in ipairs(pecas) do
    local f = p.f; local w, h = f[3], f[4]; local x, y = p.x - (p.vira and w - f[5] or f[5]), p.y - f[6]
    if x < T.x1 and x + w > T.x0 and y < T.y1 and y + h > T.y0 then
      local t = p.n and obras[p.n]; local b = t and (ms - t) / 1000 or -1
      if p.tipo == 'muro' and b >= 0 and b < 1.1 then queda(p, b) T.programa 'PECA'
      else local a = visto(p, b) if a > 0 then g.setColor(p.luz, 1, 1, a) if p.vira then g.draw(folha, quads[f], x + w, y, 0, -1, 1) else g.draw(folha, quads[f], x, y) end end end
    end
  end
end
function X.mapa()
  U.imagens() T.programa 'PECA'
  for _, p in ipairs(pecas) do local f = p.f if visto(p, p.n and obras[p.n] and 9 or -1) > 0 then local x, y = p.x - (p.vira and f[3] - f[5] or f[5]), p.y - f[6] g.setColor(p.luz, 1, 1, 1) if p.vira then g.draw(mini, quadsMini[f], x + f[3], y, 0, -4, 4) else g.draw(mini, quadsMini[f], x, y, 0, 4, 4) end end end
end
return X

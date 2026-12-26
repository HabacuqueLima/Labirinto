-- Luzes vivas: coloridas piscam, velas e lampiões tremulam, letreiros pulsam. São refeitas umas 25 vezes por segundo.
local U, T, X, D = require 'util', require 'tela', require 'cidade', require('dados.luzes').LUZES
local g, sin, floor, max, min, ale = love.graphics, math.sin, math.floor, math.max, math.min, U.ale
local L, casas, LADO, monte, halo, ponto, ultima = {}, {}, 500, nil, nil, nil, -1e9
local cores = setmetatable({}, { __index = function(t, h) local c = { U.cor(h) } t[h] = c return c end })
function L.abre()
  local d = love.image.newImageData(128, 64) -- à esquerda, a mancha; à direita, longe dela, um ponto branco
  d:mapPixel(function(x, y) if x >= 84 then return 1, 1, 1, 1 end local r = math.sqrt((x - 31.5) ^ 2 + (y - 31.5) ^ 2) / 32; local a = r < .3 and 1 - r / .3 * .5 or max(0, .5 * (1 - (r - .3) / .7)) return a, a, a, a end)
  L.img = g.newImage(d); halo = g.newQuad(0, 0, 64, 64, 128, 64); ponto = g.newQuad(90, 26, 8, 8, 128, 64); monte = g.newSpriteBatch(L.img, 4000, 'stream'); L.halo = halo
end
local function guarda(x, y, o) local k = floor(x / LADO) * 1000 + floor(y / LADO) if not casas[k] then casas[k] = {} end o.x, o.y, o.n = x, y, o.n or X.escuro(x, y) table.insert(casas[k], o) end
local function junta(d)
  for _, q in ipairs(d.velas) do guarda(q[1], q[2], { t = 'v', r = q[3], f = ale(q[1], q[2]) * 100 }) end
  for _, q in ipairs(d.janelas) do guarda(q[1], q[2], { t = 'j', w = q[3], h = q[4], f = ale(q[1], q[2]) * 100 }) end
  for _, q in ipairs(d.neon) do guarda(q[1], q[2], { t = 'n', w = q[3], h = q[4], cor = cores[q[5]], f = ale(q[1], q[2]) * 100 }) end
  for _, v in ipairs(d.fios) do local a, b = v[1][1], v[1][2]; local n, m, f = X.escuro(a, b), floor(ale(a, b) * 4), ale(b, a) * 10 for i, q in ipairs(v) do guarda(q[1], q[2], { t = 'f', cor = cores[D.cores[q[3] + 1]], n = n, i = i - 1, m = m, f = f }) end end
  for _, q in ipairs(d.portas or {}) do if X.escuro(q[1], q[2]) > .1 then guarda(q[1], q[2], { t = 'p', rx = q[3], ry = q[4] }) end end
end
function L.monta(topos, lojas)
  casas = {}; ultima = -1e9; junta(D) junta(lojas)
  for _, l in pairs(casas) do for _, o in ipairs(l) do if o.t == 'f' then for _, q in ipairs(topos) do if math.abs(o.x - q[1]) < 44 and o.y > q[2] and o.y < q[2] + 60 then o.fora = true end end end end end -- lâmpadas atrás do topo de uma escada
end
local function mancha(c, x, y, rx, ry, a) if a > .01 then if a > 1 then a = 1 end monte:setColor(c[1] * a, c[2] * a, c[3] * a, a) monte:add(halo, x - rx, y - ry, 0, rx / 32, ry / 32) end end
local function chama(t, f) local v, s = .5 * sin(t * 7.3 + f) + .32 * sin(t * 12.7 + f * 2.3) + .25 * sin(t * 3.1 + f * 1.7), sin(t * .83 + f * 3) return max(-1, v - (s > .93 and (s - .93) * 12 or 0)) end
local function liga(v) return min(1, max(0, .5 + v * 2.2)) end
local function lampada(o, t) local u = t + o.f
  if o.m == 0 then return liga(sin(u * 3 + (o.i % 2) * math.pi)) elseif o.m == 1 then return liga(sin(u * 3.4 - o.i * math.pi * .4) + .1) elseif o.m == 2 then return liga(sin(u * (1.6 + ale(o.x, o.i) * 1.8) + ale(o.i, o.y) * 9) + .15) end
  return liga(sin(u * 2.4 - floor(o.i / 5) * 1.6) + .1)
end
local VELA, CLARA, BRASA, BRANCA = cores['#ffb347'], cores['#fff2b8'], cores['#2b1420'], cores['#ffffff']
local JC, JE = cores['#ffe9a0'], cores['#5a1f1c']
local function refaz(t)
  monte:clear()
  for a = floor((T.x0 - 400) / LADO), floor((T.x1 + 400) / LADO) do for b = floor((T.y0 - 200) / LADO), floor((T.y1 + 200) / LADO) do for _, o in ipairs(casas[a * 1000 + b] or {}) do
    if not o.fora and o.x > T.x0 - 280 and o.x < T.x1 + 280 and o.y > T.y0 - 160 and o.y < T.y1 + 160 then
      local forte, x, y = .55 + .45 * o.n, o.x, o.y
      if o.t == 'f' then local c = lampada(o, t) mancha(o.cor, x, y, 30, 30, c * .85 * forte) mancha(o.cor, x, y, 12, 13, c) mancha(BRANCA, x, y - 1, 7, 8, c * .95)
      elseif o.t == 'p' then mancha(VELA, x, y, o.rx, o.ry, .3 * o.n)
      elseif o.t == 'v' then local c = chama(t, o.f) mancha(VELA, x, y, o.r * (1 + c * .12), o.r * (1 + c * .12), (.34 + c * .3) * forte) mancha(CLARA, x + sin(t * 5 + o.f) * 1.5, y + 2 - c * 2, 15 + c * 3, 21 + c * 6, .75 + c * .25) if c < -.25 then mancha(BRASA, x, y, 24, 28, (-c - .25) * .85) end
      elseif o.t == 'j' then local c = chama(t * .8, o.f); local k, q = c > 0 and c * .34 or -c * .42, c > 0 and JC or JE monte:setColor(q[1] * k, q[2] * k, q[3] * k, k) monte:add(ponto, x, y, 0, o.w / 8, o.h / 8) if o.n > .3 then mancha(VELA, x + o.w / 2, y + o.h / 2, o.w * 1.3, o.h, (.16 + c * .14) * o.n) end
      else local c = liga(sin(t * 1.7 + o.f) * .8 + .15) mancha(o.cor, x, y, o.w * .62, o.h * 1.15, (.08 + c * .5) * forte) end
    end
  end end end
end
function L.desenha(ms) if ms - ultima > 38 then ultima = ms refaz(ms / 1000) end U.imagens() T.programa 'LISO' g.setColor(1, 1, 1, 1) g.draw(monte) end
return L

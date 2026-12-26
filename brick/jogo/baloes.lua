-- Balões na mão dos adultos: soltam-se e voam quando a menina passa.
local U, T, Menina, D = require 'util', require 'tela', require 'menina', require('dados.baloes').BALOES
local g, sin, max, min = love.graphics, math.sin, math.max, math.min
local X, fora, voando = { soltos = {} }, {}, {}
local ESCURO = { U.cor '#2b1b15' }
for _, q in ipairs(D) do for i, v in ipairs(q.v) do local r, gg, b = U.cor(v[3]); v.cor = { r * (1 - q.n * .42), gg * (1 - q.n * .42), b * (1 - q.n * .3) }; v.a, v.b = q.x - v[1], q.y - v[2]; v.fase = ((v[1] * 7 + (i - 1) * 900) % 3400) / 3400 end end
function X.monta(vaos) X.soltos, fora, voando = {}, {}, {} for i, q in ipairs(D) do for _, v in ipairs(vaos) do if q.r == v.r and math.abs(q.x - v.x) < v.vao + 15 then fora[i] = true end end end end
function X.passa(r, x, agora)
  local n = 0
  for i, q in ipairs(D) do if q.r == r and math.abs(q.x - x) < 55 and not X.soltos[i] and not fora[i] then n = n + 1; X.soltos[i] = true
    for k, v in ipairs(q.v) do voando[#voando + 1] = { q = q, v = v, i = k - 1, lado = (k - 2) * 60 + (math.random() - .5) * 90, alt = 1000 + math.random() * 350, t0 = agora + (k - 1) * 130, dura = 5200 + math.random() * 1200 } end end end
  return n
end
local function um(q, v, x, y, giro, a, brisa)
  local s = q.s / 14.5 g.push() g.translate(x, y) g.rotate(giro) if brisa then g.translate(v.a, v.b) g.rotate(brisa) g.translate(-v.a, -v.b) end
  local p = {} for i = 0, 6 do local t = i / 6; local u = 1 - t; p[i * 2 + 1] = 2 * u * t * (v.a * .2 + 3) + t * t * v.a; p[i * 2 + 2] = 2 * u * t * v.b * .5 + t * t * v.b end
  U.formas() g.setColor(ESCURO[1], ESCURO[2], ESCURO[3], a) g.setLineWidth(1.3) g.line(p)
  U.imagens() U.tinta(a, unpack(v.cor)) Menina.figura('balao', 0, 0, s) U.tinta(a) Menina.figura('balaoLinha', 0, 0, s) U.tinta(a * (.75 - q.n * .3)) Menina.figura('balaoBrilho', 0, 0, s) g.pop()
end
function X.desenha(ms)
  T.programa 'LISO'
  for i, q in ipairs(D) do if not X.soltos[i] and not fora[i] and q.x > T.x0 - 80 and q.x < T.x1 + 80 and q.y > T.y0 and q.y - 160 < T.y1 then for _, v in ipairs(q.v) do um(q, v, v[1], v[2], 0, 1, math.rad(-4 * math.cos((ms / 3400 + v.fase) * math.pi))) end end end
end
function X.voa(ms) -- os que se soltaram, na frente de tudo
  T.programa('LISO', true)
  for k = #voando, 1, -1 do local b = voando[k]; local u = max(0, (ms - b.t0) / b.dura) if u >= 1 then table.remove(voando, k) else local w = u * 9 + b.i * 2 um(b.q, b.v, b.v[1] + b.lado * u + sin(w) * 26 * min(1, u * 4), b.v[2] - b.alt * u ^ 1.35, math.rad(sin(w + 1.5) * 9), u < .8 and 1 or (1 - u) * 5) end end
end
return X

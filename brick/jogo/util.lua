local U = {}
local sin, floor = math.sin, math.floor
function U.ale(x, y) local s = sin(x * 12.9898 + y * 78.233) * 43758.5453 return s - floor(s) end -- número ao acaso, sempre o mesmo para o mesmo lugar
function U.lim(v, a, b) return v < a and a or v > b and b or v end
function U.sinal(v) return v > 0 and 1 or v < 0 and -1 or 0 end
function U.cor(h) return tonumber(h:sub(2, 3), 16) / 255, tonumber(h:sub(4, 5), 16) / 255, tonumber(h:sub(6, 7), 16) / 255 end
function U.sai(u) return 1 - (1 - u) ^ 2 end -- começa depressa e termina devagar
function U.entre(q, u) -- quadros de animação { instante, valores... }; devolve os valores no instante u
  for i = 2, #q do local a, b = q[i - 1], q[i] if u <= b[1] or i == #q then local k, o = U.lim((u - a[1]) / (b[1] - a[1]), 0, 1), {} for j = 2, #a do o[j - 1] = a[j] + (b[j] - a[j]) * k end return unpack(o) end end
end
-- Cores: as imagens já vêm com a cor multiplicada pela transparência; linhas e formas, não.
local g = love.graphics
function U.imagens() g.setBlendMode('alpha', 'premultiplied') end
function U.formas() g.setBlendMode('alpha', 'alphamultiply') end
function U.brilhos() g.setBlendMode('add', 'premultiplied') end
function U.tinta(a, r, gg, b) if r then g.setColor(r * a, gg * a, b * a, a) else g.setColor(a, a, a, a) end end
return U

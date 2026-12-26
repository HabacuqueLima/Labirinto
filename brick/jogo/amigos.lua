-- Os quatro gatos: depois de achados, andam em fila atrás da menina, pelo mesmo caminho que ela fez.
local U, C, T = require 'util', require 'carga', require 'tela'
local g, abs, max, floor, ceil = love.graphics, math.abs, math.max, math.floor, math.ceil
local X, fila, trilho = {}, {}, {}
local VAO, RABO = 62, 78; local FIM = RABO + VAO * 3 + 40
local img, quads = nil, {}
local function dist(a, b) return math.sqrt(a * a + b * b) end
function X.abre() img = C.fixa 'amigos.png' X.img = img for i = 0, 3 do quads[i] = {} for p = 0, 3 do quads[i][p] = g.newQuad(p * 150, i * 135, 150, 135, 600, 540) end end X.quads = quads end
local function estica(p, J) -- sem passado, a fila nasce no lado da rua que tem mais espaço
  trilho = {} if p.e then p = { r = p.e.r, x = p.e.xb } end
  local a, b = J.anda(p, -1, FIM), J.anda(p, 1, FIM); local q = abs(a.x - p.x) >= abs(b.x - p.x) and a or b; local n = max(1, ceil(abs(q.x - p.x) / 20))
  for i = 0, n do trilho[i + 1] = { J.xy { r = p.r, x = q.x + (p.x - q.x) * i / n } } end
end
local function atras(d) for i = #trilho, 2, -1 do local a, b = trilho[i], trilho[i - 1]; local q = dist(a[1] - b[1], a[2] - b[2]) if q >= d then return a[1] + (b[1] - a[1]) * d / q, a[2] + (b[2] - a[2]) * d / q end d = d - q end return trilho[1][1], trilho[1][2] end
function X.total() return #fila end
function X.lado(p, J) return #trilho > 0 and U.sinal((atras(RABO)) - (J.xy(p))) or 0 end
function X.zera() fila, trilho = {}, {} end
function X.entra(i, p, J, x, y) if #trilho == 0 then estica(p, J) end local q = { i = i, x = x, y = y, l = 1, p = 0, t = 0 }; fila[#fila + 1] = q if not x then q.x, q.y = atras(RABO + VAO * (#fila - 1)) end end
function X.anda(p, J, dt)
  if #fila == 0 then return end
  local x, y = J.xy(p); local u = trilho[#trilho]
  if not u then estica(p, J) elseif dist(x - u[1], y - u[2]) > 2 then trilho[#trilho + 1] = { x, y } if #trilho > 900 then local o = {} for i = 451, #trilho do o[#o + 1] = trilho[i] end trilho = o end end
  local k = 1 - math.exp(-dt / 90)
  for n, q in ipairs(fila) do local a, b = atras(RABO + VAO * (n - 1))
    if dist(a - q.x, b - q.y) < .6 then q.p = 0 else
      local dx, dy = (a - q.x) * k, (b - q.y) * k; local v = dist(dx, dy); q.x, q.y, q.t = q.x + dx, q.y + dy, q.t + v if abs(dx) > .15 then q.l = dx < 0 and -1 or 1 end
      q.p = v < dt * .03 and 0 or abs(dy) > abs(dx) * 3 and 3 or 1 + floor(q.t / 24) % 2 end
  end
end
function X.desenha() U.imagens() T.programa('LISO', true) g.setColor(1, 1, 1, 1) for _, q in ipairs(fila) do g.draw(img, quads[q.i][q.p], q.x, q.y - 12, 0, q.l * 2 / 3, 2 / 3, 75, 114) end end
return X

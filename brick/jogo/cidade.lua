-- A cidade e as lojas da partida, que ficam atrás dela.
local U, C, T, D, F = require 'util', require 'carga', require 'tela', require('dados.lojas').LOJAS, require 'dados.folhas'
local g, floor, max, min = love.graphics, math.floor, math.max, math.min
local X, vagas = {}, {}
local NOITE = require('dados.caminhos').CIDADE.noite
function X.escuro(x, y) local v = 0 for _, n in ipairs(NOITE) do v = max(v, n[4] * min(1, max(0, 1 - math.sqrt((x - n[1]) ^ 2 + (y - n[2]) ^ 2) / n[3]) * 1.9)) end return v * v * (3 - 2 * v) end
function X.abre()
  X.planta, X.mini, X.claro, X.noite = C.fixa 'planta.png', C.fixa 'lojas-mini.png', C.fixa 'lojas-luz.png', C.fixa 'noite.png'
  X.quad = g.newQuad(0, 0, 125, 125, X.planta:getDimensions()); X.quadMini = g.newQuad(0, 0, 1, 1, X.mini:getDimensions())
end
function X.monta(M) -- devolve as luzes e os gatos de telhado das fachadas, já no lugar desta partida
  local luz, gatos = { velas = {}, janelas = {}, neon = {}, fios = {}, portas = {} }, {}; vagas = {}
  for _, l in ipairs(M.lojas) do
    local f, s, x = D.faixas[l.i], (l.chao - l.teto) / 324, l.c * 500; local y, w, h, n = l.teto - D.teto * s, f.w * 500, D.alto * s, 0
    for _, a in ipairs { .02, .25, .5, .75, .98 } do for _, b in ipairs { 0, .5, 1 } do n = max(n, X.escuro(x + w * a, y + h * b)) end end
    local function poe(l, q, ...) l[#l + 1] = { x + q[1], y + q[2] * s, ... } end
    for _, q in ipairs(f.velas) do poe(luz.velas, q, q[3]) end for _, q in ipairs(f.janelas) do poe(luz.janelas, q, q[3], q[4] * s) end for _, q in ipairs(f.neon) do poe(luz.neon, q, q[3], q[4] * s, q[5]) end
    for _, fio in ipairs(f.fios) do local o = {} for _, q in ipairs(fio) do poe(o, q, q[3]) end luz.fios[#luz.fios + 1] = o end
    for _, a in ipairs(f.gatos) do gatos[#gatos + 1] = { l.r, x + a } end
    if l.grande then luz.portas[#luz.portas + 1] = { x + w / 2, l.chao + 20, w * .52, 105 } end
    vagas[#vagas + 1] = { f = f, n = 'lojas/' .. (l.i - 1) .. '.' .. F.lojas[tostring(l.i - 1)], x = x, y = y, w = w, h = h, s = s, escura = n > .02 }
  end
  return luz, gatos
end
local function pinta(v, mini)
  local f, img, W, H = v.f, not mini and C.pega(v.n), v.f.w * 125, D.alto / 4
  local s = T.programa(v.escura and 'LOJA' or 'LISO')
  if img then
    if v.escura then s:send('uMini', { f.mx / 1500, f.my / 1111, W / 1500, H / 1111 }) end
    g.draw(img, v.x, v.y, 0, 1, v.s)
  else
    if v.escura then s:send('uMini', { 0, 0, 1, 1 }) end
    X.quadMini:setViewport(f.mx + .5, f.my + .5, W - 1, H - 1); g.draw(X.mini, X.quadMini, v.x, v.y, 0, v.w / (W - 1), v.h / (H - 1))
  end
end
function X.desenha()
  U.imagens() g.setColor(1, 1, 1, 1); local x0, y0, x1, y1 = T.x0, T.y0, T.x1, T.y1
  for _, v in ipairs(vagas) do
    if v.x < x1 and v.x + v.w > x0 and v.y < y1 and v.y + v.h > y0 then pinta(v) elseif v.x < x1 + T.mx1 and v.x + v.w > x0 - T.mx0 and v.y < y1 + T.my1 and v.y + v.h > y0 - T.my0 then C.pega(v.n) end
  end
  T.programa 'LISO'
  local a0, a1, b0, b1 = max(0, floor(x0 / 500)), min(15, floor(x1 / 500)), max(0, floor(y0 / 500)), min(11, floor(y1 / 500))
  for l = b0, b1 do for c = a0, a1 do
    local k = c .. '_' .. l; local img = C.pega('cidade/' .. k .. '.' .. F.cidade[k])
    if img then g.draw(img, c * 500, l * 500) else X.quad:setViewport(c * 125, l * 125, 125, 125); g.draw(X.planta, X.quad, c * 500, l * 500, 0, 4, 4) end
  end end
  for l = max(0, floor((y0 - T.my0) / 500)), min(11, floor((y1 + T.my1) / 500)) do for c = max(0, floor((x0 - T.mx0) / 500)), min(15, floor((x1 + T.mx1) / 500)) do
    if l < b0 or l > b1 or c < a0 or c > a1 then local k = c .. '_' .. l; C.pega('cidade/' .. k .. '.' .. F.cidade[k]) end
  end end
end
function X.mapa() U.imagens() g.setColor(1, 1, 1, 1) for _, v in ipairs(vagas) do pinta(v, true) end T.programa 'LISO' g.draw(X.planta, 0, 0, 0, 4, 4) end -- a cidade inteira
return X

-- Cenas dos becos: ficam quietas até a menina chegar.
local U, C, T, Luzes = require 'util', require 'carga', require 'tela', require 'luzes'
local g, sin, cos, abs, max, min, floor, ale = love.graphics, math.sin, math.cos, math.abs, math.max, math.min, math.floor, U.ale
local X, cenas = { vistas = {}, total = 0 }, {}
local DURA = { magico = 5, realejo = 11, flores = 8, fogos = 9, fonte = 1e9 }
local CORES = {} for i, h in ipairs { '#ff5a4d', '#ffd23a', '#4fd67a', '#4aa8ff', '#ff7ac8', '#c58bff' } do CORES[i - 1] = { U.cor(h) } end
local ESCURO, OURO, AGUA, CREME = { U.cor '#2b1b15' }, { U.cor '#ffd23a' }, { U.cor '#d8f3ff' }, { U.cor '#fffdf6' }
local foco
function X.abre()
  local d = love.image.newImageData(64, 64) d:mapPixel(function(x, y) local a = max(0, 1 - math.sqrt((x - 31.5) ^ 2 + (y - 31.5) ^ 2) / 32) return a, a, a, a end)
  foco = g.newImage(d) X.foco = foco; X.figuras = {} for n in pairs(DURA) do X.figuras[n] = C.fixa('cena-' .. n .. '.png') end
end
local function brilho(x, y, r, c, a) if a > 0 then g.setColor(c[1] * a, c[2] * a, c[3] * a, a) g.draw(foco, x - r, y - r, 0, r / 32, r / 32) end end
local function tinta(c, a) g.setColor(c[1], c[2], c[3], a) end
local function curva(ax, ay, bx, by, cx, cy, t) local s = 1 - t return s * s * ax + 2 * s * t * bx + t * t * cx, s * s * ay + 2 * s * t * by + t * t * cy end
local function bola(x, y, rx, ry, c, a, linha) tinta(c, a) g.ellipse('fill', x, y, rx, ry, 14) tinta(ESCURO, a) g.setLineWidth(linha) g.ellipse('line', x, y, rx, ry, 14) end
local function notinha(x, y, s, dupla, c, a) -- ♪ e ♫
  local function traco(l, cor, e) tinta(cor, a) g.setLineWidth(l)
    g.ellipse('fill', x - 5 * s, y, 4.4 * s + e, 3.4 * s + e, 12) g.line(x - 1.4 * s, y, x - 1.4 * s, y - 15 * s)
    if dupla then g.ellipse('fill', x + 6 * s, y - 2 * s, 4.4 * s + e, 3.4 * s + e, 12) g.line(x + 9.6 * s, y - 2 * s, x + 9.6 * s, y - 17 * s) g.line(x - 1.4 * s, y - 14 * s, x + 9.6 * s, y - 16 * s) else g.line(x - 1.4 * s, y - 15 * s, x + 5 * s, y - 9 * s) end
  end
  traco(2.2 * s + 5, ESCURO, 2.5) traco(2.2 * s, c, 0)
end
local EFEITO = {}
function EFEITO.magico(b) -- pombas saem da cartola
  U.formas()
  for k = 0, 12 do local u = b - k * .14 if u >= 0 and u <= 3 then
    local v = ale(k, 1) - .5; local x, y, asa, l, a = 52 + v * 520 * (u / 3) + sin(u * 4 + k) * 14, -96 - 170 * u - 30 * u * u, sin(u * 17 + k) * 13, v < 0 and -1 or 1, max(0, min(1, u * 6, 3 - u))
    for _, s in ipairs { -1, 1 } do local cima, baixo = {}, {}
      for i = 0, 5 do local t = i / 5; cima[i * 2 + 1], cima[i * 2 + 2] = curva(x, y, x + s * 10, y - asa - 8, x + s * 21, y - asa, t) baixo[i * 2 + 1], baixo[i * 2 + 2] = curva(x, y + 5, x + s * 10, y + 1, x + s * 21, y - asa, t) end
      tinta(CREME, a) for i = 1, 9, 2 do g.polygon('fill', cima[i], cima[i + 1], cima[i + 2], cima[i + 3], baixo[i + 2], baixo[i + 3], baixo[i], baixo[i + 1]) end
      tinta(ESCURO, a) g.setLineWidth(1.8) g.line(cima) g.line(baixo)
    end
    bola(x, y + 2, 9, 5, CREME, a, 1.8) bola(x + l * 9, y - 2, 4.4, 4.4, CREME, a, 1.8)
  end end
  U.brilhos() for k = 0, 21 do local u = b - k * .1 if u >= 0 and u <= 1.2 then brilho(52 + (ale(k, 2) - .5) * 130 * u, -98 - ale(k, 3) * 120 * u, 11, CORES[k % 6], 1 - u / 1.2) end end
end
function EFEITO.fonte(b, t) -- depois de acesa, fica ligada
  local e = min(1, b / 1.2); U.formas()
  for k = 0, 83 do local alto = k < 38; local u, l, w = (t * (alto and .9 or 1.05) + ale(k, 4)) % 1, k % 2 == 1 and 1 or -1, .55 + ale(k, 5) * .45 tinta(AGUA, .85 * e * (1 - u * .4))
    if alto then g.circle('fill', l * 42 * w * u, -134 - 46 * e * u * 2 * (1 - u) * 2 + 40 * u * u, 2.6, 8) else g.circle('fill', l * (40 + 36 * w * u), -94 + 62 * u * u, 2.3, 8) end end
  U.brilhos() for k = 0, 4 do brilho((k - 2) * 33, -17, 26, CORES[(k + 1) % 6], .7 * e * (.55 + .3 * sin(t * 1.6 + k * 1.3))) end brilho(0, -90, 120, { U.cor '#6fc8ff' }, .5 * e * (.3 + .12 * sin(t * 1.3)))
end
function EFEITO.realejo(b, t)
  local e, a = max(0, min(1, b * 3, 11 - b)), t * 5; U.formas() tinta(ESCURO, 1) g.setLineWidth(6) g.line(2, -54, -6 + cos(a) * 12, -54 + sin(a) * 12) tinta(OURO, 1) g.circle('fill', -6 + cos(a) * 12, -54 + sin(a) * 12, 5, 12)
  for k = 0, 8 do local u = (b * .45 + k / 9) % 1 if u <= b * .45 then notinha(50 + sin(u * 7 + k) * 26 + (k % 3 - 1) * 28, -112 - u * 150, .95 + (k % 3) * .22, k % 2 == 0, CORES[k % 6], e * min(1, u * 6, (1 - u) * 3)) end end
  U.brilhos() for k = 0, 6 do brilho(4 + k * 16, -87, 17, CORES[k % 6], e * (.5 + .5 * sin(b * 4 - k * .9))) end
end
function EFEITO.flores(b) -- borboletas
  U.formas()
  for k = 0, 29 do local u, v = b - ale(k, 6) * 1.2, 7 - ale(k, 7) if u >= 0 and u <= v then
    local q, a = u / v, ale(k, 8) * 7 + u * (1.1 + ale(k, 9)); local r, asa, op = 20 + 170 * q + sin(u * 3 + k) * 14, .25 + .75 * abs(sin(u * 9 + k)), max(0, min(1, u * 4, (v - u) * 1.5)); local x, y = cos(a) * r, -45 - 250 * q * (.35 + ale(k, 10)) + sin(a * 1.3) * 26
    for _, l in ipairs { -1, 1 } do bola(x + l * 7 * asa, y - 4, 7.5 * asa, 7.5, CORES[k % 6], op, 1.5) bola(x + l * 5 * asa, y + 5, 5 * asa, 5, CORES[k % 6], op, 1.5) end tinta(ESCURO, op) g.rectangle('fill', x - 1.3, y - 8, 2.6, 16)
  end end
end
local FAISCA, CLARO = { U.cor '#ffd890' }, { U.cor '#fff2c0' }
function EFEITO.fogos(b)
  U.brilhos()
  for k = 0, 6 do local u = b - k if u >= 0 and u <= 2.2 then
    local x0 = ({ [0] = -34, -12, 12, 34 })[k % 4]; local x1, y1, c, s = x0 + (ale(k, 11) - .5) * 240, -230 - ale(k, 12) * 150, CORES[k % 6], min(1, u / .65)
    if u < .65 then for j = 0, 5 do local w = max(0, s - j * .05) brilho(x0 + (x1 - x0) * w, -80 + (y1 + 80) * (1 - (1 - w) ^ 2), 13 - j, FAISCA, 1 - j / 6) end
    else local q = (u - .65) / 1.55 brilho(x1, y1, 150, c, .55 * (1 - q) * .5) for j = 0, 33 do local a, r = j * .3696, (j % 2 == 1 and 128 or 78) * (1 - (1 - q) ^ 3) brilho(x1 + cos(a) * r, y1 + sin(a) * r + 46 * q * q, 11, j % 2 == 1 and c or CLARO, 1 - q) end end
  end end
end
function X.monta(lista) X.vistas, X.total, cenas = {}, 0, {} for i, c in ipairs(lista) do cenas[i] = { tipo = c.tipo, x = c.x, y = c.y, r = c.r, hora = -9e9, perto = false } end end
function X.repoe(l) for _, n in ipairs(l) do if not X.vistas[n] then X.vistas[n] = true; X.total = X.total + 1 end end end
function X.chega(r, x, agora)
  for _, c in ipairs(cenas) do local perto = c.r == r and abs(c.x - x) < 130; local entrou = perto and not c.perto; c.perto = perto
    if entrou and agora - c.hora > (c.tipo == 'fonte' and 6 or DURA[c.tipo]) * 1000 then c.hora = agora if not X.vistas[c.tipo] then X.vistas[c.tipo] = true; X.total = X.total + 1 end return c.tipo end end
end
local LUZ = { U.cor '#ffb860' }
function X.desenha(ms, frente)
  for _, c in ipairs(cenas) do if c.x + 330 > T.x0 and c.x - 330 < T.x1 and c.y + 30 > T.y0 and c.y - 480 < T.y1 then
    T.programa 'LISO' g.push() g.translate(c.x, c.y)
    if not frente then U.brilhos() brilho(0, -60, 130, LUZ, .3) U.imagens() g.setColor(1, 1, 1, 1); g.draw(X.figuras[c.tipo], -120, -180, 0, .5, .5)
    else local b = c.tipo == 'fonte' and X.vistas.fonte and c.hora < 0 and 99 or (ms - c.hora) / 1000 if b >= 0 and b < DURA[c.tipo] and (c.tipo ~= 'fonte' or X.vistas.fonte) then EFEITO[c.tipo](b, ms / 1000) end end
    g.pop()
  end end
end
return X

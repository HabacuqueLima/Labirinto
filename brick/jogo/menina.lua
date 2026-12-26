-- A menina, montada em partes, e as outras figuras da folha arte/figuras.png.
local U, C, T, F = require 'util', require 'carga', require 'tela', require('dados.folhas').figuras
local g, rad = love.graphics, math.rad
local X, img, quads = {}, nil, {}
function X.abre() img = C.fixa 'figuras.png' for n, f in pairs(F) do quads[n] = g.newQuad(f[1], f[2], f[3], f[4], img:getDimensions()) end end
local function figura(n) local f = F[n] g.draw(img, quads[n], f[5], f[6], 0, f[7], f[7]) end -- no sistema do desenho original
local function gira(n, graus, x, y) local f = F[n] g.draw(img, quads[n], x, y, rad(graus), f[7], f[7], (x - f[5]) / f[7], (y - f[6]) / f[7]) end
function X.figura(n, x, y, s) local f = F[n] g.draw(img, quads[n], x + f[5] * s, y + f[6] * s, 0, f[7] * s, f[7] * s) end
local function vaivem(t, meio) local u = (t / meio) % 2 if u > 1 then u = 2 - u end return u * u * (3 - 2 * u) end -- 0 a 1 e de volta, suave nas pontas
-- e: { anda, sobe, lado, tem = função, bate = segundos desde a batida }
function X.desenha(x, y, t, e)
  U.imagens() T.programa('LISO', true) g.setColor(1, 1, 1, 1) g.push() g.translate(x, y)
  if e.bate and e.bate < .22 then local dx = U.entre({ { 0, 0 }, { .25, 9 }, { .6, -7 }, { 1, 0 } }, e.bate / .22) g.translate(dx, 0) end
  g.scale(.86) g.translate(-75, -175)
  local sobe, tem = e.sobe, e.tem; local sombra, lanterna, patins = tem 'sombrinha' and not sobe, tem 'lanterna' and not sobe, tem 'patins'
  local roda = patins and not sobe
  local a = e.anda and -26 + 52 * vaivem(t, roda and .55 or .3) or 0; local pula = e.anda and -4 * vaivem(t, roda and .5 or .15) or 0
  g.push() g.translate(0, -4 * vaivem(t, .5) - (sombra and 64 or 0) - (tem 'chapeu' and 10 or 0)) figura 'seta' g.pop()
  g.push() if e.lado < 0 and not sobe then g.translate(150, 0) g.scale(-1, 1) end
  if sombra then figura 'sombrinha' end
  figura 'contorno' gira('contorno1', a, 67, 135) gira('contorno2', -a, 83, 135)
  gira(patins and 'perna1p' or 'perna1', a, 67, 135) gira(patins and 'perna2p' or 'perna2', -a, 83, 135)
  g.translate(0, pula)
  figura(sobe and 'troncoC' or 'troncoF')
  gira(lanterna and 'braco1l' or 'braco1', sobe and 150 or -a, 57, 92) gira('braco2', sobe and -150 or sombra and -78 or a, 93, 92)
  figura(sobe and 'cabecaC' or 'cabecaF') figura(tem 'chapeu' and 'chapeu' or 'laco')
  g.pop() g.pop()
end
return X

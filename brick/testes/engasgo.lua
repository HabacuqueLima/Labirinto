-- Passeia pela cidade e mede o trabalho de carregar imagens em cada quadro.
return function(H, foto, espera, aperta)
  local P, C, T = H.P(), H.C(), H.T(); local passa, pior, total, n, mais, turvo = C.passa, 0, 0, 0, 0, 0
  local bytes, maior, ni = 0, 0, love.graphics.newImage; love.graphics.newImage = function(d, ...) if type(d) ~= 'string' then bytes = bytes + d:getSize() end return ni(d, ...) end
  local mt = getmetatable(ni(love.image.newImageData(1, 1))).__index; local rp = mt.replacePixels; mt.replacePixels = function(i, d, ...) bytes = bytes + d:getSize() return rp(i, d, ...) end
  C.passa = function(t) bytes = 0; local a = love.timer.getTime() passa(t) local d = (love.timer.getTime() - a) * 1000; pior = math.max(pior, d); maior = math.max(maior, bytes); if d > 4 then mais = mais + 1 end n = n + 1 end
  local F, turvas = require('dados.folhas').cidade, 0; P.comecou = true
  for _, l in ipairs { { 11, 1 }, { 11, -1 }, { 5, 1 }, { 9, -1 } } do local r, s = l[1], l[2] for x = 0, 7000, 500 * 1.35 / 60 do local X = s > 0 and 500 + x or 7500 - x; local c = math.floor(X / 500) if P.J.alt[r * 16 + c] then P.p = { r = r, x = X } end coroutine.yield() for l = math.floor(T.y0 / 500), math.floor((T.y1 - 1) / 500) do for k = math.floor(T.x0 / 500), math.floor((T.x1 - 1) / 500) do local q = k .. '_' .. l if F[q] and not C.pega('cidade/' .. q .. '.' .. F[q]) and x > 2000 then turvas = turvas + 1 end end end if C.faltam() > 0 then turvo = turvo + 1 end end end
  print('pedaços da cidade vistos antes de chegar:', turvas, 'texturas criadas no caminho:', C.criadas)
  print(('quadros %d; maior envio em um quadro: %.2f MB; pior carga: %.1f ms; quadros com carga acima de 4 ms: %d; quadros com algo a caminho: %d; texturas %.0f MB'):format(n, maior / 1048576, pior, mais, turvo, love.graphics.getStats().texturememory / 1048576))
end

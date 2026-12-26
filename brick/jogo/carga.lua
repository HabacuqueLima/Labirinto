-- Imagens grandes são lidas em outras linhas de execução e entram no vídeo em fatias, em texturas que já existem.
-- Assim nenhum quadro precisa criar uma textura nem receber uma imagem inteira.
local C, imgs, fios, tipos = {}, {}, {}, {}
local pedidos, prontas = love.thread.getChannel 'imagens-pedidos', love.thread.getChannel 'imagens-prontas'
local quadro = 0
local ALTO_GENTE = 600 -- as folhas de pessoas têm alturas diferentes; todas cabem nesta
C.GENTE = { 1000, ALTO_GENTE }
local function nova(w, h) local d = love.image.newImageData(w, h); local i = love.graphics.newImage(d) i:setFilter('linear', 'linear') d:release() return i end
function C.abre() for i = 1, 2 do fios[i] = love.thread.newThread 'fio_imagens.lua'; fios[i]:start() end end
function C.reserva() -- texturas prontas para reusar: { largura, altura, quantas }
  for _, q in ipairs { { 500, 500, 48 }, { 500, 404, 18 }, { 1000, 404, 14 }, { 1500, 404, 2 }, { 1000, ALTO_GENTE, 12 } } do local t = { livres = {} } for i = 1, q[3] do t.livres[i] = nova(q[1], q[2]) end tipos[q[1] .. 'x' .. q[2]] = t end
end
function C.fecha() pedidos:clear() for _ in ipairs(fios) do pedidos:push 'fim' end end
function C.fixa(n) local i = love.graphics.newImage('arte/' .. n) i:setFilter('linear', 'linear') return i end
function C.pega(n) -- devolve a imagem, ou nil enquanto ela não chega; o segundo valor é quando chegou
  local o = imgs[n] if not o then o = {}; imgs[n] = o; pedidos:push('arte/' .. n) end
  o.uso = quadro return o.img, o.hora
end
local function textura(w, h) -- uma livre; senão, a que está há mais tempo fora da tela; senão, uma nova
  if w == 1000 and h ~= 404 then h = ALTO_GENTE end local k = w .. 'x' .. h; local t = tipos[k] if not t then t = { livres = {} }; tipos[k] = t end
  local i = table.remove(t.livres) if i then return i, k end
  local velha, uso for n, o in pairs(imgs) do if o.tipo == k and o.img and quadro - o.uso > 60 and (not uso or o.uso < uso) then velha, uso = n, o.uso end end
  if velha then i = imgs[velha].img; imgs[velha] = nil return i, k end
  C.criadas = (C.criadas or 0) + 1 return nova(w, h), k
end
function C.passa(tempo) -- uma vez por quadro; tempo: quanto pode gastar, em segundos
  quadro = quadro + 1; local t0, enviado = love.timer.getTime(), 0
  repeat
    local p = prontas:pop() if not p then break end
    local o = imgs[p[1]:sub(6)]
    if not p[2] then print('imagem com defeito', p[1], p[3]) else
      local _, f, y, w, h = unpack(p)
      if not o.tex then o.tex, o.tipo = textura(w, h); o.falta = h end
      o.tex:replacePixels(f, 1, 1, 0, y); enviado = enviado + f:getSize(); o.falta = o.falta - f:getHeight(); f:release()
      if o.falta == 0 then o.img, o.hora = o.tex, love.timer.getTime() * 1000 end
    end
  until love.timer.getTime() - t0 > (tempo or .002) or not tempo and enviado >= 5e5
end
function C.faltam() local n = 0 for _, o in pairs(imgs) do if not o.img then n = n + 1 end end return n end
return C

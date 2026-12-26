-- Lê as imagens fora do quadro a quadro e já as devolve cortadas em fatias, para o vídeo receber um pouco por vez.
require 'love.image'
local FATIA = 100 -- linhas por fatia
local pedidos, prontas = love.thread.getChannel 'imagens-pedidos', love.thread.getChannel 'imagens-prontas'
while true do
  local n = pedidos:demand(); if n == 'fim' then break end
  local ok, d = pcall(love.image.newImageData, n)
  if not ok then prontas:push { n, false, tostring(d) } else
    local w, h = d:getDimensions()
    for y = 0, h - 1, FATIA do local a = math.min(FATIA, h - y); local f = love.image.newImageData(w, a) f:paste(d, 0, 0, 0, y, w, a) prontas:push { n, f, y, w, h } end
    d:release()
  end
end

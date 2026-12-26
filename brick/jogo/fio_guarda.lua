-- Escreve a partida no cartão fora do quadro a quadro, porque o cartão às vezes demora.
local pedidos = love.thread.getChannel 'guardar'
while true do
  local q = pedidos:demand(); if q == 'fim' then break end
  if not (love.filesystem.write(q[1] .. '.novo', q[2]) and love.filesystem.write(q[1], q[2])) then print('não foi possível guardar', q[1]) end
end

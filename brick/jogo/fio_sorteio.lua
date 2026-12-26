require 'love.timer'
local pedidos, prontos, parar = love.thread.getChannel 'sorteio-pedidos', love.thread.getChannel 'sorteio-prontos', love.thread.getChannel 'parar'
local cidade, sorteio = require('dados.caminhos').CIDADE, require 'sorteio'
while true do
  local q = pedidos:demand(); if q == 'fim' then break end
  local ok, M = pcall(sorteio, cidade, q[1], q[2], function() return parar:peek() end)
  if parar:peek() then break end
  prontos:push { q[1], ok and M or false, ok and '' or tostring(M) }
end

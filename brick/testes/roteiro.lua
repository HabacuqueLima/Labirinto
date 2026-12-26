-- Joga sozinho e tira fotos da tela. Usado por testes/roda.sh; não vai no pacote.
return function(H)
  local fila, t, pasta = {}, 0, os.getenv 'FOTOS'
  local function foto(n) love.graphics.captureScreenshot(function(d) local f = io.open(pasta .. '/' .. n .. '.png', 'wb') f:write(d:encode('png'):getString()) f:close() end) end
  local co = coroutine.create(function()
    local function espera(s) local a = love.timer.getTime() while love.timer.getTime() - a < s do coroutine.yield() end end
    local function aperta(n, s) H.tecla(n, true) espera(s or .05) H.tecla(n, false) espera(.05) end
    while H.estado() ~= 'jogo' do coroutine.yield() end
    dofile(os.getenv 'ROTEIRO')(H, foto, espera, aperta) print 'ROTEIRO OK' love.event.quit()
  end)
  local up = love.update function love.update(dt) up(dt) if coroutine.status(co) ~= 'dead' then local ok, e = coroutine.resume(co) if not ok then print('ERRO NO ROTEIRO', e) love.event.quit(1) end end end
end

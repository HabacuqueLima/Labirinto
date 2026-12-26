function love.conf(t)
  local janela = os.getenv('LABIRINTO_JANELA') -- para testar no computador: LABIRINTO_JANELA=1024x768
  local l, a = (janela or ''):match('^(%d+)x(%d+)$')
  t.identity = 'labirinto'; t.version = '11.5'
  t.window.title = 'Labirinto'; t.window.width = tonumber(l) or 1024; t.window.height = tonumber(a) or 768
  t.window.fullscreen = not janela; t.window.fullscreentype = 'desktop'; t.window.vsync = 1; t.window.msaa = 0
  t.modules.physics = false; t.modules.video = false; t.modules.touch = false; t.modules.mouse = false
end

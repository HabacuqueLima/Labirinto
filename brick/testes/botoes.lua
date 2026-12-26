-- Os botões do Brick chegam com os nomes do Xbox: A como 'b', B como 'a', X como 'y', Y como 'x'.
return function(H, foto, espera, aperta)
  local P = H.P(); local usou, mexeu = 0, 0; P.luneta = function() usou = usou + 1 end; P.acao = function() mexeu = mexeu + 1 end
  local function brick(n) local b = ({ A = 'b', B = 'a', X = 'y', Y = 'x' })[n] or n love.gamepadpressed(nil, b) espera(.05) local pan = P.pan love.gamepadreleased(nil, b) espera(.05) return pan end
  brick 'X' assert(usou == 1, 'X') brick 'Y' assert(usou == 1 and H.estado() == 'jogo', 'Y sem os gatos') brick 'A' assert(mexeu == 1, 'A') assert(brick 'B' and not P.pan, 'B')
  P.gatos = 4 brick 'Y' assert(H.estado() == 'mapa', 'Y') brick 'A' assert(H.X().perto, 'A no mapa') brick 'B' assert(H.estado() == 'jogo', 'B no mapa')
  brick 'start' assert(H.estado() == 'pausa') espera(.2) foto 'pausa' espera(.2) brick 'B' assert(H.estado() == 'jogo', 'B na pausa') brick 'start' brick 'A' assert(H.estado() == 'jogo', 'A na pausa') print 'botões certos'
end

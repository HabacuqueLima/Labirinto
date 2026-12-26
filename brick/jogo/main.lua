-- Labirinto para consoles portáteis (LÖVE 11.5). Aqui: abertura, botões, menus, sorteio em segundo plano e partida guardada.
io.stdout:setvbuf 'line'
local U, C, T, Cidade, Pecas, Gente, Luzes, Cenas, Menina, Amigos, Baloes, Sons, P, X
local estado, sel, confirma, dados, opcoes = 'abrindo', 1, false, nil, { v = 2, mudo = false, semMusica = false, troca = true }
local pedidos, prontos = love.thread.getChannel 'sorteio-pedidos', love.thread.getChannel 'sorteio-prontos'
local fio, guardado, proxima, desdeSalvar, quadros, abriuEm = nil, nil, nil, 0, 0, 0

-- Arquivos guardados: tabelas simples escritas em Lua.
local function escreve(v) if type(v) == 'table' then local o = {} for k, x in pairs(v) do o[#o + 1] = '[' .. (type(k) == 'string' and ('%q'):format(k) or tostring(k)) .. ']=' .. escreve(x) end return '{' .. table.concat(o, ',') .. '}' end return type(v) == 'string' and ('%q'):format(v) or type(v) == 'number' and ('%.14g'):format(v) or tostring(v) end
local guardar, fioGuarda = love.thread.getChannel 'guardar', nil
local function grava(n, v) guardar:push { n, 'return ' .. escreve(v) .. '\n' } end
local function le(n) for _, f in ipairs { n, n .. '.novo' } do local s = love.filesystem.read(f); local h = s and loadstring(s) if h then setfenv(h, {}) local ok, v = pcall(h) if ok and type(v) == 'table' then return v end end end end -- se faltou energia no meio, vale a outra cópia
local function salva() if P and P.M then P.mudou = false; desdeSalvar = 0; local d = P.guarda() grava('guardado.txt', d) end end
local function salvaOpcoes() opcoes.mudo, opcoes.semMusica, opcoes.zoom = Sons.mudo, Sons.semMusica, P.zoom grava('opcoes.txt', opcoes) end

local function sorteia(semente, tentativa) pedidos:push { semente, tentativa or 0 } end
local function sementeNova() return love.math.random(0, 2 ^ 31 - 1) end
local function comeca(M, d) P.monta(M, d) estado, abriuEm = 'chegando', quadros; proxima = nil; sorteia(sementeNova()) salva() end -- já deixa o próximo labirinto pronto
local function jogoNovo() Sons.toca 'estrela' if proxima then comeca(proxima) else estado = 'sorteando' end end

function love.load()
  local f = io.open('/dev/urandom', 'rb') -- o relógio do console pode estar parado: sem isto, a cada vez viriam os mesmos labirintos
  if f then local a, b, c = (f:read(3) or ''):byte(1, 3) f:close() if c then love.math.setRandomSeed(a + b * 256 + c * 65536, os.time() % 2 ^ 32) end end
  love.graphics.setBackgroundColor(28 / 255, 24 / 255, 48 / 255) love.graphics.setLineStyle 'smooth' love.keyboard.setKeyRepeat(false)
  U, C, T = require 'util', require 'carga', require 'tela'
  Cidade, Pecas, Gente, Luzes, Cenas, Menina, Amigos, Baloes, Sons, P, X = require 'cidade', require 'pecas', require 'gente', require 'luzes', require 'cenas', require 'menina', require 'amigos', require 'baloes', require 'sons', require 'partida', require 'painel'
  T.L, T.A = love.graphics.getDimensions() X.abre()
  local r = { love.graphics.getRendererInfo() } print(('tela %dx%d; vídeo: %s'):format(T.L, T.A, table.concat(r, ' | ')))
  for _, j in ipairs(love.joystick.getJoysticks()) do print('controle:', j:getName(), j:getGUID(), j:isGamepad()) end
  fio = love.thread.newThread 'fio_sorteio.lua' fio:start() C.abre() fioGuarda = love.thread.newThread 'fio_guarda.lua' fioGuarda:start()
  local o = le 'opcoes.txt' or {} if o.v ~= 2 then o.v, o.troca = nil, nil end -- a primeira versão guardava os botões trocados
  for k, v in pairs(o) do opcoes[k] = v end
  guardado = le 'guardado.txt'; local s = guardado and guardado.v == 1 and guardado
  if s then sorteia(s.semente, s.tentativa) else guardado = nil; local l = require 'sementes'; local q = l[love.math.random(#l)] sorteia(q[1], q[2]) end
end
local function abre() -- depois do primeiro quadro, para a tela não ficar preta
  local claro Cidade.abre() T.abre(Cidade.noite, Cidade.claro) Pecas.abre() Gente.abre() Luzes.abre() Cenas.abre() Menina.abre() Amigos.abre() P.abre() C.reserva() Sons.abre()
  Sons.mudo, Sons.semMusica = opcoes.mudo, opcoes.semMusica; P.zoom = opcoes.zoom or P.zoom; estado = 'sorteando'
end

-- ---------- botões ----------
local TECLAS = { up = 'cima', down = 'baixo', left = 'esq', right = 'dir', ['return'] = 'a', space = 'a', backspace = 'b', b = 'b', l = 'x', x = 'x', m = 'y', y = 'y', escape = 'start', p = 'start', ['-'] = 'l1', ['='] = 'r1', ['+'] = 'r1' }
local BOTOES = { dpup = 'cima', dpdown = 'baixo', dpleft = 'esq', dpright = 'dir', a = 'a', b = 'b', x = 'x', y = 'y', start = 'start', back = 'select', leftshoulder = 'l1', rightshoulder = 'r1' }
-- O sistema chama os botões pela posição, como em um controle de Xbox: o A do Brick chega como 'b', e o X, como 'y'.
local TROCA = { a = 'b', b = 'a', x = 'y', y = 'x' }
local preso, eixo = {}, { x = 0, y = 0 }
local function aperta(n) return preso[n] end
local function direcao() local dx, dy = (aperta 'dir' and 1 or 0) - (aperta 'esq' and 1 or 0), (aperta 'baixo' and 1 or 0) - (aperta 'cima' and 1 or 0) if dx == 0 then dx = eixo.x end if dy == 0 then dy = eixo.y end return dx, dy end
local function pausa() return { 'Continuar', Sons.semMusica and 'Música: desligada' or 'Música: ligada', Sons.mudo and 'Sons: desligados' or 'Sons: ligados', opcoes.troca and 'Botões: como no Brick' or 'Botões: como no Xbox', confirma and 'Perder esta partida? Aperte de novo' or 'Jogo novo', 'Sair' } end
local function volta() estado = 'jogo' confirma = false end
local function escolhe()
  if estado == 'fim' then if sel == 1 then P.acabou, P.fim = false, false volta() else jogoNovo() end return end
  if sel == 1 then volta() elseif sel == 2 then Sons.semMusica = not Sons.semMusica salvaOpcoes() elseif sel == 3 then Sons.mudo = not Sons.mudo salvaOpcoes() Sons.toca 'estrela' elseif sel == 4 then opcoes.troca = not opcoes.troca salvaOpcoes()
  elseif sel == 5 then if confirma then confirma = false jogoNovo() else confirma = true end else love.event.quit() end
end
local function apertou(n)
  if n == 'select' and preso.start or n == 'start' and preso.select then love.event.quit() return end
  if estado == 'jogo' then
    if n == 'start' then if not P.acabou then estado, sel, confirma = 'pausa', 1, false; P.pan = false end elseif n == 'a' then P.acao() elseif n == 'x' then P.luneta() elseif n == 'b' then P.pan = not P.acabou and P.lente() == 0
    elseif n == 'y' and P.gatos == 4 and not P.acabou and P.lente() == 0 then estado = 'mapa'; P.pan = false X.abreMapa() end
  elseif estado == 'pausa' or estado == 'fim' then local total = estado == 'fim' and 2 or 6
    if n == 'cima' then sel = (sel - 2) % total + 1 confirma = false elseif n == 'baixo' then sel = sel % total + 1 confirma = false elseif n == 'a' then escolhe() elseif estado == 'pausa' and (n == 'b' or n == 'start') then volta() end
  elseif estado == 'mapa' then if n == 'a' then X.perto = not X.perto elseif n == 'b' or n == 'y' or n == 'start' then estado = 'jogo' P.camera(0, 0, 0, true) end end
end
local function solta(n) if n == 'b' and P then P.pan = false end end
local function tecla(n, sim) if not n then return end if sim then if not preso[n] then preso[n] = true apertou(n) end elseif preso[n] then preso[n] = nil solta(n) end end
local function trocado(b) local n = BOTOES[b] return opcoes.troca and TROCA[n] or n end
function love.keypressed(k) tecla(TECLAS[k], true) end function love.keyreleased(k) tecla(TECLAS[k], false) end
function love.gamepadpressed(_, b) tecla(trocado(b), true) end
function love.gamepadreleased(_, b) local n = BOTOES[b] tecla(n, false) if TROCA[n] then tecla(TROCA[n], false) end end
function love.gamepadaxis(_, e, v) if e == 'leftx' then eixo.x = v > .5 and 1 or v < -.5 and -1 or 0 elseif e == 'lefty' then local a = eixo.y; eixo.y = v > .5 and 1 or v < -.5 and -1 or 0 if eixo.y ~= a and eixo.y ~= 0 and estado ~= 'jogo' and estado ~= 'mapa' then apertou(eixo.y > 0 and 'baixo' or 'cima') end end end
function love.joystickhat(j, _, h) if j:isGamepad() then return end tecla('cima', h:find 'u' ~= nil) tecla('baixo', h:find 'd' ~= nil) tecla('esq', h:find 'l' ~= nil) tecla('dir', h:find 'r' ~= nil) end
function love.focus(f) if not f then preso = {} eixo.x, eixo.y = 0, 0 if P then P.pan = false end end end
function love.joystickremoved() preso = {} eixo.x, eixo.y = 0, 0 end

-- ---------- quadro a quadro ----------
function love.update(s)
  quadros = quadros + 1; local dt = U.lim(s * 1000, 1, 50)
  if estado == 'abrindo' then if quadros > 2 then abre() end return end
  local fechado = estado == 'sorteando' or estado == 'chegando'; C.passa(fechado and .012 or nil) Sons.passa(dt)
  local r = prontos:pop() if r then if not r[2] then print('sorteio falhou', r[1], r[3]) sorteia(sementeNova()) if estado == 'sorteando' then guardado = nil end else proxima = r[2] end end
  if fio:getError() then error(fio:getError()) end
  if estado == 'sorteando' and proxima then local d = guardado; guardado = nil comeca(proxima, d) end
  if estado == 'chegando' and quadros - abriuEm > 3 and (C.faltam() == 0 or quadros - abriuEm > 300) then estado = 'jogo' end -- espera as primeiras imagens
  if estado == 'jogo' then
    local dx, dy = direcao() if P.pan then P.passa(dt, 0, 0, dx, dy) else P.passa(dt, dx, dy, 0, 0) end
    if preso.l1 or preso.r1 then P.aproxima(math.exp((preso.r1 and 1 or -1) * dt * .0012)) end if P.fim then estado, sel = 'fim', 1 salva() end
  end
  desdeSalvar = desdeSalvar + dt if P.M and (P.mudou or desdeSalvar > 15000 and estado == 'jogo') then salva() end
end
local CONTROLES = 'A: porta e muro    B + direcional: olhar\nX: luneta    Y: mapa    L1 e R1: zoom'
function love.draw()
  if estado == 'abrindo' or estado == 'sorteando' then X.espera(estado == 'abrindo' and 'Abrindo as lojas' or 'Sorteando as ruas') return end
  if estado == 'chegando' then P.desenha() X.espera 'Abrindo as lojas' return end
  if estado == 'mapa' then X.mapa(U.lim(love.timer.getDelta() * 1000, 1, 50), direcao()) return end
  P.desenha() X.jogo(U.lim(love.timer.getDelta() * 1000, 1, 50))
  if estado == 'pausa' then X.menu('Pausa', pausa(), sel, CONTROLES) elseif estado == 'fim' then X.fim(sel) end
end
function love.quit() if P and P.M then salva() salvaOpcoes() end if fioGuarda then guardar:push 'fim' fioGuarda:wait() end love.thread.getChannel('parar'):push(true) pedidos:push 'fim' C.fecha() if Sons then Sons.cala() end return false end

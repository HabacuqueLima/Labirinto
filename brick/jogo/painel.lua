-- O que fica por cima da cidade: contador de gatos, bolsa, avisos, menus, fim e o mapa inteiro.
local U, T, P, Menina, Amigos, Cidade, Pecas, Sons = require 'util', require 'tela', require 'partida', require 'menina', require 'amigos', require 'cidade', require 'pecas', require 'sons'
local g, floor, max, min = love.graphics, math.floor, math.max, math.min
local X = { mapaZ = 1, mu = .5, mv = .5 }
local E, fontes, lente = 1, {}, nil -- E: pontos da tela por unidade da página
local TINTA, OURO, VINHO, CREME, CLARA, TITULO = { U.cor '#2b1b15' }, { U.cor '#ffd23a' }, { U.cor '#8f2430' }, { U.cor '#fff3d0' }, { U.cor '#fff3d0' }, { U.cor '#ffe08a' }
local function agora() return love.timer.getTime() * 1000 end
local function fonte(qual, tam) local k = qual .. tam if not fontes[k] then fontes[k] = g.newFont('fontes/' .. qual .. '.ttf', floor(tam * E + .5)) end return fontes[k] end
local function cor(c, a) g.setColor(c[1], c[2], c[3], a or 1) end
function X.abre()
  E = min(T.L / 540, T.A / 405); X.E = E
  local d = love.image.newImageData(160, 120) -- a borda escura da luneta
  d:mapPixel(function(x, y) local r = math.sqrt(((x + .5) / 160 - .5) ^ 2 / .72 ^ 2 + ((y + .5) / 120 - .5) ^ 2 / .58 ^ 2) local a, cr, cg, cb = U.entre({ { 0, 0, 20, 12, 32 }, { .72, 0, 20, 12, 32 }, { .84, .55, 20, 12, 32 }, { 1, 1, 20, 12, 32 }, { 9, 1, 20, 12, 32 } }, r) return cr / 255 * a, cg / 255 * a, cb / 255 * a, a end)
  lente = g.newImage(d)
end
local function caixa(x, y, w, h, fundo, borda, a, raio)
  U.formas(); borda, raio = (borda or 3) * E, (raio or 12) * E cor(TINTA, a) g.setLineWidth(1.5) g.rectangle('fill', x, y, w, h, raio, raio, 12) g.rectangle('line', x, y, w, h, raio, raio, 12)
  cor(fundo, a) g.rectangle('fill', x + borda, y + borda, w - 2 * borda, h - 2 * borda, raio - borda, raio - borda, 12)
end
local function texto(s, f, x, y, w, onde, c, a) g.setFont(f) U.formas() cor(c, a) g.printf(s, floor(x), floor(y), w, onde or 'center') end
local function linhas(s, f, w) local _, l = f:getWrap(s, w) return #l end
local function botao(letra, x, y, r) U.formas() cor(TINTA) g.circle('fill', x, y, r, 28) g.circle('line', x, y, r, 28) cor(OURO) g.circle('fill', x, y, r - 2 * E, 28) local f = fonte('JosefinSans', 14) texto(letra, f, x - r, y - f:getAscent() * .5 - 1 * E, 2 * r, 'center', TINTA) end
local function pulso(n) local t = P.pulso[n] and (agora() - P.pulso[n]) / 400 or 1 return t < 1 and 1 + .25 * math.sin(t * math.pi) or 1 end
local function turma(x, y, s) -- os quatro gatos; os que faltam ficam em sombra
  U.imagens() for i = 0, 3 do if P.tem('gato' .. i) then g.setColor(1, 1, 1, 1) else g.setColor(0, 0, 0, .35) end g.draw(Amigos.img, Amigos.quads[i][0], x + i * 66 * s, y, 0, 66 * s / 150, 66 * s / 150) end
end

local ultima, op = nil, 0
local function dica(dt)
  if P.dica then ultima = P.dica end local vale = P.dica and not (P.dica.ate and agora() > P.dica.ate); op = U.lim(op + (vale and 1 or -1) * dt / 350, 0, 1)
  if P.dica and not vale then P.dica = nil end if op <= 0 or not ultima then return end
  local ft, fx = fonte('Lobster', 32), fonte('JosefinSans', 17); fx:setLineHeight(1.3); local longa = #ultima.texto > 130; local larg = (longa and 430 or 350) * E; local w = larg
  if ultima.titulo == '' or #ultima.texto < 60 then w = min(larg, max(ft:getWidth(ultima.titulo), fx:getWidth(ultima.texto))) + 2 end
  local n = linhas(ultima.texto, fx, w); local ht = ultima.titulo ~= '' and 38 * E or 0; local h = ht + n * fx:getHeight() * 1.3 + 26 * E; local bw = w + 44 * E; local x, y = (T.L - bw) / 2, longa and T.A - h - 14 * E or 62 * E -- os avisos compridos vão embaixo, para não tapar a menina
  caixa(x, y, bw, h, VINHO, 3, op) if ht > 0 then texto(ultima.titulo, ft, x, y + 11 * E, bw, 'center', TITULO, op) end texto(ultima.texto, fx, x + 22 * E, y + ht + 15 * E, w, 'center', CLARA, op)
end
function X.jogo(dt)
  local e = P.lente() if e > 0 then U.imagens() U.tinta(e) g.draw(lente, 0, 0, 0, T.L / 160, T.A / 120) end
  local k = pulso 'gatos' local x, y, w, h = 12 * E, 12 * E, 92 * E, 42 * E
  g.push() g.translate(x + w / 2, y + h / 2) g.scale(k) g.translate(-x - w / 2, -y - h / 2)
  caixa(x, y, w, h, CREME) U.imagens() g.setColor(1, 1, 1, 1) Menina.figura('gato', x + 10 * E, y + 7 * E, .7 * E) local f = fonte('JosefinSans', 18) texto(P.gatos .. '/4', f, x + 40 * E, y + 13 * E, 44 * E, 'center', TINTA) g.pop()
  -- bolsa: chaves e picaretas
  local l = {} for i = 0, 4 do if P.chaves[i] then l[#l + 1] = 'item-chave' .. i end end if P.picaretas > 0 then l[#l + 1] = 'item-picareta' end
  if #l > 0 then
    local n = P.picaretas > 0 and '×' .. P.picaretas or ''; local tw = n ~= '' and fonte('JosefinSans', 19):getWidth(n) + 4 * E or 0; w, h = #l * 52 * E + tw + 22 * E, 52 * E; y = T.A - h - 16 * E; k = pulso 'bolsa'
    g.push() g.translate(x + w / 2, y + h / 2) g.scale(k) g.translate(-x - w / 2, -y - h / 2) caixa(x, y, w, h, CREME)
    for i, q in ipairs(l) do P.item(q, x + (i - 1) * 52 * E + 1 * E, y - 10 * E, 72 * E) end if n ~= '' then texto(n, fonte('JosefinSans', 19), x + #l * 52 * E + 10 * E, y + 18 * E, tw + 4 * E, 'left', TINTA) end g.pop()
  end
  local dx = T.L - 14 * E
  if P.tem 'luneta' then dx = dx - 54 * E y = T.A - 70 * E caixa(dx, y, 54 * E, 54 * E, CREME) local claro = P.lunetaPronta() and 1 or .35 P.item('achado-luneta', dx - 12 * E, y - 12 * E, 80 * E, claro) if claro == 1 then botao('X', dx + 50 * E, y + 3 * E, 12 * E) end dx = dx - 16 * E end
  if P.gatos == 4 then dx = dx - 54 * E y = T.A - 70 * E caixa(dx, y, 54 * E, 54 * E, CREME) U.imagens() g.setColor(1, 1, 1, 1) Menina.figura('mapa', dx + 9 * E, y + 9 * E, .9 * E) botao('Y', dx + 50 * E, y + 3 * E, 12 * E) end
  P.sobra = (#l > 0 or P.tem 'luneta' or P.gatos == 4) and 60 * E or 0
  if P.pan then local s = 'Solte o B para voltar à menina'; f = fonte('JosefinSans', 17); w = f:getWidth(s) + 36 * E caixa((T.L - w) / 2, T.A - 58 * E, w, 40 * E, CREME) texto(s, f, (T.L - w) / 2, T.A - 46 * E, w, 'center', TINTA) end
  dica(dt)
end
local function opcao(s, x, y, w, sel) local h, f = 38 * E, fonte('JosefinSans', 18) if sel then U.formas() cor(CLARA) g.rectangle('fill', x - 3 * E, y - 3 * E, w + 6 * E, h + 6 * E, 14 * E, 14 * E, 12) end caixa(x, y, w, h, sel and OURO or CREME) texto(s, f, x, y + 11 * E, w, 'center', TINTA) end
local function veu(a) U.formas() g.setColor(28 / 255, 18 / 255, 48 / 255, a) g.rectangle('fill', 0, 0, T.L, T.A) end
function X.menu(titulo, itens, sel, rodape)
  veu(.6) local w, f = 340 * E, fonte('JosefinSans', 14); f:setLineHeight(1.3); local hr = rodape and linhas(rodape, f, w - 40 * E) * f:getHeight() * 1.3 + 8 * E or 0; local h = 68 * E + #itens * 43 * E + hr; local x, y = (T.L - w) / 2, (T.A - h) / 2
  caixa(x, y, w, h, VINHO, 4, 1, 16) texto(titulo, fonte('Lobster', 36), x, y + 14 * E, w, 'center', TITULO) for i, s in ipairs(itens) do opcao(s, x + 24 * E, y + (60 + (i - 1) * 43) * E, w - 48 * E, i == sel) end
  if rodape then texto(rodape, f, x + 20 * E, y + h - hr - 2 * E, w - 40 * E, 'center', CLARA) end
end
function X.fim(sel)
  veu(.6) local w, h = 350 * E, 388 * E local x, y = (T.L - w) / 2, (T.A - h) / 2 caixa(x, y, w, h, VINHO, 4, 1, 16)
  U.imagens() g.setColor(1, 1, 1, 1) Menina.figura('taca', x + w / 2 - 42 * E, y + 12 * E, .84 * E) texto('Você chegou!', fonte('Lobster', 40), x, y + 92 * E, w, 'center', TITULO)
  local s = max(1, floor(P.ms / 1000 + .5)); local m, r = floor(s / 60), s % 60; local f = fonte('JosefinSans', 17); f:setLineHeight(1.3)
  texto('Você encontrou a torre do relógio em ' .. (m > 0 and m .. ' min' .. (r > 0 and ' ' .. r .. ' s' or '') or r .. ' s') .. '.', f, x + 20 * E, y + 148 * E, w - 40 * E, 'center', CLARA)
  turma(x + w / 2 - 110 * E, y + 192 * E, .84 * E); local f2 = fonte('JosefinSans', 15); f2:setLineHeight(1.3)
  texto(('Portas abertas: %d de %d. Muros derrubados: %d. Surpresas nos becos: %d de 11.'):format(P.abertas, #P.M.portas, P.caidos, P.surpresas), f2, x + 16 * E, y + 246 * E, w - 32 * E, 'center', CLARA)
  opcao(P.surpresas == 11 and P.gatos == 4 and 'Continuar passeando' or 'Continuar procurando', x + 24 * E, y + 288 * E, w - 48 * E, sel == 1) opcao('Jogar de novo', x + 24 * E, y + 335 * E, w - 48 * E, sel == 2)
end
function X.mapa(dt, dx, dy) -- a cidade inteira: mostra onde ela está e as portas trancadas, sem marcar o caminho
  local alvo = X.perto and 2.6 or 1; X.mapaZ = X.mapaZ + (alvo - X.mapaZ) * (1 - math.exp(-dt / 110)); local base = min(T.L / 8000, T.A / 6000)
  T.z = base * X.mapaZ; local mx, my = min(.5, T.L / T.z / 16000), min(.5, T.A / T.z / 12000)
  if X.perto then X.mu = X.mu + dx * dt * .00035; X.mv = X.mv + dy * dt * .00045 end X.mu, X.mv = U.lim(X.mu, mx, 1 - mx), U.lim(X.mv, my, 1 - my)
  g.clear(28 / 255, 24 / 255, 48 / 255) T.cx, T.cy, T.luz = X.mu * 8000, X.mv * 6000, 0; T.mede() T.entra() Cidade.mapa() Pecas.mapa() T.sai()
  local function tela(x, y) return (x - T.x0) * T.z, (y - T.y0) * T.z end U.formas()
  for i, q in ipairs(P.M.portas) do if not P.obras[q[2] * 16 + q[1]] then local x, y = tela((q[1] + 1) * 500, P.J.alt[q[2] * 16 + q[1]] - 80); local l = 7 * E cor(TINTA) g.rectangle('fill', x - l - 2 * E, y - l - 2 * E, 2 * l + 4 * E, 2 * l + 4 * E, 5 * E, 5 * E) g.setColor(1, 1, 1) g.rectangle('fill', x - l, y - l, 2 * l, 2 * l, 4 * E, 4 * E) g.setColor(U.cor(P.HEX[i - 1])) g.rectangle('fill', x - l + 2 * E, y - l + 2 * E, 2 * l - 4 * E, 2 * l - 4 * E, 2 * E, 2 * E) end end
  local x, y = P.J.xy(P.p) x, y = tela(x, y - 70) local r = 9 * E * (1 + .25 * (1 - math.cos(agora() / 800 * math.pi))) cor(TINTA) g.circle('fill', x, y, r + 2 * E, 32) g.setColor(1, 1, 1) g.circle('fill', x, y, r, 32) g.setColor(U.cor '#ffc928') g.circle('fill', x, y, r - 2 * E, 32)
  local s, f = X.perto and 'A: ver tudo      B: voltar ao jogo' or 'A: ver de perto      B: voltar ao jogo', fonte('JosefinSans', 16); local w = f:getWidth(s) + 40 * E caixa((T.L - w) / 2, T.A - 48 * E, w, 38 * E, CREME) texto(s, f, (T.L - w) / 2, T.A - 37 * E, w, 'center', TINTA)
end
function X.abreMapa() local x, y = P.J.xy(P.p) X.perto, X.mapaZ, X.mu, X.mv = false, 1, x / 8000, y / 6000 end
function X.espera(s) g.clear(28 / 255, 24 / 255, 48 / 255) texto('Labirinto', fonte('Lobster', 60), 0, T.A * .32, T.L, 'center', TITULO) texto(s .. ('.'):rep(1 + floor(agora() / 400) % 3), fonte('JosefinSans', 19), 0, T.A * .55, T.L, 'center', CLARA) end
return X

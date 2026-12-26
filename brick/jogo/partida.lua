-- A partida: o que acontece quando a menina anda, acha coisas, abre portas e derruba muros. Segue jogo.js.
local U, T, Regras = require 'util', require 'tela', require 'regras'
local Cidade, Pecas, Gente, Luzes, Cenas, Baloes, Amigos, Menina, Sons = require 'cidade', require 'pecas', require 'gente', require 'luzes', require 'cenas', require 'baloes', require 'amigos', require 'menina', require 'sons'
local CIDADE = require('dados.caminhos').CIDADE
local g, floor, abs, max, min = love.graphics, math.floor, math.abs, math.max, math.min
local COLS, LARG, ALT, VEL, VELESC, PE, PERTO, LUNETA = 16, 8000, 6000, 400, 330, 12, 45, 1.7
local P = { CORES = { [0] = 'vermelha', 'azul', 'verde', 'amarela', 'roxa' }, HEX = { [0] = '#d93a32', '#2f7fe0', '#2fa35a', '#f2b51f', '#9a55d0' } }
local GATO = { [0] = 'preto', 'frajola', 'tricolor', 'branco de rabo cinza' }
local PECA = { chapeu = { 'Chapéu de palha', 'Ficou ótimo nela!' }, sombrinha = { 'Guarda-chuva', 'Para desfilar pela cidade.' }, patins = { 'Patins', 'Agora ela anda mais rápido!' }, lanterna = { 'Lanterna', 'Ilumina os bairros escuros.' }, luneta = { 'Luneta', 'Aperte X para ver mais longe.' }, giz = { 'Giz mágico', 'Marca por onde ela já passou. O X é beco sem saída.' } }
local VAO = { magico = 118, realejo = 118, fonte = 100, flores = 100, fogos = 85 }
local AJUDA = 'Use o direcional para andar e usar as escadas. Ache as chaves das portas, derrube muros com a picareta e chegue à torre do relógio! O caminho e as lojas mudam a cada jogo.'
local achadosImg, achadosQ, M, J, saidas, escada
local onde, trilha, tranco, insiste, espera, lado, saiu, plano, anda, bateu = -1, 0, 0, nil, 0, 1, true, {}, false, -9e9
local longe, tempoLonge, zPerto, recarga, efeitos = 0, 0, 0, 0, {}
local function agora() return love.timer.getTime() * 1000 end
local function gatoDe(a) return tonumber(a.tipo:match '^gato(%d)') end
local function tem(n) return P.itens[n] end
P.tem = tem
function P.abre()
  achadosImg = require('carga').fixa 'achados.png'; achadosQ = {} for n, q in pairs(require('dados.folhas').achados) do achadosQ[n] = g.newQuad(q[1], q[2], 196, 196, achadosImg:getDimensions()) end
  P.zoom = P.zoom or 1.15
end
function P.item(n, x, y, l, a) U.imagens() U.tinta(a or 1) g.draw(achadosImg, achadosQ[n], x, y, 0, l / 196, l / 196) end -- quadrado de lado l
function P.avisa(titulo, texto, dura) P.dica = { titulo = titulo, texto = texto, ate = dura and agora() + dura or nil } end
local function calaDica() if P.dica then P.dica.ate = min(P.dica.ate or 9e15, agora()) end end
function P.zMin() return max(T.L / 1150, T.A / 2300) end -- o zoom mínimo mostra pouco mais que uma parte: o mapa completo nunca aparece

local function conta() -- o que está na bolsa: o que foi achado menos o que já foi usado
  local caidos, abertas, n, chaves = 0, 0, 0, {}
  for k in pairs(P.obras) do if J.fechados[k].muro then caidos = caidos + 1 else abertas = abertas + 1 end end
  P.itens, P.surpresas = {}, Cenas.total
  for i in pairs(P.achou) do local a = M.achados[i] if a.tipo == 'picareta' then n = n + 1 elseif a.tipo == 'chave' then local q = M.portas[a.cor + 1] if not P.obras[q[2] * COLS + q[1]] then chaves[a.cor] = true end else P.itens[a.tipo] = true if PECA[a.tipo] then P.surpresas = P.surpresas + 1 end end end
  P.picaretas, P.chaves, P.caidos, P.abertas, P.gatos = n - caidos, chaves, caidos, abertas, Amigos.total()
end
function P.monta(m, d) -- m: labirinto sorteado; d: partida guardada, se houver
  M = m; P.M = m; J = Regras(CIDADE, M); P.J = J; P.p = J.inicio; P.obras, P.achou, P.passou = {}, {}, {}; onde = -1
  saidas, escada = {}, {} for i = 0, COLS * CIDADE.andares - 1 do saidas[i] = J.alt[i] and #J.vizinhos(i) or 0 end
  for _, q in ipairs(M.portas) do for k = 0, 1 do local i = q[2] * COLS + q[1] + k; saidas[i] = saidas[i] + 1 end end
  for _, e in ipairs(M.escadas) do escada[e[2] * COLS + e[1]] = e end
  Pecas.monta(M, J.alt, P.obras); Cenas.monta(M.cenas); local vaos, topos = {}, {} for i, c in ipairs(M.cenas) do vaos[i] = { x = c.x, y = c.y, r = c.r, vao = VAO[c.tipo] } end
  local luz, gatos = Cidade.monta(M)
  Gente.monta(vaos, gatos, function(x, y) local c, r = floor(x / 500), 0 while not J.alt[r * COLS + c] or J.alt[r * COLS + c] < y do r = r + 1 end return J.guia(r, x) end, M.semente)
  Baloes.monta(vaos) for i, e in ipairs(M.escadas) do topos[i] = { e[4], J.alt[(e[2] - 1) * COLS + e[1]] } end Luzes.monta(topos, luz); Amigos.zera()
  P.ms, P.comecou, P.venceu, P.acabou, P.fim = 0, false, false, false, false; trilha, tranco, insiste, espera, lado, saiu, plano, efeitos = 0, 0, nil, 0, 1, true, {}, {}; longe, tempoLonge, recarga = 0, 0, 0; P.pan = false; P.pulso = {}
  if d then
    Cenas.repoe(d.cenas) for _, v in ipairs(d.passou) do P.passou[v] = true end for _, k in ipairs(d.obras) do if J.fechados[k] then P.obras[k] = -1e12; J.abrir(k) end end
    P.p = { r = d.r, x = d.x }; P.ms, P.comecou, P.venceu = d.ms, d.comecou, d.venceu; saiu = not J.chegou(P.p) for _, i in ipairs(d.achou) do if M.achados[i] then P.achou[i] = true end end
    for i in pairs(P.achou) do local k = gatoDe(M.achados[i]) if k then Amigos.entra(k, P.p, J) end end for _, i in ipairs(d.soltos) do Baloes.soltos[i] = true end
  end
  conta() T.z = P.zMin() * P.zoom; T.cx, T.cy = J.xy(P.p); T.cy = T.cy - 130 P.camera(0, 0, 0, true)
  P.dica = nil if not P.comecou then P.avisa('Labirinto', AJUDA) end
  P.mudou = true
end
local function chaves(t) local o = {} for k in pairs(t) do o[#o + 1] = k end return o end
function P.guarda() -- o que é preciso para continuar depois; a escada vira o pé dela
  local p = P.p.e and { r = P.p.e.r, x = P.p.e.xb } or P.p
  return { v = 1, semente = M.semente, tentativa = M.tentativas, r = p.r, x = p.x, ms = floor(P.ms), comecou = P.comecou, venceu = P.venceu, obras = chaves(P.obras), achou = chaves(P.achou), cenas = chaves(Cenas.vistas), soltos = chaves(Baloes.soltos), passou = chaves(P.passou) }
end

local function recolhe(i)
  local a = M.achados[i]; local gato = gatoDe(a); P.achou[i] = true
  if gato then Amigos.entra(gato, P.p, J, a.x, a.y + PE) end conta() Sons.toca(gato and 'amigo' or 'tesouro')
  if gato then local l = Amigos.lado(P.p, J); efeitos[#efeitos + 1] = { t = 'coracao', x = P.p.x + (l ~= 0 and l or -lado) * 36, y = a.y - 68, t0 = agora(), dura = 1900 }; P.pulso.gatos = agora()
  else efeitos[#efeitos + 1] = { t = 'achado', n = 'achado-' .. a.tipo .. (a.cor or ''), x = a.x, y = a.y, t0 = agora(), dura = 850 }; P.pulso.bolsa = agora() end
  if a.tipo == 'chave' then P.avisa('Chave ' .. P.CORES[a.cor], 'Ela abre a porta ' .. P.CORES[a.cor] .. '.', 3200)
  elseif a.tipo == 'picareta' then P.avisa('Picareta', 'Derruba um muro de tijolos, à sua escolha.', 3200)
  elseif gato then if P.gatos == 4 then P.avisa('Os quatro gatos!', 'A turma está completa! Agora você pode abrir o mapa da cidade inteira quando quiser, no botão Y.', 7000) else P.avisa('Gato ' .. GATO[gato], 'Ele vai com ela até a torre!', 3600) end
  else P.avisa(PECA[a.tipo][1], PECA[a.tipo][2], 3800) end
  P.mudou = true
end
local function usa(item, o, s) -- abre a porta ou derruba o muro
  espera = o.muro and 750 or 600; P.obras[o.id] = agora() + (o.muro and 300 or 250); J.abrir(o.id); insiste = nil; lado = s; Sons.toca(o.muro and 'muro' or 'porta'); conta(); P.mudou = true
  local x, y = J.xy(P.p); efeitos[#efeitos + 1] = { t = 'usa', n = 'item-' .. item, x = x, y = y - 34, s = s, muro = o.muro, t0 = agora(), dura = 620 }
end
local function ondeEsta(i, r, x) -- dica de direção da chave, vista da porta
  local a for _, q in ipairs(M.achados) do if q.cor == i then a = q end end
  local v, h = a.r < r - 1 and 'mais acima' or a.r > r + 1 and 'mais abaixo', a.x < x - 900 and 'à esquerda' or a.x > x + 900 and 'à direita'
  return v and h and v .. ', ' .. h or v or h or 'bem perto'
end
local function bate(s) -- tentou passar por uma barreira
  local o = J.obstaculo(P.p, s); lado = s
  if o and o.porta then local cor = P.CORES[o.porta]
    if P.chaves[o.porta] then usa('chave' .. o.porta, o, s) P.avisa('', 'A porta ' .. cor .. ' abriu!', 2000) return end
    P.avisa('Porta trancada', 'A chave ' .. cor .. ' está em um beco ' .. ondeEsta(o.porta, o.r, o.x) .. '.', 4200)
  elseif o then local n = P.picaretas -- a primeira batida só avisa, para ninguém gastar a picareta sem querer
    if n > 0 and insiste == o.id then usa('picareta', o, s) P.avisa('', n > 2 and ('O muro caiu! Restam %d picaretas.'):format(n - 1) or n == 2 and 'O muro caiu! Resta 1 picareta.' or 'O muro caiu! A picareta se quebrou.', 2400) return end
    insiste = o.id; P.avisa('', n == 0 and 'Uma picareta derrubaria este muro.' or 'Insista para derrubar o muro com a picareta.', 3000)
  end
  Sons.toca(o and o.porta and 'trancada' or 'bloqueio'); bateu = agora()
end
function P.acao() -- botão A: porta ou muro ao lado dela
  if P.acabou or espera > 0 or P.p.e then return end
  for _, s in ipairs { lado, -lado } do if J.obstaculo(P.p, s) then bate(s) return end end
  if P.comecou then calaDica() end
end
function P.luneta() if longe > 0 or tempoLonge > 0 or agora() < recarga or not tem 'luneta' or P.acabou then return end zPerto = T.z; tempoLonge = 4200; Sons.toca 'luneta' end
function P.lunetaPronta() return tempoLonge <= 0 and longe <= 0 and agora() >= recarga end
function P.lente() return longe * longe * (3 - 2 * longe) end

local function passo(dt, dx, dy)
  local t = agora()
  if espera > 0 then espera = espera - dt; anda = false return end
  if P.acabou then dx, dy = 0, 0 end
  local p = P.p; local dist, x0, y0 = (p.e and VELESC or tem 'patins' and VEL * 1.35 or VEL) * dt / 1000, J.xy(p)
  if dx ~= 0 or dy ~= 0 then plano = {} p = J.mover(p, dx, dy, dist) elseif #plano > 0 then p = J.seguir(p, plano, dist) end
  P.p = p; local x, y = J.xy(p); local andou = abs(x - x0) + abs(y - y0) > .01 if x - x0 > .5 then lado = 1 elseif x - x0 < -.5 then lado = -1 end
  if andou and not P.comecou then P.comecou = true calaDica() end if P.comecou and not P.venceu then P.ms = P.ms + dt end
  if andou then trilha = trilha + math.sqrt((x - x0) ^ 2 + (y - y0) ^ 2); local r = not p.e and tem 'patins'; local n = p.e and 80 or r and 170 or 120 if trilha >= n then trilha = trilha % n Sons.toca(p.e and 'degrau' or r and 'rolar' or 'passo') end else trilha = 70 end
  if dx ~= 0 and not andou and not p.e and not P.acabou then if tranco <= 0 then bate(dx) tranco = 650 end tranco = tranco - dt else tranco = 0 end
  if andou and not p.e then local caes, gatos = Gente.chama(p.r, p.x, t) if caes > 0 then Sons.toca 'latido' end if gatos > 0 then Sons.toca 'miado' end end
  if not p.e and P.comecou then local c = Cenas.chega(p.r, p.x, t) if c then Sons.toca(c) conta() P.mudou = true end end
  local c, r = J.celula(p); local aqui = r * COLS + c if onde >= 0 and aqui ~= onde then P.passou[min(onde, aqui) .. '_' .. max(onde, aqui)] = true end onde = aqui
  if andou and not p.e and Baloes.passa(p.r, p.x, t) > 0 then Sons.toca 'balao' end
  for i, a in ipairs(M.achados) do if not P.achou[i] and abs(a.y + PE - y) < 14 and abs(a.x - x) < PERTO then recolhe(i) end end
  anda = andou
  if not J.chegou(p) then saiu = true elseif not P.acabou and saiu then P.acabou, P.venceu, saiu = true, true, false; plano = J.rota(p, J.porta); P.pan = false end -- entrou no andar da torre: caminha até a porta e termina
  if P.acabou and not P.fim and #plano == 0 then P.fim = true; P.dica = nil; Sons.toca 'chegada'; P.mudou = true end
end
function P.camera(dt, panx, pany, ja)
  local z = T.z
  if tempoLonge > 0 or longe > 0 then
    tempoLonge = tempoLonge - dt; longe = U.lim(longe + (tempoLonge > 0 and 1 or -1) * dt / 650, 0, 1); local e = P.lente(); z = 1 / ((1 - e) / zPerto + e * LUNETA / P.zMin()) if longe == 0 then z = zPerto; recarga = agora() + 12000 end
  else z = P.zMin() * P.zoom end
  T.z = z; local mx, my, sobra = T.L / 2 / z, T.A / 2 / z, P.sobra and P.sobra / z or 0
  if P.pan and (panx ~= 0 or pany ~= 0) then T.cx = T.cx + panx * dt * .9 / z; T.cy = T.cy + pany * dt * .9 / z
  elseif not P.pan then local x, y = J.xy(P.p); local k = ja and 1 or 1 - math.exp(-dt / 170); local ax, ay = U.lim(x, mx, LARG - mx), U.lim(y - 130, my, max(my, ALT + sobra - my)) T.cx = T.cx + (ax - T.cx) * k; T.cy = T.cy + (ay - T.cy) * k end
  T.cx = U.lim(T.cx, mx, LARG - mx); T.cy = U.lim(T.cy, my, max(my, ALT + sobra - my))
end
function P.aproxima(k) P.zoom = U.lim(P.zoom * k, 1, 2.4) end
function P.passa(dt, dx, dy, panx, pany) passo(dt, dx, dy) Amigos.anda(P.p, J, dt) P.camera(dt, panx, pany) T.segue(dt) end

local function centro(i) local x = i % COLS * 500 + 250 return J.xy { r = floor(i / COLS), x = x } end
local function tracos(l, resto) -- linha tracejada: 20 de risco, 19 de vão, com pontas redondas
  local cheio, falta = true, 20
  for i = 3, #l, 2 do local ax, ay, bx, by = l[i - 2], l[i - 1], l[i], l[i + 1]; local d = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2); local p = 0
    while p < d do local n = min(falta, d - p) if cheio then local x0, y0, x1, y1 = ax + (bx - ax) * p / d, ay + (by - ay) * p / d, ax + (bx - ax) * (p + n) / d, ay + (by - ay) * (p + n) / d g.line(x0, y0, x1, y1) if falta == 20 then g.circle('fill', x0, y0, 3.25, 8) end if n == falta then g.circle('fill', x1, y1, 3.25, 8) end end p = p + n; falta = falta - n if falta <= 1e-6 then cheio = not cheio; falta = cheio and 20 or 19 end end
  end
end
local function giz() -- riscos no chão por onde ela já passou
  U.formas() T.programa 'LISO' g.setColor(1, .992, .949, .8) g.setLineWidth(6.5); local visto, ini = {}, J.inicio.r * COLS + floor(J.inicio.x / 500)
  for v in pairs(P.passou) do
    local a, b = v:match '(%d+)_(%d+)'; a, b = tonumber(a), tonumber(b); local ax, ay = centro(a); local bx, by = centro(b); visto[a] = true; visto[b] = true
    if max(ax, bx) > T.x0 - 260 and min(ax, bx) < T.x1 + 260 and by > T.y0 - 50 and ay < T.y1 + 50 then local l = {}
      if b - a == 1 then for i = 0, 10 do local x = ax + 50 * i; l[#l + 1] = x; l[#l + 1] = select(2, J.xy { r = floor(a / COLS), x = x }) - 13 end else local e = escada[b] if e then l = { bx, by - 13, e[3], by - 13, e[4], ay - 13, ax, ay - 13 } end end
      if #l > 0 then tracos(l) end
    end
  end
  g.setLineWidth(9) for i in pairs(visto) do if saidas[i] == 1 and i ~= ini and #J.vizinhos(i) < 2 then local x, y = centro(i) if x > T.x0 - 60 and x < T.x1 + 60 and y > T.y0 - 50 and y < T.y1 + 50 then g.line(x - 24, y - 26, x + 24, y - 2) g.line(x + 24, y - 26, x - 24, y - 2) end end end
end
local function efeito(e, t)
  local u = (t - e.t0) / e.dura if u >= 1 then return false end
  if u < 0 then return true end
  if e.t == 'achado' then local sobe, k, a = U.entre({ { 0, 0, 1, 1 }, { .45, 40, 1.9, 1 }, { 1, 230, .5, 0 } }, U.sai(u)); P.item(e.n, e.x - 70 * k, e.y - sobe - 100 * k, 140 * k, a)
  elseif e.t == 'coracao' then local k, sobe, a = U.entre({ { 0, .1, -24, 0 }, { .16, 1.25, 0, 1 }, { .28, .95, 0, 1 }, { .4, 1.2, 4, 1 }, { .52, .95, 8, 1 }, { .75, 1.05, 22, 1 }, { 1, .8, 60, 0 } }, U.sai(u)) U.imagens() U.tinta(a) Menina.figura('coracao', e.x, e.y - sobe, k * 1.15)
  else local dx, dy, gr, a = U.entre(e.muro and { { 0, 8, -20, -70, 1 }, { .4, 8, -24, -80, 1 }, { .67, 34, -4, 35, 1 }, { 1, 34, -4, 35, 0 } } or { { 0, 8, -30, 0, 1 }, { .5, 56, -26, 0, 1 }, { .75, 56, -26, 90, 1 }, { 1, 56, -26, 90, 0 } }, u * u) g.push() g.translate(e.x + e.s * dx, e.y + dy) g.scale(e.s, 1) g.rotate(math.rad(gr)) P.item(e.n, -70, -100, 140, a) g.pop() end
  return true
end
function P.desenha()
  local t = agora(); local p = P.p; local x, y = J.xy(p); local reta = p.e and p.e.xb == p.e.xt
  T.luz = tem 'lanterna' and Cidade.escuro(x, y) * (reta and .6 or 1) or 0; T.lx, T.ly = x, y - 70; T.mede(); T.entra()
  Cidade.desenha() Pecas.desenha(t) if tem 'giz' then giz() end Cenas.desenha(t, false) Gente.desenha(t, Baloes.soltos) Cenas.desenha(t, true) Luzes.desenha(t) Baloes.desenha(t)
  T.programa 'LISO' U.imagens()
  for i, a in ipairs(M.achados) do if not P.achou[i] and a.x > T.x0 - 80 and a.x < T.x1 + 80 and a.y > T.y0 - 50 and a.y < T.y1 + 110 then a.claro = a.claro or 1 - .5 * Cidade.escuro(a.x, a.y) g.setColor(a.claro, a.claro, a.claro, 1) g.draw(achadosImg, achadosQ['achado-' .. a.tipo .. (a.cor or '')], a.x - 70, a.y - 100, 0, 140 / 196, 140 / 196) end end
  Amigos.desenha() Menina.desenha(x, y - PE, t / 1000, { anda = anda, sobe = reta, lado = lado, tem = tem, bate = (t - bateu) / 1000 })
  T.programa('LISO', true) for i = #efeitos, 1, -1 do if not efeito(efeitos[i], t) then table.remove(efeitos, i) end end Baloes.voa(t)
  T.sai()
end
return P

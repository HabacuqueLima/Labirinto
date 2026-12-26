-- Sorteia o labirinto de uma partida. É o mesmo sorteio de sorteio.js: a mesma semente dá o mesmo labirinto nos dois.
-- Lugares são números a partir de 0: andar * colunas + coluna.
local bit = require 'bit'
local band, bxor, bor, rshift, lshift, tobit = bit.band, bit.bxor, bit.bor, bit.rshift, bit.lshift, bit.tobit
local floor, abs, exp, min, max = math.floor, math.abs, math.exp, math.min, math.max

local function imul(a, b) -- multiplicação de 32 bits, sem perder precisão
  local ah, al, bh, bl = rshift(a, 16), band(a, 0xffff), rshift(b, 16), band(b, 0xffff)
  return tobit(tobit(al * bl) + lshift(tobit(ah * bl + al * bh), 16))
end
local function filtra(l, f) local o = {} for _, v in ipairs(l) do if f(v) then o[#o + 1] = v end end return o end
local function fatia(l, n) local o = {} for i = 1, min(n, #l) do o[i] = l[i] end return o end
local function ordena(l, antes) -- mantém a ordem dos empates
  local d = {} for i, v in ipairs(l) do d[i] = { v, i } end
  table.sort(d, function(a, b) local q = antes(a[1], b[1]) if q == 0 then return a[2] < b[2] end return q < 0 end)
  for i, v in ipairs(d) do l[i] = v[1] end return l
end

-- tentativa: por onde começar, quando já se sabe quantas a semente gasta. desiste(): interrompe o sorteio.
return function(cidade, semente, tentativa, desiste)
  local COLS, ROWS, CW, BECOS, CAMINHO, VOLTA0, VOLTA1 = cidade.colunas, cidade.andares, 500, 30, 60, 106, 132
  local N, alt = COLS * ROWS, {}
  for i = 0, N - 1 do alt[i] = cidade.alturaPiso[i + 1] or false end
  local function id(c, r) return r * COLS + c end
  local S, T = id(cidade.inicio[1], cidade.inicio[2]), id(cidade.chegada[1], cidade.chegada[2])
  local estado = 0
  local function semear(a) estado = tobit(a) end
  local function R()
    estado = tobit(estado + 0x6D2B79F5); local a = estado
    local t = imul(bxor(a, rshift(a, 15)), bor(1, a)); t = bxor(tobit(t + imul(bxor(t, rshift(t, 7)), bor(61, t))), t)
    return (bxor(t, rshift(t, 14)) % 4294967296) / 4294967296
  end
  local function um(l) return l[floor(R() * #l) + 1] end
  local function mistura(l) for i = #l - 1, 1, -1 do local j = floor(R() * (i + 1)); l[i + 1], l[j + 1] = l[j + 1], l[i + 1] end return l end

  local EA, EB, EV, nE, ponta, usada, certo, semPorta, lojas
  local vagas, ordemVagas = {}, {}
  for i, v in ipairs(cidade.vagas) do local k = id(v[1], v[2]); vagas[k] = { teto = v[3], chao = v[4] }; ordemVagas[i] = k end
  local faixas = cidade.faixas
  local function cabe(a, b, v) ponta[a][v == 1 and 3 or 1] = nE; ponta[b][v == 1 and 4 or 2] = nE; EA[nE], EB[nE], EV[nE] = a, b, v; nE = nE + 1 end
  local function muda() -- as lojas nas vagas, as grandes primeiro
    local livres, grandes, ordem = {}, {}, {}
    for _, k in ipairs(ordemVagas) do livres[k] = true end
    for i = 1, #faixas do ordem[i] = i end
    ordena(mistura(ordem), function(a, b) local q = faixas[b][2] - faixas[a][2] if q ~= 0 then return q end return faixas[b][1] - faixas[a][1] end)
    lojas = {}
    for _, i in ipairs(ordem) do
      local w, grande = faixas[i][1], faixas[i][2] == 1
      local onde = filtra(ordemVagas, function(a)
        if not livres[a] or a % COLS + w > COLS then return false end
        for k = 0, w - 1 do if not livres[a + k] or vagas[a + k].chao ~= vagas[a].chao or grande and a + k == S then return false end end
        return true
      end)
      if #onde == 0 then return false end
      local function perto(a) local m = 99 for _, b in ipairs(grandes) do m = min(m, abs(a % COLS - b % COLS) + abs(floor(a / COLS) - floor(b / COLS)) * 2) end return m end
      local a = um(onde)
      if grande then for _ = 1, 2 do local b = um(onde) if perto(b) > perto(a) then a = b end end grandes[#grandes + 1] = a end
      local teto = 0
      for k = 0, w - 1 do livres[a + k] = nil; teto = max(teto, vagas[a + k].teto) end
      lojas[#lojas + 1] = { i = i, c = a % COLS, r = floor(a / COLS), w = w, teto = teto, chao = vagas[a].chao, grande = grande }
    end
    local semEscada = { [S] = true, [T + COLS] = true }; semPorta = {}
    for _, l in ipairs(lojas) do if l.grande then for k = 0, l.w - 1 do semEscada[id(l.c + k, l.r)] = true if k < l.w - 1 then semPorta[id(l.c + k, l.r)] = true end end end end
    EA, EB, EV, nE, ponta, usada, certo = {}, {}, {}, 0, {}, {}, {}
    for i = 0, N - 1 do ponta[i] = { -1, -1, -1, -1 } end
    for i = 0, N - 1 do if alt[i] then
      if i % COLS < COLS - 1 and alt[i + 1] then cabe(i, i + 1, 0) end
      if i + COLS < N and alt[i + COLS] and not semEscada[i + COLS] then cabe(i, i + COLS, 1) end
    end end
    for e = 0, nE - 1 do usada[e] = false; certo[e] = false end
    return true
  end
  local total, grau, pai, prof, liga, fila = 0, {}, {}, {}, {}, {}
  for i = 0, N - 1 do if alt[i] then total = total + 1 end grau[i], pai[i], prof[i], liga[i], fila[i] = 0, 0, 0, 0, 0 end
  local pontas, verticais, retas
  local function reta(i) if i < COLS or i >= N - COLS then return 0 end local p = ponta[i] return p[4] >= 0 and usada[p[4]] and p[3] >= 0 and usada[p[3]] and 1 or 0 end
  local function troca(e, v)
    local a, b, vert, d = EA[e], EB[e], EV[e] == 1, v and 1 or -1
    if vert then retas = retas - reta(a) - reta(b); verticais = verticais + d end
    if a ~= S and a ~= T and grau[a] == 1 then pontas = pontas - 1 end grau[a] = grau[a] + d if a ~= S and a ~= T and grau[a] == 1 then pontas = pontas + 1 end
    if b ~= S and b ~= T and grau[b] == 1 then pontas = pontas - 1 end grau[b] = grau[b] + d if b ~= S and b ~= T and grau[b] == 1 then pontas = pontas + 1 end
    usada[e] = v if vert then retas = retas + reta(a) + reta(b) end
  end
  local function enraiza()
    local n, k = 1, 0; fila[0] = S; pai[S] = -1; prof[S] = 0
    while k < n do
      local i = fila[k]; local pi, qi, p = pai[i], prof[i] + 1, ponta[i]
      for q = 1, 4 do local e = p[q] if e >= 0 and usada[e] then local j = EA[e] if j == i then j = EB[e] end if j ~= pi then pai[j] = i; prof[j] = qi; liga[j] = e; fila[n] = j; n = n + 1 end end end
      k = k + 1
    end
    for e = 0, nE - 1 do certo[e] = false end
    local i = T while i ~= S do certo[liga[i]] = true; i = pai[i] end
  end
  local function traca()
    for e = 0, nE - 1 do usada[e] = false end for i = 0, N - 1 do grau[i] = 0 end pontas, verticais, retas = 0, 0, 0
    local p, l, postas = {}, {}, 0 for i = 0, N - 1 do p[i] = i end
    local function raiz(x) while p[x] ~= x do p[x] = p[p[x]]; x = p[x] end return x end
    for e = 0, nE - 1 do l[e + 1] = { R() + EV[e] * .35, e } end
    table.sort(l, function(a, b) if a[1] == b[1] then return a[2] < b[2] end return a[1] < b[1] end)
    for _, x in ipairs(l) do local e = x[2]; local a, b = raiz(EA[e]), raiz(EB[e]) if a ~= b then p[a] = b; troca(e, true); postas = postas + 1 end end
    if postas ~= total - 1 then return false end
    enraiza()
    local function custo() return 4 * abs(pontas - BECOS) + .5 * abs(prof[T] + 1 - CAMINHO) + .3 * abs(verticais - total * .36) + 1.2 * retas + 30 * (grau[T] - 1) end
    local agora, VEZES, volta = custo(), 24000, {}
    for k = 0, VEZES - 1 do
      if k % 2000 == 0 and desiste and desiste() then return nil end
      local e = floor(R() * nE)
      if not usada[e] then
        local n, a, b = 0, EA[e], EB[e]
        while a ~= b do n = n + 1 if prof[a] > prof[b] then volta[n] = liga[a]; a = pai[a] else volta[n] = liga[b]; b = pai[b] end end
        local x = volta[floor(R() * n) + 1]; local noCaminho = certo[x]; troca(x, false); troca(e, true) if noCaminho then enraiza() end
        local novo, calor = custo(), 3 * (1 - k / VEZES) + .01
        if novo <= agora or R() < exp((agora - novo) / calor) then agora = novo if not noCaminho then enraiza() end
        else troca(e, false); troca(x, true) if noCaminho then enraiza() end end
      end
    end
    return pontas == BECOS and grau[T] == 1 and prof[T] >= 56 and prof[T] <= 63
  end
  local function alem(i) local v = { [i] = true } for k = 0, total - 1 do local j = fila[k] if j ~= S and v[pai[j]] then v[j] = true end end return v end
  local function longe(de, mais)
    local o, f, k = { [de] = 0 }, { de }, 1
    while f[k] do
      local i = f[k]; local d = o[i] + 1
      local function vai(j) if not o[j] then o[j] = d; f[#f + 1] = j end end
      for q = 1, 4 do local e = ponta[i][q] if e >= 0 and usada[e] then vai(EA[e] == i and EB[e] or EA[e]) end end
      if mais then for _, w in ipairs(mais) do if w == i then vai(i + 1) elseif w + 1 == i then vai(w) end end end
      k = k + 1
    end
    return o
  end
  local function funda(a) return prof[a] > prof[a + 1] and a or a + 1 end

  local function distribui()
    local becos, planas = {}, {}
    for i = 0, N - 1 do if alt[i] and grau[i] == 1 and i ~= S and i ~= T then becos[#becos + 1] = i end end
    for e = 0, nE - 1 do local a = EA[e] if usada[e] and EV[e] == 0 and alt[a] == alt[EB[e]] and not semPorta[a] then planas[#planas + 1] = a end end
    local function noCaminho(a) return certo[ponta[a][1]] end
    local L, boas, trios, fechadas = prof[T], {}, {}, {}
    for _, a in ipairs(planas) do if noCaminho(a) then boas[#boas + 1] = { a = a, q = prof[funda(a)] / L } end end
    for _, x in ipairs(boas) do if x.q >= .15 and x.q <= .4 then for _, y in ipairs(boas) do if y.q >= x.q + .17 then for _, w in ipairs(boas) do if w.q >= y.q + .15 and w.q <= .93 then trios[#trios + 1] = { x.a, y.a, w.a } end end end end end end
    for i = 0, N - 1 do if i % COLS < COLS - 1 and alt[i] and alt[i + 1] and not usada[ponta[i][1]] then fechadas[#fechadas + 1] = i end end
    for _, trio in ipairs(fatia(mistura(trios), 40)) do
      local function tenta()
        if desiste and desiste() then return nil end
        local depois, zonas = {}, {} for k = 1, 3 do depois[k] = alem(funda(trio[k])) end
        local function zona(i) local n = 0 for k = 1, 3 do if depois[k][i] then n = n + 1 end end return n end
        for z = 0, 3 do zonas[z] = filtra(becos, function(b) return zona(b) == z end) end
        if #zonas[0] < 6 or #zonas[1] < 5 or #zonas[2] < 4 then return nil end
        local guarda, pares = {}, {}
        for _, a in ipairs(planas) do if not noCaminho(a) then local v = alem(funda(a)); local g = filtra(becos, function(b) return v[b] end) if #g > 1 and #g < 5 then guarda[#guarda + 1] = { a = a, v = v, g = g } end end end
        for _, x in ipairs(guarda) do for _, y in ipairs(guarda) do if x.a < y.a and not x.v[y.a] and not y.v[x.a] and #x.g + #y.g < 8 and abs(x.a % COLS - y.a % COLS) + abs(x.a - y.a) / COLS > 4 then pares[#pares + 1] = { x, y } end end end
        if #pares == 0 then return nil end
        local extras, guardados, guardado, soltos = mistura(um(pares)), {}, {}, {}
        for _, o in ipairs(extras) do for _, b in ipairs(o.g) do if not guardado[b] then guardado[b] = true; guardados[#guardados + 1] = b end end end
        for z = 0, 3 do soltos[z] = filtra(zonas[z], function(b) return not guardado[b] end) end
        local D, voltas = {}, {}
        local function d(a, b) local o = D[a] if not o then o = longe(a); D[a] = o end return o[b] end
        for _, a in ipairs(soltos[0]) do if d(a, trio[1]) >= 5 then for _, b in ipairs(soltos[1]) do if d(b, trio[2]) >= 5 then for _, c in ipairs(soltos[2]) do if d(c, trio[3]) >= 5 then
          local n = d(S, a) + d(a, trio[1]) + d(trio[1], b) + d(b, trio[2]) + d(trio[2], c) + d(c, trio[3]) + d(trio[3], T) if n >= VOLTA0 and n <= VOLTA1 then voltas[#voltas + 1] = { a, b, c, n } end
        end end end end end end
        if #voltas == 0 then return nil end
        local v = um(voltas); local chaves, resto = { v[1], v[2], v[3] }, {}
        for z = 0, 3 do for _, b in ipairs(soltos[z]) do if b ~= v[1] and b ~= v[2] and b ~= v[3] then resto[#resto + 1] = b end end end
        mistura(resto) if #resto < 12 then return nil end
        chaves[4] = table.remove(resto); chaves[5] = table.remove(resto)
        local muros = filtra(fechadas, function(a) if R() >= .42 then return false end for k = 1, 3 do if (depois[k][a] or false) ~= (depois[k][a + 1] or false) then return false end end return true end)
        while longe(S, muros)[T] < L * .84 do
          local m, mq for _, w in ipairs(muros) do local q = longe(S, filtra(muros, function(x) return x ~= w end))[T] if not m or q > mq then m, mq = w, q end end
          muros = filtra(muros, function(x) return x ~= m end)
        end
        if #muros < 13 then return nil end
        muros = fatia(mistura(muros), 19); table.sort(muros)
        local muro = {} for _, a in ipairs(muros) do muro[a] = true end
        return { becos = becos, portas = { trio[1], trio[2], trio[3], extras[1].a, extras[2].a }, chaves = chaves, guardados = guardados, resto = resto, zona = zona, muros = muros, grades = filtra(fechadas, function(a) return not muro[a] end), passos = v[4] }
      end
      local P = tenta() if P then return P end
    end
  end

  local P; tentativa = tentativa or 0
  while true do
    if tentativa > 400 then error('sorteio sem saída') end
    semear(bxor(tobit(semente), imul(tentativa, 0x9E3779B1)))
    if muda() and traca() then P = distribui() end
    if desiste and desiste() then return nil end
    if P then break end
    tentativa = tentativa + 1
  end
  -- O que há em cada beco: nenhum fica vazio.
  local lugar, livre = {}, {} for i, b in ipairs(P.chaves) do lugar[b] = 'chave' .. (i - 1) end for _, b in ipairs(P.resto) do livre[b] = true end
  local function poe(b, t) lugar[b] = t; livre[b] = nil end
  local function livres() return filtra(P.resto, function(b) return livre[b] end) end
  local function dist(a, b) return math.sqrt((a % COLS - b % COLS) ^ 2 + ((floor(a / COLS) - floor(b / COLS)) * .8) ^ 2) end
  for _, b in ipairs(P.guardados) do poe(b, 'picareta') end
  local faltam = 10 - #P.guardados
  for z = 0, 1 do for _, b in ipairs(fatia(filtra(livres(), function(b) return P.zona(b) == z end), z == 1 and 1 or 2)) do if faltam > 0 then poe(b, 'picareta'); faltam = faltam - 1 end end end
  local gatos, gq for _ = 1, 60 do local g, q = fatia(mistura(livres()), 4), 99 for _, a in ipairs(g) do for _, b in ipairs(g) do if a ~= b then q = min(q, dist(a, b)) end end end if not gatos or q > gq then gatos, gq = g, q end end
  for i, b in ipairs(gatos) do poe(b, 'gato' .. (i - 1)) end
  local cedo = mistura(fatia(ordena(livres(), function(a, b) return prof[a] - prof[b] end), 6)) for i, t in ipairs { 'giz', 'lanterna', 'patins' } do poe(cedo[i], t) end
  local CENAS, sobra = { magico = true, fonte = true, flores = true, realejo = true, fogos = true }, mistura(livres())
  for i, t in ipairs { 'chapeu', 'sombrinha', 'luneta', 'magico', 'fonte', 'flores', 'realejo', 'fogos' } do poe(sobra[i], t) end for _, b in ipairs(livres()) do poe(b, 'picareta') end
  local function cel(i) return { i % COLS, floor(i / COLS) } end
  local M = { semente = semente, tentativas = tentativa, lojas = lojas, lados = {}, escadas = {}, portas = {}, muros = {}, grades = {}, cenas = {}, achados = {}, passos = P.passos }
  for _, b in ipairs(P.becos) do
    local t, c = lugar[b], cel(b); local o = { x = c[1] * CW + 250, y = alt[b] - 12, r = c[2], tipo = t }
    if CENAS[t] then M.cenas[#M.cenas + 1] = o else if t:match '^chave' then o.tipo = 'chave'; o.cor = tonumber(t:sub(6)) end M.achados[#M.achados + 1] = o end
  end
  for e = 0, nE - 1 do if EV[e] == 1 and usada[e] then
    local c = cel(EB[e]); local x, q, m = c[1] * CW, R(), floor(R() * 71); local mao = x + (m < 36 and 102 + m or 317 + m)
    M.escadas[#M.escadas + 1] = q < .6 and { c[1], c[2], mao, mao } or q < .8 and { c[1], c[2], x + 75, x + 425 } or { c[1], c[2], x + 425, x + 75 }
  end end
  local porta = {} for i, a in ipairs(P.portas) do porta[a] = true; M.portas[i] = cel(a) end
  for e = 0, nE - 1 do if usada[e] and EV[e] == 0 and not porta[EA[e]] then M.lados[#M.lados + 1] = cel(EA[e]) end end
  for i, a in ipairs(P.muros) do M.muros[i] = cel(a) end
  for i, a in ipairs(P.grades) do local c = cel(a); c[3] = R() < .5 and 1 or 2; M.grades[i] = c end
  return M
end

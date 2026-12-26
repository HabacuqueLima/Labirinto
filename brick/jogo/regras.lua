-- Regras de movimento, iguais às de regras.js. Posição: { r = andar, x = } no piso, ou { e = escada, u = 0 (pé) a 1 (topo) }.
local floor, abs, min, max = math.floor, math.abs, math.min, math.max
return function(cidade, M)
  local COLS, CW, FOLGA, ALCANCE = cidade.colunas, 500, 72, 190
  local alt, N = {}, COLS * cidade.andares for i = 0, N - 1 do alt[i] = cidade.alturaPiso[i + 1] or nil end
  local J = { FOLGA = FOLGA, alt = alt }
  local lados, sobe, fechados, originais = {}, {}, {}, {}
  local function id(c, r) return r * COLS + c end
  local function col(x) return min(COLS - 1, max(0, floor(x / CW))) end
  local function sinal(v) return v > 0 and 1 or v < 0 and -1 or 0 end
  for _, l in ipairs(M.lados) do lados[id(l[1], l[2])] = true; originais[id(l[1], l[2])] = true end
  for i, p in ipairs(M.portas) do fechados[id(p[1], p[2])] = { porta = i - 1 } end
  for _, m in ipairs(M.muros) do fechados[id(m[1], m[2])] = { muro = true } end
  for k, o in pairs(fechados) do o.id = k; o.r = floor(k / COLS); o.x = (k % COLS + 1) * CW end
  for _, q in ipairs(M.escadas) do local c, r, xb, xt = q[1], q[2], q[3], q[4]; local e = { c = c, r = r, xb = xb, xt = xt, yb = alt[id(c, r)], yt = alt[id(c, r - 1)] }; e.comp = math.sqrt((e.xt - e.xb) ^ 2 + (e.yt - e.yb) ^ 2); sobe[id(c, r)] = e end
  J.fechados, J.escadas = fechados, sobe
  local function existe(c, r) return c >= 0 and c < COLS and r >= 0 and alt[id(c, r)] ~= nil end
  local function abre(c, r, s) return lados[id(s > 0 and c or c - 1, r)] and c + s >= 0 and c + s < COLS or false end
  local function xmin(c, r) return abre(c, r, -1) and c * CW or c * CW + (c > 0 and FOLGA or 28) end
  local function xmax(c, r) return abre(c, r, 1) and (c + 1) * CW or (c + 1) * CW - (c < COLS - 1 and FOLGA or 28) end
  local function chao(r, x)
    local c, b = col(x), floor(x / CW + .5); local k = x - b * CW
    if abs(k) < 56 and b > 0 and b < COLS and lados[id(b - 1, r)] then local p, q = alt[id(b - 1, r)], alt[id(b, r)] return p + (q - p) * (k + 56) / 112 end
    return alt[id(c, r)]
  end
  local function xy(p) if p.e then local e = p.e return e.xb + (e.xt - e.xb) * p.u, e.yb + (e.yt - e.yb) * p.u end return p.x, chao(p.r, p.x) end
  local function celula(p) if p.e then return p.e.c, p.u < .5 and p.e.r or p.e.r - 1 end return col(p.x), p.r end
  local function naEscada(e, u) if u <= 0 then return { r = e.r, x = e.xb } elseif u >= 1 then return { r = e.r - 1, x = e.xt } end return { e = e, u = u } end
  local function anda(p, s, dist)
    local x, falta = p.x, dist; local c = col(x) if s < 0 and x % CW == 0 and x > 0 and abre(c, p.r, -1) then c = c - 1 end
    while falta > 0 do
      local l = s > 0 and xmax(c, p.r) or xmin(c, p.r); local passo = min(falta, max(0, (l - x) * s)); x = x + passo * s; falta = falta - passo
      if falta <= 0 or not abre(c, p.r, s) then break end c = c + s
    end
    return { r = p.r, x = x }
  end
  local function escadaPerto(p, dy)
    local melhor; local c = col(p.x)
    for _, k in ipairs { c, c - 1, c + 1 } do
      if k == c or abre(c, p.r, k - c) then
        local r = dy < 0 and p.r or p.r + 1; local e = existe(k, r) and sobe[id(k, r)]
        if e then local x = dy < 0 and e.xb or e.xt; local q = abs(x - p.x) if q <= ALCANCE and (not melhor or q < melhor.q) then melhor = { e = e, x = x, q = q } end end
      end
    end
    return melhor
  end
  local function mover(p, dx, dy, dist)
    if p.e then
      local e = p.e; local reta = e.xt == e.xb; local q, m = reta and 90 or 45, 0
      if dy ~= 0 then m = -dy elseif dx ~= 0 then if p.u * e.comp < q then m = -1 elseif (1 - p.u) * e.comp < q then m = 1 elseif not reta then m = dx * sinal(e.xt - e.xb) end end
      return naEscada(e, p.u + m * dist / e.comp)
    end
    local k = dy ~= 0 and escadaPerto(p, dy)
    if k then if k.q > dist then return anda(p, sinal(k.x - p.x), dist) end return naEscada(k.e, dy < 0 and max(.001, (dist - k.q) / k.e.comp) or min(.999, 1 - (dist - k.q) / k.e.comp)) end
    if dx ~= 0 then return anda(p, dx, dist) end return p
  end
  local function vizinhos(i) local c = i % COLS; local r, o = (i - c) / COLS, {} if abre(c, r, 1) then o[#o + 1] = i + 1 end if abre(c, r, -1) then o[#o + 1] = i - 1 end if sobe[i] then o[#o + 1] = i - COLS end if sobe[i + COLS] then o[#o + 1] = i + COLS end return o end
  local function celulas(a, b)
    local de, q, k = { [a] = a }, { a }, 1
    while q[k] and q[k] ~= b do for _, v in ipairs(vizinhos(q[k])) do if not de[v] then de[v] = q[k]; q[#q + 1] = v end end k = k + 1 end
    if not de[b] then return nil end
    local o = { b } while o[1] ~= a do table.insert(o, 1, de[o[1]]) end return o
  end
  local function rota(p, alvo) -- etapas até { r, x }: { x } no piso ou { e, para }
    local etapas, ini, destino = {}, nil, id(col(alvo.x), alvo.r)
    if p.e then
      local b = id(p.e.c, p.e.r); local s = celulas(b, destino) if not s then return nil end
      local topo = s[2] == b - COLS; etapas[1] = { e = p.e, para = topo and 1 or 0 } if topo then table.remove(s, 1) end ini = s
    else ini = celulas(id(celula(p)), destino) end
    if not ini then return nil end
    for i = 2, #ini do local k = ini[i] - ini[i - 1] if abs(k) == COLS then local up = k < 0; local e = sobe[up and ini[i - 1] or ini[i]]; etapas[#etapas + 1] = { r = up and e.r or e.r - 1, x = up and e.xb or e.xt }; etapas[#etapas + 1] = { e = e, para = up and 1 or 0 } end end
    etapas[#etapas + 1] = { r = alvo.r, x = alvo.x } return etapas
  end
  local function seguir(p, etapas, dist)
    while #etapas > 0 and dist > 0 do
      local t = etapas[1]
      if t.e then local u = p.e and p.u or 1 - t.para; local q = abs(t.para - u) * t.e.comp if q > dist then return { e = t.e, u = u + (t.para == 1 and 1 or -1) * dist / t.e.comp } end p = naEscada(t.e, t.para); dist = dist - q
      else local q = abs(t.x - p.x) if q > dist then return anda(p, sinal(t.x - p.x), dist) end p = { r = t.r, x = t.x }; dist = dist - q end
      table.remove(etapas, 1)
    end
    return p
  end
  function J.obstaculo(p, s) if p.e then return nil end local c = col(p.x); local o = fechados[id(s > 0 and c or c - 1, p.r)] return o and not lados[o.id] and abs(o.x - p.x) <= FOLGA + 1 and o or nil end
  function J.abrir(k) if fechados[k] then lados[k] = true end end
  local proximo
  function J.guia(r, x) -- para onde seguir até a torre, para quem aponta o caminho
    if not proximo then
      local passa, fim = {}, id(cidade.chegada[1], cidade.chegada[2]) for k in pairs(originais) do passa[k] = true end for _, p in ipairs(M.portas) do passa[id(p[1], p[2])] = true end
      proximo = { [fim] = fim }; local f, k = { fim }, 1
      while f[k] do local i = f[k]
        local function vai(j, ha) if ha and not proximo[j] then proximo[j] = i; f[#f + 1] = j end end
        vai(i + 1, passa[i]); vai(i - 1, passa[i - 1] and i % COLS > 0); vai(i - COLS, sobe[i]); vai(i + COLS, sobe[i + COLS]); k = k + 1
      end
    end
    local i = id(col(x), r); local n = proximo[i]; local e = n < i - 1 and sobe[i] or n > i + 1 and sobe[n] or nil
    local alvo if e then alvo = n < i and e.xb or e.xt elseif n == i then alvo = cidade.chegada[1] * CW + CW / 2 else alvo = n > i and 1e9 or -1e9 end
    local lado = abs(alvo - x) > 12 and sinal(alvo - x) or e and sinal(n < i and e.xt - e.xb or e.xb - e.xt) or 0
    return not e and 'l' or n < i and 'c' or 'b', lado ~= 0 and lado or 1, n
  end
  J.xy, J.anda, J.mover, J.rota, J.seguir, J.celula, J.vizinhos = xy, anda, mover, rota, seguir, celula, vizinhos
  J.inicio = { r = cidade.inicio[2], x = cidade.inicio[1] * CW + CW / 2 }; J.porta = { r = cidade.chegada[2], x = cidade.chegada[1] * CW + CW / 2 }
  function J.chegou(p) return not p.e and p.r == cidade.chegada[2] and col(p.x) == cidade.chegada[1] end
  return J
end

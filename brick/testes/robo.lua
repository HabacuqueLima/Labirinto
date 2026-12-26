-- Joga uma partida inteira sozinho: pega tudo, abre as portas, derruba um muro e chega à torre.
return function(H, foto, espera, aperta)
  local P, M, J = H.P(), H.P().M, H.P().J
  local function celula() local c, r = J.celula(P.p) return r * 16 + c end
  local function caminho(de, para) local pai, q, k = { [de] = de }, { de }, 1 while q[k] do for _, v in ipairs(J.vizinhos(q[k])) do if not pai[v] then pai[v] = q[k]; q[#q + 1] = v end end k = k + 1 end if not pai[para] then return end local o = { para } while o[1] ~= de do table.insert(o, 1, pai[o[1]]) end return o end
  local n = 0
  local function anda(dx, dy, ate) local k = 0 while not ate() do P.passa(16, dx, dy, 0, 0); k = k + 1; n = n + 1 if n % 60 == 0 then coroutine.yield() end assert(k < 2000, 'ficou presa em ' .. celula()) end end
  local function parada() for _ = 1, 60 do P.passa(16, 0, 0, 0, 0) end end
  local function vai(i) local o = assert(caminho(celula(), i), 'sem caminho até ' .. i)
    for k = 2, #o do local d = o[k] - o[k - 1]
      if math.abs(d) == 1 then anda(d, 0, function() return not P.p.e and celula() == o[k] and math.abs(P.p.x - (o[k] % 16 * 500 + 250)) < 200 end)
      else local dy = d / 16; local e = J.escadas[d < 0 and o[k - 1] or o[k]]; local x = d < 0 and e.xb or e.xt if math.abs(P.p.x - x) > 12 then local s = P.p.x < x and 1 or -1 anda(s, 0, function() return (P.p.x - x) * s >= -8 end) end anda(0, dy, function() return not P.p.e and celula() == o[k] end) end end
    local x = i % 16 * 500 + 250 if math.abs(P.p.x - x) > 12 then local s = P.p.x < x and 1 or -1 anda(s, 0, function() return (P.p.x - x) * s >= -8 end) end
  end
  local feitas = {}
  local function pega() local mexeu repeat mexeu = false
      for i, a in ipairs(M.achados) do local c = a.r * 16 + math.floor(a.x / 500) if not P.achou[i] and caminho(celula(), c) then vai(c) assert(P.achou[i], 'não pegou ' .. a.tipo) mexeu = true end end
      for _, c in ipairs(M.cenas) do local k = c.r * 16 + math.floor(c.x / 500) if not feitas[c.tipo] and caminho(celula(), k) then vai(k) feitas[c.tipo] = true mexeu = true end end
      for i, q in ipairs(M.portas) do local k = q[2] * 16 + q[1] if P.chaves[i - 1] and not P.obras[k] then for s = 0, 1 do if not P.obras[k] and caminho(celula(), k + s) then vai(k + s) local d = s == 0 and 1 or -1 anda(d, 0, function() return P.obras[k] end) parada() mexeu = true end end end end
    until not mexeu end
  pega() for i, a in ipairs(M.achados) do assert(P.achou[i], 'faltou ' .. a.tipo) end assert(P.gatos == 4 and P.surpresas == 11 and P.abertas == 5, 'contas')
  local antes = P.picaretas; for _, q in ipairs(M.muros) do local k = q[2] * 16 + q[1] if caminho(celula(), k) then vai(k) anda(1, 0, function() return P.obras[k] end) parada() break end end assert(P.picaretas == antes - 1 and P.caidos == 1, 'picareta')
  vai(2 * 16 + 13) for _ = 1, 400 do P.passa(16, 0, 0, 0, 0) end assert(P.fim, 'não terminou') print(('partida %d completa em %d min, picaretas %d'):format(M.semente, P.ms / 60000, P.picaretas))
  espera(2) foto 'fim' espera(.3)
end

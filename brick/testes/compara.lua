-- Compara a versão em Lua com o que o jogo original fez. Uso: luajit compara.lua <jogo> <casos.lua>
package.path = arg[1] .. '/?.lua;' .. package.path
local C, S, G = require('dados.caminhos').CIDADE, require 'sorteio', require 'regras'
local function igual(a, b, onde) if type(a) == 'table' then assert(type(b) == 'table' and #a == #b, onde .. ': tamanho') for i = 1, #a do igual(a[i], b[i], onde .. '.' .. i) end elseif type(a) == 'number' then assert(type(b) == 'number' and math.abs(a - b) < 1e-6, onde .. ': ' .. tostring(a) .. ' x ' .. tostring(b)) else assert(a == b, onde .. ': ' .. tostring(a) .. ' x ' .. tostring(b)) end end
local n, t0 = 0, 0
for i, c in ipairs(dofile(arg[2])) do
  local t = os.clock(); local M = S(C, c.m.semente); t0 = t0 + os.clock() - t; local w = 'caso ' .. i
  igual(c.m.tentativas, M.tentativas + 1, w .. ' tentativas'); igual(c.m.passos, M.passos, w .. ' passos')
  for _, k in ipairs { 'lados', 'escadas', 'portas', 'muros', 'grades' } do igual(c.m[k], M[k], w .. ' ' .. k) end
  for k, l in ipairs(c.m.lojas) do local q = M.lojas[k]; igual(l, { q.i, q.c, q.r, q.w, q.teto, q.chao, q.grande and 1 or 0 }, w .. ' loja') end
  for k, l in ipairs(c.m.cenas) do local q = M.cenas[k]; igual(l, { q.tipo, q.x, q.y, q.r }, w .. ' cena') end
  for k, l in ipairs(c.m.achados) do local q = M.achados[k]; igual(l, { q.tipo, q.cor or -1, q.x, q.y, q.r }, w .. ' achado') end
  local J = G(C, M); local p, k = J.inicio, 0
  for _, mil in ipairs(c.passos) do for _, s in ipairs(mil) do local o = s[1] ~= 0 and J.obstaculo(p, s[1]) or nil; igual(s[6], o and o.id or -1, w .. ' barreira ' .. k) if o and k % 25 == 20 then J.abrir(o.id) end p = J.mover(p, s[1], s[2], s[3]); local x, y = J.xy(p); igual({ s[4], s[5] }, { x, y }, w .. ' passo ' .. k); k = k + 1; n = n + 1 end end
  local e = J.rota(p, J.porta); assert((e ~= nil) == (#c.volta > 0), w .. ' rota') if e then local q = p for j, v in ipairs(c.volta) do q = J.seguir(q, e, 37); igual(v, { J.xy(q) }, w .. ' volta ' .. j) end end
  for _, g in ipairs(c.guias) do local b, l, para = J.guia(math.floor(g[1] / 16), g[1] % 16 * 500 + 130); igual({ g[2], g[3], g[4] }, { b, l, para }, w .. ' guia') end
end
print(('tudo igual: %d passos comparados; sorteio em %.1f s'):format(n, t0))

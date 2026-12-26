-- Câmera e programas de vídeo. A luz da lanterna e a noite dos bairros são contas feitas em cada ponto da tela.
local T, g = { cx = 0, cy = 0, z = 1, luz = 0 }, love.graphics
local FONTE = [[
varying vec2 vNoite; varying vec2 vDodge; varying vec2 vMini;
#ifdef VERTEX
uniform vec3 uCam; uniform vec2 uLuz; uniform vec4 uMini;
vec4 position(mat4 tp, vec4 v) {
  vec2 w = (TransformMatrix * v).xy * uCam.z + uCam.xy;
  vNoite = w / vec2(8000.0, 6000.0); vDodge = vec2(0.0); vMini = vec2(0.0);
#ifdef LANTERNA
  vDodge = (w - uLuz) / 1188.0 + 0.5;
#endif
#ifdef LOJA
  vMini = uMini.xy + VertexTexCoord.xy * uMini.zw;
#endif
  return tp * v;
}
#endif
#ifdef PIXEL
uniform Image uNoite; uniform Image uClaro; uniform Image uDodge; uniform float uForca;
vec4 effect(vec4 cor, Image tex, vec2 tc, vec2 sc) {
  vec4 c = Texel(tex, tc);
#ifdef LOJA
  vec4 k = Texel(uClaro, vMini); c.rgb *= k.rgb + Texel(uNoite, vNoite).rgb * (1.0 - k.a); c *= cor;
#elif defined(PECA)
  c.rgb *= mix(vec3(1.0), Texel(uNoite, vNoite).rgb, cor.r); c *= cor.a;
#else
  c *= cor;
#endif
#ifdef LANTERNA
  vec4 d = Texel(uDodge, vDodge); c.rgb = mix(c.rgb, min(c.rgb / (1.0 - d.rgb), vec3(c.a)), d.a * uForca);
#endif
  return c;
}
#endif
]]
local progs, atual = {}, nil
function T.abre(noite, claro)
  T.L, T.A = g.getDimensions()
  -- A lanterna clareia como o "color-dodge" da página: cor e força da luz a cada distância.
  local P, d = { { 0, .7, 186, 160, 114 }, { .38, .48, 164, 134, 90 }, { .58, .16, 120, 90, 60 }, { .7, 0, 120, 90, 60 }, { 9, 0, 120, 90, 60 } }, love.image.newImageData(128, 128)
  d:mapPixel(function(x, y) local r = math.sqrt((x - 63.5) ^ 2 + (y - 63.5) ^ 2) / 64 local a, cr, cg, cb = require('util').entre(P, r) return cr / 255, cg / 255, cb / 255, a end)
  local dodge = g.newImage(d)
  for _, tipo in ipairs { 'LISO', 'PECA', 'LOJA' } do for _, l in ipairs { false, true } do
    local s = g.newShader('#define ' .. tipo .. ' 1\n' .. (l and '#define LANTERNA 1\n' or '') .. FONTE); progs[tipo .. (l and 'L' or '')] = s
    for n, v in pairs { uNoite = noite, uClaro = claro, uDodge = dodge } do if s:hasUniform(n) then s:send(n, v) end end
  end end
end
function T.programa(tipo, semLuz)
  local n = tipo .. (T.luz > .01 and not semLuz and 'L' or '') if atual == n then return progs[n] end
  local s = progs[n]; atual = n; g.setShader(s)
  if s:hasUniform 'uCam' then s:send('uCam', { T.x0, T.y0, 1 / T.z }) end
  if s:hasUniform 'uLuz' then s:send('uLuz', { T.lx, T.ly }) end if s:hasUniform 'uForca' then s:send('uForca', T.luz) end
  return s
end
-- Quanto se carrega além da borda da tela, de cada lado: mais para onde a câmera está indo.
T.mx0, T.mx1, T.my0, T.my1 = 300, 300, 300, 300
local ax, ay, vx, vy
function T.segue(dt)
  local k = 1 - math.exp(-dt / 250); if not ax or math.abs(T.cx - ax) + math.abs(T.cy - ay) > 400 then ax, ay, vx, vy = T.cx, T.cy, 0, 0 end
  vx, vy, ax, ay = vx + ((T.cx - ax) / dt - vx) * k, vy + ((T.cy - ay) / dt - vy) * k, T.cx, T.cy
  local function m(v) return 250 + math.min(500, math.max(0, v * 2500)) end T.mx0, T.mx1, T.my0, T.my1 = m(-vx), m(vx), m(-vy), m(vy)
end
function T.mede() local w, h = T.L / T.z, T.A / T.z T.x0, T.y0 = T.cx - w / 2, T.cy - h / 2 T.x1, T.y1 = T.x0 + w, T.y0 + h end
function T.entra() g.push() g.scale(T.z) g.translate(-T.x0, -T.y0) atual = nil end -- daqui em diante, tudo em coordenadas do mapa
function T.sai() g.setShader() atual = nil g.pop() end
return T

-- Os mesmos sons da página, gravados em arquivos por ferramentas/sons.js.
local S, fontes, vez, ultimo, musica = { mudo = false, semMusica = false }, {}, {}, -9, nil
local VEZES = { passo = 4, degrau = 4, latido = 3, miado = 3, rolar = 3 }
local BAIXA = { estrela = 1.3, tesouro = 1.3, chegada = 1.3, porta = 1.3, muro = 1.3, amigo = 1.3, magico = 1.3, flores = 1.3, fonte = 1.3, fogos = 7, realejo = 10 }
local vol, alvo, ate = 1, 1, 0 -- a música abre espaço para os achados
function S.abre()
  if not love.audio then return end
  for _, f in ipairs(love.filesystem.getDirectoryItems 'som') do local n = f:match '^(.*)%.wav$' if n then local ok, s = pcall(love.audio.newSource, 'som/' .. f, 'static') if ok then fontes[n] = s else print(s) end end end
  local ok, m = pcall(love.audio.newSource, 'som/musica.ogg', 'stream') if ok then musica = m; m:setLooping(true) end
end
function S.toca(n)
  if S.mudo then return end local agora = love.timer.getTime()
  if n == 'bloqueio' or n == 'trancada' then if agora - ultimo < .25 then return end ultimo = agora end
  if BAIXA[n] then alvo = n == 'realejo' and 0 or .4; ate = agora + BAIXA[n] end
  local v = VEZES[n]; if v then vez[n] = ((vez[n] or 0) + love.math.random(1, v - 1)) % v end
  local f = fontes[v and n .. (vez[n] + 1) or n] if f then f:stop() f:play() end
end
function S.passa(dt)
  if not musica then return end
  if love.timer.getTime() > ate then alvo = 1 end
  vol = vol + (alvo - vol) * (1 - math.exp(-dt / (alvo < vol and 50 or 500))); musica:setVolume(vol)
  local quer = not S.mudo and not S.semMusica if quer and not musica:isPlaying() then musica:play() elseif not quer and musica:isPlaying() then musica:pause() end
end
function S.cala() love.audio.stop() end
return S

-- Rode duas vezes com GUARDADO=pasta: a primeira joga e sai, a segunda confere se a partida continuou igual.
return function(H,foto,espera,aperta) local P=H.P() local M=P.M P.comecou=true
 if love.filesystem.getInfo('marca') then local s=love.filesystem.load('marca')() assert(s[1]==M.semente and P.gatos==4 and P.abertas==1 and math.abs(P.p.x-s[2])<1 and P.comecou and P.obras[s[3]],'não continuou igual') print 'continuou igual' foto 'continua' espera(.2)
 else for i,a in ipairs(M.achados) do P.p={r=a.r,x=a.x} espera(.05) end local q=M.portas[1] P.p={r=q[2],x=(q[1]+1)*500-72} espera(.1) aperta 'dir' espera(1) assert(P.abertas==1) love.filesystem.write('marca',('return {%d,%.14g,%d}'):format(M.semente,P.p.x,q[2]*16+q[1])) end end

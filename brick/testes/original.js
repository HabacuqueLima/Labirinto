// Gera, com o jogo original, labirintos e caminhadas para comparar com a versão em Lua. Uso: node original.js <Labirinto> <saída.lua>
const fs = require('fs'), [orig, sai] = process.argv.slice(2); for (const f of ['mapa/caminhos.js', 'sorteio.js', 'regras.js']) (0, eval)(fs.readFileSync(orig + '/' + f, 'utf8'));
const lua = v => v === null || v === undefined ? 'false' : Array.isArray(v) ? '{' + v.map(lua).join(',') + '}' : typeof v === 'object' ? '{' + Object.entries(v).map(([k, x]) => `[${JSON.stringify(k)}]=${lua(x)}`).join(',') + '}' : typeof v === 'number' ? String(v) : JSON.stringify(v);
let s = 12345; const ale = () => (s = (s * 1103515245 + 12345) % 2147483648) / 2147483648, casos = [];
const sementes = [0, 1, 2147483647, ...Array.from({ length: 37 }, () => Math.floor(ale() * 2 ** 31))];
for (const semente of sementes) {
  const M = Sorteio(CIDADE, semente), J = Regras(M); let p = J.inicio, passos = [], dx = 1, dy = 0; const m = { semente, tentativas: M.tentativas, passos: M.passos, lojas: M.lojas.map(l => [l.i + 1, l.c, l.r, l.w, l.teto, l.chao, l.grande ? 1 : 0]), lados: M.lados, escadas: M.escadas, portas: M.portas, muros: M.muros, grades: M.grades, cenas: M.cenas.map(c => [c.tipo, c.x, c.y, c.r]), achados: M.achados.map(c => [c.tipo, c.cor ?? -1, c.x, c.y, c.r]) };
  for (let k = 0; k < 6000; k++) { if (k % 25 === 0) { [dx, dy] = [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [-1, -1], [1, -1], [-1, 1]][Math.floor(ale() * 8)]; } const d = 3 + ale() * 12, o = dx && J.obstaculo(p, dx); if (o && k % 25 === 20) J.abrir(o.id); p = J.mover(p, dx, dy, d); const [x, y] = J.xy(p); passos.push([dx, dy, d, x, y, o ? o.id : -1]); }
  const e = J.rota(p, J.porta), guias = []; let q = p; const volta = []; if (e) for (let k = 0; k < 200; k++) { q = J.seguir(q, e, 37); volta.push(J.xy(q)); }
  for (let i = 0; i < 224; i++) if (CIDADE.alturaPiso[i] != null) { const g = J.guia(Math.floor(i / 16), i % 16 * 500 + 130); guias.push([i, g.braco, g.lado, g.para]); } casos.push({ m, passos, volta, guias });
}
fs.writeFileSync(sai, 'local C = {}\n' + casos.map((c, i) => `C[${i + 1}] = (function() local o = {m=${lua(c.m)},volta=${lua(c.volta)},guias=${lua(c.guias)}, passos={}} ${Array.from({ length: 6 }, (_, k) => `o.passos[${k + 1}] = (function() return ${lua(c.passos.slice(k * 1000, k * 1000 + 1000))} end)()`).join(' ')} return o end)()`).join('\n') + '\nreturn C\n');

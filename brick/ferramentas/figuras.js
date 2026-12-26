// Fotografa as figuras em SVG da página (a menina em partes, ícones, balão, coração) e escreve os dados do mapa em Lua.
// Uso: node figuras.js <pasta do Labirinto> <pasta das figuras soltas> <pasta jogo/dados>. Depois: python3 junta.py
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const [orig, sai, dados] = process.argv.slice(2); fs.mkdirSync(sai, { recursive: true });
const lua = v => v === null ? 'false' : Array.isArray(v) ? '{' + v.map(lua).join(',') + '}' : typeof v === 'object' ? '{' + Object.entries(v).map(([k, x]) => `[${JSON.stringify(k)}]=${lua(x)}`).join(',') + '}' : JSON.stringify(v);
const NOMES = { caminhos: ['CIDADE'], lojas: ['LOJAS'], luzes: ['LUZES'], baloes: ['BALOES'], gente: ['GENTE', 'GATOS'], pecas: ['PECAS'] };
for (const [f, vs] of Object.entries(NOMES)) { (0, eval)(fs.readFileSync(path.join(orig, 'mapa', f + '.js'), 'utf8')); fs.writeFileSync(path.join(dados, f + '.lua'), `-- Gerado por ferramentas/figuras.js a partir de mapa/${f}.js\nreturn {${vs.map(v => `${v}=${lua(globalThis[v])}`).join(',\n')}}\n`); }
(async () => {
  const b = await chromium.launch({ executablePath: process.env.CHROME || undefined }), p = await b.newPage({ viewport: { width: 900, height: 700 }, deviceScaleFactor: 2 });
  const corpo = fs.readFileSync(path.join(orig, 'index.html'), 'utf8').replace(/<script[\s\S]*?<\/script>/g, '').replace(/<style[\s\S]*?<\/style>/g, '').replace(/<link[^>]*>/g, ''); await p.setContent(corpo);
  const lista = {};
  // caixa: [x, y, l, a] no sistema do desenho; k: pontos da tela por unidade do desenho
  const foto = async (nome, svg, [x, y, l, a], k) => { await p.evaluate(([s, v, w, h]) => { let q = document.getElementById('palco'); if (!q) { document.body.replaceChildren(q = document.createElement('div')); q.id = 'palco'; q.style.cssText = 'position:fixed;left:0;top:0'; document.documentElement.style.background = document.body.style.background = 'transparent'; } q.innerHTML = s; const e = q.firstElementChild; e.setAttribute('viewBox', v); e.style.cssText = `display:block;width:${w}px;height:${h}px`; }, [svg, [x, y, l, a].join(' '), l * k / 2, a * k / 2]);
    await p.screenshot({ path: path.join(sai, nome + '.png'), omitBackground: true, clip: { x: 0, y: 0, width: l * k / 2, height: a * k / 2 } }); lista[nome] = { x, y, k }; };
  const partes = await p.evaluate(() => {
    const o = {}, svg = document.querySelector('#eu svg'), V = '#vira', C = '#vira>.corpo', f = i => `${C}>:nth-child(${i})`;
    const PARTES = { seta: ['#seta'], sombrinha: [`${V}>.sombrinha`], contorno: [`${V}>.contorno:nth-child(2)`], contorno1: [`${V}>.contorno>.p1`], contorno2: [`${V}>.contorno>.p2`], perna1: [`${V}>.p1`, '-.patins'], perna2: [`${V}>.p2`, '-.patins'], perna1p: [`${V}>.p1`], perna2p: [`${V}>.p2`], troncoF: [f(1), f(2), f(3), f(4)], troncoC: [f(2), f(5)], braco1: [f(6), '-.lanterna'], braco1l: [f(6)], braco2: [f(7)], cabecaF: [f(8), f(9)], cabecaC: [f(8), f(10)], laco: [f(11)], chapeu: [f(12)] };
    for (const [n, l] of Object.entries(PARTES)) { const s = svg.cloneNode(true), fica = l.filter(q => q[0] !== '-').flatMap(q => [...s.querySelectorAll(q)]); if (!fica.length) throw Error(n); for (const q of l) if (q[0] === '-') for (const e of s.querySelectorAll(q.slice(1))) e.remove();
      const limpa = e => { for (const k of [...e.children]) if (fica.includes(k)) continue; else if (fica.some(q => k.contains(q))) limpa(k); else k.remove(); }; limpa(s); o[n] = s.outerHTML; }
    // o contorno é todo branco; na página isso vem do estilo
    for (const n in o) { const d = document.createElement('div'); d.innerHTML = o[n]; for (const e of d.querySelectorAll('.contorno')) { e.setAttribute('stroke', '#fff'); e.setAttribute('fill', '#fff'); e.setAttribute('stroke-width', 13); e.setAttribute('stroke-linejoin', 'round'); e.setAttribute('stroke-linecap', 'round'); } o[n] = d.innerHTML; }
    const g = s => document.querySelector(s), sem = (s, c) => { const k = g(s).cloneNode(true); for (const e of k.querySelectorAll(c)) e.remove(); return k.outerHTML; };
    o._gato = g('#cg svg').outerHTML; o._mapa = g('#abre svg').outerHTML; o._taca = g('#fim svg').outerHTML; return o;
  });
  for (const [n, s] of Object.entries(partes)) if (n[0] !== '_') await foto(n, s, [-45, -90, 240, 290], 1.8);
  await foto('gato', partes._gato, [0, 0, 40, 40], 1.6); await foto('mapa', partes._mapa, [0, 0, 40, 40], 1.8); await foto('taca', partes._taca, [0, 0, 100, 100], 2.2);
  const cor = /<svg viewBox="-20 -20 40 38"[\s\S]*?<\/svg>/.exec(fs.readFileSync(path.join(orig, 'jogo.js'), 'utf8'))[0]; await foto('coracao', cor, [-24, -24, 48, 46], 2.6);
  const S = 14.5, svg = c => `<svg xmlns="http://www.w3.org/2000/svg">${c}</svg>`, cx = [-17, -34, 34, 38];
  await foto('balao', svg(`<ellipse cy="${-S}" rx="${S * .84}" ry="${S}" fill="#fff"/>`), cx, 2.4); await foto('balaoLinha', svg(`<ellipse cy="${-S}" rx="${S * .84}" ry="${S}" fill="none" stroke="#2b1b15" stroke-width="2"/>`), cx, 2.4); await foto('balaoBrilho', svg(`<ellipse cx="${-S * .3}" cy="${-S * 1.35}" rx="${S * .16}" ry="${S * .26}" fill="#fff"/>`), cx, 2.4);
  fs.writeFileSync(path.join(sai, 'lista.json'), JSON.stringify(lista)); await b.close();
})();

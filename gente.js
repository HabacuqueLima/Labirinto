// Pessoas, cachorros e gatos da rua, desenhados por cima do mapa e sempre em movimento.
const APONTAM = 15; // quantas pessoas mostram o caminho em cada partida; as outras não apontam
globalThis.Gente = (tela, d, gatos, calmo, soltou, extra) => {
  const g = tela.getContext('2d'), folhas = new Map(), sin = Math.sin, partes = {}, bichos = [];
  const ale = (x, y) => { const s = sin(x * 12.9898 + y * 78.233) * 43758.5453; return s - Math.floor(s); }, bicho = o => { o.voz = -9e9; o.perto = false; bichos.push(o); return o; };
  const grupo = (x, y) => { let m = -1, q = 70; BALOES.forEach((b, i) => { const k = Math.hypot(b.x - x, (b.y - y + 75) * .7); if (k < q) { q = k; m = i; } }); return m; }; // balões na mão deste adulto
  for (const [n, v] of Object.entries(d)) partes[n] = v.map(([sx, sy, w, h, x, y, px, py, tipo]) => {
    const o = { sx, sy, w, h, x, y, px, py, tipo: tipo[0], f: ale(x, y) * 40, rit: .8 + ale(y, x) * .6 };
    if (o.tipo === 'c' || o.tipo === 'g') { o.r = +tipo.slice(1); return bicho(o); }
    if (o.tipo === 'a') { o.braco = tipo[1]; o.desenho = +tipo.slice(2); o.tipo = 'p'; }
    o.olha = o.desenho || parseInt(tipo.slice(1)) || 0; o.balao = tipo.endsWith('b') ? grupo(x, y) : -1; o.passeia = o.olha && ale(x + 3, y + 7) < (o.tipo === 'k' ? .6 : .45) ? 15 + ale(y + 5, x) * 13 : 0; return o;
  });
  const fixos = bichos.length; // depois destes vêm os gatos de telhado
  function carrega(quer, pronto) { // junto com as partes do mapa
    for (const n of quer) if (!folhas.has(n)) { const i = new Image(), o = { i, t: 0 }; folhas.set(n, o); i.onload = () => { o.t = performance.now(); pronto(); }; i.onerror = () => setTimeout(() => { folhas.delete(n); pronto(); }, 1500); i.src = `mapa/gente-${n}.webp`; }
    for (const n of folhas.keys()) if (!quer.has(n) && folhas.size > 9) folhas.delete(n);
  }
  return {
    carrega, bichos,
    abre(vaos, telhado, guia, semente) { // guia(x, y): para onde aponta quem está ali, { braco, lado }
      bichos.length = fixos; for (const [r, x] of [...gatos, ...telhado]) bicho({ tipo: 'g', r, x }); for (const o of [...Object.values(partes).flat(), ...bichos]) o.fora = vaos.some(v => Math.abs(o.x - v.x) < v.vao && (o.r === undefined ? o.y > v.y - 60 && o.y < v.y + 40 : o.r === v.r && o.y !== undefined));
      const quem = Object.values(partes).flat().filter(o => o.braco), livres = quem.filter(o => o.braco === 'n' && !o.fora), sim = []; let n = semente % 9973; // sorteia quem aponta, de modo a ficarem espalhados
      while (sim.length < APONTAM && livres.length) { let m = null; for (let k = 0; k < 6; k++) { const i = Math.floor(ale(++n, 7) * livres.length), q = Math.min(1e9, ...sim.map(o => Math.hypot(o.x - livres[i].x, o.y - livres[i].y))); if (!m || q > m.q) m = { i, q }; } sim.push(...livres.splice(m.i, 1)); }
      const pes = new Set(sim.map(o => o.x + '_' + o.y)); for (const o of quem) { const aponta = pes.has(o.x + '_' + o.y), q = aponta ? guia(o.x, o.y) : { braco: 'n' }; if (q.braco !== o.braco) o.fora = true; else if (aponta) o.vira = q.lado * o.desenho; o.parado = aponta; }
      return sim;
    }, // quem está na frente de uma cena dá lugar a ela
    chama(r, x, agora) { // bichos que a menina acabou de alcançar respondem uma vez por passagem; devolve quantos cachorros e gatos
      const n = [0, 0]; for (const c of bichos) { if (c.fora) continue; const perto = c.r === r && Math.abs(c.x - x) < 85; if (perto && !c.perto && agora - c.voz > 2500) { c.voz = agora; n[c.tipo === 'c' ? 0 : 1]++; } c.perto = perto; } return n;
    },
    desenha(ms, cx, cy, L, A, z) {
      const t = calmo ? 0 : ms / 1000, k = Math.min(2.25, globalThis.devicePixelRatio || 1), W = Math.round(L * k), H = Math.round(A * k), x0 = cx - L / 2 / z, y0 = cy - A / 2 / z, x1 = x0 + L / z, y1 = y0 + A / z, s = z * k;
      if (tela.width !== W || tela.height !== H) { tela.width = W; tela.height = H; }
      tela.style.width = L / z + 'px'; tela.style.height = A / z + 'px'; tela.style.transform = `translate(${x0}px,${y0}px)`;
      g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, W, H); let n = 0; g.save(); extra(g, ms, x0, y0, x1, y1, s, false); g.restore();
      for (const [nome, { i, t: chegou }] of folhas) if (chegou) {
        g.globalAlpha = calmo ? 1 : Math.min(1, Math.max(.05, (ms - chegou) / 250));
        for (const o of partes[nome] || []) {
          if (o.fora || o.x - o.w - 30 > x1 || o.x + o.w + 30 < x0 || o.y - o.py > y1 || o.y + 20 < y0) continue; n++;
          const u = t * o.rit + o.f; let giro = 0, dx = 0, dy = 0, alto = 1, vira = 1;
          if (o.parado) vira = o.vira; // quem aponta o caminho fica parado
          else if (calmo) { /* parado */ }
          else if (o.tipo === 'm') { const c = t * 4.76 / 2 + o.f; giro = sin(c) * .065; dx = sin(c) * 2.5; alto = 1 + sin(c * 2) * .022; } // músico balança no compasso da valsa
          else if (o.tipo === 'c') { const b = (ms - o.voz) / 1000; alto = 1 + sin(u * 3) * .03; giro = sin(u * 1.3) * .03; if (b >= 0 && b < .6) { dy = -Math.abs(sin(b * 10.5)) * 8; giro = -sin(b * 21) * .05; } }
          else if (o.tipo === 'g') { const b = (ms - o.voz) / 700; alto = 1 + sin(u * 1.7) * .025; giro = sin(u * .8) * .05; if (b >= 0 && b < 1) alto += sin(b * Math.PI) * .2; } // estica o pescoço ao miar
          else if (o.balao >= 0 && !soltou(o.balao)) { giro = sin(u * 1.15) * .017 + sin(u * .47) * .008; dx = sin(u * .47) * 1.4; alto = 1 + sin(u * 1.9) * .011; } // não puxa os balões da mão
          else {
            const crianca = o.tipo === 'k';
            if (o.passeia) { // dá uns passos, para, vira-se e volta
              const w = u * (crianca ? .75 : .5), v = sin(w) * 1.7, anda = Math.abs(v) < 1 ? Math.cos(v * Math.PI / 2) : 0; dx = o.passeia * sin(Math.max(-1, Math.min(1, v)) * Math.PI / 2); vira = Math.max(-1, Math.min(1, Math.cos(w) * 20)) * o.olha;
              const p = u * (crianca ? 9 : 6.5); dy = -Math.abs(sin(p)) * 3.4 * anda; giro = sin(p) * .045 * anda + sin(u * 1.3) * .02;
            } else { // fica no lugar: troca o peso de perna, inclina-se e às vezes olha para o outro lado
              giro = sin(u * 1.35) * .036 + sin(u * .53) * .018; dx = sin(u * .53) * 4; alto = 1 + sin(u * 2.3) * .02; if (o.olha) vira = Math.max(-1, Math.min(1, (sin(u * .31) + .45) * 26));
            }
            if (crianca) dy -= Math.max(0, sin(u * 3.2) - .4) * 15 * (o.passeia ? .5 : 1); else alto += Math.max(0, sin(u * .9 + 2) - .93) * .5;
          }
          if (vira > -.12 && vira < .12) vira = vira < 0 ? -.12 : .12; // nunca some no meio da volta
          const c = Math.cos(giro) * s, q = sin(giro) * s; g.setTransform(c * vira, q * vira, -q * alto, c * alto, (o.x + dx - x0) * s, (o.y + dy - y0) * s);
          g.drawImage(i, o.sx, o.sy, o.w, o.h, -o.px, -o.py, o.w, o.h);
        }
      }
      g.save(); extra(g, ms, x0, y0, x1, y1, s, true); g.restore(); return n;
    },
  };
};

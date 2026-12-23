// Pessoas, cachorros e gatos da rua, desenhados por cima do mapa e sempre em movimento.
globalThis.Gente = (tela, d, telhado, calmo, soltou, obras, extra) => { // obras: portas abertas e muros caídos, com a hora em que aconteceu
  const g = tela.getContext('2d'), folhas = new Map(), sin = Math.sin, partes = {}, bichos = [];
  const ale = (x, y) => { const s = sin(x * 12.9898 + y * 78.233) * 43758.5453; return s - Math.floor(s); }, bicho = o => { o.voz = -9e9; o.perto = false; bichos.push(o); return o; };
  const grupo = (x, y) => { let m = -1, q = 70; BALOES.forEach((b, i) => { const k = Math.hypot(b.x - x, (b.y - y + 75) * .7); if (k < q) { q = k; m = i; } }); return m; }; // balões na mão deste adulto
  for (const [n, v] of Object.entries(d)) partes[n] = v.map(([sx, sy, w, h, x, y, px, py, tipo]) => {
    const o = { sx, sy, w, h, x, y, px, py, tipo: tipo[0], f: ale(x, y) * 40, rit: .8 + ale(y, x) * .6 }; if (/[wd]/i.test(o.tipo)) { o.n = +tipo.slice(1); const e = CAMINHOS.alturaPiso[o.n], q = CAMINHOS.alturaPiso[o.n + 1], b = Math.max(e, q); o.pe = [e - b, q - b]; return o; }
    if (o.tipo === 'c' || o.tipo === 'g') { o.r = +tipo.slice(1); return bicho(o); }
    o.olha = parseInt(tipo.slice(1)) || 0; o.balao = tipo.endsWith('b') ? grupo(x, y) : -1; o.passeia = o.olha && ale(x + 3, y + 7) < (o.tipo === 'k' ? .6 : .45) ? 15 + ale(y + 5, x) * 13 : 0; return o;
  });
  for (const [r, x] of telhado) bicho({ tipo: 'g', r, x });
  function obra(o, i, ms, x0, y0, s) { // muros e portas: em pé, caindo ou já abertos
    const quando = obras.get(o.n), b = quando === undefined ? -1 : calmo ? 9 : (ms - quando) / 1000, X = (o.x - x0) * s, Y = (o.y - y0) * s, cheio = g.globalAlpha, inteiro = a => { g.globalAlpha = cheio * a; g.setTransform(s, 0, 0, s, X, Y); g.drawImage(i, o.sx, o.sy, o.w, o.h, -o.px, -o.py, o.w, o.h); g.globalAlpha = cheio; };
    if (o.tipo === 'd') { if (b < .45) inteiro(1 - Math.max(0, b) / .45); }
    else if (o.tipo === 'D') { if (b >= 0) inteiro(Math.min(1, b / .3)); }
    else if (o.tipo === 'W') { if (b > .35) inteiro(Math.min(1, (b - .35) / .3)); }
    else if (b < 0) inteiro(1);
    else if (b < 1.1) { // os dois pilares tombam para dentro do vão e se desfazem
      const q = Math.min(1, b / .6), giro = q * q * 1.5; g.globalAlpha = cheio * Math.max(0, 1 - Math.max(0, b - .5) / .3);
      [-1, 1].forEach((l, k) => { const a = -l * giro, c = Math.cos(a) * s, e = sin(a) * s, bx = l * 29, by = o.pe[k]; g.setTransform(c, e, -e, c, X + bx * s, Y + by * s); const sw = k ? o.w - o.px : o.px; g.drawImage(i, o.sx + (k ? o.px : 0), o.sy, sw, o.h, (k ? 0 : -o.px) - bx, -o.py - by, sw, o.h); });
      for (let k = 0; k < 14; k++) { const v = ale(k, o.n), w = ale(o.n, k + 3), bx = (v - .5) * 90 + (v - .5) * 190 * b, by = -60 * w - 190 * w * b + 520 * b * b; if (by > 4) continue; const a = b * 9 * (v - .5); g.globalAlpha = cheio; g.setTransform(Math.cos(a) * s, sin(a) * s, -sin(a) * s, Math.cos(a) * s, X + bx * s, Y + by * s); g.fillStyle = '#2b1b15'; g.fillRect(-9, -6, 18, 12); g.fillStyle = k % 3 ? '#b5603c' : '#e0cfa2'; g.fillRect(-7, -4, 14, 8); }
      g.setTransform(s, 0, 0, s, X, Y); for (let k = 0; k < 9; k++) { const v = ale(k + 7, o.n); g.globalAlpha = cheio * .5 * Math.max(0, 1 - b / 1.1) * Math.min(1, b * 5); g.fillStyle = '#d9c6a8'; g.beginPath(); g.arc((k - 4) * (12 + b * 16), -8 - v * 50 * b - 10 * v, 14 + b * 26 * (.5 + v), 0, 7); g.fill(); } // poeira
      g.globalAlpha = cheio;
    }
  }
  function carrega(quer, pronto) { // junto com as partes do mapa
    for (const n of quer) if (!folhas.has(n)) { const i = new Image(), o = { i, t: 0 }; folhas.set(n, o); i.onload = () => { o.t = performance.now(); pronto(); }; i.onerror = () => setTimeout(() => { folhas.delete(n); pronto(); }, 1500); i.src = `mapa/gente-${n}.webp`; }
    for (const n of folhas.keys()) if (!quer.has(n) && folhas.size > 9) folhas.delete(n);
  }
  return {
    carrega, bichos,
    chama(r, x, agora) { // bichos que a menina acabou de alcançar respondem uma vez por passagem; devolve quantos cachorros e gatos
      const n = [0, 0]; for (const c of bichos) { const perto = c.r === r && Math.abs(c.x - x) < 85; if (perto && !c.perto && agora - c.voz > 2500) { c.voz = agora; n[c.tipo === 'c' ? 0 : 1]++; } c.perto = perto; } return n;
    },
    desenha(ms, cx, cy, L, A, z) {
      const t = calmo ? 0 : ms / 1000, k = Math.min(2.25, globalThis.devicePixelRatio || 1), W = Math.round(L * k), H = Math.round(A * k), x0 = cx - L / 2 / z, y0 = cy - A / 2 / z, x1 = x0 + L / z, y1 = y0 + A / z, s = z * k;
      if (tela.width !== W || tela.height !== H) { tela.width = W; tela.height = H; }
      tela.style.width = L / z + 'px'; tela.style.height = A / z + 'px'; tela.style.transform = `translate(${x0}px,${y0}px)`;
      g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, W, H); let n = 0; g.save(); extra(g, ms, x0, y0, x1, y1, s, false); g.restore();
      for (const [nome, { i, t: chegou }] of folhas) if (chegou) {
        g.globalAlpha = calmo ? 1 : Math.min(1, Math.max(.05, (ms - chegou) / 250));
        for (const o of partes[nome] || []) {
          if (o.x - o.w - 30 > x1 || o.x + o.w + 30 < x0 || o.y - o.py > y1 || o.y + 20 < y0) continue; n++;
          if (o.n !== undefined) { obra(o, i, ms, x0, y0, s); continue; }
          const u = t * o.rit + o.f; let giro = 0, dx = 0, dy = 0, alto = 1, vira = 1;
          if (calmo) { /* parado */ }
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

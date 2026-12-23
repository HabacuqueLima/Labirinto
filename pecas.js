// Escadas, bloqueios, muros e portas da partida: peças soltas, postas por cima da imagem da cidade e atrás das pessoas.
globalThis.Pecas = (d, calmo, pronto) => {
  const figura = n => { const i = new Image(), o = { i, ok: false }, busca = () => { i.src = `mapa/${n}.webp`; }; i.onload = () => { o.ok = true; pronto(); }; i.onerror = () => setTimeout(busca, 1500); busca(); return o; };
  const folha = figura('pecas'), noite = figura('noite'), NOITE = 20, prontas = new Map(), sin = Math.sin; let pecas = [], obras = new Map();
  const ale = (x, y) => { const s = sin(x * 12.9898 + y * 78.233) * 43758.5453; return s - Math.floor(s); };
  function tinge(p, c) { // a peça com a luz do lugar onde ela está
    const [sx, sy, w, h, bx, by] = p.f, g = c.getContext('2d'), x0 = p.x - (p.vira ? w - bx : bx), y0 = p.y - by, poe = () => { g.setTransform(p.vira ? -1 : 1, 0, 0, 1, p.vira ? w : 0, 0); g.drawImage(folha.i, sx, sy, w, h, 0, 0, w, h); g.setTransform(1, 0, 0, 1, 0, 0); };
    c.width = w; c.height = h; poe(); if (!noite.ok) return c; g.globalCompositeOperation = 'multiply'; g.globalAlpha = p.luz; g.drawImage(noite.i, x0 / NOITE, y0 / NOITE, w / NOITE, h / NOITE, 0, 0, w, h); g.globalAlpha = 1; g.globalCompositeOperation = 'destination-in'; poe(); return c;
  }
  function pronta(p) { // guarda só as mais recentes, para não encher a memória do celular
    let c = prontas.get(p); if (c) { prontas.delete(p); prontas.set(p, c); return c; } if (prontas.size > 48) { const [v, u] = prontas.entries().next().value; prontas.delete(v); c = u; } c = tinge(p, c || document.createElement('canvas')); if (noite.ok) prontas.set(p, c); return c;
  }
  const quando = (p, ms) => { const t = obras.get(p.n); return t === undefined ? -1 : calmo ? 9 : (ms - t) / 1000; };
  // quanto da peça aparece b segundos depois de a porta abrir ou o muro ser atingido
  const visto = (p, b) => p.tipo === 'porta' ? b < 0 ? 1 : Math.max(0, 1 - b / .45) : p.tipo === 'aberta' ? b < 0 ? 0 : Math.min(1, b / .3) : p.tipo === 'cacos' ? b < .35 ? 0 : Math.min(1, (b - .35) / .3) : p.tipo === 'muro' ? b < 0 ? 1 : 0 : 1;
  function queda(g, p, b, X, Y, s) { // cada metade do muro tomba para dentro do vão e se desfaz
    const [, , w, h, bx, by] = p.f, q = Math.min(1, b / .6), l = p.lado, a = -l * q * q * 1.5, c = Math.cos(a) * s, e = sin(a) * s, px = l * 34; g.globalAlpha = Math.max(0, 1 - Math.max(0, b - .5) / .3);
    if (g.globalAlpha > 0) { g.setTransform(c, e, -e, c, X + px * s, Y); g.drawImage(pronta(p), -bx - px, -by, w, h); }
    if (l < 0) return; const T = (k, dx, dy, r) => g.setTransform(Math.cos(r) * s, sin(r) * s, -sin(r) * s, Math.cos(r) * s, X + dx * s, Y + dy * s);
    for (let k = 0; k < 16; k++) { const v = ale(k, p.n), u = ale(p.n, k + 3), dx = (v - .5) * 100 + (v - .5) * 190 * b, dy = -60 * u - 190 * u * b + 520 * b * b; if (dy > 4) continue; g.globalAlpha = 1; T(k, dx, dy, b * 9 * (v - .5)); g.fillStyle = '#2b1b15'; g.fillRect(-9, -6, 18, 12); g.fillStyle = k % 3 ? '#b5603c' : '#e0cfa2'; g.fillRect(-7, -4, 14, 8); }
    T(0, 0, 0, 0); for (let k = 0; k < 9; k++) { const v = ale(k + 7, p.n); g.globalAlpha = .5 * Math.max(0, 1 - b / 1.1) * Math.min(1, b * 5); g.fillStyle = '#d9c6a8'; g.beginPath(); g.arc((k - 4) * (12 + b * 16), -8 - v * 50 * b - 10 * v, 14 + b * 26 * (.5 + v), 0, 7); g.fill(); } // poeira
  }
  return {
    monta(m, feitas) { // m: labirinto sorteado; feitas: portas abertas e muros caídos, com a hora em que aconteceu
      obras = feitas; pecas = []; prontas.clear(); const N = m.colunas, alt = m.alturaPiso, poe = (nome, x, y, o, v = 0) => { const l = d[nome]; if (!l) throw Error('sem a peça ' + nome); pecas.push({ f: l[v % l.length], x, y, luz: .9, ...o }); };
      const dois = (nome, c, r, o) => { const n = r * N + c; for (const l of [-1, 1]) poe(nome + (l < 0 ? 'E' : 'D'), (c + 1) * 500, alt[l < 0 ? n : n + 1] - 8, { n, tipo: nome, lado: l, luz: .7, ...o }); };
      for (const [c, r, pe, topo] of m.escadas) { const y = alt[r * N + c], h = y - alt[(r - 1) * N + c]; poe((pe === topo ? 'm' : 'l') + h, pe, y, { vira: topo < pe }, c * 7 + r * 3); }
      for (const [c, r, t] of m.grades) dois(t === 1 ? 'grade' : 'cavalete', c, r);
      for (const [c, r] of m.muros) { dois('cacos', c, r); dois('muro', c, r); }
      m.portas.forEach(([c, r], i) => { const n = r * N + c; for (const t of ['aberta', 'porta']) poe(t + i, (c + 1) * 500, alt[n] - 6, { n, tipo: t, luz: .5 }); });
    },
    desenha(g, ms, x0, y0, x1, y1, s) {
      if (!folha.ok) return; for (const p of pecas) {
        const [, , w, h, bx, by] = p.f, x = p.x - (p.vira ? w - bx : bx), y = p.y - by; if (x > x1 || x + w < x0 || y > y1 || y + h < y0) continue;
        const b = p.n === undefined ? -1 : quando(p, ms); if (p.tipo === 'muro' && b >= 0 && b < 1.1) { queda(g, p, b, (p.x - x0) * s, (p.y - y0) * s, s); continue; }
        const a = visto(p, b); if (a <= 0) continue; g.globalAlpha = a; g.setTransform(s, 0, 0, s, (x - x0) * s, (y - y0) * s); g.drawImage(pronta(p), 0, 0);
      }
    },
    mapa(g, k) { // tudo de uma vez, para o mapa da cidade inteira
      if (!folha.ok) return false; const c = document.createElement('canvas'); g.imageSmoothingQuality = 'high'; for (const p of pecas) { const a = visto(p, p.n !== undefined && obras.has(p.n) ? 9 : -1); if (a <= 0) continue; const [, , w, h, bx, by] = p.f; tinge(p, c); g.drawImage(c, (p.x - (p.vira ? w - bx : bx)) * k, (p.y - by) * k, w * k, h * k); } return true;
    },
  };
};

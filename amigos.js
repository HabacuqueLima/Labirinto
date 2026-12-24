// Os quatro gatos: depois de achados, andam em fila atrás da menina, pelo mesmo caminho que ela fez.
globalThis.Amigos = (antesDe, regras) => { // regras(): as do labirinto desta partida
  const fila = [], VAO = 62, RABO = 78, FIM = RABO + VAO * 3 + 40; let trilho = [];
  const pose = (g, p) => { if (g.p !== p) { g.p = p; g.e.style.backgroundPosition = `${-p * 100}px ${-g.i * 90}px`; } };
  const poe = g => { g.e.style.transform = `translate(${g.x}px,${g.y - 12}px)${g.l < 0 ? ' scaleX(-1)' : ''}`; };
  function estica(p) { // sem passado, a fila nasce no lado da rua que tem mais espaço
    trilho = []; const J = regras(); if (p.e) p = { r: p.e.r, x: p.e.xb }; const [a, b] = [-1, 1].map(s => J.anda(p, s, FIM)), q = Math.abs(a.x - p.x) >= Math.abs(b.x - p.x) ? a : b, n = Math.max(1, Math.ceil(Math.abs(q.x - p.x) / 20)); for (let i = 0; i <= n; i++) trilho.push(J.xy({ r: p.r, x: q.x + (p.x - q.x) * i / n }));
  }
  function atras(d) { for (let i = trilho.length - 1; i > 0; i--) { const [x, y] = trilho[i], [a, b] = trilho[i - 1], q = Math.hypot(x - a, y - b); if (q >= d) return [x + (a - x) * d / q, y + (b - y) * d / q]; d -= q; } return trilho[0]; }
  return {
    get total() { return fila.length; },
    lado(p) { return trilho.length ? Math.sign(atras(RABO)[0] - regras().xy(p)[0]) : 0; }, // de que lado da menina os gatos ficam
    zera() { for (const g of fila) g.e.remove(); fila.length = 0; trilho = []; },
    entra(i, p, x, y) { if (!trilho.length) estica(p); const e = document.createElement('div'); e.className = 'amigo'; antesDe.before(e); const g = { i, e, x, y, l: 1, p: -1, t: 0 }; fila.push(g); if (x == null) [g.x, g.y] = atras(RABO + VAO * (fila.length - 1)); pose(g, 0); poe(g); },
    anda(p, dt) { // devolve se algum gato ainda está andando
      if (!fila.length) return false; const [x, y] = regras().xy(p), u = trilho.at(-1); if (!u) estica(p); else if (Math.hypot(x - u[0], y - u[1]) > 2) { trilho.push([x, y]); if (trilho.length > 900) trilho.splice(0, 450); }
      let mexe = false; fila.forEach((g, n) => {
        const [a, b] = atras(RABO + VAO * n), k = 1 - Math.exp(-dt / 90), dx = (a - g.x) * k, dy = (b - g.y) * k, v = Math.hypot(dx, dy); if (Math.hypot(a - g.x, b - g.y) < .6) { if (g.p) { pose(g, 0); poe(g); } return; }
        mexe = true; g.x += dx; g.y += dy; g.t += v; if (Math.abs(dx) > .15) g.l = dx < 0 ? -1 : 1; pose(g, v < dt * .03 ? 0 : Math.abs(dy) > Math.abs(dx) * 3 ? 3 : 1 + Math.floor(g.t / 24) % 2); poe(g);
      }); return mexe;
    },
  };
};

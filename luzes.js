// Luzes vivas: um canvas do tamanho da tela, por cima do mapa e atrás da menina.
// Coloridas piscam, velas e lampiões tremulam, letreiros pulsam. As que não estão em LUZES ficam fixas na imagem.
globalThis.Luzes = (tela, cidade, escuro) => {
  const g = tela.getContext('2d'), LADO = 500, casas = new Map(), sin = Math.sin, tons = new Map();
  const ale = (x, y) => { const s = sin(x * 12.9898 + y * 78.233) * 43758.5453; return s - Math.floor(s); };
  const guarda = (x, y, o) => { const k = Math.floor(x / LADO) + '_' + Math.floor(y / LADO); if (!casas.has(k)) casas.set(k, []); casas.get(k).push(o); };
  function junta(d) { // velas, janelas, neon e fios da cidade ou das lojas da partida
    d.velas.forEach(([x, y, r]) => guarda(x, y, { t: 'v', x, y, r, n: escuro(x, y), f: ale(x, y) * 100 }));
    d.janelas.forEach(([x, y, w, h]) => guarda(x, y, { t: 'j', x, y, w, h, n: escuro(x, y), f: ale(x, y) * 100 }));
    d.neon.forEach(([x, y, w, h, cor]) => guarda(x, y, { t: 'n', x, y, w, h, cor, n: escuro(x, y), f: ale(x, y) * 100 }));
    d.fios.forEach(v => { const [a, b] = v[0], n = escuro(a, b), m = Math.floor(ale(a, b) * 4), f = ale(b, a) * 10; v.forEach(([x, y, c], i) => guarda(x, y, { t: 'f', x, y, cor: cidade.cores[c], n, i, m, f })); });
    (d.portas || []).forEach(([x, y, rx, ry]) => { const n = escuro(x, y); if (n > .1) guarda(x, y, { t: 'p', x, y, rx, ry, n }); }); // clarão das lojas grandes na calçada, nos bairros escuros
  }
  function halo(cor) { // mancha de luz pronta, para não criar degradê a cada quadro
    if (!tons.has(cor)) { const c = document.createElement('canvas'); c.width = c.height = 64; const k = c.getContext('2d'), r = k.createRadialGradient(32, 32, 0, 32, 32, 32), v = parseInt(cor.slice(1), 16), q = a => `rgba(${v >> 16},${v >> 8 & 255},${v & 255},${a})`; r.addColorStop(0, q(1)); r.addColorStop(.3, q(.5)); r.addColorStop(1, q(0)); k.fillStyle = r; k.fillRect(0, 0, 64, 64); tons.set(cor, c); }
    return tons.get(cor);
  }
  const mancha = (cor, x, y, rx, ry, a) => { if (a > .01) { g.globalAlpha = Math.min(1, a); g.drawImage(halo(cor), x - rx, y - ry, rx * 2, ry * 2); } };
  // chama: ondas de ritmos diferentes e, de vez em quando, uma quase apagada. De -1 a 1.
  const chama = (t, f) => { const v = .5 * sin(t * 7.3 + f) + .32 * sin(t * 12.7 + f * 2.3) + .25 * sin(t * 3.1 + f * 1.7), s = sin(t * .83 + f * 3); return Math.max(-1, v - (s > .93 ? (s - .93) * 12 : 0)); };
  // lâmpada colorida: acende e apaga com suavidade, em ritmo calmo (menos de uma vez por segundo)
  const liga = v => Math.min(1, Math.max(0, .5 + v * 2.2));
  const lampada = (o, t) => { const u = t + o.f; return o.m === 0 ? liga(sin(u * 3 + (o.i % 2) * Math.PI)) : o.m === 1 ? liga(sin(u * 3.4 - o.i * Math.PI * .4) + .1) : o.m === 2 ? liga(sin(u * (1.6 + ale(o.x, o.i) * 1.8) + ale(o.i, o.y) * 9) + .15) : liga(sin(u * 2.4 - Math.floor(o.i / 5) * 1.6) + .1); };
  return {
    abre(topos, lojas) { casas.clear(); junta(cidade); junta(lojas); for (const l of casas.values()) for (const o of l) if (o.t === 'f') o.fora = topos.some(([x, y]) => Math.abs(o.x - x) < 44 && o.y > y && o.y < y + 60); }, // lâmpadas atrás do topo de uma escada
    desenha(ms, cx, cy, L, A, z) {
      const t = ms / 1000, k = Math.min(1.5, globalThis.devicePixelRatio || 1), W = Math.round(L * k), H = Math.round(A * k), x0 = cx - L / 2 / z, y0 = cy - A / 2 / z, s = z * k;
      if (tela.width !== W || tela.height !== H) { tela.width = W; tela.height = H; }
      tela.style.width = L / z + 'px'; tela.style.height = A / z + 'px'; tela.style.transform = `translate(${x0}px,${y0}px)`;
      g.setTransform(1, 0, 0, 1, 0, 0); g.globalAlpha = 1; g.clearRect(0, 0, W, H); g.setTransform(s, 0, 0, s, -x0 * s, -y0 * s); let n = 0;
      for (let a = Math.floor((x0 - 400) / LADO); a * LADO < x0 + L / z + 400; a++) for (let b = Math.floor((y0 - 200) / LADO); b * LADO < y0 + A / z + 200; b++) for (const o of casas.get(a + '_' + b) || []) {
        if (o.fora) continue; n++; const forte = .55 + .45 * o.n;
        if (o.t === 'p') mancha('#ffb347', o.x, o.y, o.rx, o.ry, .3 * o.n);
        else if (o.t === 'v') { const c = chama(t, o.f); mancha('#ffb347', o.x, o.y, o.r * (1 + c * .12), o.r * (1 + c * .12), (.34 + c * .3) * forte); mancha('#fff2b8', o.x + sin(t * 5 + o.f) * 1.5, o.y + 2 - c * 2, 15 + c * 3, 21 + c * 6, .75 + c * .25); if (c < -.25) mancha('#2b1420', o.x, o.y, 24, 28, (-c - .25) * .85); }
        else if (o.t === 'j') { const c = chama(t * .8, o.f); g.globalAlpha = c > 0 ? c * .34 : -c * .42; g.fillStyle = c > 0 ? '#ffe9a0' : '#5a1f1c'; g.fillRect(o.x, o.y, o.w, o.h); if (o.n > .3) mancha('#ffb347', o.x + o.w / 2, o.y + o.h / 2, o.w * 1.3, o.h, (.16 + c * .14) * o.n); }
        else if (o.t === 'n') { const c = liga(sin(t * 1.7 + o.f) * .8 + .15); mancha(o.cor, o.x, o.y, o.w * .62, o.h * 1.15, (.08 + c * .5) * forte); }
        else { const c = lampada(o, t); mancha(o.cor, o.x, o.y, 30, 30, c * .85 * forte); mancha(o.cor, o.x, o.y, 12, 13, c); mancha('#ffffff', o.x, o.y - 1, 7, 8, c * .95); }
      }
      g.globalAlpha = 1; return n;
    },
  };
};

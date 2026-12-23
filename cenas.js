// Cenas dos becos: ficam quietas até a menina chegar. Desenhadas na mesma tela das pessoas, em coordenadas do mapa.
globalThis.Cenas = (calmo, pronto) => {
  const sin = Math.sin, cos = Math.cos, ale = (a, b) => { const s = sin(a * 12.9898 + b * 78.233) * 43758.5453; return s - Math.floor(s); }, vistas = new Set();
  let cenas = []; const figuras = {}, CORES = ['#ff5a4d', '#ffd23a', '#4fd67a', '#4aa8ff', '#ff7ac8', '#c58bff'], DURA = { magico: 5, realejo: 11, flores: 8, fogos: 9, fonte: 1e9 };
  const figura = u => { const i = new Image(), o = { i, ok: false }; i.onload = () => { o.ok = true; pronto(); }; i.src = u; return o; };
  const roda = (g, x, y, r) => { g.beginPath(); g.arc(x, y, r, 0, 7); g.fill(); };
  const brilho = (g, x, y, r, cor, a) => { const k = g.createRadialGradient(x, y, 0, x, y, r), v = parseInt(cor.slice(1), 16), c = q => `rgba(${v >> 16},${v >> 8 & 255},${v & 255},${q})`; k.addColorStop(0, c(a)); k.addColorStop(1, c(0)); g.fillStyle = k; g.fillRect(x - r, y - r, 2 * r, 2 * r); };
  const EFEITO = {
    magico(g, b) { // pombas saem da cartola
      for (let k = 0; k < 13; k++) { const u = b - k * .14; if (u < 0 || u > 3) continue; const v = ale(k, 1) - .5, x = 52 + v * 520 * (u / 3) + sin(u * 4 + k) * 14, y = -96 - 170 * u - 30 * u * u, asa = sin(u * 17 + k) * 13, l = v < 0 ? -1 : 1; g.globalAlpha = Math.min(1, u * 6, 3 - u); g.strokeStyle = '#2b1b15'; g.fillStyle = '#fffdf6'; g.lineWidth = 1.8; g.beginPath(); g.moveTo(x, y); g.quadraticCurveTo(x - 10, y - asa - 8, x - 21, y - asa); g.quadraticCurveTo(x - 10, y + 1, x, y + 5); g.quadraticCurveTo(x + 10, y + 1, x + 21, y - asa); g.quadraticCurveTo(x + 10, y - asa - 8, x, y); g.closePath(); g.fill(); g.stroke(); g.beginPath(); g.ellipse(x, y + 2, 9, 5, 0, 0, 7); g.fill(); g.stroke(); g.beginPath(); g.arc(x + l * 9, y - 2, 4.4, 0, 7); g.fill(); g.stroke(); }
      g.globalCompositeOperation = 'lighter'; for (let k = 0; k < 22; k++) { const u = b - k * .1; if (u < 0 || u > 1.2) continue; g.globalAlpha = 1 - u / 1.2; brilho(g, 52 + (ale(k, 2) - .5) * 130 * u, -98 - ale(k, 3) * 120 * u, 11, CORES[k % 6], 1); }
    },
    fonte(g, b, t) { // depois de acesa, fica ligada
      const e = Math.min(1, b / 1.2); g.fillStyle = '#d8f3ff'; for (let k = 0; k < 84; k++) { const alto = k < 38, u = (t * (alto ? .9 : 1.05) + ale(k, 4)) % 1, l = k % 2 ? 1 : -1, w = .55 + ale(k, 5) * .45; g.globalAlpha = .85 * e * (1 - u * .4); const x = alto ? l * 42 * w * u : l * (40 + 36 * w * u), y = alto ? -134 - 46 * e * u * 2 * (1 - u) * 2 + 40 * u * u : -94 + 62 * u * u; roda(g, x, y, alto ? 2.6 : 2.3); }
      g.globalCompositeOperation = 'lighter'; for (let k = 0; k < 5; k++) { g.globalAlpha = e * (.55 + .3 * sin(t * 1.6 + k * 1.3)); brilho(g, (k - 2) * 33, -17, 26, CORES[(k + 1) % 6], .7); } g.globalAlpha = e * (.3 + .12 * sin(t * 1.3)); brilho(g, 0, -90, 120, '#6fc8ff', .5);
    },
    realejo(g, b, t) {
      const e = Math.min(1, b * 3, 11 - b); g.globalAlpha = 1; const a = t * 5; g.strokeStyle = '#2b1b15'; g.lineWidth = 6; g.lineCap = 'round'; g.beginPath(); g.moveTo(2, -54); g.lineTo(-6 + cos(a) * 12, -54 + sin(a) * 12); g.stroke(); g.fillStyle = '#ffd23a'; roda(g, -6 + cos(a) * 12, -54 + sin(a) * 12, 5);
      g.textAlign = 'center'; g.lineWidth = 5; g.lineJoin = 'round'; for (let k = 0; k < 9; k++) { const u = (b * .45 + k / 9) % 1; if (u > b * .45) continue; g.globalAlpha = e * Math.min(1, u * 6, (1 - u) * 3); g.font = `${26 + (k % 3) * 6}px sans-serif`; const x = 50 + sin(u * 7 + k) * 26 + (k % 3 - 1) * 28, y = -112 - u * 150; g.strokeText(k % 2 ? '♪' : '♫', x, y); g.fillStyle = CORES[k % 6]; g.fillText(k % 2 ? '♪' : '♫', x, y); }
      g.globalCompositeOperation = 'lighter'; for (let k = 0; k < 7; k++) { g.globalAlpha = e * (.5 + .5 * sin(b * 4 - k * .9)); brilho(g, 4 + k * 16, -87, 17, CORES[k % 6], 1); }
    },
    flores(g, b) { // borboletas
      for (let k = 0; k < 30; k++) { const u = b - ale(k, 6) * 1.2, v = 7 - ale(k, 7); if (u < 0 || u > v) continue; const q = u / v, a = ale(k, 8) * 7 + u * (1.1 + ale(k, 9)), r = 20 + 170 * q + sin(u * 3 + k) * 14, x = cos(a) * r, y = -45 - 250 * q * (.35 + ale(k, 10)) + sin(a * 1.3) * 26, asa = .25 + .75 * Math.abs(sin(u * 9 + k)); g.globalAlpha = Math.min(1, u * 4, (v - u) * 1.5); g.fillStyle = CORES[k % 6]; g.strokeStyle = '#2b1b15'; g.lineWidth = 1.5; for (const l of [-1, 1]) { g.beginPath(); g.ellipse(x + l * 7 * asa, y - 4, 7.5 * asa, 7.5, 0, 0, 7); g.fill(); g.stroke(); g.beginPath(); g.ellipse(x + l * 5 * asa, y + 5, 5 * asa, 5, 0, 0, 7); g.fill(); g.stroke(); } g.fillStyle = '#2b1b15'; g.fillRect(x - 1.3, y - 8, 2.6, 16); }
    },
    fogos(g, b) {
      g.globalCompositeOperation = 'lighter'; for (let k = 0; k < 7; k++) { const u = b - k * 1; if (u < 0 || u > 2.2) continue; const x0 = [-34, -12, 12, 34][k % 4], x1 = x0 + (ale(k, 11) - .5) * 240, y1 = -230 - ale(k, 12) * 150, c = CORES[k % 6], s = Math.min(1, u / .65); if (u < .65) { for (let j = 0; j < 6; j++) { const w = Math.max(0, s - j * .05); g.globalAlpha = 1 - j / 6; brilho(g, x0 + (x1 - x0) * w, -80 + (y1 + 80) * (1 - (1 - w) ** 2), 13 - j, '#ffd890', 1); } continue; }
        const w = u - .65, q = w / 1.55; g.globalAlpha = (1 - q) * .5; brilho(g, x1, y1, 150, c, .55); for (let j = 0; j < 34; j++) { const a = j * .3696, r = (j % 2 ? 128 : 78) * (1 - (1 - q) ** 3); g.globalAlpha = 1 - q; brilho(g, x1 + cos(a) * r, y1 + sin(a) * r + 46 * q * q, 11, j % 2 ? c : '#fff2c0', 1); } }
    },
  };
  return {
    vistas, abre(lista) { vistas.clear(); cenas = lista.map(c => ({ ...c, hora: -9e9, perto: false })); }, repoe(l) { for (const n of l || []) if (cenas.some(c => c.tipo === n)) vistas.add(n); },
    chega(r, x, agora) { for (const c of cenas) { const perto = c.r === r && Math.abs(c.x - x) < 130, entrou = perto && !c.perto; c.perto = perto; if (entrou && agora - c.hora > (c.tipo === 'fonte' ? 6 : DURA[c.tipo]) * 1000) { c.hora = agora; vistas.add(c.tipo); return c.tipo; } } return null; },
    desenha(g, ms, x0, y0, x1, y1, s, frente) {
      for (const c of cenas) {
        if (c.x + 330 < x0 || c.x - 330 > x1 || c.y + 30 < y0 || c.y - 480 > y1) continue; const f = figuras[c.tipo] ??= figura(`mapa/cena-${c.tipo}.webp`);
        g.setTransform(s, 0, 0, s, (c.x - x0) * s, (c.y - y0) * s); g.save();
        if (!frente) { g.globalAlpha = 1; g.globalCompositeOperation = 'lighter'; brilho(g, 0, -60, 130, '#ffb860', .3); g.globalCompositeOperation = 'source-over'; if (f.ok) g.drawImage(f.i, -120, -180, 240, 190); }
        else { const b = c.tipo === 'fonte' && vistas.has('fonte') && c.hora < 0 ? 99 : (ms - c.hora) / 1000; if (!calmo && b >= 0 && b < DURA[c.tipo] && (c.tipo !== 'fonte' || vistas.has('fonte'))) EFEITO[c.tipo](g, b, ms / 1000); else if (calmo && c.tipo === 'fonte' && vistas.has('fonte')) EFEITO.fonte(g, 9, 1); }
        g.restore();
      }
    },
  };
};

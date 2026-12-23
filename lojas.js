// As lojas da partida: cada faixa de fachadas vai para a vaga sorteada, atrás da imagem da cidade, que é transparente ali.
// A fachada é guardada de dia; aqui ela escurece conforme o bairro novo, menos nas vitrines, janelas e letreiros acesos.
globalThis.Lojas = (caixa, d, pronto) => {
  const NOITE = 20, POR = 125, figuras = new Map(), prontas = new Map(), rascunho = document.createElement('canvas'); let vagas = [], fila = [], pedido = 0;
  function figura(n) { let o = figuras.get(n); if (!o) { const i = new Image(); o = { i, ok: false }; figuras.set(n, o); const busca = () => { i.src = `mapa/${n}.webp`; }; i.onload = () => (i.decode ? i.decode() : Promise.resolve()).catch(() => {}).then(() => { o.ok = true; anda(); pronto(); }); i.onerror = () => setTimeout(busca, 1500); busca(); } o.uso = performance.now(); return o; }
  const mini = figura('lojas-mini'), claro = figura('lojas-luz'), noite = figura('noite'), folha = v => 'lojas-' + String(v.f.f).padStart(2, '0');
  function pinta(g, v, inteira, X, Y, w, h) { // a faixa na vaga v, já com a luz do lugar
    const { f } = v, W = f.w * POR, H = d.alto / 4; if (inteira) g.drawImage(figura(folha(v)).i, f.x, f.y, W * 4, d.alto, X, Y, w, h); else g.drawImage(mini.i, f.mx, f.my, W, H, X, Y, w, h);
    if (!v.escura) return; const c = rascunho, k = c.getContext('2d'); if (c.width < W) { c.width = 3 * POR; c.height = Math.ceil(H); } k.clearRect(0, 0, c.width, c.height); k.drawImage(noite.i, v.x / NOITE, v.y / NOITE, W * 4 / NOITE, v.h / NOITE, 0, 0, W, H); k.drawImage(claro.i, f.mx, f.my, W, H, 0, 0, W, H);
    g.globalCompositeOperation = 'multiply'; g.drawImage(c, 0, 0, W, H, X, Y, w, h); g.globalCompositeOperation = 'source-over';
  }
  function anda() { if (!pedido && fila.length) pedido = requestAnimationFrame(trabalha); }
  function trabalha() { // uma fachada por quadro, com três miniaturas no lugar das que ainda faltam, para a câmera não engasgar
    pedido = 0; if (!noite.ok || !claro.ok) return; let n = 0, m = 0; const espera = [];
    for (const v of fila) { if (!prontas.has(v)) continue; const o = figura(folha(v)); if (n || !o.ok) { if (mini.ok && !v.c.dataset.cor && m < 3) { m++; v.c.dataset.cor = 'mini'; v.c.width = v.f.w * POR; v.c.height = d.alto / 4; pinta(v.c.getContext('2d'), v, false, 0, 0, v.c.width, v.c.height); } espera.push(v); continue; } n++; v.c.dataset.cor = 'inteira'; v.c.width = v.f.w * 500; v.c.height = d.alto; pinta(v.c.getContext('2d'), v, true, 0, 0, v.c.width, v.c.height); }
    fila = espera; if (n || m) anda();
  }
  const tira = v => { v.c.remove(); v.c.width = v.c.height = 0; v.c = null; prontas.delete(v); };
  return {
    // devolve as luzes e os gatos de telhado das fachadas, já no lugar desta partida
    monta(m, escuro) {
      for (const v of prontas.keys()) tira(v); fila = []; const luz = { velas: [], janelas: [], neon: [], fios: [], portas: [] }, gatos = [];
      vagas = m.lojas.map(l => { const f = d.faixas[l.i], s = (l.chao - l.teto) / 324, x = l.c * 500, y = l.teto - d.teto * s, w = f.w * 500, h = d.alto * s, n = [.02, .25, .5, .75, .98].flatMap(a => [0, .5, 1].map(b => escuro(x + w * a, y + h * b))), P = ([a, b]) => [x + a, y + b * s];
        f.velas.forEach(q => luz.velas.push([...P(q), q[2]])); f.janelas.forEach(q => luz.janelas.push([...P(q), q[2], q[3] * s])); f.neon.forEach(q => luz.neon.push([...P(q), q[2], q[3] * s, q[4]])); f.fios.forEach(l => luz.fios.push(l.map(q => [...P(q), q[2]]))); f.gatos.forEach(a => gatos.push([l.r, x + a]));
        if (l.grande) luz.portas.push([x + w / 2, l.chao + 20, w * .52, 105]); return { f, x, y, w, h, escura: Math.max(...n) > .02, c: null }; }); return { luz, gatos };
    },
    carrega(x0, y0, x1, y1) {
      for (const v of vagas) { const dentro = v.x < x1 && v.x + v.w > x0 && v.y < y1 && v.y + v.h > y0;
        if (dentro && !v.c) { const c = v.c = document.createElement('canvas'); c.width = c.height = 1; c.style.cssText = `left:${v.x}px;top:${v.y}px;width:${v.w + 1}px;height:${v.h}px`; caixa.append(c); prontas.set(v, 1); fila.push(v); figura(folha(v)); }
        else if (v.c && (v.x > x1 + 700 || v.x + v.w < x0 - 700 || v.y > y1 + 700 || v.y + v.h < y0 - 700)) tira(v); }
      const velhas = [...figuras].filter(([n]) => /\d$/.test(n)).sort((a, b) => a[1].uso - b[1].uso), usadas = new Set(fila.map(folha)); for (const [n] of velhas.slice(0, Math.max(0, velhas.length - 10))) if (!usadas.has(n)) figuras.delete(n); anda();
    },
    mapa(g, k) { if (!mini.ok || !noite.ok || !claro.ok) return false; for (const v of vagas) pinta(g, v, false, v.x * k, v.y * k, v.w * k, v.h * k); return true; }, // para o mapa da cidade inteira
  };
};

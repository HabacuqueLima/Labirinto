// Balões na mão dos adultos: soltam-se e voam quando a menina passa.
globalThis.Baloes = (mapa, antesDe, grupos, calmo) => {
  const soltos = new Set(), nos = []; let fora = new Set();
  const noite = (cor, n) => { const v = parseInt(cor.slice(1), 16), k = [.42, .42, .3].map(q => 1 - n * q); return `rgb(${[v >> 16, v >> 8 & 255, v & 255].map((c, i) => Math.round(c * k[i])).join()})`; };
  function cria(g) { return g.v.map(([x, y, cor], i) => { const e = document.createElement('div'), a = g.x - x, b = g.y - y, s = g.s; e.className = 'balao'; e.style.transform = `translate(${x}px,${y}px)`; // origem no nó do balão
      e.innerHTML = `<svg width="1" height="1" aria-hidden="true" style="transform-origin:${a}px ${b}px;animation-delay:${-(x * 7 + i * 900) % 3400}ms"><path d="M0 0Q${a * .2 + 3} ${b * .5} ${a} ${b}" fill="none" stroke="#2b1b15" stroke-width="1.3"/><ellipse cy="${-s}" rx="${s * .84}" ry="${s}" fill="${noite(cor, g.n)}" stroke="#2b1b15" stroke-width="2"/><ellipse cx="${-s * .3}" cy="${-s * 1.35}" rx="${s * .16}" ry="${s * .26}" fill="#fff" opacity="${.75 - g.n * .3}"/></svg>`; antesDe.before(e); return e; }); }
  function voa(e, [x, y], i) {
    if (calmo || !e.animate) { e.remove(); return; }
    e.style.zIndex = 3; e.firstChild.style.animation = 'none'; const lado = (i - 1) * 60 + (Math.random() - .5) * 90, alt = 1000 + Math.random() * 350, q = []; for (let k = 0; k <= 12; k++) { const u = k / 12; q.push({ transform: `translate(${x + lado * u + Math.sin(u * 9 + i * 2) * 26 * Math.min(1, u * 4)}px,${y - alt * u ** 1.35}px) rotate(${Math.sin(u * 9 + i * 2 + 1.5) * 9}deg)`, opacity: u < .8 ? 1 : (1 - u) * 5 }); }
    e.animate(q, { duration: 5200 + Math.random() * 1200, delay: i * 130, fill: 'both' }).onfinish = () => e.remove();
  }
  const solta = i => { soltos.add(i); nos[i].forEach((e, k) => voa(e, grupos[i].v[k], k)); nos[i] = []; };
  return {
    soltos,
    abre(vaos) { fora = new Set(grupos.flatMap((g, i) => vaos.some(v => g.r === v.r && Math.abs(g.x - v.x) < v.vao + 15) ? [i] : [])); },
    poe() { nos.flat().forEach(e => e.remove()); grupos.forEach((g, i) => { nos[i] = soltos.has(i) || fora.has(i) ? [] : cria(g); }); },
    passa(r, x) { let n = 0; grupos.forEach((g, i) => { if (g.r === r && Math.abs(g.x - x) < 55 && !soltos.has(i) && !fora.has(i)) { solta(i); n++; } }); return n; }, // devolve quantos grupos se soltaram
  };
};

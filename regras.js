// Regras de movimento, sem nada de tela. Posição do personagem:
//   no piso:   { r: andar, x }
//   na escada: { e: escada, u: 0 (pé) a 1 (topo) }
globalThis.Regras = d => {
  const COLS = d.colunas, CW = 500, LARG = COLS * CW, FOLGA = 72, ALCANCE = 190;
  const id = (c, r) => r * COLS + c, lados = new Set(d.lados.map(([c, r]) => id(c, r))), sobe = new Map(), col = x => Math.min(COLS - 1, Math.max(0, Math.floor(x / CW)));
  const fechados = new Map([...d.portas.map(([c, r], i) => [id(c, r), { porta: i }]), ...d.muros.map(([c, r]) => [id(c, r), { muro: 1 }])]), originais = new Set(lados);
  for (const [k, o] of fechados) { o.id = k; o.r = Math.floor(k / COLS); o.x = (k % COLS + 1) * CW; }
  const existe = (c, r) => c >= 0 && c < COLS && r >= 0 && d.alturaPiso[id(c, r)] != null;
  for (const [c, r, xb, xt] of d.escadas) sobe.set(id(c, r), { c, r, xb, xt, yb: d.alturaPiso[id(c, r)], yt: d.alturaPiso[id(c, r - 1)] });
  for (const e of sobe.values()) e.comp = Math.hypot(e.xt - e.xb, e.yt - e.yb);
  const abre = (c, r, s) => lados.has(id(s > 0 ? c : c - 1, r)) && c + s >= 0 && c + s < COLS; // dá para passar ao lado s?
  const min = (c, r) => abre(c, r, -1) ? c * CW : c * CW + (c ? FOLGA : 28), max = (c, r) => abre(c, r, 1) ? (c + 1) * CW : (c + 1) * CW - (c < COLS - 1 ? FOLGA : 28);
  const chao = (r, x) => { // altura do piso, com os degraus entre prédios
    const c = col(x), y = d.alturaPiso[id(c, r)], b = Math.round(x / CW), k = x - b * CW;
    if (Math.abs(k) < 56 && b > 0 && b < COLS && lados.has(id(b - 1, r))) { const p = d.alturaPiso[id(b - 1, r)], q = d.alturaPiso[id(b, r)]; return p + (q - p) * (k + 56) / 112; }
    return y;
  };
  const xy = p => p.e ? [p.e.xb + (p.e.xt - p.e.xb) * p.u, p.e.yb + (p.e.yt - p.e.yb) * p.u] : [p.x, chao(p.r, p.x)];
  const celula = p => p.e ? [p.e.c, p.u < .5 ? p.e.r : p.e.r - 1] : [col(p.x), p.r];
  const naEscada = (e, u) => u <= 0 ? { r: e.r, x: e.xb } : u >= 1 ? { r: e.r - 1, x: e.xt } : { e, u };
  function anda(p, s, dist) { // anda no piso até a distância ou até a barreira
    let x = p.x, falta = dist; let c = s < 0 && x % CW === 0 && x > 0 && abre(col(x), p.r, -1) ? col(x) - 1 : col(x);
    while (falta > 0) { const lim = s > 0 ? max(c, p.r) : min(c, p.r), passo = Math.min(falta, Math.max(0, (lim - x) * s)); x += passo * s; falta -= passo; if (falta <= 0 || !abre(c, p.r, s)) break; c += s; }
    return { r: p.r, x };
  }
  function escadaPerto(p, dy) { // dy < 0: para cima; dy > 0: para baixo
    let melhor = null; const c = col(p.x);
    for (const k of [c, c - 1, c + 1]) { if (k !== c && !abre(c, p.r, k - c)) continue; const e = existe(k, dy < 0 ? p.r : p.r + 1) && sobe.get(id(k, dy < 0 ? p.r : p.r + 1)); if (!e) continue; const x = dy < 0 ? e.xb : e.xt, q = Math.abs(x - p.x); if (q <= ALCANCE && (!melhor || q < melhor.q)) melhor = { e, x, q }; }
    return melhor;
  }
  function mover(p, dx, dy, dist) { // um passo pelo teclado
    if (p.e) { const reta = p.e.xt === p.e.xb, q = reta ? 90 : 45; // perto de uma ponta, esquerda e direita saem da escada
      const m = dy ? -dy : !dx ? 0 : p.u * p.e.comp < q ? -1 : (1 - p.u) * p.e.comp < q ? 1 : reta ? 0 : dx * Math.sign(p.e.xt - p.e.xb); return naEscada(p.e, p.u + m * dist / p.e.comp); }
    const k = dy && escadaPerto(p, dy);
    if (k) return k.q > dist ? anda(p, Math.sign(k.x - p.x), dist) : naEscada(k.e, dy < 0 ? Math.max(.001, (dist - k.q) / k.e.comp) : Math.min(.999, 1 - (dist - k.q) / k.e.comp));
    return dx ? anda(p, dx, dist) : p;
  }
  function vizinhos(i) { const c = i % COLS, r = (i - c) / COLS, o = []; if (abre(c, r, 1)) o.push(i + 1); if (abre(c, r, -1)) o.push(i - 1); if (sobe.has(i)) o.push(i - COLS); if (sobe.has(i + COLS)) o.push(i + COLS); return o; }
  function celulas(a, b) { const de = new Map([[a, a]]), q = [a]; for (const n of q) { if (n === b) break; for (const v of vizinhos(n)) if (!de.has(v)) { de.set(v, n); q.push(v); } } if (!de.has(b)) return null; const o = [b]; while (o[0] !== a) o.unshift(de.get(o[0])); return o; }
  // Rota até { r, x } ou até a ponta mais distante de uma escada { e }. Cada etapa é { x } no piso ou { e, para }.
  function rota(p, alvo) {
    let ini, etapas = [], fim;
    if (alvo.e) { const e = alvo.e; if (p.e === e) return [{ e, para: p.u < .5 ? 1 : 0 }]; const b = id(e.c, e.r), s = celulas(id(...celula(p)), b); if (!s) return null; const peloTopo = s.includes(b - COLS); fim = peloTopo ? { r: e.r, x: e.xb } : { r: e.r - 1, x: e.xt }; }
    else fim = alvo;
    const destino = id(col(fim.x), fim.r);
    if (p.e) { const b = id(p.e.c, p.e.r), s = celulas(b, destino), topo = s && s[1] === b - COLS; if (!s) return null; etapas.push({ e: p.e, para: topo ? 1 : 0 }); ini = topo ? s.slice(1) : s; } else ini = celulas(id(...celula(p)), destino);
    if (!ini) return null;
    for (let i = 1; i < ini.length; i++) { const k = ini[i] - ini[i - 1]; if (Math.abs(k) !== COLS) continue; const e = sobe.get(k < 0 ? ini[i - 1] : ini[i]); etapas.push({ r: k < 0 ? e.r : e.r - 1, x: k < 0 ? e.xb : e.xt }, { e, para: k < 0 ? 1 : 0 }); }
    etapas.push(fim); return etapas;
  }
  function seguir(p, etapas, dist) { // avança pela rota, consumindo as etapas cumpridas
    while (etapas.length && dist > 0) {
      const t = etapas[0];
      if (t.e) { const u = p.e ? p.u : 1 - t.para, q = Math.abs(t.para - u) * t.e.comp; if (q > dist) return { e: t.e, u: u + (t.para ? 1 : -1) * dist / t.e.comp }; p = naEscada(t.e, t.para); dist -= q; }
      else { const q = Math.abs(t.x - p.x); if (q > dist) return anda(p, Math.sign(t.x - p.x), dist); p = { r: t.r, x: t.x }; dist -= q; }
      etapas.shift();
    }
    return p;
  }
  function pontos(p, etapas) { const o = [xy(p)]; for (const t of etapas) if (t.e) o.push(xy(naEscada(t.e, t.para))); else { const a = o.at(-1)[0]; for (let k = 1; k <= 8; k++) o.push(xy({ r: t.r, x: a + (t.x - a) * k / 8 })); } return o; }
  function tocado(x, y, semEscada) { // o que existe no ponto tocado: uma escada ou o piso daquele andar
    let melhor = null;
    if (!semEscada) for (const e of sobe.values()) { if (y < e.yt + 12 || y > e.yb - 45) continue; const u = (y - e.yb) / (e.yt - e.yb), q = Math.abs(x - (e.xb + (e.xt - e.xb) * u)); if (q < 48 && (!melhor || q < melhor.q)) melhor = { e, q }; }
    if (melhor) return { e: melhor.e };
    const c = col(x); for (let r = 0; r < d.andares; r++) if (existe(c, r) && y < d.alturaPiso[id(c, r)] + 45) return y < d.alturaPiso[id(c, r)] - 1250 ? null : { r, x: Math.min(max(c, r) - (abre(c, r, 1) ? 1 : 0), Math.max(min(c, r), x)) };
    return null;
  }
  // Portas e muros: cada um fecha a passagem entre uma coluna e a seguinte, até ser aberto.
  const obstaculo = (p, s) => { if (p.e) return null; const c = col(p.x), o = fechados.get(id(s > 0 ? c : c - 1, p.r)); return o && !lados.has(o.id) && Math.abs(o.x - p.x) <= FOLGA + 1 ? o : null; };
  const obstaculoEm = (x, y) => { for (const o of fechados.values()) if (!lados.has(o.id) && Math.abs(o.x - x) < 66) { const b = Math.max(d.alturaPiso[o.id], d.alturaPiso[o.id + 1]); if (y < b + 20 && y > b - (o.muro ? 135 : 200)) return o; } return null; };
  const abrir = k => { if (fechados.has(k)) lados.add(k); }, fechar = () => { lados.clear(); for (const k of originais) lados.add(k); };
  // Para onde seguir até a chegada: { r, x } é o fim do próximo trecho e braco diz se ele é na rua (l) ou por escada, para cima (c) ou para baixo (b). As portas contam como abertas, e os muros, como fechados.
  let proximo = null;
  function guia(r, x) {
    if (!proximo) { const passa = new Set([...originais, ...d.portas.map(([c, r]) => id(c, r))]), fim = id(...d.chegada), f = [fim]; proximo = new Map([[fim, fim]]); for (const i of f) for (const [j, ha] of [[i + 1, passa.has(i)], [i - 1, passa.has(i - 1) && i % COLS > 0], [i - COLS, sobe.has(i)], [i + COLS, sobe.has(i + COLS)]]) if (ha && !proximo.has(j)) { proximo.set(j, i); f.push(j); } }
    const i = id(col(x), r), n = proximo.get(i), e = n < i - 1 ? sobe.get(i) : n > i + 1 ? sobe.get(n) : null, alvo = e ? n < i ? e.xb : e.xt : n === i ? d.chegada[0] * CW + CW / 2 : n > i ? 1e9 : -1e9;
    return { braco: !e ? 'l' : n < i ? 'c' : 'b', lado: Math.abs(alvo - x) > 12 ? Math.sign(alvo - x) : e && Math.sign(n < i ? e.xt - e.xb : e.xb - e.xt) || 1, para: n };
  }
  return { guia, obstaculo, obstaculoEm, abrir, fechar, fechados, FOLGA, xy, anda, mover, rota, seguir, pontos, tocado, celula, vizinhos, inicio: { r: d.inicio[1], x: d.inicio[0] * CW + CW / 2 }, porta: { r: d.chegada[1], x: d.chegada[0] * CW + CW / 2 }, chegou: p => !p.e && p.r === d.chegada[1] && col(p.x) === d.chegada[0], LARG };
};

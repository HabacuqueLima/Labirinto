// Sorteia o labirinto de uma partida, sem nada de tela: a mesma semente dá sempre o mesmo labirinto.
// Entra a cidade, que é fixa (mapa/caminhos.js). Saem o lugar das lojas, escadas, bloqueios, portas, muros, achados e cenas, no formato que regras.js usa.
globalThis.Sorteio = (cidade, semente) => {
  const COLS = cidade.colunas, ROWS = cidade.andares, N = COLS * ROWS, CW = 500, BECOS = 30, CAMINHO = 60, VOLTA = [106, 132], alt = cidade.alturaPiso;
  // CAMINHO: lugares do início à torre. VOLTA: o mesmo, passando antes pelas três chaves e sem errar.
  const id = (c, r) => r * COLS + c, livre = i => alt[i] != null, S = id(...cidade.inicio), T = id(...cidade.chegada);
  let R; const semear = a => { R = () => { a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; };
  const um = l => l[Math.floor(R() * l.length)], mistura = l => { for (let i = l.length - 1; i > 0; i--) { const j = Math.floor(R() * (i + 1)); [l[i], l[j]] = [l[j], l[i]]; } return l; };
  let E, ponta, usada, certo, semPorta, lojas; // E: ligações possíveis entre lugares; ponta: as de cada lugar, para a direita, esquerda, baixo e cima
  // Lojas: cada faixa ocupa vagas vizinhas com o chão na mesma altura. As grandes primeiro, espalhadas; depois as comuns.
  const vagas = new Map(cidade.vagas.map(([c, r, teto, chao]) => [id(c, r), { teto, chao }]));
  function muda() {
    const livres = new Set(vagas.keys()), grandes = [], ordem = mistura(cidade.faixas.map((_, i) => i)).sort((a, b) => cidade.faixas[b][1] - cidade.faixas[a][1] || cidade.faixas[b][0] - cidade.faixas[a][0]); lojas = [];
    for (const i of ordem) {
      const [w, grande] = cidade.faixas[i], serve = a => { if (a % COLS + w > COLS) return false; for (let k = 0; k < w; k++) if (!livres.has(a + k) || vagas.get(a + k).chao !== vagas.get(a).chao || grande && a + k === S) return false; return true; }, onde = [...livres].filter(serve); if (!onde.length) return false;
      const perto = a => grandes.reduce((m, b) => Math.min(m, Math.abs(a % COLS - b % COLS) + Math.abs(Math.floor(a / COLS) - Math.floor(b / COLS)) * 2), 99); let a = um(onde); if (grande) { for (let k = 0; k < 2; k++) { const b = um(onde); if (perto(b) > perto(a)) a = b; } grandes.push(a); }
      let teto = 0; for (let k = 0; k < w; k++) { livres.delete(a + k); teto = Math.max(teto, vagas.get(a + k).teto); } lojas.push({ i, c: a % COLS, r: Math.floor(a / COLS), w, teto, chao: vagas.get(a).chao, grande });
    }
    // Nenhuma escada sobe na frente de uma loja grande, do arco do início nem da torre, e nenhuma porta fica no meio de uma fachada grande.
    const semEscada = new Set([S, T + COLS]); semPorta = new Set(); for (const { c, r, w, grande } of lojas) if (grande) for (let k = 0; k < w; k++) { semEscada.add(id(c + k, r)); if (k < w - 1) semPorta.add(id(c + k, r)); }
    E = []; ponta = Array.from({ length: N }, () => [-1, -1, -1, -1]); for (let i = 0; i < N; i++) if (livre(i)) { if (i % COLS < COLS - 1 && livre(i + 1)) cabe(i, i + 1, 0); if (i + COLS < N && livre(i + COLS) && !semEscada.has(i + COLS)) cabe(i, i + COLS, 1); }
    usada = new Uint8Array(E.length); certo = new Uint8Array(E.length); return true;
  }
  const cabe = (a, b, v) => { ponta[a][v ? 2 : 0] = ponta[b][v ? 3 : 1] = E.length; E.push([a, b, v]); };
  const total = alt.filter(y => y != null).length, grau = new Uint8Array(N), pai = new Int16Array(N), prof = new Int16Array(N), liga = new Int16Array(N), fila = new Int16Array(N);
  let pontas, verticais, retas;
  const reta = i => i >= COLS && i < N - COLS && ponta[i][3] >= 0 && usada[ponta[i][3]] && ponta[i][2] >= 0 && usada[ponta[i][2]] ? 1 : 0;
  function troca(e, v) { // põe ou tira uma ligação, mantendo as contagens em dia
    const [a, b, vert] = E[e]; if (vert) { retas -= reta(a) + reta(b); verticais += v ? 1 : -1; }
    for (const q of [a, b]) { const conta = q !== S && q !== T; if (conta && grau[q] === 1) pontas--; grau[q] += v ? 1 : -1; if (conta && grau[q] === 1) pontas++; }
    usada[e] = v; if (vert) retas += reta(a) + reta(b);
  }
  function enraiza() { // árvore vista a partir do início
    let n = 1; fila[0] = S; pai[S] = -1; prof[S] = 0; for (let k = 0; k < n; k++) { const i = fila[k]; for (const e of ponta[i]) if (e >= 0 && usada[e]) { const j = E[e][0] === i ? E[e][1] : E[e][0]; if (j !== pai[i]) { pai[j] = i; prof[j] = prof[i] + 1; liga[j] = e; fila[n++] = j; } } }
    certo.fill(0); for (let i = T; i !== S; i = pai[i]) certo[liga[i]] = 1;
  }
  function traca() { // árvore ao acaso, ajustada aos poucos até ter o número certo de becos e o caminho do tamanho certo
    usada.fill(0); grau.fill(0); pontas = verticais = retas = 0; const p = [...Array(N).keys()], raiz = x => p[x] === x ? x : (p[x] = raiz(p[x]));
    for (const [, e] of E.map((x, i) => [R() + x[2] * .35, i]).sort((a, b) => a[0] - b[0])) { const a = raiz(E[e][0]), b = raiz(E[e][1]); if (a !== b) { p[a] = b; troca(e, 1); } }
    if (usada.reduce((n, v) => n + v, 0) !== total - 1) return false; // as lojas isolaram um pedaço da cidade
    enraiza(); const custo = () => 4 * Math.abs(pontas - BECOS) + .5 * Math.abs(prof[T] + 1 - CAMINHO) + .3 * Math.abs(verticais - total * .36) + 1.2 * retas + 30 * (grau[T] - 1);
    let agora = custo(); const VEZES = 24000, volta = [];
    for (let k = 0; k < VEZES; k++) {
      const e = Math.floor(R() * E.length); if (usada[e]) continue; volta.length = 0; let [a, b] = E[e]; while (a !== b) if (prof[a] > prof[b]) { volta.push(liga[a]); a = pai[a]; } else { volta.push(liga[b]); b = pai[b]; }
      const x = um(volta), noCaminho = certo[x]; troca(x, 0); troca(e, 1); if (noCaminho) enraiza();
      const novo = custo(), calor = 3 * (1 - k / VEZES) + .01; if (novo <= agora || R() < Math.exp((agora - novo) / calor)) { agora = novo; if (!noCaminho) enraiza(); } else { troca(e, 0); troca(x, 1); if (noCaminho) enraiza(); }
    }
    return pontas === BECOS && grau[T] === 1 && prof[T] >= 56 && prof[T] <= 63;
  }
  const alem = i => { const v = new Uint8Array(N); v[i] = 1; for (let k = 0; k < total; k++) { const j = fila[k]; if (j !== S && v[pai[j]]) v[j] = 1; } return v; }; // tudo o que fica depois de i
  const longe = (de, mais = []) => { const o = new Int16Array(N).fill(-1), f = [de]; o[de] = 0; for (const i of f) { const vai = j => { if (o[j] < 0) { o[j] = o[i] + 1; f.push(j); } }; for (const e of ponta[i]) if (e >= 0 && usada[e]) vai(E[e][0] === i ? E[e][1] : E[e][0]); for (const w of mais) if (w === i) vai(i + 1); else if (w + 1 === i) vai(w); } return o; };
  const funda = a => prof[a] > prof[a + 1] ? a : a + 1; // lado de lá da passagem entre a e a + 1

  function distribui() { // devolve null quando este traçado não serve
    const becos = []; for (let i = 0; i < N; i++) if (livre(i) && grau[i] === 1 && i !== S && i !== T) becos.push(i);
    const planas = E.filter(([a, b, v], e) => usada[e] && !v && alt[a] === alt[b] && !semPorta.has(a)).map(e => e[0]), noCaminho = a => certo[ponta[a][0]], L = prof[T];
    // Três portas cortam o caminho certo, em trechos separados.
    const boas = planas.filter(noCaminho).map(a => ({ a, q: prof[funda(a)] / L })), trios = [];
    for (const x of boas) for (const y of boas) for (const w of boas) if (x.q >= .15 && x.q <= .4 && y.q >= x.q + .17 && w.q >= y.q + .15 && w.q <= .93) trios.push([x.a, y.a, w.a]);
    const fechadas = []; for (let i = 0; i < N; i++) if (i % COLS < COLS - 1 && livre(i) && livre(i + 1) && !usada[ponta[i][0]]) fechadas.push(i);
    for (const trio of mistura(trios).slice(0, 40)) {
      const depois = trio.map(a => alem(funda(a))), zona = i => depois.reduce((n, v) => n + v[i], 0), zonas = [0, 1, 2, 3].map(z => becos.filter(b => zona(b) === z));
      if (zonas[0].length < 6 || zonas[1].length < 5 || zonas[2].length < 4) continue;
      // Duas portas guardam picaretas em ramos errados.
      const guarda = planas.filter(a => !noCaminho(a)).map(a => { const v = alem(funda(a)); return { a, v, g: becos.filter(b => v[b]) }; }).filter(o => o.g.length > 1 && o.g.length < 5), pares = [];
      for (const x of guarda) for (const y of guarda) if (x.a < y.a && !x.v[y.a] && !y.v[x.a] && x.g.length + y.g.length < 8 && Math.abs(x.a % COLS - y.a % COLS) + Math.abs(x.a - y.a) / COLS > 4) pares.push([x, y]);
      if (!pares.length) continue; const extras = mistura(um(pares)), guardados = new Set(extras.flatMap(o => o.g)), soltos = zonas.map(z => z.filter(b => !guardados.has(b)));
      // Cada chave pode ser alcançada antes da porta que ela abre, e a volta para buscar as três tem sempre um tamanho parecido.
      const D = new Map([S, T, ...trio, ...soltos.flat()].map(i => [i, longe(i)])), d = (a, b) => D.get(a)[b], voltas = [];
      for (const a of soltos[0]) for (const b of soltos[1]) for (const c of soltos[2]) { if (d(a, trio[0]) < 5 || d(b, trio[1]) < 5 || d(c, trio[2]) < 5) continue; const n = d(S, a) + d(a, trio[0]) + d(trio[0], b) + d(b, trio[1]) + d(trio[1], c) + d(c, trio[2]) + d(trio[2], T); if (n >= VOLTA[0] && n <= VOLTA[1]) voltas.push([a, b, c, n]); }
      if (!voltas.length) continue; const [k0, k1, k2, passos] = um(voltas), chaves = [k0, k1, k2]; let resto = mistura(soltos.flat().filter(b => !chaves.includes(b))); if (resto.length < 12) continue; chaves.push(resto.pop(), resto.pop());
      // Muros de tijolo: nenhum dá a volta em uma porta do caminho certo nem encurta demais a partida. Esses viram grade ou cavalete.
      let muros = fechadas.filter(a => R() < .42 && depois.every(v => v[a] === v[a + 1])); const cortados = new Set(), curto = () => longe(S, muros)[T];
      while (curto() < L * .84) { let m = null; for (const w of muros) { const q = longe(S, muros.filter(x => x !== w))[T]; if (!m || q > m.q) m = { w, q }; } muros = muros.filter(x => x !== m.w); cortados.add(m.w); }
      if (muros.length < 13) continue; muros = mistura(muros).slice(0, 19).sort((a, b) => a - b);
      return { becos, portas: [...trio, ...extras.map(o => o.a)], chaves, guardados: [...guardados], resto, zona, muros, grades: fechadas.filter(a => !muros.includes(a)), passos };
    }
    return null;
  }

  let P = null, tentativa = 0; for (; !P; tentativa++) { if (tentativa > 400) throw Error('sorteio sem saída'); semear(semente ^ Math.imul(tentativa, 0x9E3779B1)); if (muda() && traca()) P = distribui(); }
  // O que há em cada beco: nenhum fica vazio.
  const lugar = new Map(P.chaves.map((b, i) => [b, 'chave' + i])), livres = new Set(P.resto), poe = (b, t) => { lugar.set(b, t); livres.delete(b); }, dist = (a, b) => Math.hypot(a % COLS - b % COLS, (Math.floor(a / COLS) - Math.floor(b / COLS)) * .8);
  for (const b of P.guardados) poe(b, 'picareta'); let faltam = 10 - P.guardados.length; for (const z of [0, 1]) for (const b of [...livres].filter(b => P.zona(b) === z).slice(0, z ? 1 : 2)) if (faltam > 0) { poe(b, 'picareta'); faltam--; }
  let gatos = null; for (let k = 0; k < 60; k++) { const g = mistura([...livres]).slice(0, 4); let q = 99; for (const a of g) for (const b of g) if (a !== b) q = Math.min(q, dist(a, b)); if (!gatos || q > gatos.q) gatos = { g, q }; } gatos.g.forEach((b, i) => poe(b, 'gato' + i)); // bem espalhados
  const cedo = mistura([...livres].sort((a, b) => prof[a] - prof[b]).slice(0, 6)); ['giz', 'lanterna', 'patins'].forEach((t, i) => poe(cedo[i], t)); // os mais úteis não ficam para o fim
  const sobra = mistura([...livres]), CENAS = ['magico', 'fonte', 'flores', 'realejo', 'fogos']; ['chapeu', 'sombrinha', 'luneta', ...CENAS].forEach((t, i) => poe(sobra[i], t)); for (const b of [...livres]) poe(b, 'picareta');
  const cel = i => [i % COLS, Math.floor(i / COLS)], achados = [], cenas = []; for (const b of P.becos) { const t = lugar.get(b), [c, r] = cel(b), o = { x: c * CW + 250, y: alt[b] - 12, r }; if (CENAS.includes(t)) cenas.push({ tipo: t, ...o }); else achados.push(/^chave/.test(t) ? { tipo: 'chave', cor: +t[5], ...o } : { tipo: t, ...o }); }
  const escadas = E.filter(([, , v], e) => v && usada[e]).map(([, b]) => { // [coluna, andar de baixo, x do pé, x do topo]. As de mão ficam nos lados, para não tapar o nome da loja.
    const [c, r] = cel(b), x = c * CW, q = R(), m = Math.floor(R() * 71), mao = x + (m < 36 ? 102 + m : 317 + m); return q < .6 ? [c, r, mao, mao] : q < .8 ? [c, r, x + 75, x + 425] : [c, r, x + 425, x + 75]; });
  const lados = E.filter(([a, , v], e) => usada[e] && !v && !P.portas.includes(a)).map(e => cel(e[0]));
  return { ...cidade, semente, lojas, lados, escadas, portas: P.portas.map(cel), muros: P.muros.map(cel), grades: P.grades.map(a => [...cel(a), R() < .5 ? 1 : 2]), cenas, achados, passos: P.passos, tentativas: tentativa };
};

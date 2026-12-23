// Tela, câmera, controles e partida. As regras de movimento ficam em regras.js.
{
  const LARG = 12000, ALT = 8000, PW = 1000, PH = 2000, COL = 12, LIN = 4, VEL = 400, VELESC = 330, PE = 12;
  const $ = i => document.getElementById(i), tela = $('tela'), mapa = $('mapa'), eu = $('eu'), vira = $('vira'), alvo = $('alvo'), dica = $('dica'), acha = $('acha'), fim = $('fim');
  const J = Regras(CAMINHOS), partes = new Map(), dedos = new Map(), teclas = new Set(), toque = matchMedia('(pointer:coarse)').matches;
  let L = 0, A = 0, z = 1, p = J.inicio, plano = [], acabou = false, ms = 0, comecou = false, segue = true, vx = 0, vy = 0, antes = 0, pedido = 0, lado = 1, toqueEm = null, relogio = 0;
  // Achados: a menina recolhe chaves e picaretas ao passar por elas; as 24 estrelas escondidas saem com um toque.
  const ACHADOS = CAMINHOS.achados, CORES = ['vermelha', 'azul', 'verde', 'amarela', 'roxa'], PERTO = 45, calmo = matchMedia('(prefers-reduced-motion:reduce)').matches;
  const ITENS = ACHADOS.filter(a => !a.escondida).length, GATO = ['preto', 'frajola', 'tricolor', 'branco de rabo cinza'], totalE = ACHADOS.length - ITENS, totalP = CAMINHOS.portas.length, obras = new Map(), achou = new Set(), figuras = [];
  const som = Sons(); let trilha = 0, tranco = 0, batida = 0, alem = null, insiste = 0, espera = 0;
  const baloes = Baloes(mapa, eu, BALOES, calmo);
  const PECA = { chapeu: ['Chapéu de palha', 'Ficou ótimo nela!'], sombrinha: ['Guarda-chuva', 'Para desfilar pela cidade.'], patins: ['Patins', 'Agora ela anda mais rápido!'], lanterna: ['Lanterna', 'Ilumina os bairros escuros.'], luneta: ['Luneta', 'Use o botão da luneta para ver mais longe.'], giz: ['Giz mágico', 'Marca por onde ela já passou. O X é beco sem saída.'] };
  const tem = n => ACHADOS.some((a, i) => a.tipo === n && achou.has(i)), gatoDe = a => /^gato\d/.test(a.tipo) ? +a.tipo[4] : -1, estrelas = () => [...achou].filter(i => ACHADOS[i].escondida).length;
  const cenas = Cenas(CAMINHOS.cenas, calmo, () => pede()), amigos = Amigos(eu, J), luz = $('luz'), passou = new Set(); let onde = -1;
  // Becos de verdade: uma só saída, contando as portas trancadas como saídas.
  const SAIDAS = new Map(CAMINHOS.alturaPiso.map((y, i) => [i, y == null ? 0 : J.vizinhos(i).length])); for (const [c, r] of CAMINHOS.portas) for (const k of [0, 1]) SAIDAS.set(r * 24 + c + k, SAIDAS.get(r * 24 + c + k) + 1);
  const ESCADA = new Map(CAMINHOS.escadas.map(e => [e[1] * 24 + e[0], e])), centro = i => J.xy({ r: Math.floor(i / 24), x: i % 24 * 500 + 250 });
  function giz(g, x0, y0, x1, y1, s) { // riscos no chão por onde ela já passou
    g.setTransform(s, 0, 0, s, -x0 * s, -y0 * s); g.lineCap = g.lineJoin = 'round'; g.strokeStyle = '#fffdf2'; g.globalAlpha = .8; g.lineWidth = 6.5; g.setLineDash([20, 19]); const visto = new Set();
    for (const v of passou) { const [a, b] = v.split('_').map(Number), [ax, ay] = centro(a), [bx, by] = centro(b); visto.add(a); visto.add(b); if (Math.max(ax, bx) < x0 - 260 || Math.min(ax, bx) > x1 + 260 || by < y0 - 50 || ay > y1 + 50) continue;
      g.beginPath(); if (b - a === 1) for (let i = 0; i <= 10; i++) { const x = ax + 50 * i; g.lineTo(x, J.xy({ r: Math.floor(a / 24), x })[1] - 13); } else { const e = ESCADA.get(b); g.moveTo(bx, by - 13); g.lineTo(e[2], by - 13); g.lineTo(e[3], ay - 13); g.lineTo(ax, ay - 13); } g.stroke(); }
    g.setLineDash([]); g.lineWidth = 9; for (const i of visto) if (SAIDAS.get(i) === 1 && i !== INI && J.vizinhos(i).length < 2) { const [x, y] = centro(i); if (x < x0 - 60 || x > x1 + 60 || y < y0 - 50 || y > y1 + 50) continue; g.beginPath(); g.moveTo(x - 24, y - 26); g.lineTo(x + 24, y - 2); g.moveTo(x + 24, y - 26); g.lineTo(x - 24, y - 2); g.stroke(); }
  }
  const INI = J.inicio.r * 24 + Math.floor(J.inicio.x / 500);
  const extra = (g, ms, x0, y0, x1, y1, s, frente) => { if (!frente && tem('giz')) { g.save(); giz(g, x0, y0, x1, y1, s); g.restore(); } cenas.desenha(g, ms, x0, y0, x1, y1, s, frente); };
  const escuro = (x, y) => { let v = 0; for (const [a, b, r, f] of CAMINHOS.noite) v = Math.max(v, f * Math.min(1, Math.max(0, 1 - Math.hypot(x - a, y - b) / r) * 1.9)); return v * v * (3 - 2 * v); };
  const gente = Gente($('gente'), GENTE, GATOS, calmo, i => baloes.soltos.has(i), obras, extra);
  let venceu = false, saiu = true;
  let [cx, cy] = J.xy(p); cy -= 200;
  const lim = (v, a, b) => Math.min(b, Math.max(a, v));
  // O zoom mínimo mostra pouco mais que uma das 48 partes: o mapa completo nunca aparece.
  const zMin = () => Math.max(L / 1150, A / 2300), zMax = () => zMin() * 3.2;
  // A luneta mostra um pouco mais, por alguns segundos: ainda longe de ser a cidade inteira.
  const LUNETA = 1.7; let longe = 0, tempoLonge = 0, zPerto = 0; const suave = v => v * v * (3 - 2 * v);
  const limita = () => { z = lim(z, longe ? zMin() / LUNETA : zMin(), zMax()); cx = lim(cx, L / 2 / z, LARG - L / 2 / z); cy = lim(cy, A / 2 / z, ALT - A / 2 / z); };

  function carrega() { // só as partes próximas da tela
    const mx = L / 2 / z + 450, my = A / 2 / z + 500, quer = new Set();
    for (let l = Math.max(0, Math.floor((cy - my) / PH)); l < LIN && l * PH < cy + my; l++) for (let c = Math.max(0, Math.floor((cx - mx) / PW)); c < COL && c * PW < cx + mx; c++) {
      const n = `l${l + 1}-c${String(c + 1).padStart(2, '0')}`; quer.add(n); if (partes.has(n)) continue;
      const i = new Image(); i.alt = ''; i.draggable = false; i.decoding = 'async'; i.style.left = c * PW + 'px'; i.style.top = l * PH + 'px';
      i.onload = () => i.classList.add('ok'); i.onerror = () => { i.remove(); setTimeout(() => { partes.delete(n); pede(); }, 1500); }; i.src = `mapa/${n}.webp`; partes.set(n, i); mapa.prepend(i);
    }
    gente.carrega(quer, pede);
    for (const [n, i] of partes) if (!quer.has(n) && partes.size > 9) { i.remove(); partes.delete(n); }
  }
  function avisa(titulo, texto, dura) { clearTimeout(relogio); dica.firstElementChild.textContent = titulo; dica.lastElementChild.textContent = texto; dica.classList.remove('fora'); if (dura) relogio = setTimeout(() => dica.classList.add('fora'), dura); }
  function marca(x, y, nao) { alvo.hidden = false; alvo.className = nao ? 'nao' : ''; alvo.style.transform = `translate(${x}px,${y}px)`; if (nao) setTimeout(() => { if (alvo.className === 'nao') alvo.hidden = true; }, 700); }

  // O que está na bolsa sai do que foi achado menos o que já foi usado: uma chave por porta, uma picareta por muro.
  const plural = (n, a, b) => `${n} ${n === 1 ? a : b}`, caidos = () => [...obras.keys()].filter(k => J.fechados.get(k).muro).length;
  const picaretas = () => [...achou].filter(i => ACHADOS[i].tipo === 'picareta').length - caidos();
  const temChave = i => !obras.has(portaDe(i)) && [...achou].some(k => ACHADOS[k].cor === i), portaDe = i => { const [c, r] = CAMINHOS.portas[i]; return r * 24 + c; };
  function conta() {
    const e = estrelas(), gatos = amigos.total; $('cg').hidden = !gatos; $('cg').lastElementChild.textContent = `${gatos}/4`; $('cg').setAttribute('aria-label', `Gatos amigos: ${gatos} de 4`); $('luneta').hidden = !tem('luneta'); $('abre').hidden = e < totalE;
    for (const n of ['chapeu', 'sombrinha', 'patins', 'lanterna']) eu.classList.toggle('tem-' + n, tem(n)); luz.hidden = !tem('lanterna'); [...$('turma').children].forEach((g, i) => g.classList.toggle('falta', !tem('gato' + i)));
    $('ce').lastElementChild.textContent = `${e}/${totalE}`; $('ce').setAttribute('aria-label', `Estrelas escondidas: ${e} de ${totalE}`);
    const n = picaretas(), c = CORES.map((_, i) => i).filter(temChave), b = $('bolsa'), figura = (q, alt) => { const f = new Image(); f.src = `mapa/item-${q}.webp`; f.alt = alt; return f; };
    b.hidden = !n && !c.length; b.replaceChildren(...c.map(i => figura('chave' + i, 'Chave ' + CORES[i]))); if (n) { const q = document.createElement('b'); q.textContent = '×' + n; q.setAttribute('aria-label', plural(n, 'picareta', 'picaretas')); b.append(figura('picareta', ''), q); }
    const m = caidos(), p = obras.size - m; $('resumo').textContent = `Portas abertas: ${p} de ${totalP}. Muros derrubados: ${m}. Estrelas escondidas: ${e} de ${totalE}. Surpresas nos becos: ${[...achou].filter(i => PECA[ACHADOS[i].tipo]).length + cenas.vistas.size} de 11.`; $('turma').setAttribute('aria-label', `Gatos amigos: ${gatos} de 4`); $('continua').textContent = e === totalE && gatos === 4 ? 'Continuar passeando' : 'Continuar procurando';
  }
  function poe() { // desenha no mapa os achados que ainda não foram recolhidos
    for (const f of figuras) f?.remove(); figuras.length = 0; amigos.zera(); for (const i of achou) if (gatoDe(ACHADOS[i]) >= 0) amigos.entra(gatoDe(ACHADOS[i]), p);
    ACHADOS.forEach((a, i) => { if (achou.has(i)) return; const f = figuras[i] = new Image(), k = (a.tam || 66) / 66; f.className = 'achado'; f.alt = ''; f.draggable = false; f.src = `mapa/achado-${a.escondida ? 'escondida' : a.tipo + (a.cor ?? '')}.webp`; f.style.transformOrigin = '70px 100px'; f.style.transform = `translate(${a.x}px,${a.y}px) scale(${k})`; if (a.claro < 1) f.style.filter = `brightness(${a.claro})`; eu.before(f); });
    conta();
  }
  function recolhe(i) {
    const a = ACHADOS[i], f = figuras[i], gato = gatoDe(a); achou.add(i); figuras[i] = null; if (gato >= 0) amigos.entra(gato, p, a.x, a.y + PE); conta(); som.toca(gato >= 0 ? 'amigo' : a.escondida ? 'estrela' : 'tesouro');
    if (gato >= 0) { f?.remove(); $('cg').animate?.([{ transform: 'scale(1)' }, { transform: 'scale(1.25)' }, { transform: 'scale(1)' }], 400); }
    else if (calmo || !f?.animate) f?.remove(); else { const b = f.style.transform; f.style.zIndex = 3; f.style.filter = ''; f.animate([{ transform: b }, { transform: `translate(${a.x}px,${a.y - 40}px) scale(1.9)`, opacity: 1, offset: .45 }, { transform: `translate(${a.x}px,${a.y - 230}px) scale(.5)`, opacity: 0 }], { duration: 850, easing: 'ease-out' }).onfinish = () => f.remove(); f.style.opacity = 0; $(a.escondida ? 'ce' : a.tipo === 'luneta' ? 'luneta' : 'bolsa').animate([{ transform: 'scale(1)' }, { transform: 'scale(1.25)' }, { transform: 'scale(1)' }], 400); }
    if (a.tipo === 'chave') avisa('Chave ' + CORES[a.cor], `Ela abre a porta ${CORES[a.cor]}.`, 3200);
    else if (a.tipo === 'picareta') avisa('Picareta', 'Derruba um muro de tijolos, à sua escolha.', 3200);
    else if (gato >= 0) avisa(amigos.total === 4 ? 'Os quatro gatos!' : 'Gato ' + GATO[gato], amigos.total === 4 ? 'A turma está completa.' : 'Ele vai com ela até a torre!', 3600);
    else if (PECA[a.tipo]) avisa(...PECA[a.tipo], 3800);
    else if (estrelas() === totalE) avisa('Todas as estrelas!', 'Agora você pode abrir o mapa da cidade inteira quando quiser, no botão do mapa.', 7000); else avisa('', 'Você achou uma estrela escondida!', 1800);
  }

  function usa(item, o, s) { // abre a porta ou derruba o muro
    espera = o.muro ? 750 : 600; obras.set(o.id, performance.now() + (o.muro ? 300 : 250)); J.abrir(o.id); insiste = 0; lado = s; som.toca(o.muro ? 'muro' : 'porta'); conta(); acende(performance.now());
    if (calmo || !eu.animate) return; const f = new Image(), [x, y] = J.xy(p), vai = (dx, dy, g) => ({ transform: `translate(${x + s * dx}px,${y - 34 + dy}px) scaleX(${s}) rotate(${g}deg)` }); f.src = `mapa/item-${item}.webp`; f.alt = ''; f.className = 'achado'; f.style.zIndex = 3; f.style.transformOrigin = '70px 100px'; mapa.append(f);
    f.animate(o.muro ? [vai(8, -20, -70), { ...vai(8, -24, -80), offset: .4 }, vai(34, -4, 35), { ...vai(34, -4, 35), opacity: 0 }] : [vai(8, -30, 0), { ...vai(56, -26, 0), offset: .5 }, vai(56, -26, 90), { ...vai(56, -26, 90), opacity: 0 }], { duration: 620, easing: 'ease-in' }).onfinish = () => f.remove();
  }
  function ondeEsta(i, r, x) { // dica de direção da chave, vista da porta
    const a = ACHADOS.find(q => q.cor === i), v = a.r < r - 1 ? 'mais acima' : a.r > r + 1 ? 'mais abaixo' : '', h = a.x < x - 900 ? 'à esquerda' : a.x > x + 900 ? 'à direita' : ''; return [v, h].filter(Boolean).join(', ') || 'bem perto';
  }
  function bate(s, tocou) { // tentou passar por uma barreira
    const o = J.obstaculo(p, s), agora = performance.now();
    if (o?.porta >= 0) { if (temChave(o.porta)) { usa('chave' + o.porta, o, s); avisa('', `A porta ${CORES[o.porta]} abriu!`, 2000); return; } avisa('Porta trancada', `A chave ${CORES[o.porta]} está em um beco ${ondeEsta(o.porta, o.r, o.x)}.`, 4200); }
    else if (o?.muro) { // a primeira batida só avisa, para ninguém gastar a picareta sem querer
      const n = picaretas(); if (n && insiste === o.id) { usa('picareta', o, s); avisa('', n > 1 ? `O muro caiu! ${n > 2 ? 'Restam' : 'Resta'} ${plural(n - 1, 'picareta', 'picaretas')}.` : 'O muro caiu! A picareta se quebrou.', 2400); return; }
      insiste = o.id; avisa('', !n ? 'Uma picareta derrubaria este muro.' : toque ? 'Toque de novo no muro para usar a picareta.' : 'Insista para derrubar o muro com a picareta.', 3000); }
    else if (tocou) avisa('', 'A passagem está fechada.', 2000);
    alem = null; som.toca(o?.porta >= 0 ? 'trancada' : 'bloqueio'); if (s) lado = s; eu.classList.remove('bate'); void eu.offsetWidth; eu.classList.add('bate');
  }
  function direcao() { const t = k => teclas.has(k) ? 1 : 0; return [t('ArrowRight') - t('ArrowLeft'), t('ArrowDown') - t('ArrowUp')]; }
  function passo(dt) { // move o personagem; devolve se ele andou
    if (espera > 0) { espera -= dt; eu.classList.remove('anda'); if (espera <= 0 && alem) { const s = Math.sign(alem.x - p.x), q = J.anda(p, s, Math.abs(alem.x - p.x)); plano = [{ r: q.r, x: q.x }]; alem = null; } return true; }
    const [dx, dy] = direcao(), dist = (p.e ? VELESC : tem('patins') ? VEL * 1.35 : VEL) * dt / 1000, [x0, y0] = J.xy(p), subia = p.e;
    if (dx || dy) { plano = []; batida = 0; alem = null; p = J.mover(p, dx, dy, dist); } else if (plano.length) p = J.seguir(p, plano, dist);
    if (batida && !plano.length) { const s = batida; batida = 0; bate(s, true); }
    if (!plano.length && !alvo.className) alvo.hidden = true;
    const [x, y] = J.xy(p), andou = Math.abs(x - x0) + Math.abs(y - y0) > .01; if (x - x0 > .5) lado = 1; else if (x - x0 < -.5) lado = -1;
    if (andou && !comecou) { comecou = true; dica.classList.add('fora'); } if (comecou && !venceu) ms += dt;
    if (andou) { trilha += Math.hypot(x - x0, y - y0); const r = !p.e && tem('patins'), n = p.e ? 80 : r ? 170 : 120; if (trilha >= n) { trilha %= n; som.toca(p.e ? 'degrau' : r ? 'rolar' : 'passo'); } } else trilha = 70;
    if (dx && !andou && !p.e && !acabou) { if (tranco <= 0) { bate(dx); tranco = 650; } tranco -= dt; } else tranco = 0;
    if (andou && !p.e) { const [caes, gatos] = gente.chama(p.r, p.x, performance.now()); if (caes) som.toca('latido'); if (gatos) som.toca('miado'); }
    if (!p.e && comecou) { const c = cenas.chega(p.r, p.x, performance.now()); if (c) { som.toca(c); conta(); } }
    const q = J.celula(p), aqui = q[1] * 24 + q[0]; if (onde >= 0 && aqui !== onde) passou.add(Math.min(onde, aqui) + '_' + Math.max(onde, aqui)); onde = aqui;
    if (!luz.hidden) { luz.style.transform = `translate(${x}px,${y - 70}px)`; luz.style.opacity = p.e && p.e.xb === p.e.xt ? escuro(x, y) * .6 : escuro(x, y); }
    if (andou && !p.e && baloes.passa(p.r, p.x)) som.toca('balao');
    ACHADOS.forEach((a, i) => { if (!a.escondida && Math.abs(a.y + PE - y) < 14 && Math.abs(a.x - x) < PERTO && !achou.has(i)) recolhe(i); });
    const reta = p.e && p.e.xb === p.e.xt; eu.classList.toggle('anda', andou); eu.classList.toggle('sobe', !!reta);
    eu.style.transform = `translate(${x}px,${y - PE}px)`; vira.setAttribute('transform', lado < 0 && !reta ? 'translate(150 0) scale(-1 1)' : '');
    if (!J.chegou(p)) saiu = true; else if (!acabou && saiu) { // entrou no andar da torre: caminha até a porta e termina
      acabou = venceu = true; saiu = false; teclas.clear(); plano = J.rota(p, J.porta); segue = true;
    }
    if (acabou && fim.hidden && !plano.length) { const s = Math.max(1, Math.round(ms / 1000)), m = Math.floor(s / 60), r = s % 60; $('tempo').textContent = `Você encontrou a torre do relógio em ${m ? `${m} min${r ? ` ${r} s` : ''}` : `${r} s`}.`; dica.classList.add('fora'); fim.hidden = false; som.toca('chegada'); $('continua').focus({ preventScroll: true }); }
    return andou || espera > 0;
  }
  function quadro(t) {
    pedido = 0; if (!L) return; // a tela ainda não foi medida
    const dt = lim(t - antes, 1, 50); antes = t; let mais = passo(dt) || plano.length > 0 || direcao()[0] !== 0; if (amigos.anda(p, dt)) mais = true;
    if (tempoLonge > 0 || longe) { tempoLonge -= dt; longe = calmo ? +(tempoLonge > 0) : lim(longe + (tempoLonge > 0 ? 1 : -1) * dt / 650, 0, 1); const e = suave(longe); z = 1 / ((1 - e) / zPerto + e * LUNETA / zMin()); $('lente').style.opacity = e; mais = true; if (!longe) { z = zPerto; setTimeout(recarrega, 12000); } }
    if (segue && !dedos.size) { const [x, y] = J.xy(p), k = 1 - Math.exp(-dt / 170), ax = lim(x, L / 2 / z, LARG - L / 2 / z), ay = lim(y - 130, A / 2 / z, ALT - A / 2 / z); cx += (ax - cx) * k; cy += (ay - cy) * k; if (Math.hypot(ax - cx, ay - cy) > .5) mais = true; }
    else if (!dedos.size && Math.hypot(vx, vy) > .01) { cx -= vx * dt; cy -= vy * dt; const f = Math.exp(-dt / 320); vx *= f; vy *= f; mais = true; }
    limita(); mapa.style.transform = `translate3d(${L / 2 - cx * z}px,${A / 2 - cy * z}px,0) scale(${z})`; carrega(); acende(t); acha.hidden = segue || acabou;
    if (mais) pede(); else antes = 0;
  }
  // As luzes e as pessoas têm relógio próprio, a uns 25 quadros por segundo; com movimento reduzido, ficam paradas.
  const luzes = Luzes($('luzes'), LUZES); let ultimaLuz = 0;
  const acende = t => { if (L) { ultimaLuz = t; gente.desenha(t, cx, cy, L, A, z); luzes.desenha(calmo ? 0 : t, cx, cy, L, A, z); } };
  const pisca = t => { if (t - ultimaLuz > 38) acende(t); requestAnimationFrame(pisca); };
  const pede = () => { if (!pedido) { if (!antes) antes = performance.now() - 16; pedido = requestAnimationFrame(quadro); } };

  function estrelaEm(x, y) { let m = null; ACHADOS.forEach((a, i) => { if (!a.escondida || achou.has(i)) return; const q = Math.hypot(a.x - x, a.y - a.tam / 2 - y); if (q < Math.max(34, 22 / z) && (!m || q < m.q)) m = { i, q }; }); return m; }
  function toca(px, py) { // leva o personagem ao ponto tocado, se o caminho todo estiver na tela
    if (acabou || longe) return; const r = tela.getBoundingClientRect(), x = cx + (px - r.left - L / 2) / z, y = cy + (py - r.top - A / 2) / z, mx = L / 2 / z, my = A / 2 / z, estrela = estrelaEm(x, y);
    if (estrela) { recolhe(estrela.i); return; }
    const visivel = e => J.pontos(p, e).every(([a, b]) => Math.abs(a - cx) <= mx + 5 && b - PE > cy - my && b - PE < cy + my);
    batida = 0; alem = null; const o = !p.e && J.obstaculoEm(x, y); // tocou em uma porta ou em um muro: vai até o lado mais perto e tenta passar
    if (o) {
      const m = [-1, 1].map(s => { const f = { r: o.r, x: o.x + s * J.FOLGA }, e = J.rota(p, f); return e && visivel(e) && { s: -s, f, e, q: J.pontos(p, e).reduce((a, b, i, l) => i ? a + Math.hypot(b[0] - l[i - 1][0], b[1] - l[i - 1][1]) : 0, 0) }; }).filter(Boolean).sort((a, b) => a.q - b.q)[0];
      if (m) { plano = m.e; batida = m.s; alem = { x: o.x + m.s * 110 }; segue = true; vx = vy = 0; dica.classList.add('fora'); marca(m.f.x, J.xy(m.f)[1] - PE); pede(); return; }
    }
    let d, etapas, cabe = false; for (const sem of [false, true]) { d = J.tocado(x, y, sem); etapas = d && J.rota(p, d); if (cabe = !!etapas && visivel(etapas)) break; }
    const chao = !cabe && !p.e && J.tocado(x, y, true);
    if (chao && chao.r === p.r) { // do outro lado de uma barreira: vai até ela e para
      const s = Math.sign(x - p.x), q = J.anda(p, s, Math.abs(x - p.x)); plano = [{ r: q.r, x: q.x }]; batida = s; alem = { x: chao.x }; segue = true; vx = vy = 0; marca(q.x, J.xy(q)[1] - PE); dica.classList.add('fora'); pede(); return;
    }
    if (!cabe) { plano = []; som.toca('bloqueio'); marca(x, y, true); avisa('', segue ? 'Daqui não se vê um caminho até lá.' : 'O caminho até lá não está todo na tela.', 2200); return; }
    if (comecou) dica.classList.add('fora'); plano = etapas; segue = true; vx = vy = 0; const f = d.e ? J.xy(J.seguir(p, J.rota(p, d), 1e9)) : J.xy(d); marca(f[0], f[1] - PE); pede();
  }
  const recarrega = () => { $('luneta').disabled = false; };
  function espia() { if (longe || tempoLonge > 0 || $('luneta').disabled || $('luneta').hidden || acabou) return; zPerto = z; tempoLonge = 4200; $('luneta').disabled = true; som.toca('luneta'); tela.focus({ preventScroll: true }); pede(); }
  function aproxima(k, px, py) { if (longe) return; const n = lim(z * k, zMin(), zMax()), r = tela.getBoundingClientRect(), dx = px - r.left - L / 2, dy = py - r.top - A / 2; cx += dx / z - dx / n; cy += dy / z - dy / n; z = n; pede(); }

  tela.addEventListener('pointerdown', e => { if (e.target.closest('button,#fim') || e.button) return; tela.setPointerCapture(e.pointerId); dedos.set(e.pointerId, { x: e.clientX, y: e.clientY, t: e.timeStamp }); vx = vy = 0; toqueEm = dedos.size === 1 ? { x: e.clientX, y: e.clientY, t: e.timeStamp } : null; });
  tela.addEventListener('pointermove', e => {
    const d = dedos.get(e.pointerId); if (!d) return; if (toqueEm && Math.hypot(e.clientX - toqueEm.x, e.clientY - toqueEm.y) < 10) return;
    const dx = e.clientX - d.x, dy = e.clientY - d.y, dt = Math.max(1, e.timeStamp - d.t); toqueEm = null; tela.classList.add('pega');
    if (dedos.size === 1) { segue = false; cx -= dx / z; cy -= dy / z; vx = vx * .6 + dx / z / dt * .4; vy = vy * .6 + dy / z / dt * .4; }
    else if (dedos.size === 2) { const o = [...dedos.entries()].find(([i]) => i !== e.pointerId)[1], a = Math.hypot(d.x - o.x, d.y - o.y), b = Math.hypot(e.clientX - o.x, e.clientY - o.y); if (a > 10) aproxima(b / a, (e.clientX + o.x) / 2, (e.clientY + o.y) / 2); vx = vy = 0; }
    Object.assign(d, { x: e.clientX, y: e.clientY, t: e.timeStamp }); pede();
  });
  const solta = e => { const d = dedos.get(e.pointerId); if (!d) return; dedos.delete(e.pointerId); if (e.timeStamp - d.t > 80) vx = vy = 0; if (!dedos.size) tela.classList.remove('pega'); if (toqueEm && e.type === 'pointerup' && e.timeStamp - toqueEm.t < 600) toca(toqueEm.x, toqueEm.y); toqueEm = null; pede(); };
  tela.addEventListener('pointerup', solta); tela.addEventListener('pointercancel', solta);
  tela.addEventListener('wheel', e => { e.preventDefault(); if (e.ctrlKey || e.metaKey) aproxima(Math.exp(-e.deltaY * .01), e.clientX, e.clientY); else { segue = false; vx = vy = 0; cx += e.deltaX / z; cy += e.deltaY / z; pede(); } }, { passive: false });
  for (const t of ['pointerdown', 'pointerup', 'click', 'keydown']) addEventListener(t, som.acorda, true);
  const botao = $('som'), notas = $('musica'), pinta = () => { botao.setAttribute('aria-pressed', String(!som.mudo)); notas.setAttribute('aria-pressed', String(!som.semMusica && !som.mudo)); }; pinta(); botao.addEventListener('click', () => { som.alterna(); pinta(); som.toca('estrela'); tela.focus({ preventScroll: true }); });
  notas.addEventListener('click', () => { if (som.mudo) { som.alterna(); if (som.semMusica) som.alternaMusica(); } else som.alternaMusica(); pinta(); tela.focus({ preventScroll: true }); });
  addEventListener('keydown', e => {
    if (!$('cidade').hidden) { if (e.key === 'Escape') fechaMapa(); return; }
    if (acabou || e.altKey || e.ctrlKey || e.metaKey) return;
    if (/^Arrow/.test(e.key)) { e.preventDefault(); teclas.add(e.key); segue = true; alvo.className = ''; pede(); }
    else if (e.key === 'l' || e.key === 'L') espia(); else if ((e.key === 'm' || e.key === 'M') && !$('abre').hidden) abreMapa();
    else if (['+', '=', '-'].includes(e.key)) { const r = tela.getBoundingClientRect(); aproxima(e.key === '-' ? .8 : 1.25, r.left + L / 2, r.top + A / 2); }
  });
  addEventListener('keyup', e => teclas.delete(e.key)); addEventListener('blur', () => teclas.clear());
  document.addEventListener('visibilitychange', () => { som.pausa(document.hidden); teclas.clear(); antes = 0; pede(); });
  document.addEventListener('gesturestart', e => e.preventDefault());
  for (const t of ['click', 'pointerup']) acha.addEventListener(t, () => { segue = true; vx = vy = 0; tela.focus({ preventScroll: true }); pede(); });
  // Mapa da cidade inteira: só depois das 24 estrelas. Mostra onde ela está e as portas ainda trancadas, sem marcar o caminho.
  const cidade = $('cidade'), rolo = $('rolo'), folha = $('folha');
  function amplia(sim, u = .5, v = .5) { rolo.classList.toggle('perto', sim); if (sim) { folha.scrollLeft = u * rolo.offsetWidth - folha.clientWidth / 2; folha.scrollTop = v * rolo.offsetHeight - folha.clientHeight / 2; } }
  function abreMapa() {
    teclas.clear(); plano = []; const i = rolo.querySelector('img'); if (!i.getAttribute('src')) i.src = 'mapa/cidade.webp'; for (const e of rolo.querySelectorAll('i')) e.remove();
    const ponto = (x, y, c, cor) => { const e = document.createElement('i'); e.className = c; e.style.left = x / 120 + '%'; e.style.top = y / 80 + '%'; if (cor) e.style.background = cor; rolo.append(e); }; CAMINHOS.portas.forEach(([c, r], k) => { if (!obras.has(portaDe(k))) ponto((c + 1) * 500, CAMINHOS.alturaPiso[r * 24 + c] - 80, 'tranca', ['#d93a32', '#2f7fe0', '#2fa35a', '#f2b51f', '#9a55d0'][k]); });
    const [x, y] = J.xy(p); ponto(x, y - 70, 'ela'); cidade.hidden = false; amplia(false); $('fecha').focus({ preventScroll: true });
  }
  function fechaMapa() { cidade.hidden = true; tela.focus({ preventScroll: true }); pede(); }
  rolo.addEventListener('click', e => { const b = rolo.getBoundingClientRect(); amplia(!rolo.classList.contains('perto'), (e.clientX - b.left) / b.width, (e.clientY - b.top) / b.height); });
  $('abre').addEventListener('click', abreMapa); $('fecha').addEventListener('click', fechaMapa); $('luneta').addEventListener('click', espia);
  const ajuda = () => avisa('Labirinto', toque ? 'Toque na rua ou em uma escada para andar. Ache as chaves das portas, derrube muros com a picareta e chegue à torre do relógio!' : 'Use as setas para andar e usar as escadas. Ache as chaves das portas, derrube muros com a picareta e chegue à torre do relógio!');
  $('continua').addEventListener('click', () => { acabou = false; fim.hidden = true; tela.focus({ preventScroll: true }); pede(); });
  $('denovo').addEventListener('click', () => { p = J.inicio; plano = []; acabou = comecou = venceu = false; saiu = true; achou.clear(); obras.clear(); J.fechar(); cenas.zera(); passou.clear(); onde = -1; tempoLonge = 0; espera = insiste = batida = 0; alem = null; baloes.soltos.clear(); baloes.poe(); poe(); ms = 0; segue = true; lado = 1; alvo.hidden = true; fim.hidden = true;[cx, cy] = J.xy(p); ajuda(); tela.focus(); pede(); });
  const medida = new ResizeObserver(() => { if (longe) { z = zPerto; longe = tempoLonge = 0; $('lente').style.opacity = 0; setTimeout(recarrega, 12000); } const k = L ? z / zMin() : 1.15; L = tela.clientWidth; A = tela.clientHeight; z = zMin() * k; pede(); }); medida.observe(tela); if (!calmo) requestAnimationFrame(pisca);

  // Guarda a partida quando a página recebe uma versão nova.
  const hot = window.claude?.hot; hot?.snapshot?.(() => { const q = p.e ? { r: p.e.r, x: p.e.xb } : p; return { v: 3, obras: [...obras.keys()], cenas: [...cenas.vistas], passou: [...passou], r: q.r, x: q.x, ms, comecou, venceu, achou: [...achou], soltos: [...baloes.soltos] }; });
  const volta = d => { if (d?.r != null && d.x != null) {
    const VELHOS = ACHADOS.map((a, i) => i).filter(i => /^(chave|picareta)$/.test(ACHADOS[i].tipo)); if (d.v === 2) d = { ...d, achou: (d.achou || []).map(i => i < 15 ? VELHOS[i] : i - 15 + ITENS) }; // antes das surpresas
    else if (d.v !== 3) d = { ...d, r: J.inicio.r, x: J.inicio.x, venceu: false, achou: (d.achou || []).filter(i => i > 29).map(i => i - 30 + ITENS) }; // partida de antes das portas: volta ao início com as estrelas
    cenas.repoe(d.cenas); for (const v of d.passou || []) passou.add(v);
    for (const k of d.obras || []) if (J.fechados.has(k)) { obras.set(k, -1e9); J.abrir(k); }
    p = { r: d.r, x: d.x }; ms = d.ms || 0; comecou = !!d.comecou; venceu = !!d.venceu; saiu = !J.chegou(p); for (const i of d.achou || []) if (ACHADOS[i]) achou.add(i); for (const i of d.soltos || []) if (BALOES[i]) baloes.soltos.add(i); baloes.poe(); poe(); if (comecou) dica.classList.add('fora');[cx, cy] = J.xy(p); pede(); } };
  baloes.poe(); poe(); ajuda(); tela.focus({ preventScroll: true }); if (hot?.ready) hot.ready(volta); else volta(hot?.data);
}

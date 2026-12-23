// Todos os sons são gerados na hora pelo navegador, sem arquivos de áudio.
globalThis.Sons = () => {
  // ---------- música: uma valsa lenta de caixinha de música, composta para o jogo ----------
  const TEMPO = .66, ACORDES = 'Am F C G Am F G E F C Dm Am F G C E'.split(' '), NOTAS = { Am: [45, 60, 64], F: [41, 57, 60], C: [48, 60, 64], G: [43, 59, 62], E: [40, 56, 59], Dm: [38, 57, 65] };
  const MELODIA = [[76, 2, 72, 1], [77, 1, 76, 1, 72, 1], [79, 2, 76, 1], [74, 3], [76, 2, 72, 1], [81, 1, 79, 1, 77, 1], [74, 1, 77, 1, 79, 1], [76, 3], [81, 2, 77, 1], [79, 2, 76, 1], [77, 1, 76, 1, 74, 1], [72, 3], [69, 1, 72, 1, 77, 1], [79, 1, 77, 1, 74, 1], [76, 2, 72, 1], [71, 3]];
  let trilha = null, compasso = 0, proximo = 0, semMusica = false, vez = 0; const VOL = .5, hz = m => 440 * 2 ** ((m - 69) / 12);
  const toque = (m, t, dura, vol, tipo = 'sine', sobe = .008) => { const o = ctx.createOscillator(), v = ctx.createGain(); o.type = tipo; o.frequency.value = hz(m); v.gain.setValueAtTime(.0001, t); v.gain.linearRampToValueAtTime(vol, t + sobe); v.gain.exponentialRampToValueAtTime(.0001, t + dura); o.connect(v); v.connect(trilha); o.start(t); o.stop(t + dura + .05); };
  function preparaMusica() { // canal próprio, com um eco discreto e sem agudos duros
    trilha = ctx.createGain(); trilha.gain.value = semMusica ? 0 : VOL; const suave = ctx.createBiquadFilter(), eco = ctx.createDelay(1), volta = ctx.createGain(); suave.type = 'lowpass'; suave.frequency.value = 3200; eco.delayTime.value = TEMPO / 2; volta.gain.value = .26;
    trilha.connect(suave); suave.connect(saida); suave.connect(eco); eco.connect(volta); volta.connect(eco); volta.connect(saida); compasso = 0; proximo = ctx.currentTime + .4;
  }
  function agenda(ate) { // marca os próximos compassos; três voltas diferentes, para não cansar
    if (proximo < ctx.currentTime) proximo = ctx.currentTime + .1;
    while (proximo < ate) {
      const i = compasso % 16, volta = Math.floor(compasso / 16) % 3, t = proximo, [b, x, y] = NOTAS[ACORDES[i]], dedo = () => (Math.random() - .5) * .018;
      toque(b, t, TEMPO * 2.8, .13, 'triangle', .03); for (const k of [1, 2]) for (const m of [x, y]) toque(m, t + k * TEMPO + dedo() + .01, TEMPO * 1.1, .045, 'triangle', .02);
      for (const m of [x, y]) toque(m, t, TEMPO * 3.3, .028, 'sine', TEMPO); // colchão
      if (volta === 1) [x, y, x + 12, y + 12, x + 12, y].forEach((m, k) => toque(m + 12, t + k * TEMPO / 2 + dedo() + .01, TEMPO * 1.4, .04));
      else { let q = 0; const l = MELODIA[i]; for (let k = 0; k < l.length; k += 2) { const u = t + q * TEMPO + dedo() + .01, dura = Math.max(1.5, l[k + 1] * TEMPO * 1.3); toque(l[k], u, dura, .11); toque(l[k] + 12, u, dura * .5, .03); if (volta === 2) toque(l[k] - 12, u, dura, .05, 'triangle', .05); q += l[k + 1]; } }
      compasso++; proximo += TEMPO * 3;
    }
  }
  const baixa = (t, d = 1.3) => { if (!trilha || semMusica) return; const v = trilha.gain; v.cancelScheduledValues(t); v.setTargetAtTime(VOL * .4, t, .05); v.setTargetAtTime(VOL, t + d, .5); }; // abre espaço para os achados

  let ctx = null, saida = null, ruido = null, mudo = false, pe = 0, ultimo = 0;
  try { mudo = localStorage.getItem('labirinto-mudo') === '1'; semMusica = localStorage.getItem('labirinto-sem-musica') === '1'; } catch { }
  const prepara = c => { // também usado pelos testes, com um contexto que grava em memória
    ctx = c; saida = c.createGain(); saida.gain.value = mudo ? 0 : .8; const comp = c.createDynamicsCompressor(); saida.connect(comp); comp.connect(c.destination);
    ruido = c.createBuffer(1, c.sampleRate * .5, c.sampleRate); const d = ruido.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
  };
  const acorda = () => { // o navegador só libera som depois de um toque ou tecla
    try { if (!ctx) { const A = globalThis.AudioContext || globalThis.webkitAudioContext; if (!A) return; prepara(new A()); preparaMusica(); agenda(2); vez = setInterval(() => { if (ctx.state === 'running' && !mudo && !semMusica) agenda(ctx.currentTime + 1.6); }, 400); } if (ctx.state !== 'running') ctx.resume()?.catch?.(() => { }); } catch { }
  };
  const envelope = (t, vol, sobe, dura) => { const v = ctx.createGain(); v.gain.setValueAtTime(.0001, t); v.gain.exponentialRampToValueAtTime(vol, t + sobe); v.gain.exponentialRampToValueAtTime(.0001, t + dura); v.connect(saida); return v; };
  function nota(f, t, dura, vol, tipo = 'sine', f2) { const o = ctx.createOscillator(); o.type = tipo; o.frequency.setValueAtTime(f, t); if (f2) o.frequency.exponentialRampToValueAtTime(f2, t + dura); o.connect(envelope(t, vol, .006, dura)); o.start(t); o.stop(t + dura + .02); }
  function sopro(t, dura, vol, filtro, freq, q = 1) { const s = ctx.createBufferSource(), k = ctx.createBiquadFilter(); s.buffer = ruido; k.type = filtro; k.frequency.value = freq; k.Q.value = q; s.connect(k); k.connect(envelope(t, vol, .003, dura)); s.start(t, Math.random() * .3, dura + .02); }
  const sino = (f, t, vol, dura = .9) => { nota(f, t, dura, vol); nota(f * 2.01, t, dura * .6, vol * .35); nota(f * 3.98, t, dura * .3, vol * .16); };
  const brilhos = (t, n, vol) => { for (let i = 0; i < n; i++) nota(2400 + Math.random() * 3200, t + i * .055 + Math.random() * .03, .22, vol); };
  const TIPOS = {
    // sola macia na pedra: calcanhar abafado e, logo depois, um roçar leve da ponta do pé
    passo(t) { pe ^= 1; const k = (pe ? 1.06 : .94) * (.95 + Math.random() * .1); sopro(t, .08, .75, 'lowpass', 420 * k, .8); nota(205 * k, t, .06, .08, 'sine', 120); sopro(t + .06, .06, .16, 'bandpass', 1900 * k, .9); },
    degrau(t) { pe ^= 1; const k = (pe ? 1.08 : .94) * (.96 + Math.random() * .08); sopro(t, .07, .6, 'lowpass', 600 * k, .8); nota(290 * k, t, .07, .09, 'sine', 190); },
    estrela(t) { [1318.5, 1760, 2217.5, 2637].forEach((f, i) => sino(f, t + i * .07, .15, .7)); brilhos(t + .2, 9, .045); },
    tesouro(t) { [523.25, 659.25, 783.99, 1046.5, 1318.5, 1568].forEach((f, i) => sino(f, t + i * .085, .19, 1.1)); [523.25, 783.99, 1046.5].forEach(f => nota(f, t + .5, 1.3, .06, 'triangle')); brilhos(t + .3, 16, .045); },
    balao(t) { nota(420, t, .5, .1, 'sine', 980); nota(560, t + .12, .5, .07, 'sine', 1250); sopro(t, .35, .12, 'highpass', 2600, .5); },
    latido(t) { const k = .85 + Math.random() * .5; for (const [d, v] of [[0, 1], [.19, .8]]) { const u = t + d, o = ctx.createOscillator(), b = ctx.createBiquadFilter(); o.type = 'sawtooth'; o.frequency.setValueAtTime(330 * k, u); o.frequency.linearRampToValueAtTime(520 * k, u + .03); o.frequency.exponentialRampToValueAtTime(210 * k, u + .12); b.type = 'bandpass'; b.frequency.value = 900 * k; b.Q.value = 1.3; o.connect(b); b.connect(envelope(u, .2 * v, .012, .13)); o.start(u); o.stop(u + .15); sopro(u, .07, .09 * v, 'bandpass', 1400 * k, 1); } },
    miado(t) { // a boca abre e fecha: a nota sobe e cai, e o filtro acompanha
      const k = .88 + Math.random() * .34, d = .55 + Math.random() * .22, o = ctx.createOscillator(), v = ctx.createOscillator(), vg = ctx.createGain(), b = ctx.createBiquadFilter(), c = ctx.createBiquadFilter(), g = ctx.createGain();
      o.type = 'sawtooth'; o.frequency.setValueAtTime(470 * k, t); o.frequency.linearRampToValueAtTime(720 * k, t + d * .3); o.frequency.linearRampToValueAtTime(660 * k, t + d * .6); o.frequency.exponentialRampToValueAtTime(410 * k, t + d); v.frequency.value = 7; vg.gain.value = 9; v.connect(vg); vg.connect(o.frequency);
      b.type = 'bandpass'; b.Q.value = 2.2; b.frequency.setValueAtTime(700 * k, t); b.frequency.linearRampToValueAtTime(1750 * k, t + d * .38); b.frequency.exponentialRampToValueAtTime(650 * k, t + d); c.type = 'lowpass'; c.frequency.value = 3000;
      g.gain.setValueAtTime(.0001, t); g.gain.linearRampToValueAtTime(.12, t + .07); g.gain.linearRampToValueAtTime(.15, t + d * .4); g.gain.exponentialRampToValueAtTime(.0001, t + d); o.connect(b); b.connect(c); c.connect(g); g.connect(saida); for (const q of [o, v]) { q.start(t); q.stop(t + d + .05); }
    },
    amigo(t) { TIPOS.miado(t); [659.25, 783.99, 1046.5].forEach((f, i) => sino(f, t + .45 + i * .1, .13, .8)); },
    rolar(t) { sopro(t, .3, .09, 'bandpass', 1300 + Math.random() * 300, 1.2); sopro(t + .02, .26, .12, 'lowpass', 380, .8); },
    luneta(t) { nota(392, t, .5, .1, 'triangle', 784); sino(1568, t + .32, .08, .7); },
    magico(t) { [523.25, 659.25, 830.6, 1046.5, 1318.5].forEach((f, i) => sino(f, t + i * .06, .13, .7)); brilhos(t + .2, 12, .04); for (let i = 0; i < 16; i++) sopro(t + .15 + i * .11 + Math.random() * .04, .07, .2 * (1 - i / 20), 'bandpass', 900 + Math.random() * 700, .8); },
    fonte(t) { sopro(t, .5, .16, 'bandpass', 1500, .5); for (let k = 1; k < 6; k++) sopro(t + k * .42, .5, .13 - k * .018, 'bandpass', 1300 + k * 90, .5); for (let i = 0; i < 16; i++) { const f = 700 + Math.random() * 1100; nota(f, t + .1 + Math.random() * 2, .09, .035, 'sine', f * 1.5); } [523.25, 698.46, 880].forEach((f, i) => sino(f, t + i * .12, .1, 1)); },
    flores(t) { for (let i = 0; i < 14; i++) sino([783.99, 880, 1046.5, 1174.7, 1318.5, 1568][Math.floor(Math.random() * 6)], t + i * .17, .055, .6); brilhos(t, 18, .02); },
    fogos(t) { for (let k = 0; k < 7; k++) { const u = t + k; nota(500, u, .6, .05, 'sine', 1500); sopro(u + .65, .5, .42, 'lowpass', 520, .7); nota(85, u + .65, .3, .3, 'sine', 45); for (let i = 0; i < 9; i++) sopro(u + .85 + i * .06 + Math.random() * .05, .03, .1, 'highpass', 3500, 1); } },
    realejo(t) { // cantiga curta de realejo, composta para o jogo
      const flauta = (m, u, d, v) => { const f = 440 * 2 ** ((m - 69) / 12); nota(f, u, d, v, 'square'); nota(f * 2.004, u, d, v * .5, 'triangle'); }, P = .3, M = [79, 0, 76, 77, 79, 84, 83, 0, 79, 81, 79, 77, 76, 0, 72, 74, 76, 77, 79, 0, 74, 76, 77, 74, 72, 76, 79, 84, 0, 84, 84, 0], X = [48, 43, 48, 43, 43, 48, 48, 48]; M.forEach((m, i) => { if (m) flauta(m, t + i * P, P * 1.1, .05); }); X.forEach((b, i) => { flauta(b, t + i * 4 * P, P, .045); for (const k of [1, 2, 3]) if (k !== 2) for (const q of [b + 16, b + 19]) flauta(q, t + (i * 4 + k) * P, P * .5, .014); }); },
    trancada(t) { for (const d of [0, .09, .2]) { sopro(t + d, .04, .5, 'bandpass', 2300, 3); nota(310, t + d, .05, .12, 'triangle', 220); } },
    porta(t) { sopro(t, .03, .6, 'bandpass', 3200, 3); sopro(t + .13, .04, .8, 'bandpass', 1900, 3); nota(240, t + .13, .08, .2, 'triangle', 150); // a chave gira
      const o = ctx.createOscillator(), b = ctx.createBiquadFilter(); o.type = 'sawtooth'; o.frequency.setValueAtTime(95, t + .3); o.frequency.linearRampToValueAtTime(150, t + .5); o.frequency.linearRampToValueAtTime(110, t + .75); b.type = 'bandpass'; b.frequency.value = 900; b.Q.value = 5; o.connect(b); b.connect(envelope(t + .3, .13, .06, .48)); o.start(t + .3); o.stop(t + .82); // e a porta range
      [659.25, 880, 1318.5].forEach((f, i) => sino(f, t + .55 + i * .09, .12, .8)); },
    muro(t) { sino(1900, t, .09, .15); sopro(t, .05, .7, 'bandpass', 2600, 2); // o golpe
      nota(95, t + .32, .4, .5, 'sine', 42); sopro(t + .3, .7, .55, 'lowpass', 700, .7); for (let i = 0; i < 11; i++) { const u = t + .32 + i * .055 + Math.random() * .04, v = 1 - i / 13; sopro(u, .06, .5 * v, 'bandpass', 500 + Math.random() * 900, 1.6); nota(120 + Math.random() * 160, u, .07, .16 * v, 'triangle', 80); } },
    bloqueio(t) { nota(170, t, .2, .5, 'triangle', 75); sopro(t, .09, .4, 'lowpass', 420); nota(116, t + .13, .24, .3, 'square', 82); },
    chegada(t) { [[392, 0], [523.25, .14], [659.25, .28], [783.99, .42], [659.25, .62], [1046.5, .76]].forEach(([f, d]) => { sino(f, t + d, .19, 1); nota(f / 2, t + d, .3, .1, 'triangle'); }); [523.25, 659.25, 783.99].forEach(f => nota(f, t + .8, 1.8, .08, 'triangle')); brilhos(t + .8, 20, .04); },
  };
  return {
    prepara, acorda, musicaAte(s) { preparaMusica(); proximo = 0; agenda(s); }, get semMusica() { return semMusica; },
    alternaMusica() { semMusica = !semMusica; if (trilha) { trilha.gain.cancelScheduledValues(ctx.currentTime); trilha.gain.setTargetAtTime(semMusica ? 0 : VOL, ctx.currentTime, .15); } try { localStorage.setItem('labirinto-sem-musica', semMusica ? '1' : '0'); } catch { } return semMusica; },
    nomes: Object.keys(TIPOS), get mudo() { return mudo; },
    toca(n) { if (!ctx || mudo) return; const t = ctx.currentTime + .005; if (n === 'bloqueio' || n === 'trancada') { if (t - ultimo < .25 && ultimo) return; ultimo = t; } if (['estrela', 'tesouro', 'chegada', 'porta', 'muro', 'amigo', 'magico', 'flores', 'fonte'].includes(n)) baixa(t); if (n === 'realejo') { trilha?.gain.cancelScheduledValues(t); if (trilha && !semMusica) { trilha.gain.setTargetAtTime(.0001, t, .1); trilha.gain.setTargetAtTime(VOL, t + 10, .6); } } if (n === 'fogos') baixa(t, 7); TIPOS[n](t); },
    alterna() { mudo = !mudo; if (saida) saida.gain.value = mudo ? 0 : .8; try { localStorage.setItem('labirinto-mudo', mudo ? '1' : '0'); } catch { } return mudo; },
    pausa(sim) { if (ctx) (sim ? ctx.suspend() : ctx.resume())?.catch?.(() => { }); },
  };
};

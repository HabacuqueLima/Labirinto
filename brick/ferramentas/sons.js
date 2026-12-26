// Grava em arquivos os sons que o navegador gera em sons.js, porque o LÖVE não tem o mesmo gerador.
// Uso: node sons.js <pasta do Labirinto> <pasta de saída .wav>
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const [orig, sai] = process.argv.slice(2), VEZES = { passo: 4, degrau: 4, latido: 3, miado: 3, rolar: 3 };
const DURA = { passo: .3, degrau: .3, estrela: 1.6, tesouro: 2.4, balao: .9, latido: .6, miado: 1, amigo: 2, rolar: .5, luneta: 1.3, magico: 2.6, fonte: 3.4, flores: 3.4, fogos: 9, realejo: 10.4, trancada: .5, porta: 1.9, muro: 1.4, bloqueio: .6, chegada: 3.2 };
(async () => {
  const b = await chromium.launch({ executablePath: process.env.CHROME || undefined }), p = await b.newPage(); await p.goto('about:blank');
  await p.addScriptTag({ content: fs.readFileSync(path.join(orig, 'sons.js'), 'utf8') });
  const grava = (nome, dura, musica) => p.evaluate(async ([nome, dura, musica]) => {
    const TX = 44100, c = new OfflineAudioContext(1, Math.ceil(TX * dura), TX), s = Sons(); s.prepara(c); if (musica) s.musicaAte(dura); else s.toca(nome);
    const d = (await c.startRendering()).getChannelData(0), o = new Int16Array(d.length); let pico = 0; for (let i = 0; i < d.length; i++) { pico = Math.max(pico, Math.abs(d[i])); o[i] = Math.max(-1, Math.min(1, d[i])) * 32767; }
    let t = ''; const u = new Uint8Array(o.buffer); for (let i = 0; i < u.length; i += 32768) t += String.fromCharCode(...u.subarray(i, i + 32768)); return [btoa(t), pico];
  }, [nome, dura, musica]);
  const wav = (nome, pcm) => { const h = Buffer.alloc(44); h.write('RIFF', 0); h.writeUInt32LE(36 + pcm.length, 4); h.write('WAVEfmt ', 8); h.writeUInt32LE(16, 16); h.writeUInt16LE(1, 20); h.writeUInt16LE(1, 22); h.writeUInt32LE(44100, 24); h.writeUInt32LE(88200, 28); h.writeUInt16LE(2, 32); h.writeUInt16LE(16, 34); h.write('data', 36); h.writeUInt32LE(pcm.length, 40); fs.writeFileSync(path.join(sai, nome + '.wav'), Buffer.concat([h, pcm])); };
  fs.mkdirSync(sai, { recursive: true });
  for (const [n, d] of Object.entries(DURA)) for (let k = 1; k <= (VEZES[n] || 1); k++) { const [t, pico] = await grava(n, d); wav(VEZES[n] ? n + k : n, Buffer.from(t, 'base64')); console.log(n, k, pico.toFixed(2)); }
  // A valsa tem 48 compassos de 1,98 s. Grava duas voltas e guarda a segunda, para o fim emendar no começo.
  const VOLTA = 48 * .66 * 3, [t, pico] = await grava('', VOLTA * 2 + .2, true), pcm = Buffer.from(t, 'base64'), n = Math.round(VOLTA * 44100) * 2; wav('musica', pcm.subarray(n + 2 * 4410, 2 * n + 2 * 4410)); console.log('musica', pico.toFixed(2));
  await b.close();
})();

"""Converte as imagens do jogo (webp) para os formatos que o LÖVE lê.
Uso: python3 arte.py <pasta do Labirinto> <pasta jogo/arte>
As imagens com transparência saem com a cor já multiplicada pela transparência, para não haver borda clara nem escura."""
import json, re, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
from PIL import Image

ORIG, DEST = Path(sys.argv[1]), Path(sys.argv[2])
P = 500  # lado de cada pedaço da cidade

def dados(nome, var):
    t = (ORIG / 'mapa' / f'{nome}.js').read_text(encoding='utf8')
    return json.loads(re.search(r'globalThis\.' + var + r'\s*=\s*(.*?);\s*(?:globalThis|$)', t, re.S).group(1))

def premult(im):
    a = np.asarray(im.convert('RGBA')).astype(np.uint16)
    a[..., :3] = (a[..., :3] * a[..., 3:] + 127) // 255
    return Image.fromarray(a.astype(np.uint8), 'RGBA')

def salva(im, nome):  # jpg quando não há transparência, png quando há
    im = im.convert('RGBA'); mn, mx = im.getchannel('A').getextrema()
    if mx == 0: return 'vazio'
    if mn >= 250: im.convert('RGB').save(DEST / f'{nome}.jpg', quality=93, subsampling=0); return 'jpg'
    premult(im).save(DEST / f'{nome}.png', compress_level=9); return 'png'

def abre(n): return Image.open(ORIG / 'mapa' / f'{n}.webp').convert('RGBA')

def parte(lc):
    l, c = lc; im = abre(f'l{l}-c{c:02d}'); o = {}
    for y in range(4):
        for x in range(2):
            col, lin = (c - 1) * 2 + x, (l - 1) * 4 + y
            o[f'{col}_{lin}'] = salva(im.crop((x * P, y * P, x * P + P, y * P + P)), f'cidade/{col}_{lin}')
    premult(abre(f'gente-l{l}-c{c:02d}')).save(DEST / f'gente/l{l}-c{c:02d}.png', compress_level=9)
    return o

def loja(i_f):
    i, f, alto = i_f; im = abre(f'lojas-{f["f"]:02d}')
    return i, salva(im.crop((f['x'], f['y'], f['x'] + f['w'] * 500, f['y'] + alto)), f'lojas/{i}')

if __name__ == '__main__':
    for d in ('cidade', 'gente', 'lojas'): (DEST / d).mkdir(parents=True, exist_ok=True)
    L = dados('lojas', 'LOJAS'); tipos = {'cidade': {}, 'lojas': {}}
    with ProcessPoolExecutor(4) as ex:
        for o in ex.map(parte, [(l, c) for l in (1, 2, 3) for c in range(1, 9)]): tipos['cidade'].update(o)
        for i, t in ex.map(loja, [(i, f, L['alto']) for i, f in enumerate(L['faixas'])]): tipos['lojas'][i] = t
    def solta(n, tam=None, sai=None):
        im = abre(n); im = premult(im.resize(tam, Image.LANCZOS) if tam else im); im.save(DEST / f'{sai or n}.png', compress_level=9)
    solta('pecas'); solta('pecas', (450, 302), 'pecas-mini')
    solta('lojas-mini'); solta('amigos', (600, 540)); solta('cidade', None, 'planta')
    abre('noite').convert('RGB').save(DEST / 'noite.png'); solta('lojas-luz')
    for f in sorted((ORIG / 'mapa').glob('cena-*.webp')): solta(f.stem)
    # achados e figuras da bolsa, em uma folha só: 200 px cada, 6 por linha
    nomes = sorted(f.stem for f in (ORIG / 'mapa').glob('*.webp') if re.match(r'achado-|item-', f.stem)); folha = Image.new('RGBA', (1200, 200 * -(-len(nomes) // 6))); onde = {}
    for k, n in enumerate(nomes):
        x, y = k % 6 * 200, k // 6 * 200; folha.paste(premult(abre(n).resize((196, 196), Image.LANCZOS)), (x + 2, y + 2)); onde[n] = [x + 2, y + 2]
    folha.save(DEST / 'achados.png', compress_level=9)
    (DEST / 'tipos.json').write_text(json.dumps({**tipos, 'achados': onde}))

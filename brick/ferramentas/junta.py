"""Junta as figuras soltas em uma folha e escreve dados/folhas.lua. Uso: python3 junta.py <figuras soltas> <jogo>"""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image
SOLTAS, JOGO = Path(sys.argv[1]), Path(sys.argv[2])
lista = json.loads((SOLTAS / 'lista.json').read_text()); itens = []
for n, q in lista.items():
    im = Image.open(SOLTAS / f'{n}.png').convert('RGBA'); cx = im.getchannel('A').getbbox(); itens.append((n, im.crop(cx), q['x'] + cx[0] / q['k'], q['y'] + cx[1] / q['k'], q['k']))
folha = Image.new('RGBA', (1024, 1024)); x = y = 2; alto = 0; linhas = []
for n, im, ox, oy, k in sorted(itens, key=lambda i: -i[1].height):
    if x + im.width + 2 > 1024: x, y, alto = 2, y + alto + 3, 0
    folha.paste(im, (x, y)); linhas.append(f'  {n} = {{ {x}, {y}, {im.width}, {im.height}, {ox:.4f}, {oy:.4f}, {1 / k:.6f} }},'); x += im.width + 3; alto = max(alto, im.height)
fim = y + alto + 2; assert fim <= 1024; a = np.asarray(folha.crop((0, 0, 1024, fim))).astype(np.uint16); a[..., :3] = (a[..., :3] * a[..., 3:] + 127) // 255
Image.fromarray(a.astype(np.uint8), 'RGBA').save(JOGO / 'arte/figuras.png')
t = json.loads((JOGO / 'arte/tipos.json').read_text()); lua = lambda d: '{ ' + ', '.join(f'["{k}"]={json.dumps(v).replace("[", "{").replace("]", "}")}' for k, v in d.items()) + ' }'
(JOGO / 'dados/folhas.lua').write_text('-- Gerado por ferramentas/junta.py. figuras: x, y, largura e altura na folha; canto e escala no desenho original\nreturn {\nfiguras = {\n' + '\n'.join(linhas) + f'\n}},\ncidade = {lua(t["cidade"])},\nlojas = {lua(t["lojas"])},\nachados = {lua(t["achados"])},\n}}\n'); print('altura', fim)

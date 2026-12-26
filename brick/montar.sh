#!/bin/bash
# Uso: montar.sh [pasta do Labirinto do navegador; por padrão, a pasta acima desta]. Com SO_PACOTE=1, usa a arte e os sons já prontos.
set -e; A=$(cd "$(dirname "$0")" && pwd); ORIG=$(cd "${1:-$A/..}" && pwd); T=$(mktemp -d); cd "$A"
if [ -z "$SO_PACOTE" ]; then
  mkdir -p jogo/arte jogo/som
  python3 ferramentas/arte.py "$ORIG" jogo/arte
  node ferramentas/figuras.js "$ORIG" "$T/fig" jogo/dados && python3 ferramentas/junta.py "$T/fig" jogo
  node ferramentas/sons.js "$ORIG" "$T/wav"
  for f in "$T"/wav/*.wav; do n=$(basename "$f" .wav)
    if [ "$n" = musica ]; then ffmpeg -loglevel error -y -i "$f" -af volume=1.6 -c:a libvorbis -q:a 4 jogo/som/musica.ogg; else ffmpeg -loglevel error -y -i "$f" -af volume=1.6 "jogo/som/$n.wav"; fi
  done
fi
mkdir -p "$T/p"; cp -r pacote/. "$T/p/"; (cd jogo && zip -q -r -0 "$T/p/labirinto/labirinto.love" . -x 'arte/tipos.json')
rm -f labirinto-brick.zip; (cd "$T/p" && zip -q -r "$A/labirinto-brick.zip" .); rm -rf "$T"; ls -lh "$A/labirinto-brick.zip"

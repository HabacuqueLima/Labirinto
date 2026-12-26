#!/bin/bash
# Uso: roda.sh <roteiro.lua> <pasta das fotos> [LxA]. Roda o jogo em uma tela virtual, seguindo o roteiro.
A=$(cd "$(dirname "$0")" && pwd); D=$(mktemp -d); mkdir -p "$2"
cp -rs "$A/../jogo/." "$D/"; rm "$D/main.lua"; cp "$A/roteiro.lua" "$D/"
{ cat "$A/../jogo/main.lua"; echo "require 'roteiro' { P = function() return P end, X = function() return X end, T = function() return T end, C = function() return C end, tecla = tecla, estado = function() return estado end }"; } > "$D/main.lua"
export XDG_DATA_HOME="${GUARDADO:-$D/guardado}" FOTOS="$2" ROTEIRO="$1" LABIRINTO_JANELA="${3:-1024x768}" ALSOFT_DRIVERS=null SDL_AUDIODRIVER=dummy
timeout "${TEMPO:-90}" xvfb-run -a -s "-screen 0 1300x1100x24" love "$D"; R=$?; rm -rf "$D"; exit $R

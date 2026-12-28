#!/bin/bash
# uso: chefe_fotos.sh <saida> <LARGxALT> <colunas da folha> [args de chefe_palco...]   -> <saida>/folha.jpg
P=$(cd "$(dirname "$0")/.." && pwd); G=${GODOT:-godot}; O=$1; R=$2; C=$3; shift 3; rm -rf "$O"; mkdir -p "$O/dados"; cd "$P"; export XDG_DATA_HOME="$O/dados"
timeout 60 $G --headless --check-only -s res://testes/chefe_palco.gd 2>&1 | grep -E "Parse Error|Compile Error" -A1 && exit 1  # erro de script: nem abre a janela
timeout ${TEMPO:-300} xvfb-run -a -s "-screen 0 4096x2304x24" $G --rendering-driver vulkan --audio-driver Dummy --resolution $R --fixed-fps 60 res://testes/chefe_palco.tscn -- --saida="$O" "$@" 2>&1 | grep -E "SCRIPT|at:|gd:|hader|ERROR|foto|criar|preparar" | grep -v V-Sync | head -40
python3 - "$O" $C <<'PY'
import sys, glob, cv2, numpy as np, os
f = sorted(glob.glob(sys.argv[1] + "/*.png"), key=os.path.getmtime); c = int(sys.argv[2]); im = [cv2.imread(x) for x in f]
if im:
	for i, x in zip(im, f): cv2.putText(i, os.path.basename(x)[:-4], (8, 22), 0, .6, (200, 220, 220), 1, cv2.LINE_AA)
	while len(im) % c: im.append(np.zeros_like(im[0]))
	cv2.imwrite(sys.argv[1] + "/folha.jpg", np.vstack([np.hstack(im[k:k + c]) for k in range(0, len(im), c)]), [1, 90])
PY

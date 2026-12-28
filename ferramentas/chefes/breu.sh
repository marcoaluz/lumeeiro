#!/bin/bash
# Refaz a malha do Breu: breu.sh   (GODOT=caminho do executável; precisa de numpy, scipy, numba)
A=$(cd "$(dirname "$0")" && pwd); P=$(cd "$A/../.." && pwd); G=${GODOT:-godot}; T=$(mktemp -d)
python3 "$A/breu.py" "$T/breu.bin" || exit 1
cd "$P" && timeout 280 "$G" --headless -s res://ferramentas/chefe_breu_forja.gd -- "$T/breu.bin" res://assets/malhas/chefe_breu.res 2>&1 | grep -E "triâng|res://|ERROR|rror"; rm -rf "$T"

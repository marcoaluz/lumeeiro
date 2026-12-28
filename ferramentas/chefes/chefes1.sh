#!/bin/bash
# uso: chefes1.sh sapo teiu   (gera e assa as malhas dos dois chefes; GODOT aponta para o executável)
A=$(cd "$(dirname "$0")" && pwd); P=$(cd "$A/../.." && pwd); G=${GODOT:-godot}; T=$(mktemp -d); L=()
for n in "$@"; do python3 "$A/$n.py" "$T/$n.bin" || exit 1; L+=("$T/$n.bin" "res://assets/malhas/chefe_$n.res"); done
cd "$P" && timeout 280 $G --headless -s res://ferramentas/chefe_forja1.gd -- "${L[@]}" 2>&1 | grep -vE "^$|^Godot|leaked|object.cpp"; rm -rf "$T"; ls -la "$P"/assets/malhas/chefe_{sapo,teiu}.res 2>/dev/null

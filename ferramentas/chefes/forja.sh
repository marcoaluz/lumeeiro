#!/bin/bash
# uso: forja.sh urutau louva lacraia   (gera as malhas .res dos chefes)
A=$(cd "$(dirname "$0")" && pwd); P=$(cd "$A/../.." && pwd); G=${GODOT:-godot}; T=$(mktemp -d); L=()
for n in "$@"; do python3 "$A/$n.py" "$T/$n.bin" || exit 1; L+=("$T/$n.bin" "res://assets/malhas/chefe_$n.res"); done
cd "$P" && timeout 200 $G --headless -s res://ferramentas/chefe_forja.gd -- "${L[@]}" 2>&1 | grep -E "res://|ERROR|rror"; rm -rf "$T"; ls -la "$P"/assets/malhas

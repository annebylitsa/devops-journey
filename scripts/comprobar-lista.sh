#!/bin/bash
# comprobar-lista.sh - hace ping a cada máquina de una lista (una por línea).
# Uso: ./comprobar-lista.sh ARCHIVO     (se saltan las líneas vacías y las que empiezan por #)
# Códigos de salida: 0 = todas responden · 1 = alguna no responde · 2 = mal uso
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "Uso: $0 ARCHIVO" >&2
    exit 2
fi

fallos=0
archivo="$1"

while IFS= read -r maquina; do
    [[ -z $maquina ]] && continue
    [[ $maquina == '#'* ]] && continue
    if ping -c 1 -W 2 "$maquina" > /dev/null 2>&1; then
        echo "RESPONDE    $maquina"
    else
        echo "NO RESPONDE $maquina"
        fallos=1
    fi
done < "$archivo"

if [[ $fallos -eq 1 ]]; then
    exit 1
fi

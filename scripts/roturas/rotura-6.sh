#!/usr/bin/env bash
# rotura-2.sh · crea un disco de prueba y lo deja casi lleno · romper y deshacer · códigos de salida: 0 hecho, 2 no eres root o argumento no válido
set -euo pipefail

# 1 · REGLAS Y VARIABLES


# 2 · FUNCIONES
solo_root () {
    if [[ $EUID -ne 0 ]]; then
        echo "Ejecútame con sudo: sudo $0" >&2
        exit 2
    fi
}

romper () {
    if ! pgrep -x yes > /dev/null; then
        nohup yes > /dev/null 2>&1 &
        nohup yes > /dev/null 2>&1 &
    fi
    echo "Rotura 6 aplicada"
}

deshacer () {
    pkill -x yes || true
    echo "Rotura 6 deshecha"
}

# 3 · PROGRAMA PRINCIPAL
solo_root
accion="${1:-romper}"

case "$accion" in
    romper) romper ;;
    deshacer|--deshacer) deshacer ;;
    *) echo "Uso: sudo $0 [--deshacer]" >&2; exit 2 ;;
esac

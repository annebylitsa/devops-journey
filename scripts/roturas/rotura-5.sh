#!/usr/bin/env bash
# rotura-5.sh · crea un disco de prueba y lo deja casi lleno · romper y deshacer · códigos de salida: 0 hecho, 1 no existe la interfaz, 2 no eres root o argumento no válido
set -euo pipefail

# 1 · REGLAS Y VARIABLES
interfaz="ens18"
servidor_malo="192.0.2.1"

# 2 · FUNCIONES
solo_root () {
    if [[ $EUID -ne 0 ]]; then
        echo "Ejecútame con sudo: sudo $0" >&2
        exit 2
    fi
}

comprobar_antes () {
    if ! ip link show "$interfaz" > /dev/null 2>&1; then
        echo "No existe la interfaz $interfaz" >&2
        exit 1
    fi
}

romper () {
    resolvectl dns "$interfaz" "$servidor_malo"
    resolvectl flush-caches
    echo "Rotura 5 aplicada"
}

deshacer () {
    resolvectl revert "$interfaz"
    resolvectl flush-caches
    echo "Rotura 5 aplicada"
}

# 3 · PROGRAMA PRINCIPAL
solo_root
comprobar_antes
accion="${1:-romper}"

case "$accion" in
    romper) romper ;;
    deshacer|--deshacer) deshacer ;;
    *) echo "Uso: sudo $0 [--deshacer]" >&2; exit 2 ;;
esac

#!/usr/bin/env bash
# rotura-2.sh · crea un disco de prueba y lo deja casi lleno · romper y deshacer · códigos de salida: 0 hecho, 2 no eres root o argumento no válido
set -euo pipefail

# 1 · REGLAS Y VARIABLES
servicio="nginx"

# 2 · FUNCIONES
solo_root () {
    if [[ $EUID -ne 0 ]]; then
        echo "Ejecútame con sudo: sudo $0" >&2
        exit 2
    fi
}

romper () {
    systemctl stop "$servicio"
    systemctl disable "$servicio"
    echo "Rotura 2 aplicada"
}

deshacer () {
    systemctl enable --now "$servicio"
    echo "Rotura 2 deshecha"
}

# 3 · PROGRAMA PRINCIPAL
solo_root
accion="${1:-romper}"

case "$accion" in
    romper) romper ;;
    deshacer|--deshacer) deshacer ;;
    *) echo "Uso: sudo $0 [--deshacer]" >&2; exit 2 ;;
esac

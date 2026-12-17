#!/usr/bin/env bash
# rotura-4.sh · crea un disco de prueba y lo deja casi lleno · romper y deshacer · códigos de salida: 0 hecho, 1 ufw apagado, 2 no eres root o argumento no válido
set -euo pipefail

# 1 · REGLAS Y VARIABLES


# 2 · FUNCIONES
solo_root () {
    if [[ $EUID -ne 0 ]]; then
        echo "Ejecútame con sudo: sudo $0" >&2
        exit 2
    fi
}

comprobar_antes () {
    if ufw status | grep -q "Status: inactive"; then
        echo "ufw está apagado: sin cortafuegos esta rotura no hace nada" >&2
        exit 1
    fi
}

romper () {
    ufw delete allow 80/tcp || true
    echo "Rotura 4 aplicada"
}

deshacer () {
    ufw allow 80/tcp
    echo "Rotura 4 deshecha"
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

#!/usr/bin/env bash
# rotura-3.sh · crea un disco de prueba y lo deja casi lleno · romper y deshacer · códigos de salida: 0 hecho, 1 no existe la carpeta, 2 no eres root o argumento no válido
set -euo pipefail

# 1 · REGLAS Y VARIABLES
carpeta_web="/var/www/provision"

# 2 · FUNCIONES
solo_root () {
    if [[ $EUID -ne 0 ]]; then
        echo "Ejecútame con sudo: sudo $0" >&2
        exit 2
    fi
}

comprobar_antes () {
    if [[ ! -d $carpeta_web ]]; then
        echo "No existe $carpeta_web: lanza antes provision.sh" >&2
        exit 1
    fi
}

romper () {
    chmod 700 "$carpeta_web"
    echo "Rotura 3 aplicada"
}

deshacer () {
   chmod 755 "$carpeta_web"
   echo "Rotura 3 deshecha"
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

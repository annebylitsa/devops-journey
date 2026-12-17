#!/usr/bin/env bash
# rotura-1.sh · crea un disco de prueba y lo deja casi lleno · romper y deshacer · códigos de salida: 0 hecho, 2 no eres root o argumento no válido
set -euo pipefail

# 1 · REGLAS Y VARIABLES
imagen="/var/tmp/disco-roto.img"
punto="/mnt/datos"

# 2 · FUNCIONES
solo_root () {
    if [[ $EUID -ne 0 ]]; then
        echo "Ejecútame con sudo: sudo $0" >&2
        exit 2
    fi
}

romper () {
    mkdir -p "$punto"
    if [[ ! -e $imagen ]]; then
        truncate -s 64M "$imagen"
        mkfs.ext4 -F -q "$imagen"
    fi

    if ! mountpoint -q "$punto"; then
        mount -o loop "$imagen" "$punto"
    fi

    fallocate -l 50M "$punto/relleno.bin"

    echo "Rotura 1 aplicada"
}

deshacer () {
    if mountpoint -q "$punto"; then
        umount "$punto"
    fi

    rm -f "$imagen"

    echo "Rotura 1 deshecha"
}

# 3 · PROGRAMA PRINCIPAL
solo_root
accion="${1:-romper}"

case "$accion" in
    romper) romper ;;
    deshacer|--deshacer) deshacer ;;
    *) echo "Uso: sudo $0 [--deshacer]" >&2; exit 2 ;;
esac

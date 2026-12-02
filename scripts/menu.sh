#!/bin/bash
# menu.sh - menú que enseña opciones, espera a que se escoja una, hace lo que toque y repite hasta que se elija Salir.

# 1. Repetir sin parar, hasta que se elija Salir
while true; do
    echo "Menú"
    echo " 1) Ver el uso del disco"
    echo " 2) Salir"
    read -r -p "-> " opcion
    case $opcion in
        1) df -h / ;;
        2) break ;;
        *) echo "No te he entendido: $opcion" ;;
    esac
done

#!/bin/bash
# backup.sh - hace una copia comprimida de una carpeta y comprueba que se pueda leer con salidas 0, 1, 2 y 3
set -euo pipefail

# Función mostrar_uso
mostrar_uso(){
    echo "Uso: $0 [-s ORIGEN] [-o DESTINO] [-k NÚMERO] [-h]" >&2
    echo "  -s ORIGEN carpeta origen" >&2
    echo "  -o DESTINO carpeta destino" >&2
    echo "  -k NÚMERO número de copias que se quiere conservar" >&2
    echo "  -h esta ayuda" >&2
}

# Función registrar
registrar() {
    echo "$(date '+%F %T') $1" >> "$registro"
}


# 1. Valores por defecto
origen=""
destino="$HOME/copias"
conservar=7

# 2 · Leer las opciones con getopts "s:o:k:h": s → origen, o → destino, k → conservar, h → uso y exit 0, otra cosa → uso y exit 2
while getopts "s:o:k:h" opcion; do
    case $opcion in
        s) origen=$OPTARG ;;
        o) destino=$OPTARG ;;
        k) conservar=$OPTARG ;;
        h) mostrar_uso ; exit 0 ;;
        *) mostrar_uso ; exit 2 ;;
    esac
done

# 3 · Si sobran argumentos sueltos → mensaje, uso y exit 2
if [[ $OPTIND -le $# ]]; then
    echo "Sobran argumentos sueltos" >&2
    mostrar_uso
    exit 2
fi

# 4 · Si falta -s (origen vacío) → mensaje, uso y exit 2
if [[ -z $origen ]]; then
    echo "Error: origen no especificado" >&2
    mostrar_uso
    exit 2
fi

# 5 · Validar -k con el patrón de E3 → mensaje, uso y exit 2
if [[ ! $conservar =~ ^[1-9][0-9]*$ ]]; then
    echo "El numero de copias a conservar debe ser un entero mayor que 0: $conservar" >&2
    mostrar_uso
    exit 2
fi

# 6 · Comprobar el origen: si NO es una carpeta -> mensaje por el canal de errores y salir con 3
if [[ ! -d $origen ]]; then
    echo "El origen no existe o no es una carpeta: $origen" >&2
    exit 3
fi

mkdir -p "$destino"
registro="$destino/backup.log"
fecha=$(date +%F_%H%M%S)
archivo="$destino/copia-$fecha.tar.gz"

# 7 · Crear la copia: si tar FALLA -> avisar, borrar lo que haya quedado y salir con 1
if ! tar -czf "$archivo" -C "$origen" .; then
    echo "ERROR al crear $archivo" >&2
    registrar "ERROR al crear $archivo (borrada)"
    rm -f "$archivo"
    exit 1
fi

# 8 · Verificar: leer la copia entera SIN sacarla; si falla -> avisar, borrarla y salir con 1
if ! tar -tzf "$archivo" > /dev/null; then
    echo "ERROR al verificar $archivo" >&2
    registrar "ERROR al verificar $archivo (borrada)"
    rm -f "$archivo"
    exit 1
fi

# 9 · Rotar: de todas las copias, de la más vieja a la más nueva, quitar las N últimas (las que se quedan) y borrar el resto
find "$destino" -maxdepth 1 -name 'copia-*.tar.gz' | sort | head -n -"$conservar" | while IFS= read -r vieja; do
    registrar "BORRADA $vieja"
    rm "$vieja"
done

# 10 · Final script, registro y mensaje de éxito y salida 0

tamano=$(du -h "$archivo" | cut -f1)
restantes=$(find "$destino" -maxdepth 1 -name 'copia-*.tar.gz' | wc -l)
registrar "OK $archivo ($tamano; conservadas: $restantes)"
echo "OK $archivo ($tamano; conservadas: $restantes)"

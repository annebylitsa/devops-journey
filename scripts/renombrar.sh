#!/bin/bash
# renombrar.sh - cambia la extensión de los archivos de la carpeta indicada

# 1. Si el número de argumento NO es 3: mensaje de uso por el canal de errores y salir con 2
if [[ $# -ne 3 ]]; then
    echo "Uso: $0 CARPETA EXT_VIEJA EXT_NUEVA" >&2
    exit 2
fi 

# 2. Guardar los tres argumentos en variables co nnombre: carpeta (el 1.o), vieja (el 2.o), nueva (el 3.o)
carpeta=$1
vieja=$2
nueva=$3

# 3. Si la carpeta NO existe: mensaje por el canal de errores («No existe la carpeta: ...») y salir con 2
if [[ ! -d $carpeta ]]; then
    echo "No existe la carpeta: $carpeta" >&2
    exit 2
fi

# 4. Recorrer los archivos de la carpeta que acaban en la extensión vieja
for archivo in "$carpeta"/*."$vieja"; do
    [[ -e $archivo ]] || continue # [[ comprueba si archivo existe ]] || continue si es falso
    nuevo="${archivo%.*}.$nueva" # ${archivo%.*} corta desde el último punto (`.txt` fuera) y le añade la extensión nueva
    mv "$archivo" "$nuevo"
    echo "$archivo -> $nuevo"
done

    
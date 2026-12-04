#!/bin/bash
# renombrar.sh - cambia la extensión de los archivos de la carpeta indicada
set -euo pipefail

# NUEVO - Mensaje de uso
mostrar_uso() {
    echo "No existe la carpeta: $carpeta" >&2
}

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
    mostrar_uso
    exit 2
fi

# NUEVO variable problemas

hubo_problemas=0

# 4. Recorrer los archivos de la carpeta que acaban en la extensión vieja
for archivo in "$carpeta"/*."$vieja"; do
    [[ -e $archivo ]] || continue # [[ comprueba si archivo existe ]] || continue si es falso
    destino="${archivo%.*}.$nueva" # ${archivo%.*} corta desde el último punto (`.txt` fuera) y le añade la extensión nueva
    if [[ -e $destino ]]; then
        echo "SALTO (ya existe): $destino" >&2
        hubo_problemas=1
        continue
    fi 
    # NUEVO - Mover y comprobar cómo terminó mv: si va bien, el mensaje de siempre; si no, avisar y apuntar el problema
    if mv "$archivo" "$destino"; then
        echo "$archivo -> $destino"
    else
        echo "FALLO al mover: $archivo" >&2
        hubo_problemas=1
    fi
done

exit "$hubo_problemas"
    
#!/bin/bash
# log-report.sh: recibe un archivo y comprueba que puede trabajar y escribe el informe con códigos de salida 0, 2 y 3
set -euo pipefail

# Función mostrar_uso: escribe POR EL CANAL DE ERRORES
mostrar_uso () {
    echo "Uso: $0 ARCHIVO [N]" >&2
    echo "ARCHIVO: nombre del archivo" >&2
    echo "[N]: Número" >&2
}

# Si el número de argumentos ($#) es menor que 1 o mayor que 2 → mostrar_uso y exit 2
if [[ ! $# =~ ^[1-2]$ ]]; then
    mostrar_uso
    exit 2
fi


# Archivo es el primer argumento · top es el segundo, y vale 5 si no lo dan (${2:-5}, del Día 19)
archivo="$1"
top="${2:-5}"


# Si top NO cumple → mensaje por >&2 con el valor, mostrar_uso y exit 2
if [[ ! $top =~ ^[1-9][0-9]*$ ]]; then
    echo "N debe ser un entero mayor que 0: $2" >&2
    mostrar_uso
    exit 2
fi


# Si el archivo NO se puede LEER → mensaje por >&2 y exit 3
if [[ ! -r $archivo ]]; then
    echo "No puedo leer el archivo: $archivo" >&2
    mostrar_uso
    exit 3
fi


# Total = el número de líneas del archivo
total=$(awk 'END { print NR }' "$archivo")


# Si total vale 0 → escribe «El archivo está vacío: ...» y exit 0 (¡no es un error!)
if [[ $total -eq 0 ]]; then
    echo "El archivo está vacío: $archivo"
    exit 0
fi


# Título:
echo "=== Informe de $archivo ($total peticiones) ==="


# ── SECCIÓN 1 · las N IPs más frecuentes ──
echo ""
echo "--- Las $top IPs más frecuentes ---"
awk '{ cuenta[$1]++ } END { for (ip in cuenta) print cuenta[ip], ip }' "$archivo" | sort -nr | head -n "$top"


# ── SECCIÓN 2 · peticiones por código de estado ──
echo ""
echo "--- Peticiones por código de estado ---"
awk '{ if ($9 ~ /^[0-9][0-9][0-9]$/) codigos[$9]++; else raras++ } 
    END { for (c in codigos) print c, codigos[c]; if (raras > 0) print "sin código:", raras }' "$archivo" | sort


# ── SECCIÓN 3 · rutas con 404 ──
echo
echo "--- Rutas con 404 (las más pedidas primero) ---"
n404=$(awk '$9 == 404 { n++ } END { print n + 0 }' "$archivo")
if [[ $n404 -eq 0 ]]; then
    echo "(ninguna)"
else
    awk '$9 == 404 { rutas[$7]++ } END { for (r in rutas) print rutas[r], r }' "$archivo" | sort -nr
fi

# ── SECCIÓN 4 · peticiones por hora del día ──
echo
echo "--- Peticiones por hora del día ---"
awk '{ horas[substr($4, 14, 2)]++ } END { for (h in horas) print h "h", horas[h] }' "$archivo" | sort

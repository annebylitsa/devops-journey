#!/bin/bash
# healthcheck.sh · comprueba la salud de la máquina · mira el uso disco, de la memoria, de la carga, de un servicio y de un puerto · códigos de salida: 0 todo bien, 1 algún chequeo falla, 2 mal uso y 3 no pudo medir
set -euo pipefail

# 1. Función mostrar_uso
mostrar_uso () {
    echo "Uso: $0 [-d DISCO] [-m MEMORIA] [-c CARGA] [-r RUTA] [-s SERVICIO] [-p PUERTO] [-h]" >&2
    echo "  -d DISCO disco usado" >&2
    echo "  -m MEMORIA memoria usada" >&2
    echo "  -c CARGA carga de 5 min" >&2
    echo "  -r RUTA disco o carpeta a medir" >&2
    echo "  -s SERVICIO servicio activo" >&2
    echo "  -p PUERTO puerto que debe escuchar" >&2
    echo "  -h esta ayuda" >&2
}

# 2. Valores por defecto
umbral_disco=80
umbral_memoria=80
umbral_carga=100
ruta=/
servicio=ssh
puerto=22


# 3. [repetido] while getopts "d:m:c:r:s:p:h" opcion; do case $opcion in ... una rama por letra (con $OPTARG): d, m, c, r, s, p · h: mostrar_uso y exit 0 · *: mostrar_uso y exit 2
while getopts "d:m:c:r:s:p:h" opcion; do
    case $opcion in
        d) umbral_disco=$OPTARG ;;
        m) umbral_memoria=$OPTARG ;;
        c) umbral_carga=$OPTARG ;;
        r) ruta=$OPTARG ;;
        s) servicio=$OPTARG ;;
        p) puerto=$OPTARG ;;
        h) mostrar_uso; exit 0 ;;
        *) mostrar_uso; exit 2 ;;
    esac
done

# 4. Función validar_numero: $1 = nombre de la opción · $2 = el valor. Si $2 NO cumple ^[0-9]+$ (con =~) → mensaje por >&2 con la opción y el valor, mostrar_uso y exit 2
validar_numero () {
    if [[ ! $2 =~ ^[0-9]+$ ]]; then
        echo "La opción $1 necesita un número entero: $2" >&2
        mostrar_uso
        exit 2
    fi
}

# 5. Llámala cuatro veces: con -d, -m, -c y -p (y sus variables)

validar_numero "-d" "$umbral_disco"
validar_numero "-m" "$umbral_memoria"
validar_numero "-c" "$umbral_carga"
validar_numero "-p" "$puerto"


# --- PARTE 2 ---
problemas=0

# Función registrar
registrar_ok () {
    echo "OK    $1"
}

registrar_fallo () {
    echo "FALLO $1" 
    problemas=$(( problemas + 1 ))
}

# Título
echo "=== Chequeo de salud de $(hostname) · $(date '+%F %H:%M') ==="

# ── 1 · DISCO ──
uso_disco=$(df --output=pcent "$ruta" | tail -n 1 | tr -dc '0-9') || { echo "No pude medir el disco: $ruta" >&2; exit 3; }

if [[ $uso_disco -ge $umbral_disco ]]; then
    registrar_fallo "Disco $ruta: $uso_disco% (umbral $umbral_disco%)"
    
    else

    registrar_ok "Disco $ruta: $uso_disco% (umbral $umbral_disco%)"
fi

# ── 2 · M  MEMORIA ──
uso_memoria=$(awk '$1 == "MemTotal:" { total = $2 } $1 == "MemAvailable:" { libre = $2 } END { print int((total - libre) * 100 / total) }' /proc/meminfo)

if [[ $uso_memoria -ge $umbral_memoria ]]; then
    registrar_fallo "Memoria: $uso_memoria% usada (umbral $umbral_memoria%)";

    else

    registrar_ok "Memoria: $uso_memoria% usada (umbral $umbral_memoria%)";
fi

# ── 3 · CARGA ──
nucleos=$(nproc) 
carga=$(awk '{ print int($2 * 100 + 0.5) }' /proc/loadavg) 
carga_pct=$(( carga / nucleos ))

if [[ $carga_pct -ge $umbral_carga ]]; then
    registrar_fallo "Carga (5 min): $carga_pct% de $nucleos núcleos (umbral $umbral_carga%)";

    else

    registrar_ok "Carga (5 min): $carga_pct% de $nucleos núcleos (umbral $umbral_carga%)";
fi


# ── 4 · SERVICIO ──
if systemctl is-active --quiet "$servicio"; then
    registrar_ok "Servicio $servicio: activo";

    else

    registrar_fallo "Servicio $servicio: no está activo";
fi


# ── 5 · PUERTO ──
if ss -tln | grep -q ":$puerto "; then
    registrar_ok "Puerto $puerto: alguien escucha";

    else

    registrar_fallo "Puerto $puerto: nadie escucha";
fi

# ── RESUMEN ──
echo ""
if [[ $problemas -gt 0 ]]; then
    echo "Resultado: $problemas problema(s)" >&2;
    exit 1

    else
    echo "Resultado: todo bien"
fi

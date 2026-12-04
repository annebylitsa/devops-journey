#!/bin/bash
# alerta-disco.sh - alarma automática que avisa si el disco está lleno con códigos 0, 1, 2 y 3
set -euo pipefail

# NUEVO - El mensaje de uso, en una función
mostrar_uso() {
    echo "Uso: $0 [-u UMBRAL] [-d RUTA] [-h]" >&2
    echo "  -u UMBRAL  porcentaje a partir del cual avisar (por defecto 80)" >&2
    echo "  -d RUTA    disco o carpeta a medir (por defecto /)" >&2
    echo "  -h         esta ayuda" >&2
}

# Nuevo - Valores por defecto
umbral=80
ruta=/

# Nuevo - Leer las opciones: -u UMBRAL, -d RUTA, -h (ayuda)
while getopts "u:d:h" opcion; do
    case $opcion in
        u) umbral=$OPTARG ;;
        d) ruta=$OPTARG ;;
        h) mostrar_uso; exit 0 ;;
        *) mostrar_uso; exit 2 ;;
    esac
done

# NUEVO - Validar el umbral: si NO son solo dígitos -> mensaje, uso y salir con 2
if [[ ! $umbral =~ ^[0-9]+$ ]]; then
    echo "El umbral debe ser un número entero: $umbral" >&2
    mostrar_uso
    exit 2
fi

# 2. El uso del disco raíz (comando de la tarea D2)
uso=$(df --output=pcent "$ruta" | tail -n 1 | tr -dc '0-9') || { echo "No pude medir: $ruta" >&2; exit 3; }

# 3. Si el uso es MAYOR o IGUAL que el umbral: avisar por el canal de errores y salir con 1
if [[ "$uso" -ge "$umbral" ]]; then
    echo "ALERTA: $ruta está al ${uso}% (umbral ${umbral}%)" >&2
    exit 1
fi

# 4. Si no ha saltado la alarma: decir que está bien (el script sale con 0 por si solo)
echo "OK: $ruta está al ${uso}% (umbral ${umbral}%)"

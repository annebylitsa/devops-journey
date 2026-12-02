#!/bin/bash
# alerta-disco.sh - alarma automática que avisa si el disco está lleno con códigos 0 y 1

# 1. El umbral: el primer argumento o, si no se da, 80
umbral=${1:-80} 

# 2. El uso del disco raíz (comando de la tarea D2)
uso=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')

# 3. Si el uso es MAYOR o IGUAL que el umbral: avisar por el canal de errores y salir con 1
if [[ "$uso" -ge "$umbral" ]]; then
    echo "ALERTA: / está al ${uso}% (umbral ${umbral}%)" >&2
    exit 1
fi

# 4. Si no ha saltado la alarma: decir que está bien (el script sale con 0 por si solo)
echo "OK: / está al ${uso}% (umbral ${umbral}%)"

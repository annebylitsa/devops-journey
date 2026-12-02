#!/bin/bash
# comprobar-ping.sh

# 1. Si no se proporciona un argumento, mensaje de uso por el canal de errores y salir con 2
if [[ $# -eq 0 ]]; then  # si el no. de argumentos es igual a 0
    echo "Uso: $0 MÁQUINA [MÁQUINA...]" >&2
    exit 2
fi

# 2. Recorrer TODOS los argumentos, cada uno intacto
fallo=no
for maquina in "$@"; do
    if ping -c 1 -W 2 "$maquina" > /dev/null 2>&1; then
        echo "RESPONDE    $maquina"
    else
        echo "NO RESPONDE $maquina"
        fallo=si
    fi
done

# 3. Si alguna máquina falló, salir con 1
if [[ $fallo = si ]]; then
    exit 1
fi

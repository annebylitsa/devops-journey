#!/usr/bin/env bash
# sorteo.sh · ejecuta un script de rotura al azar · sudo ./sorteo.sh, desde la carpeta de las roturas · códigos: 0 algo roto, 1 la rotura elegida no se pudo aplicar, 2 no eres root
set -euo pipefail

# 1 · PROGRAMA PRINCIPAL
if [[ $EUID -ne 0 ]]; then
        echo "Ejecútame con sudo: sudo $0" >&2
        exit 2
fi

numero="$(( RANDOM % 6 + 1 ))"

"./rotura-$numero.sh" > /dev/null 2>&1 || { echo "No he podido romper nada. Vuelve a lanzarme." >&2; exit 1; }
echo "Hecho. Algo no va bien en la máquina. Empieza a observar."

#!/usr/bin/env bash
# sorteo.sh · qué hace · sudo ./sorteo.sh, desde la carpeta de las roturas · códigos: 0 algo roto, 1 la rotura elegida no se pudo aplicar, 2 no eres root, 3 ya han salido las seis
set -euo pipefail

# 1 · VARIABLES
registro="/var/tmp/sorteo-hechas.txt"

# 2 · COMPROBAR ROOT
if [[ $EUID -ne 0 ]]; then
        echo "Ejecútame con sudo: sudo $0" >&2
        exit 2
fi

# 3 · MEMORIA
if [[ ! -e $registro ]]; then
        touch "$registro"
fi

lineas=$(wc -l < "$registro")

if [[ $lineas -ge 6 ]]; then
        echo "Ya han salido las seis. Para empezar otra ronda: sudo rm $registro" >&2
        exit 3
fi

# 4 · SORTEO
numero="$(( RANDOM % 6 + 1 ))"

while grep -qx "$numero" "$registro"; do
        numero="$(( RANDOM % 6 + 1 ))"
done


# 5 · ROMPER
"./rotura-$numero.sh" > /dev/null 2>&1 || { echo "No he podido romper nada. Vuelve a lanzarme." >&2; exit 1; }

# 6 · APUNTAR Y AVISAR
echo "$numero" >> "$registro"
echo "Hecho. Algo no va bien en la máquina. Empieza a observar."

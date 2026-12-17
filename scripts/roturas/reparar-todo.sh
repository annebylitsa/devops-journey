#!/usr/bin/env bash
# reparar-todo.sh · lanza --deshacer en todos los scripts de rotura · salidas: 0 éxito y 2 si no se lanza con sudo
set -euo pipefail

# 1 · PROGRAMA PRINCIPAL
if [[ $EUID -ne 0 ]]; then
        echo "Ejecútame con sudo: sudo $0" >&2
        exit 2
fi

for n in 1 2 3 4 5 6; do "./rotura-$n.sh" --deshacer > /dev/null 2>&1 || echo "rotura-$n.sh --deshacer ha avisado" >&2; done
echo "Terminado. Comprueba la máquina."
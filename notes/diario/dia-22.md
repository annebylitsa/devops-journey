# Diario día 22

## Qué aprendí
- Qué es una **expresión regular**: un patrón que describe la forma de un texto (`^` y `$` para el principio y el final de la línea, `[0-9]+` para una o más cifras, `\.` para un punto de verdad, `( )` para guardar un trozo).
- Qué es un **arreglo asociativo**: una sola variable con muchas casillas, cada una con una etiqueta (un nombre) y un valor. En Bash se declara con `declare -A` y se recorren las etiquetas con `"${!arreglo[@]}"`; en `awk` se cuenta con `veces[$1]++`. El orden de `for (k in a)` no está definido, así que se ordena con `sort`.
- `awk` parte cada línea **por espacios** y no entiende comillas: por eso en un registro de nginx `"GET /ruta HTTP/1.1"` ocupa tres campos (`$6`, `$7` y `$8`) y el código de estado es `$9`.
- Con `sed -E`, los paréntesis guardan un trozo de lo que ha casado y `\1` lo vuelve a escribir: así se tapa el último número de una IP (`203.0.113.xxx`) sin perder el resto.
- `grep -c` **sale con código 1 cuando no encuentra nada**, aunque escriba `0`; con `set -e`, eso mata el script en silencio. `awk` sale con 0.

## Práctica
- Escribí `log-report.sh`, que lee un registro de acceso de nginx y saca cuatro secciones: top de IPs, peticiones por código, rutas con 404 y peticiones por hora. Lo hice en dos mitades y lo comprobé con un registro de muestra de 72 peticiones (con una línea malformada puesta a propósito) y con el registro real de mi nginx (24 peticiones): los totales cuadraban en las dos.
- Probé los casos de uso: sin argumentos (código 2), `N` mal (2), archivo que no existe (3), archivo vacío (0).
- Hice un experimento con un script de cuatro líneas: con `grep -c` y `set -e` el script muere sin escribir nada si no hay 404; con `awk` y `n + 0` escribe `Hay 0 con 404`.
- ShellCheck no dijo nada y salió con 0.

## Errores y cómo los resolví
- Al abrir VS Code no conectaba con la VM: estaban apagadas las máquinas en Proxmox. Las encendí y volvió a funcionar (las IP no cambiaron).
- Ejecuté `scp devops-lab2:...` **dentro de `devops-lab2`** y dio `Permission denied (publickey)`: el alias solo existe en mi PC con Windows, y la llave también. Lo hice desde PowerShell, en el PC.
- Usé el alias `devops-lab` en `scp`, pero no existía en mi `~/.ssh/config`; usé la IP de la máquina en su lugar.

## Resumen del día
- Terminé el script completo y funciona con mi registro real. Hay partes que todavía no tengo claras (la estructura de `awk` y `substr`). Siento que esto ha sido mi primer gran muro contra el que me he chocado y tengo que dedicarle más tiempo y esfuerzo para poder seguir adelante.

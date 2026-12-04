# Diario día 20

## Qué aprendí
- Los tres interruptores de `set -euo pipefail`.
- Funciones en Bash, cómo se definen y cómo se llaman.
- Leer opciones con `getopts "u:d:h" opcion`.
- Leer un archivo línea a línea con `while IFS= read -r linea; do ...; done < archivo`, y por qué no hay que usar `for linea in $(cat archivo)`.
- Comprobar que un texto es un número con `[[ ! $umbral =~ ^[0-9]+$ ]]` y saltar líneas con `[[ ... ]] && continue`.
- Depurar con ShellCheck primero y con `bash -x` después.

## Práctica
- Hice más robustos tres scripts: `alerta-disco.sh` (opciones `-u`, `-d` y `-h`, valida que el umbral sea un número y sale con `3` si no puede medir), `renombrar.sh` (no pisa archivos que ya existen y no escribe `->` si `mv` falla) y `comprobar-lista.sh`, un script con fallos a propósito que depuré yo con ShellCheck y `bash -x`.
- Probé `chmod 555` en una carpeta para ver que sin permiso de escritura en la carpeta `mv` no puede renombrar aunque el archivo tenga permisos.
- Repasé `scripts/README.md` con los casos nuevos, la tabla «antes → ahora» y los avisos de ShellCheck que me salieron.

## Errores y cómo los resolví
- En `comprobar-lista.sh` metí un `for` dentro del `while` para saltar las líneas vacías y los comentarios, y no hacía lo que yo quería: el `continue` solo salta dentro del `for` de dentro, y la variable `linea` no existía en ese `while` (la que lee `read` es `maquina`). Lo arreglé quitando el `for` y poniendo las dos comprobaciones directamente en el `while`, antes del `ping`.
- Al saltar los comentarios, primero escribí `"#*"` entero entre comillas, y entonces el asterisco también perdía su función. Lo arreglé dejando entre comillas solo la almohadilla y el asterisco fuera: `'#'*`.
- En el `|| ___` de `alerta-disco.sh` yo había escrito `|| >&2 exit 2` y me quedé tan pancha. Lo abrí para comprobar y salía sin mensaje y con el número equivocado. Lo correcto es `|| { echo "No pude medir: $ruta" >&2; exit 3; }`, con las llaves para que `echo` y `exit` formen una sola orden.
- En `comprobar-lista.sh` el script salía con `0` aunque hubiera máquinas que no respondían porque marcaba `fallos` y comprobaba `fallo`. ShellCheck me lo dijo (SC2154) y `bash -x` también (`+ [[ '' -eq 1 ]]`); además faltaba la `u` en `set -eo pipefail`, que habría avisado sola.


## Resumen del día
- Hoy he intentado hacerlo todo por mi cuenta y las dudas las he resuelto preguntando. Identifico muy bien los errores y ya me he hecho al esqueleto y al funcionamiento de los bucles, aunque para corregirlos me valgo de mis apuntes, que creo que es algo común. Si me dieran solo la descripción de un script nuevo, pondría los interruptores primero e intentaría hacer mi propio esqueleto. Probablemente necesitaría ayuda todavía, pero me veo fuerte y quisiera intentarlo.
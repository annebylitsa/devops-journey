# Diario día 19

## Qué aprendí
- Qué es Bash, en detalle.
- Variables y asignación, espansión y el peligro del espacio, tabla de parámetros especiales.
- Scripts
- Códigos de salida
- `if`, `while`, `for` y `case`
- Qué es el ShellCheck y cómo funciona

## Práctica
- Escribí (con ayuda) cuatro sripts diferentes con funcionalidades diferentes, poniendo en práctica `if`, `for`, `while` y también `case`. El proceso ha sido complejo puesto que habían muchas cosas que no terminaba de entender. Por ejemplo, hubo un caso donde escribí `for archivo in "$carpeta"/*."$vieja"; do` y no entendía cómo es que Bash iba a entender qué es ese `archivo` si no lo he especificado en ningún lado hasta que me explicaron que para eso estaba `for`. Un caos.
- Mi script favorito fue uno donde contruí un menú interactivo donde el usuario tenía que escoger qué hacer, fue el último que hice y aunque tocaba cosas que todavía no manejaba del todo (`case`), se me dio bastante bien y me resultó divertido.

## Errores y cómo los resolví
- Primero ejecuté sin querer `echo "{$nombre}s` y me devolvió `{Ann}s` lo cual me resulta curioso porque ha tenido en cuenta la variable pero también le ha añadido las llaves.
- Tuve un error y escribí `#!bin/bash` al principio del script, por lo que al ejecutarlo me daba error `bash: ./renombrar.sh: cannot execute: required file not found`. Lo arreglé revisando la escritura porque me daba la sensación de que el fallo estaba al principio.

## Resumen del día
- Dividí el día en 2 por lo complejo que me ha resultado. Si bien se suponía que tenía que pasar 40 minutos en una tarea de construcción de script, igual me pasé hora y media o dos intentando entender lo que hacía. Considero que es importante decicarle todo el tiempo necesario a algo tan complejo y que me cuesta tanto, por lo que estoy satisfecha. Más aun sabiendo que al final he ido entendiendo lo que hacía. Tengo ganas de hacer más scripts.


# Diario día 26

## Qué aprendí
- Qué es un **informe de incidente** (*postmortem*): qué pasó, cuánto afectó, cómo se arregló, por qué pasó y qué se hace para que no se repita. Y por qué se escribe **sin culpa**: si señalar da miedo, la gente esconde los fallos, y un fallo escondido se repite.
- Que **un síntoma no es una causa ni un arreglo**: el síntoma es lo que se ve (`timed out`, un 403), la causa es por qué pasa y el arreglo es el cambio que lo resuelve.
- Que `inactive` y `disabled` son **cosas distintas** (parado ahora frente a que no arrancaría al reiniciar), y por eso `enable --now` cubre las dos.
- Que `umount` **oculta** un disco, no borra lo que tiene dentro.
- Que `healthcheck.sh` tiene límites: mide una ruta, un servicio y un puerto, y la carga de 5 minutos; no habría visto cuatro de las seis averías.
- Un **chequeo fijo de 10 órdenes** comparado con el estado «Normal» te lleva a la fila que cambió.

## Práctica
- Escribí `sorteo.sh` **sin repetir averías** (registro en `/var/tmp/sorteo-hechas.txt`, `while grep -qx`, `touch`, `wc -l <`).
- Diagnostiqué **seis averías a ciegas** y las arreglé a mano con un solo cambio (DNS, permisos de la carpeta de la web, `ufw`, disco de prueba lleno, nginx parado, dos procesos `yes`) y escribí **seis informes** en `notes/incidentes/`.
- **Cierre:** *(pendiente: pega aquí la salida de `sort -n /var/tmp/sorteo-hechas.txt | tr '\n' ' '`, el código del séptimo sorteo y el resultado de `shellcheck`, sin IPs)*.
- **Respuesta al «Hecho cuando»:** hay seis informes de incidente subidos al repo, cada uno con sus seis partes; `notes/incidentes/README.md` con el resumen y mi lista de «qué añadir al monitor».

## Errores y cómo los resolví
- Usé `rotura-5.sh --deshacer` como arreglo de la primera avería; el ciclo pide arreglar a mano con un solo cambio. Lo reconocí y en las siguientes usé la orden real.
- En el informe 4 afirmé cosas por conocer mis scripts y no por lo que mostraba la máquina; lo dejé escrito en un apartado EXTRA.

## Resumen del día
- Me ha sorprendido lo rápido que identificaba las averías y las solucionaba. También hay que decir que saber qué se podía romper y la forma rápida de arreglarlo ayudaba bastante al proceso. Pero aun así, siento que se me ha dado bien dentro de lo que cabe. Considero que, en una situación real, podría identificar la incidencia y probablemente resolverla.

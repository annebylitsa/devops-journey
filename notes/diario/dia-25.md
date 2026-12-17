# Diario día 25

## Qué aprendí
- Que diagnosticar es un **método** y no adivinar: observar (qué esperaba, qué pasa, cómo se reproduce), formular una **hipótesis**, **probar** con algo que descarte, **arreglar** cambiando una sola cosa cada vez y **documentar**.
- El método **USE** (Brendan Gregg): para cada recurso se mira la **utilización** (`df -h`, `uptime`), la **saturación** (cola de trabajo pendiente: `vmstat`, la carga frente a `nproc`) y los **errores** (`dmesg`, `journalctl`).
- Que un sistema que funcionaba deja de hacerlo porque **algo lo tocó** (un cambio de configuración, un permiso, una regla): mirar «qué cambió último» es buen primer sitio.
- Que **se prueba desde fuera**: con la regla del 80 borrada, `curl` desde `lab2` seguía dando 200 porque el tráfico local no pasa por el cortafuegos; desde otra máquina daba `timed out`. Un `timed out` es un paquete que se pierde (cortafuegos) y un `refused` es que nadie escucha.
- Que un 403 lo da nginx cuando su usuario (`www-data`) no puede leer la carpeta, y que el `error.log` guarda la historia: sigue mostrando el último error aunque ya esté arreglado.
- Piezas de Bash nuevas: `mountpoint -q` (¿hay un disco montado ahí?), `|| true` para que un comando que puede fallar no pare un script con `set -e`, `case` para elegir entre `romper` y `deshacer`, `|| { ...; exit N; }` para avisar y salir, y `$(( RANDOM % 6 + 1 ))` para un número al azar entre 1 y 6.

## Práctica
- Dejé `devops-lab2` bien con `provision.sh`, hice una *snapshot* (`antes-roturas`) y escribí **seis scripts** (`rotura-1.sh` a `rotura-6.sh`) que rompen la máquina de seis formas: un disco de prueba que se llena, nginx parado, permisos de la web mal puestos (403), el puerto 80 cerrado en `ufw`, el DNS roto y dos procesos que se comen la CPU. Cada uno se **deshace** con `--deshacer` y se puede lanzar **dos veces seguidas** sin error. Los probé cada uno con una predicción antes y con la salida «rota» y «arreglada» después.
- Monté el script `sorteo.sh` que rompe una al azar sin decir cuál y `reparar-todo.sh` las deshace todas.
- Cierre: `shellcheck rotura-*.sh` sin avisos y con código `0`. Deshice las seis y rehice la tabla de partida, que tuvo resultados iguales a excepeción del `load average` que subió un poco pero realmente es lo normal dadas las prácticas.

## Errores y cómo los resolví
- Se me olvidó la `/` al principio de `/var/tmp/...` y dio «directorio inexistente». La puse en el script.
- Escribí `unmount` en vez de `umount` y dio «comando desconocido».
- Escribí `yep` en vez de `yes` en la rotura 6 y no se lanzó ningún proceso, cómico.


## Resumen del día
- Las cosas van saliendo poco a poco y cada vez me siento más suelta con los scripts. Siento que se me van olvidando los comandos que aprendí al principio pero también soy consciente que si los sigo usando en mi día a día los afianzaré. Eso o los buscaré en internet como suele hacer la gente cuando no se acuerda de algo.
- En general, ha sido un día denso pero a la vez sencillo.
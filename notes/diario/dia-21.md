# Diario día 21

## Qué aprendí
- Qué es una copia de seguridad.
- Qué son `tar` y `gzip`, qué hace cada una y cómo se usan en conjunto.
- Las letras/opciones de `tar` (crear, extraer, listar, pasar por `gzip`, *file*, *verbose*, `-C` y el `.` al final).
- Cómo leer la línea entera de `tar`, qué significa y hace cada parte.
- Cómo crear, extraer, listar archivos con esos comandos.
- Vuelta a los *timers* y servicios, esta vez aplicados a un script que he creado yo.
- El proceso de **crear > verificar > rotar** y por qué es importante verificar antes de rotar: si rotara antes de verificar y la copia nueva fallara, habría borrado una copia buena a cambio de una mala.

## Práctica
- Creé un script que hacía copias de seguridad con valores por defecto, que se ejecutaba sin opciones en un principio. Luego compliqué el script permitiendo que quien lo ejecutara pueda poner sus propias opciones que establecí con `getopts` que son `-s ORIGEN` carpeta origen, `-o DESTINO` carpeta destino, `-k NÚMERO` el número de copias a conservar y `-h` que es el mensaje de uso. Otra cosa que añadí fue una función `registrar` que apuntaba en un registro todas las salidas del script.
- Luego, hice que el script se ejecutara sólo con `backup.service` y `backup.timer`. Al principio activé el primero sólo, con `Type=oneshot` por lo que se ejecutó una sola vez y ya. Luego activé el *timer* con `OnCalendar=minutely` para que hiciera la rotación cada minuto, todo esto con `-k 3` de modo que siempre había 3 copias en la carpeta.
- Para hacer que sea como una copia de seguridad al uso, en el apartado `[Timer]` del *timer* puse `OnCalendar=*-*-* 03:00:00` que hace que la copia se haga todos los días a las tres de la mañana, y `Persistent=true` que hace que se ejecute inmediatamente una vez encendido si, por ejemplo, el ordenador estaba apagado. También se conservan siete copias en esta versión, indicado con `-k 7`.

## Errores y cómo los resolví
- En el comando `tar -czf /tmp/prueba21/ejemplo.tar.gz -C ~/datos-prueba .` se me olvidó indicar el `.` del final y me respondió `tar: Cowardly refusing to create an empty archive`.

## Resumen del día
- Hay una cosa que se me ha atragantado y es la parte de `-C`, que tiene que indicar la carpeta origen. Me costó entender por qué ya que todo me parecía un lío, y entre eso y el `head -n -N` tenía la cabeza hecha un lío. Pero he terminado entendiéndolo eventualmente. En general, ha sido un buen día, aunque debo decir que refactorizar un script en vez de hacer uno nuevo de cero me ha parecido diabólico y un lío en general. Todavía me falta mucho por aprender de los scripts y a veces enfrentarme a cosas nuevas sin haber terminado de entender las anteriores me bloquea. Con todo, creo que sigo avanzando, y aunque pida ayuda para resolver algunas dudas no creo que me esté estancando. 

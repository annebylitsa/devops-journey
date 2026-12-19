# Incidente 6 · Uso de CPU por encima de lo normal

## 1 · Resumen
Con `uptime` se identificó una anomalía en `load averages` y se confirmó con `ps aux --sort=-%cpu` la existencia de dos procesos `yes` que acaparaban el uso de la CPU, se terminaron con `kill`. Se resolvió en menos de 30 minutos.

## 2 · Síntoma
El comando `uptime` muestra `load average: 1.10, 0.27, 0.09` lo que significa que la carga subió hace poco.

## 3 · Línea de tiempo

| Paso | Qué hice                                                                                     | Qué vi                                                                         | Qué concluí                                                                                                                |
| ---- | -------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------- |
| 1    | Ejecuté `uptime`                                                                             | `load average: 1.10, 0.27, 0.09`                                               | De normal la máquina está en `0.07`, esto implica que el 55% de los dos núcleos está en uso y que la carga subió hace poco |
| 2    | Ejecuté `ps aux --sort=-%cpu \| head -n 4`                                                   | Dos procesos que usan el `99%` de la CPU                                       | Los núcleos de la CPU están casi al máximo                                                                                 |
| 3    | Ejecuté `top` para terminar de confirmar que esos son los procesos que más gastan            | Dos procesos de comando `yes` usando la gran mayoría de la CPU                 | Hay dos procesos impidiendo el correcto funcionamiento de la máquina                                                       |
| 4    | Revisé las líneas de los procesos para asegurarme de que no eran esenciales y apunté sus PID | Ambos tienen la misma estructura y el `yes` en `COMMAND` no indica importancia | `yes` repite una letra sin fin y no sirve a ningún servicio por lo que ambos procesos deben ser terminados                 |
| 5    | Ya que el dueño de los procesos es `root`, ejecuté `sudo kill 64539` y `sudo kill 64538`     | Los comandos no devolvieron nada (buena señal)                                 | Parece que los procesos han sido eliminados                                                                                |
| 6    | Confirmé de nuevo con `top` y  `ps aux --sort=-%cpu \| head -n 4` que ya no estaban          | Las líneas de los procesos `yes` ya no estaban                                 | Los procesos han sido correctamente eliminados                                                                             |

## 4 · Causa
Dos procesos `yes` ocupaban el uso de la CPU prácticamente al completo.

## 5 · Arreglo
Confirmé la información de los procesos revisando sus líneas en `ps aux` y `top` y decidí que lo correcto era eliminarlos con `sudo kill 64539` y `sudo kill 64538`. 

## 6 · Cómo evitarlo
**Detectar**: una comprobación automatizada que revise el uso de la CPU y avise cuando se identifique una anomalía como un pico de uso o un aumento gradual pero alto. `healthcheck.sh` podría detectar una incidencia de este tipo dependiendo del momento ya que la carga de la CPU figura entre los factores que mira, solo que el valor que mira es el de 5 minutos de load averages, no el último minuto. Sin embargo, cabe destacar que mi toma de decisiones se basó en el valor del último minuto ya que se trata de un ejercicio de romper y ver qué esta roto al instante. En una situación real considero que `healthcheck.sh` sería de verdadera utilidad.
**Mitigar**: apuntar `uptime`, `ps aux --sort=-%cpu | head -n 4` y `top` para revisar y `sudo kill PID` en un runbook.
**Prevenir**: limitar cuánta CPU se pueda gastar en un proceso.


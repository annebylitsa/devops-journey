# Incidente 4 · Uso del disco alto

## 1 · Resumen
La máquina `lab2` presentaba un uso del disco del `98%` por `/dev/loop0` montado en la carpeta `/mnt/datos`, se desmontó para arreglar la incidencia. Se resolvió en menos de 30 minutos.

## 2 · Síntoma
El comando `df -h` muestra `/dev/loop0` al `98%` en `/mnt/datos` · Se reproduce ejecutando `df -h` desde `lab2`

## 3 · Línea de tiempo

| Paso | Qué hice                                                             | Qué vi                                                                     | Qué concluí                                           |
| ---- | -------------------------------------------------------------------- | -------------------------------------------------------------------------- | ----------------------------------------------------- |
| 1    | Ejecuté `df -h`                                                      | `/dev/loop0` con Use en `98%` montado en `/mnt/datos`                                   | El problema se encuentra en `/mnt/datos`       |
| 2    | Ejecuté `df -i` para ver si lo que se usaba era el espacio o inodos | El `IUse%` de `/dev/loop0` era `1%`                                         | Es el espacio                                         |
| 3    | Ejecuté `ls -lh /mnt/datos` para comprobar qué había dentro          | Carpeta `lost+found` y un archivo `relleno.bin` con tamaño de 50M                            | El archivo ocupa casi todo el disco de 64M, es lo que causa ese `98%` |
| 4    | Ejecuté `sudo umount /mnt/datos`                                     | Nada                                                                       | Comando ejecutado con éxito                           |
| 5    | Ejecuté de nuevo `ls -lh /mnt/datos` para confirmar                  | Ya no tenía nada                                                           | Se ha desmontado el disco, la carpeta está vacía porque ya no hay nada montado             |
| 6    | Volví a comprobar el disco con `df -h`                             | La fila de `/dev/loop0` ya no aparecía ni había nada más que acaparase el uso del disco | El problema se ha solventado                                  |


## 4 · Causa
El disco de 64 MB montado en `/mnt/datos` contenía un `relleno.bin` de 50 MB que lo dejaba al `98%`.

## 5 · Arreglo
Tras revisar lo que contenía la carpeta `mnt/datos` y confirmar que no era nada esencial para la máquina, ejecuté `sudo umount /mnt/datos` para ocultar `/dev/loop0`. Al desmontarlo, el disco dejó deaparecer en `df -h`.

## 6 · Cómo evitarlo
**Detectar**: una comrpobación periódica (cron o timer) que mire todos los discos montados y avise si alguno pasa del umbral. `healthcheck.sh` no habría detectado esta incidencia ya que sólo mide una ruta.
**Mitigar**: apuntar el orden de comandos `df -h` → `df -i` → `ls -lh` → `findmnt` en un runbook.
**Prevenir**: limitar quién puede montar discos (solo con `sudo`) y que los montajes previstos queden documentados. De este modo, un montaje que no esté en la lista se puede identificar rápidamente como una anomalía.

## EXTRA

Dado que es un incidente que se ha causado con un script que yo misma monté, sabía qué debía hacer. Sin embargo, lo ideal habría sido ejecutar `findmnt /mnt/datos` después de identificar con `df -h` que el problema se encuentra allí. Hecho eso, debería ver con `losetup -a` qué hay detrás de `loop0`, que en mi caso era `/var/tmp/disco-roto.img`.

En una situación real, si me encontrase con algo así mi decisión sería arreglar esto de raíz y eliminar el problema con `sudo rm /mnt/datos/relleno.bin`, pero en la práctica me he guiado por la lógica detrás de los script de rotura que monté en un principio.

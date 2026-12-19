# Incidente 5 · Nginx parado

## 1 · Resumen
El servicio de `nginx` estaba parado y deshabilitado, se volvió a activar. Se resolvió en menos de 30 minutos.

## 2 · Síntoma
El comando `systemctl is-active nginx` devuelve `inactive` y `systemctl is-enabled nginx` devuelve `disabled`

## 3 · Línea de tiempo

| Paso | Qué hice                                                                                                                                      | Qué vi                                                           | Qué concluí                                                             |
| ---- | --------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------- | ----------------------------------------------------------------------- |
| 1    | Ejecuté `systemctl is-active nginx`                                                                                                           | `inactive`                                                       | Nginx está inactivo                                                     |
| 2    | Ejecuté `systemctl is-enabled nginx` para confirmar si también estaba deshabilitado                                                           | `disabled`                                                       | Nginx está también deshabilitado, no arrancaría al reiniciar la máquina |
| 3    | Ejecuté `systemctl status nginx \| tail -n 4` para ver sus últimos log                                                                        | Las tres últimas líneas indican que el servicio ha sido detenido | Confirmé que nginx está apagado                                         |
| 4    | Ejecuté `sudo systemctl enable --now nginx` para cubrir las dos cosas, activar nginx y habilitarlo para que se inicie siempre con loa máquina | Nginx se activó                                                  | Nginx volvió a activarse                                                |
| 5    | Para confirmar, volví a lanzar `systemctl is-active nginx` y `systemctl is-enabled nginx`                                                     | `active` y `enabled`                                             | Nginx funciona                                                          |


## 4 · Causa
El servicio de `nginx` ha sido detenido y deshabilitado.

## 5 · Arreglo
Ejecuté el comando `sudo systemctl enable --now nginx` para ponerlo de nuevo en funcionamiento.

## 6 · Cómo evitarlo
**Detectar**: una comprobación rutinaria automatizada de servicios instalados y su estado nos podría indicar si alguno ha sido detenido. Este tipo de incidencia se puede detectar con `healthcheck.sh -s nginx -p 80`, pero para eso debemos saber previamente qué servicio indicar (con los valores por defecto `-s ssh -p 22` no la habría visto).
**Mitigar**: apuntar comprobar nginx con `systemctl is-active nginx` y `systemctl is-enabled nginx`, y `sudo systemctl enable --now nginx` para activar y habilitar el servicio en un runbook.
**Prevenir**: limitar quién puede desactivar los servicios de la máquina y que acciones como esta queden documentadas y avisadas.

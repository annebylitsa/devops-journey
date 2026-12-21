# Incidente 1 · La VM no resolvía los nombres

## 1 · Resumen
La máquina `lab2` dejó de resolver nombres porque su servidor DNS apuntaba a una dirección que no contesta, se restauró la configuración. · Lo resolví en menos de 30  minutos.

## 2 · Síntoma
Esperaba que la máquina resolviera los nombres · Tras un rato de silencio no devolvía nada · Se reproduce ejecutando `getent ahosts example.com` desde `lab2`

## 3 · Línea de tiempo

| Paso | Qué hice                                                                  | Qué vi                                                      | Qué concluí                                                 |
| ---- | ------------------------------------------------------------------------- | ----------------------------------------------------------- | ----------------------------------------------------------- |
| 1    | Ejecuté `getent ahosts example.com \| head -n 2` para asegurarme          | No devolvió nada                                            | No se resuelven los nombres, tiene que ser problema del DNS |
| 2    | Ejecute `resolvectl status` para ver qué servidor DNS tenía la máquina    | `Current DNS Server: 192.0.2.1`<br>`DNS Servers: 192.0.2.1` | Ha cambiado el servidor DNS                                 |
| 3    | Ejecuté `sudo ./rotura-5.sh --deshacer` para deshacer el cambio de la DNS | `Rotura 5 aplicada` y salida<br>`0`                         | Que el servidor DNS ha sido revertido al que toca           |
| 4    | Para comprobar que era así volví a ejecutar `resolvectl status`           | `DNS Servers: Servidores DNS de mi proveedor`                    | El cambio de DNS se llevó a cambio con éxito                      |
| 5    | Ejecuté `getent ahosts example.com \| head -n 2` para confirmar           | Resolvía los nombres                    | El arreglo se llevó a cambio con éxito                      |

## 4 · Causa
El problema yacía en que el servidor DNS de la máquina fue cambiado sin dejar cosntancia de ello. Con `resolvectl status` se determinó que el servidor DNS era `192.0.2.1`, una dirección que no existe. Por esta razón, al ejecutar `getent ahosts example.com` la máquina no devolvía nada. 

## 5 · Arreglo
Ejecuté `sudo ./rotura-5.sh --deshacer` para revertir el cambio. Sin embargo, este no ha sido el arreglo que se buscaba en el incidente (aunque hizo su trabajo). Lo ideal habría sido ejecutar `resolvectl revert ens18`. Luego, con `resolvectl status` comprobé que el servidor había sido cambiado y para asegurarme de que el incidente estaba resuelto ejecuté `getent ahosts example.com | head -n 2`, confirmando que ahora sí resolvía los nombres.

## 6 · Cómo evitarlo
**Detectar**: un chequeo que resuelva un nombre conocida y avise si falla. `healthcheck.sh` no la habría visto, sólo mira: disco, memoria, carga, un servicio y un puerto, así que haría falta anadirle ese chequeo.
**Mitigar**: apuntar `resolvectl revert ens18` en un runbook.
**Prevenir**: limitar quien puede cambiar el DNS de la máquina y que acciones como esta queden documentadas y avisadas.

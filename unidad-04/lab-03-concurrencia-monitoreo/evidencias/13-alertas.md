# Alerta de conexiones y alerta propia

| Prueba | Salida | Codigo |
| --- | --- | --- |
| Conexiones normal | OK 1 de 100 conexiones en uso (umbral 80 %) | 0 |
| Conexiones forzada | ALERTA 1 de 100 conexiones en uso (umbral 1 %) | 3 |
| Filas muertas despues | OK 0 filas muertas para 1000000 vivas (umbral 20 %) | 0 |
| Filas muertas antes | ALERTA 150018 filas muertas para 1000000 vivas (umbral 1 %) | 3 |

La alerta propia compara las filas muertas con las vivas en pedidos. El umbral normal es 20 %. Para probar el aviso use 1 % antes de limpiar la tabla. Despues del mantenimiento probe el valor normal. El codigo 3 viene de la excepcion prevista en psql. Otro error requiere revisar la bitacora.



![captura](imagenes/act6.png)
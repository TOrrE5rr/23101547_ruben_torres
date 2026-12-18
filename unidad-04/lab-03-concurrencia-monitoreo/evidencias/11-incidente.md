# Diagnostico de un incidente

## Como diagnostique el incidente y como lo repetiria?

- Ubicar el sintoma. El reporte no terminaba.

- Identificar la operacion. En PostgreSQL ubique reporte_lento con PID 5344. En MongoDB encontre la operacion 797 en comercial_desempeno.pedidos con 2 s de ejecucion y plan COLLSCAN.

- Revisar la causa. pg_sleep esperaba 30 segundos. En MongoDB la condicion con $where agregaba una espera por cada documento revisado.

- Cancelar solo la operacion identificada. Use pg_cancel_backend para cancelar la consulta y db.killOp con el opid que devolvio db.currentOp en esta ejecucion.

- Comprobar el resultado. La consulta de PostgreSQL termino con 57014 y pude consultar el mismo PID. En MongoDB confirme la interrupcion y volvi a consultar las operaciones activas. El opid ya no estaba.

## Que informacion adicional dejarias registrada antes de cancelar una operacion ajena?

Anotaria la hora, el usuario, el equipo de origen, la aplicacion, la duracion, el identificador, los bloqueos y el impacto. Revisaria con el responsable si cancelar afecta una tarea importante y guardaria la consulta sin datos sensibles.


![captura](imagenes/act4.png)
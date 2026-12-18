# Programacion en Windows

Deje documentado el mantenimiento diario a las 02:30 y el chequeo de conexiones cada cinco minutos. Si una alerta devuelve error, la tarea lo anota en alertas_pendientes.log. El responsable de guardia revisaria ese archivo y el historial de la tarea. El envio de avisos por correo queda fuera de esta prueba.

Los comandos estan en tarea-windows.txt. Se documento la programacion sin registrar tareas permanentes. El servidor de destino debe estar disponible en el horario acordado.

## Que tarea programarias justo despues de la carga nocturna de pedidos del LAB-01 (Actividad 10)?

Programaria VACUUM con ANALYZE en pedidos y clientes. Me interesa que las estadisticas ya reflejen la carga cuando entren los usuarios.

## Por que el script de alerta escribe en un archivo de bitacora ademas de devolver un codigo de salida?

El codigo indica si fallo esa ejecucion. La bitacora me deja revisar a que hora empezo el problema, cuantas veces se repitio y que valor disparo el aviso.

## Que riesgo tiene programar VACUUM en horario de maxima actividad?

La limpieza puede competir por disco y CPU con los pedidos que se estan registrando. La moveria a una hora de poca actividad y vigilaria la duracion.

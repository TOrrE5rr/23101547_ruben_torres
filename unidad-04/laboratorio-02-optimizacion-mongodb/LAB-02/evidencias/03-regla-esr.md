# Regla ESR

El filtro de cobranza selecciona pedidos pendientes de al menos 3000 MXN. ERS coloca total antes de fecha. ESR coloca fecha antes de total. La guia usa hint para comparar ambos y despues retira ers.

## ¿Por que ESR puede examinar mas llaves y aun asi ser mas rapido?

Al recorrer los pendientes por fecha, ESR comprueba el total en el indice y evita ordenar el resultado. La ventaja depende del costo de ordenar frente al de leer las llaves adicionales.

## ¿Que riesgo tiene una etapa SORT en memoria cuando el resultado es muy grande?

Puede agotar la memoria asignada al ordenamiento. Si se permite usar disco se generan archivos temporales. Si se supera el limite y el disco esta deshabilitado, la consulta puede fallar.





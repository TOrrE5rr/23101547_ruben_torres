# Cache de WiredTiger

La salida de serverStatus muestra el limite, el espacio ocupado y las paginas que han entrado a la cache desde el arranque del servidor. En el LAB-01 shared_buffers tenia 128 MB. PostgreSQL muestra hit y read por consulta. Los contadores de WiredTiger describen el servidor completo.

## ¿Que riesgo de memoria corren dos servidores con la configuracion por omision en la misma maquina?

Las caches, las conexiones y las operaciones simultaneas compiten por la RAM. Si se agota, el sistema puede paginar a disco y aumentar el tiempo de respuesta.


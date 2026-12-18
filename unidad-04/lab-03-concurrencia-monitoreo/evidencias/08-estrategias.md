# Menos conflictos

Con lock_timeout de un segundo, la actualizacion del pedido 20 termino con 55P03. La aplicacion puede avisar al usuario y decidir si reintenta. Despues confirme la transaccion que retenia la fila.

Con SKIP LOCKED la primera sesion tomo 26, 29, 33. La segunda tomo 62, 85, 106. Los seis pedidos fueron distintos. Sirve para repartir una cola de trabajo. Un reporte completo podria omitir filas si se hiciera asi.

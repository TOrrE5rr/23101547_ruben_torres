##  ¿Que limitacion tiene la paginacion por llave para saltar a la pagina 1000?
El numero de pagina por si solo no indica donde empezar. Para saltar directamente a la pagina 1000, se necesita conocer la llave de la ultima fila de la pagina 999.

## ¿Que columnas usarias como llave si la fecha puede repetirse?
Usaria la llave compuesta (fecha, id). La fecha ordena los pedidos y el id desempata los que tienen la misma fecha. Para continuar, se guardan ambos valores del ultimo pedido mostrado.
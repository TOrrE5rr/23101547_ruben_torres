## ¿Que estrategia aplicarias con los indices durante la carga nocturna y que riesgo tiene?

Quitaria temporalmente los indices secundarios que solo sirven para busquedas, cargaria los 2 millones de pedidos y despues recrearia esos indices. Mantendria la llave primaria y los indices unicos para evitar duplicados.

El riesgo es que las consultas sean mas lentas mientras faltan los indices y que su reconstruccion tarde mas que la ventana de carga.
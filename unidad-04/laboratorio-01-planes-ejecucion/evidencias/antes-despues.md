| Consulta | Antes (ms) | Correccion | Despues (ms) | Paginas leidas antes / despues | Costo de la correccion |
|----------|------------|------------|--------------|--------------------------------|------------------------|
| Pedidos de 2025 de un cliente | 1703.080 | Indice (cliente_id, fecha) | 0.268 | 10310 / 12 | 30 MB de espacio y costo de escritura |
| Pedidos de un dia | 680.779 | Reescritura por rango | 1.695 | 10310 / 8 | Sin costo adicional |
| Busqueda por correo | 37.783 | Indice lower(correo) | 0.268 | 795 / 4 | 2456 kB de espacio y costo de escritura |
| Pagina 25 001 | 247.464 | Paginacion por llave | 0.120 | 6524 / 7 | Cambio en la aplicacion |
| Pedidos pendientes | 901.212 | Indice estado | 7.509 | 10310 / 21 | 6904 kB de espacio y costo de escritura |
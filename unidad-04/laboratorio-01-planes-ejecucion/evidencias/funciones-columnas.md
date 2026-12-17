##  ¿Que otra condicion frecuente aplica una funcion a una columna indexada?

Para buscar los pedidos de 2025, una aplicacion puede usar EXTRACT(YEAR FROM fecha) = 2025. Esta condicion extrae el año de la columna indexada fecha

##  ¿Por que la consulta por rango devuelve las mismas filas que date(fecha)?
El rango incluye el 15 de marzo de 2025 desde las 00:00 y excluye el 16 de marzo desde las 00:00. Por eso abarca todas las horas del dia 15, igual que date(fecha), incluso si hay fracciones de segundo.
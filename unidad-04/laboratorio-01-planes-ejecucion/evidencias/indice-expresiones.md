##  ¿Se podria registrar Maria.Garcia@example.test? ¿Que indice evitaria el duplicado?

Si. El indice actual distingue entre mayusculas y minusculas. Para impedir el duplicado, se debe crear un indice unico sobre el correo convertido a minusculas:

## ¿Por que no hace falta crear un indice sobre pedidos.id?

Porque pedidos.id es la llave primaria y PostgreSQL ya crea un indice unico sobre esa columna.
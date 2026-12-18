
## ¿Que motor decidio mejor sin ayuda en comparacion con el LAB-01 y por que?

En el ejemplo de la guia, PostgreSQL aprovecho las estadisticas para recorrer la tabla al contar entregados. En mi LAB-01 eligio Parallel Index Only Scan con cero accesos a la tabla. Aqui los cuatro planes de MongoDB se fuerzan con hint. Estas mediciones comparan alternativas y por si solas no demuestran cual elegiria MongoDB sin ayuda.

## ¿Que harias si una pantalla consulta los pedidos entregados de un cliente?

Filtraria por cliente y estado. Si los resultados se ordenan del mas reciente al mas antiguo, evaluaria un indice por cliente.id, estado y fecha descendente.



![Resultado de la actividad](capturas/04-selectividad.png)



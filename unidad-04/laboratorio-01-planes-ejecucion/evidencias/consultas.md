## ¿Por que una consulta que tarda menos de 1 ms en el servidor puede hacer lenta una pagina web?

El tiempo del servidor solo mide una parte de la espera. Si la pagina hace una consulta por cada uno de los 200 clientes, se acumula el tiempo de 200 viajes de ida y vuelta por la red. Pedir todos los nombres en una sola consulta reduce esos viajes a uno.
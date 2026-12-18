# Cercania de sucursales

La primera consulta con $near requiere un indice espacial y produce el error previsto en la guia. El indice ubicacion_2dsphere permite calcular la distancia con $geoNear.

## ¿Que sucursal esta mas cerca del cliente ubicado en -107.62, 24.78?

Para las coordenadas del dataset, la sucursal mas cercana es Navolato a 7.8 km.

## ¿Por que la longitud va antes que la latitud en GeoJSON? ¿Que pasaria al invertirlas?

GeoJSON usa primero el eje horizontal y despues el vertical. Al invertir el punto, la latitud seria -107.62, fuera del intervalo permitido de -90 a 90 grados.



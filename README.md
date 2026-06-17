# outer-joins-ministore

Auditoría del catálogo de productos y el historial de ventas de MiniStore usando `LEFT JOIN`, `RIGHT JOIN` y `FULL OUTER JOIN`, para detectar productos sin ventas y ventas con productos inexistentes en el catálogo.

## ¿Por qué usaste LEFT JOIN para la Consulta 1 y no INNER JOIN?

La pregunta de negocio es "¿qué productos nunca fueron vendidos?", y para responderla necesito ver **todos** los productos del catálogo, tengan ventas o no. Si usara `INNER JOIN`, la consulta solo devolvería los productos que sí tienen al menos una coincidencia en `ventas`, descartando directamente del resultado a los productos sin ventas — que son justamente los que quiero detectar. En este caso, `Hub USB-C 7p` (producto_id 108) y `Parlante Bluetooth` (producto_id 109) desaparecerían por completo del resultado con un `INNER JOIN`, cuando en realidad es información clave para el equipo de operaciones (productos que tal vez convenga discontinuar o promocionar).

## ¿Por qué usaste RIGHT JOIN para la Consulta 2? ¿Qué tabla está a la izquierda y cuál a la derecha?

En mi consulta, `productos` está a la izquierda (en el `FROM`) y `ventas` está a la derecha (en el `RIGHT JOIN`). Usé `RIGHT JOIN` porque la prioridad de esta pregunta es preservar **todas las filas de ventas**, incluso aquellas cuyo `producto_id` no exista en el catálogo. Si hubiera usado `INNER JOIN`, la venta con `producto_id = 999` simplemente no aparecería en el resultado, ocultando un error de carga de datos real. El `RIGHT JOIN` me asegura que esa fila de `ventas` se mantenga visible aunque no tenga producto asociado.

## ¿Qué representan los valores NULL en cada resultado?

En la Consulta 1, un `venta_id` en `NULL` significa que ese producto del catálogo nunca apareció en ninguna venta. Por ejemplo, en la fila del `Parlante Bluetooth` (producto_id 109), `venta_id` es `NULL` porque ese producto no tiene ninguna transacción registrada en la tabla `ventas` — es decir, nunca se vendió.

En la Consulta 2, un `producto_id` de la tabla `productos` en `NULL` significa que esa venta hace referencia a un producto que no existe en el catálogo. Es el caso de la venta con `venta_id = 10`, que registra `producto_id = 999`: como ese ID no existe en `productos`, todas sus columnas (nombre, categoría) aparecen en `NULL`. Esto es una señal de un posible error de carga de datos o de un producto que fue eliminado del catálogo sin actualizar las ventas históricas.

## ¿Cuándo usarías FULL OUTER JOIN en un caso real de negocio?

Usaría `FULL OUTER JOIN` cuando necesito hacer una auditoría completa de integridad entre dos tablas relacionadas, sin asumir de antemano cuál de las dos tiene los datos "incompletos". En este ejercicio, la Consulta 3 sirve exactamente para eso: en una sola vista, muestra tanto los productos sin ventas como las ventas sin producto válido, algo que ni el `LEFT JOIN` ni el `RIGHT JOIN` por separado podrían mostrar juntos. En un caso real, lo usaría por ejemplo al migrar datos entre sistemas, al validar que un proceso de carga (ETL) no generó registros huérfanos en ninguna de las dos direcciones, o al conciliar dos fuentes de datos que deberían estar sincronizadas (como un catálogo de productos y un sistema de ventas que se actualizan de forma independiente).

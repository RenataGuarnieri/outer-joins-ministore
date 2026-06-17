-- ══════════════════════════════════════════
-- MiniStore — Soluciones con Outer JOINs
-- Autor: Renata Guarnieri
-- Fecha: 17/06/2026
-- ══════════════════════════════════════════

-- ── CONSULTA 1: LEFT JOIN ─────────────────
-- Pregunta de negocio: ¿Qué productos del catálogo nunca fueron vendidos?
-- Mostrá todos los productos y sus ventas asociadas.
-- Los productos sin ventas aparecerán con NULL en las columnas de ventas.

SELECT
    p.producto_id,
    p.nombre,
    p.categoria,
    v.venta_id,
    v.cantidad,
    v.fecha_venta
FROM productos p
LEFT JOIN ventas v ON p.producto_id = v.producto_id
ORDER BY p.producto_id;

-- Versión filtrada: aísla únicamente los productos que nunca se vendieron
-- (los 2 con venta_id NULL: Hub USB-C 7p y Parlante Bluetooth)
SELECT
    p.producto_id,
    p.nombre,
    p.categoria,
    p.precio
FROM productos p
LEFT JOIN ventas v ON p.producto_id = v.producto_id
WHERE v.venta_id IS NULL;


-- ── CONSULTA 2: RIGHT JOIN ────────────────
-- Pregunta de negocio: ¿Existen ventas registradas con productos
-- que no figuran en nuestro catálogo? (posible error de carga de datos)
-- Los registros huérfanos aparecerán con NULL en las columnas de productos.

SELECT
    v.venta_id,
    v.producto_id,
    v.cliente_id,
    v.cantidad,
    v.fecha_venta,
    p.nombre,
    p.categoria
FROM productos p
RIGHT JOIN ventas v ON p.producto_id = v.producto_id
ORDER BY v.venta_id;

-- Versión filtrada: aísla únicamente las ventas huérfanas
-- (la venta_id = 10, con producto_id = 999 inexistente en el catálogo)
SELECT
    v.venta_id,
    v.producto_id,
    v.cliente_id,
    v.cantidad,
    v.fecha_venta
FROM productos p
RIGHT JOIN ventas v ON p.producto_id = v.producto_id
WHERE p.producto_id IS NULL;


-- ── CONSULTA 3: FULL OUTER JOIN ───────────
-- Pregunta de negocio: Vista completa de auditoría que muestre
-- todos los productos y todas las ventas sin perder ninguna fila,
-- identificando tanto productos sin ventas como ventas sin producto.

SELECT
    p.producto_id,
    p.nombre,
    p.categoria,
    v.venta_id,
    v.producto_id AS producto_id_venta,
    v.cliente_id,
    v.cantidad,
    v.fecha_venta
FROM productos p
FULL OUTER JOIN ventas v ON p.producto_id = v.producto_id
ORDER BY p.producto_id, v.venta_id;

-- Nota de compatibilidad: FULL OUTER JOIN funciona nativamente en PostgreSQL y
-- SQL Server, pero MySQL no lo soporta. Para simularlo en MySQL:
--
-- SELECT ... FROM productos p LEFT JOIN ventas v ON p.producto_id = v.producto_id
-- UNION
-- SELECT ... FROM productos p RIGHT JOIN ventas v ON p.producto_id = v.producto_id;

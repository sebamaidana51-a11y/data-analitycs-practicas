-- RetailPro | Pre-entrega 5: Consultas con JOINs para el proyecto
-- Cruzando tablas para enriquecer el análisis
-- SQL Server | Base Ventas_Tech_DB
--  Módulo 3 actualizado con la tabla regiones y con clientes y productos sin ventas.

USE Ventas_Tech_DB;
GO


-- === Consulta 1: Vista base del proyecto (INNER JOIN) ===
-- Propósito: armar en una sola consulta la vista enriquecida de ventas que va a
-- ser la fuente principal del dashboard en Power BI.


SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad,
    r.nombre_region,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas AS v
INNER JOIN clientes   AS c   ON v.id_cliente   = c.id_cliente
INNER JOIN regiones   AS r   ON c.id_region    = r.id_region
INNER JOIN productos  AS p   ON v.id_producto  = p.id_producto
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;

-- Hallazgo: las 10 ventas cruzan sin perder filas y suman 6.444,00. La región Pampeana
-- concentra 3.834,00 (59,5%), seguida por NOA con 2.100,00 y Cuyo con 510,00.


-- === Consulta 2: Clientes sin ventas (LEFT JOIN) ===
-- Propósito: detectar clientes registrados que nunca compraron.

SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.fecha_registro;

-- Hallazgo: 2 de los 7 clientes registrados nunca compraron (Sofía Díaz y Julián Ortiz).
-- Los dos se registraron en la segunda quincena de marzo.


-- === Consulta 3: Productos sin ventas (LEFT JOIN) ===
-- Propósito: identificar artículos del catálogo sin movimiento, para que el área
-- de producto revise su precio, su exhibición o si conviene mantenerlos.

SELECT
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM productos AS p
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas AS v ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL
ORDER BY p.precio DESC;

-- Hallazgo: 2 de los 8 productos del catálogo no tienen ventas (Webcam Full HD y Pendrive 128GB).
-- Son los dos más baratos del catálogo; producto debería revisar si se están mostrando o si conviene ofrecerlos como complemento de otras compras.


-- === Consulta 4: Consolidado por período (UNION ALL) ===
-- Propósito: comparar la facturación de dos períodos de marzo de 2024.
-- La columna canal no existe en las tablas: se crea como texto fijo en cada SELECT.
-- Criterio: todas las ventas son de marzo de 2024, así que se separan en
-- ventas del 1 al 10 de marzo y ventas del 11 de marzo en adelante.

SELECT
    canal,
    COUNT(*)   AS cantidad_ventas,
    SUM(total) AS total_canal
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Del 1 al 10 de marzo' AS canal
    FROM ventas
    WHERE fecha_venta >= '2024-03-01' AND fecha_venta < '2024-03-11'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Desde el 11 de marzo' AS canal
    FROM ventas
    WHERE fecha_venta >= '2024-03-11' AND fecha_venta < '2024-04-01'
) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC;

-- Hallazgo: los dos períodos tienen 5 ventas cada uno, pero del 1 al 10 de marzo se facturaron
-- 3.620,00 (56,2%) contra 2.824,00 desde el 11; la diferencia viene de la venta de 2 laptops del día 5.

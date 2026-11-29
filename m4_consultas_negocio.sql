-- RetailPro | Pre-entrega 4: Consultas SQL de negocio
-- SQL Server | Base cargada en el Módulo 3


USE Ventas_Tech_DB;
GO

SELECT * FROM categorias; 
SELECT * FROM clientes;  
SELECT * FROM productos;   
SELECT * FROM ventas;  

-- === Consulta 1. RESUMEN EJECUTIVO MENSUAL ===
-- Total facturado, cantidad de pedidos y ticket promedio, agrupados por mes.

SELECT
YEAR(fecha_venta) AS anio,
MONTH(fecha_venta) AS mes,
SUM(cantidad * precio_unitario) AS total_facturado,
COUNT(*) AS cantidad_pedidos,
CAST(AVG(cantidad * precio_unitario) AS DECIMAL(19, 2)) AS ticket_promedio
FROM ventas
GROUP BY YEAR(fecha_venta), MONTH(fecha_venta)
ORDER BY anio, mes;


-- === Consulta 2. RANKING DE PRODUCTOS ===
-- 5 Productos con mayor facturación

SELECT TOP 5
id_producto,
SUM(cantidad) AS unidades_vendidas,
SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
WHERE id_producto IS NOT NULL
GROUP BY id_producto
ORDER BY total_facturado DESC, id_producto ASC;

-- === Consulta 3. CLIENTES RECURRENTES ===
-- Clientes con más de un pedido

SELECT
id_cliente,
COUNT(*) AS cantidad_pedidos,
SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
WHERE id_cliente IS NOT NULL
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY cantidad_pedidos DESC, id_cliente ASC;

-- onsulta 4. PRODUCTOS POR ENCIMA/DEBAJO DEL PROMERIO ===
-- La CTE devuelve un total por producto. La subconsulta promedia esos totales.

;WITH facturacion_por_producto AS (
SELECT
    id_producto,
    SUM(cantidad * precio_unitario) AS total_facturado
 FROM ventas
 WHERE id_producto IS NOT NULL
 GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
CASE
    WHEN total_facturado > (SELECT AVG(total_facturado) FROM facturacion_por_producto)
    THEN N'Por encima'
    WHEN total_facturado < (SELECT AVG(total_facturado) FROM facturacion_por_producto)
    THEN N'Por debajo'
    ELSE N'Igual al promedio'
    END AS posicion_frente_al_promedio
FROM facturacion_por_producto
ORDER BY total_facturado DESC, id_producto ASC;


-- === BLOQUE DE CIERRE ===
-- Hallazgos con los datos del Módulo 3
-- 1. En marzo de 2024 se facturaron 6.444,00 en 10 pedidos, con un ticket promedio de 644,40.
-- 2. El producto 1 lideró con 3 unidades vendidas y 3.600,00 facturados, el 55,87% del total mensual.
-- 3. Solo los productos 1 y 3 superaron el promedio de facturación por producto, que fue de 1.074,00.

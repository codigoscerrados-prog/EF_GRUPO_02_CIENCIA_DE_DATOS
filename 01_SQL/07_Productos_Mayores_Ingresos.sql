/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 07_Productos_Mayores_Ingresos.sql
==================================================
*/

USE AdventureWorks_BI;
GO

SELECT TOP 10
    ID_Producto,
    Producto,

    SUM(Cantidad) AS UnidadesVendidas,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos,

    CAST(
        SUM(ImporteVenta) * 1.0 /
        NULLIF(SUM(Cantidad), 0)
        AS DECIMAL(18,2)
    ) AS IngresoPorUnidad

FROM dbo.VentasAnaliticas

GROUP BY ID_Producto, Producto

ORDER BY Ingresos DESC;
GO

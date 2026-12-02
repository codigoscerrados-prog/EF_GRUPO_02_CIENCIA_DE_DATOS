/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 06_Productos_Mas_Vendidos.sql
==================================================
*/

USE AdventureWorks_BI;
GO

SELECT TOP 10
    ID_Producto,
    Producto,

    SUM(Cantidad) AS UnidadesVendidas,

    COUNT(DISTINCT ID_Pedido) AS NumeroPedidos,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos

FROM dbo.VentasAnaliticas

GROUP BY ID_Producto, Producto

ORDER BY
    UnidadesVendidas DESC,
    Ingresos DESC;
GO

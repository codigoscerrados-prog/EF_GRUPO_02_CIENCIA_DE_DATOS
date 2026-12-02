/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 10_Canales_Venta.sql
==================================================
*/

USE AdventureWorks_BI;
GO

SELECT
    CanalVenta,

    COUNT(DISTINCT ID_Pedido) AS Pedidos,

    COUNT(DISTINCT ID_Cliente) AS Clientes,

    SUM(Cantidad) AS Unidades,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos,

    CAST(
        SUM(ImporteVenta) * 1.0 /
        NULLIF(COUNT(DISTINCT ID_Pedido), 0)
        AS DECIMAL(18,2)
    ) AS TicketPromedio

FROM dbo.VentasAnaliticas

GROUP BY CanalVenta

ORDER BY Ingresos DESC;
GO

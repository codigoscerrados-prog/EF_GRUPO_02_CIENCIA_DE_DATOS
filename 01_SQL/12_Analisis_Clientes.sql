/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 12_Analisis_Clientes.sql
==================================================
*/

USE AdventureWorks_BI;
GO

SELECT TOP 15
    ID_Cliente,
    TipoCliente,

    COUNT(DISTINCT ID_Pedido) AS Pedidos,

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

GROUP BY ID_Cliente, TipoCliente

ORDER BY Ingresos DESC;
GO

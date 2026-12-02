/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 05_Indicadores_Generales.sql
==================================================
*/

USE AdventureWorks_BI;
GO

SELECT
    COUNT(DISTINCT ID_Pedido) AS TotalPedidos,
    COUNT(DISTINCT ID_Cliente) AS TotalClientes,
    COUNT(DISTINCT ID_Producto) AS ProductosVendidos,

    SUM(Cantidad) AS UnidadesVendidas,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS IngresosTotales,

    CAST(
        SUM(ImporteVenta) * 1.0 /
        NULLIF(COUNT(DISTINCT ID_Pedido), 0)
        AS DECIMAL(18,2)
    ) AS TicketPromedio,

    CAST(
        SUM(Cantidad) * 1.0 /
        NULLIF(COUNT(DISTINCT ID_Pedido), 0)
        AS DECIMAL(18,2)
    ) AS UnidadesPorPedido

FROM dbo.VentasAnaliticas;
GO

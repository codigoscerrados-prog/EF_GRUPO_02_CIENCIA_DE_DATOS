/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 14_Estadisticas_Descriptivas.sql
==================================================
*/

USE AdventureWorks_BI;
GO

-- Estadísticas del ticket por pedido
WITH Tickets AS (
    SELECT
        ID_Pedido,

        CAST(
            SUM(ImporteVenta) AS FLOAT
        ) AS Ticket

    FROM dbo.VentasAnaliticas

    GROUP BY ID_Pedido
)

SELECT
    COUNT(*) AS TotalPedidos,

    ROUND(AVG(Ticket), 2) AS Media,

    ROUND(STDEV(Ticket), 2)
        AS DesviacionEstandar,

    ROUND(VAR(Ticket), 2)
        AS Varianza,

    ROUND(MIN(Ticket), 2)
        AS Minimo,

    ROUND(MAX(Ticket), 2)
        AS Maximo,

    ROUND(MAX(Ticket) - MIN(Ticket), 2)
        AS Rango

FROM Tickets;
GO

-- Mediana del ticket
WITH Tickets AS (
    SELECT
        ID_Pedido,

        CAST(
            SUM(ImporteVenta) AS FLOAT
        ) AS Ticket

    FROM dbo.VentasAnaliticas

    GROUP BY ID_Pedido
)

SELECT DISTINCT
    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY Ticket) OVER (),
        2
    ) AS MedianaTicket

FROM Tickets;
GO

-- Moda de cantidad por línea de venta
SELECT TOP 1
    Cantidad AS ModaCantidad,
    COUNT(*) AS Frecuencia

FROM dbo.VentasAnaliticas

GROUP BY Cantidad

ORDER BY Frecuencia DESC, Cantidad;
GO

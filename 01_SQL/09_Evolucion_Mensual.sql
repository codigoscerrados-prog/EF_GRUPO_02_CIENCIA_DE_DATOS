/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 09_Evolucion_Mensual.sql
==================================================
*/

USE AdventureWorks_BI;
GO

SELECT
    Anio,
    Mes,

    COUNT(DISTINCT ID_Pedido) AS Pedidos,

    SUM(Cantidad) AS Unidades,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos

FROM dbo.VentasAnaliticas

GROUP BY Anio, Mes

ORDER BY Anio, Mes;
GO

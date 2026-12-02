/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 15_Analisis_Pareto.sql
==================================================
*/

USE AdventureWorks_BI;
GO

WITH VentasProducto AS (
    SELECT
        ID_Producto,
        Producto,

        SUM(ImporteVenta) AS Ingresos

    FROM dbo.VentasAnaliticas

    GROUP BY ID_Producto, Producto
),

Pareto AS (
    SELECT
        ID_Producto,
        Producto,
        Ingresos,

        SUM(Ingresos) OVER (
            ORDER BY Ingresos DESC, ID_Producto
            ROWS UNBOUNDED PRECEDING
        ) AS IngresosAcumulados,

        SUM(Ingresos) OVER ()
            AS IngresosTotales

    FROM VentasProducto
)

SELECT
    ID_Producto,
    Producto,

    CAST(
        Ingresos AS DECIMAL(18,2)
    ) AS Ingresos,

    CAST(
        Ingresos * 100.0 /
        NULLIF(IngresosTotales, 0)
        AS DECIMAL(10,2)
    ) AS ParticipacionPorcentaje,

    CAST(
        IngresosAcumulados * 100.0 /
        NULLIF(IngresosTotales, 0)
        AS DECIMAL(10,2)
    ) AS PorcentajeAcumulado

FROM Pareto

ORDER BY Ingresos DESC, ID_Producto;
GO

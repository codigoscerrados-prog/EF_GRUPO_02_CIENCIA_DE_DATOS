/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 13_Analisis_Descuentos.sql
==================================================
*/

USE AdventureWorks_BI;
GO

SELECT
    CASE
        WHEN DescuentoPorcentaje = 0
            THEN 'Sin descuento'

        WHEN DescuentoPorcentaje < 0.10
            THEN 'Menor al 10%'

        WHEN DescuentoPorcentaje < 0.20
            THEN '10% a menos de 20%'

        ELSE '20% o mas'

    END AS NivelDescuento,

    COUNT(*) AS LineasVenta,

    SUM(Cantidad) AS Unidades,

    CAST(
        SUM(DescuentoImporte) AS DECIMAL(18,2)
    ) AS DescuentosAplicados,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos

FROM dbo.VentasAnaliticas

GROUP BY
    CASE
        WHEN DescuentoPorcentaje = 0
            THEN 'Sin descuento'

        WHEN DescuentoPorcentaje < 0.10
            THEN 'Menor al 10%'

        WHEN DescuentoPorcentaje < 0.20
            THEN '10% a menos de 20%'

        ELSE '20% o mas'
    END

ORDER BY Ingresos DESC;
GO

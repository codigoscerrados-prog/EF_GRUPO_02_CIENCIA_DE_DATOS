/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 08_Ventas_Categorias.sql
==================================================
*/

USE AdventureWorks_BI;
GO

-- Categorías principales
SELECT
    Categoria,

    SUM(Cantidad) AS UnidadesVendidas,

    COUNT(DISTINCT ID_Pedido) AS Pedidos,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos

FROM dbo.VentasAnaliticas

GROUP BY Categoria

ORDER BY Ingresos DESC;
GO

-- Subcategorías principales
SELECT TOP 15
    Categoria,
    Subcategoria,

    SUM(Cantidad) AS UnidadesVendidas,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos

FROM dbo.VentasAnaliticas

GROUP BY Categoria, Subcategoria

ORDER BY Ingresos DESC;
GO

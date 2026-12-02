/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 02_Auditoria_Calidad.sql
==================================================
*/

USE AdventureWorks2025;
GO

-- Calidad de las líneas de venta
SELECT
    COUNT(*) AS TotalLineas,

    COUNT(DISTINCT SalesOrderDetailID)
        AS IdentificadoresUnicos,

    COUNT(*) - COUNT(DISTINCT SalesOrderDetailID)
        AS IDsDuplicados,

    SUM(CASE
        WHEN ProductID IS NULL
        THEN 1 ELSE 0
    END) AS ProductosNulos,

    SUM(CASE
        WHEN OrderQty <= 0
        THEN 1 ELSE 0
    END) AS CantidadesInvalidas,

    SUM(CASE
        WHEN UnitPrice < 0 OR UnitPrice IS NULL
        THEN 1 ELSE 0
    END) AS PreciosInvalidos,

    SUM(CASE
        WHEN UnitPriceDiscount < 0
          OR UnitPriceDiscount > 1
        THEN 1 ELSE 0
    END) AS DescuentosInvalidos,

    SUM(CASE
        WHEN ABS(
            LineTotal -
            (OrderQty * UnitPrice *
            (1 - UnitPriceDiscount))
        ) > 0.05
        THEN 1 ELSE 0
    END) AS ImportesInconsistentes

FROM Sales.SalesOrderDetail;
GO

-- Datos faltantes en los pedidos
SELECT
    COUNT(*) AS TotalPedidos,

    SUM(CASE
        WHEN CustomerID IS NULL
        THEN 1 ELSE 0
    END) AS ClientesNulos,

    SUM(CASE
        WHEN TerritoryID IS NULL
        THEN 1 ELSE 0
    END) AS TerritoriosNulos,

    SUM(CASE
        WHEN ShipDate IS NULL
        THEN 1 ELSE 0
    END) AS FechasEnvioNulas

FROM Sales.SalesOrderHeader;
GO

-- Productos sin subcategoría
SELECT
    COUNT(*) AS TotalProductos,

    SUM(CASE
        WHEN ProductSubcategoryID IS NULL
        THEN 1 ELSE 0
    END) AS SinSubcategoria

FROM Production.Product;
GO

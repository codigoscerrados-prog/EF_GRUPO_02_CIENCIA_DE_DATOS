/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 03_Migracion_Datos.sql
==================================================
*/

USE master;
GO

-- Crear base de datos analítica
IF DB_ID('AdventureWorks_BI') IS NULL
    EXEC('CREATE DATABASE AdventureWorks_BI');
GO

USE AdventureWorks_BI;
GO

-- Elimina únicamente la tabla analítica de destino
-- para permitir una nueva carga completa.
-- No modifica AdventureWorks2025.

DROP TABLE IF EXISTS dbo.VentasAnaliticas;
GO

-- Extracción, transformación y carga
SELECT
    d.SalesOrderDetailID AS ID_Detalle,
    h.SalesOrderID AS ID_Pedido,

    CAST(h.OrderDate AS DATE) AS Fecha,

    YEAR(h.OrderDate) AS Anio,
    MONTH(h.OrderDate) AS Mes,
    DATEPART(QUARTER, h.OrderDate) AS Trimestre,

    h.CustomerID AS ID_Cliente,

    CASE
        WHEN c.StoreID IS NOT NULL THEN 'Empresa'
        WHEN c.PersonID IS NOT NULL THEN 'Persona'
        ELSE 'No clasificado'
    END AS TipoCliente,

    p.ProductID AS ID_Producto,
    p.Name AS Producto,

    COALESCE(pc.Name, 'Sin categoria')
        AS Categoria,

    COALESCE(ps.Name, 'Sin subcategoria')
        AS Subcategoria,

    COALESCE(t.Name, 'Sin territorio')
        AS Territorio,

    COALESCE(t.CountryRegionCode, 'N/D')
        AS Pais,

    CASE
        WHEN h.OnlineOrderFlag = 1 THEN 'Online'
        ELSE 'Vendedor'
    END AS CanalVenta,

    d.OrderQty AS Cantidad,
    d.UnitPrice AS PrecioUnitario,

    d.UnitPriceDiscount AS DescuentoPorcentaje,

    CAST(
        d.OrderQty * d.UnitPrice *
        d.UnitPriceDiscount
        AS DECIMAL(19,4)
    ) AS DescuentoImporte,

    CAST(
        d.LineTotal AS DECIMAL(19,4)
    ) AS ImporteVenta,

    DATEDIFF(
        DAY, h.OrderDate, h.ShipDate
    ) AS DiasHastaEnvio

INTO dbo.VentasAnaliticas

FROM AdventureWorks2025.Sales.SalesOrderDetail d

INNER JOIN AdventureWorks2025.Sales.SalesOrderHeader h
    ON d.SalesOrderID = h.SalesOrderID

INNER JOIN AdventureWorks2025.Production.Product p
    ON d.ProductID = p.ProductID

LEFT JOIN AdventureWorks2025.Production.ProductSubcategory ps
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID

LEFT JOIN AdventureWorks2025.Production.ProductCategory pc
    ON ps.ProductCategoryID = pc.ProductCategoryID

LEFT JOIN AdventureWorks2025.Sales.Customer c
    ON h.CustomerID = c.CustomerID

LEFT JOIN AdventureWorks2025.Sales.SalesTerritory t
    ON h.TerritoryID = t.TerritoryID

WHERE h.Status = 5;
GO

-- Garantizar identificadores únicos
CREATE UNIQUE CLUSTERED INDEX IX_VentasAnaliticas_ID
ON dbo.VentasAnaliticas(ID_Detalle);
GO

-- Resumen de la migración
SELECT
    COUNT(*) AS FilasMigradas,
    COUNT(DISTINCT ID_Pedido) AS Pedidos,
    COUNT(DISTINCT ID_Producto) AS Productos,
    COUNT(DISTINCT ID_Cliente) AS Clientes,
    MIN(Fecha) AS FechaInicial,
    MAX(Fecha) AS FechaFinal
FROM dbo.VentasAnaliticas;

-- Muestra de datos migrados
SELECT TOP 20 *
FROM dbo.VentasAnaliticas
ORDER BY Fecha, ID_Detalle;
GO

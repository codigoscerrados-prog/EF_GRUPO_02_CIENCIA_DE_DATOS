/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 01_Diagnostico_Tablas.sql
==================================================
*/

USE AdventureWorks2025;
GO

-- Inventario de tablas y registros
SELECT
    s.name AS Esquema,
    t.name AS Tabla,
    SUM(p.rows) AS TotalRegistros
FROM sys.tables t
INNER JOIN sys.schemas s
    ON t.schema_id = s.schema_id
INNER JOIN sys.partitions p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY s.name, t.name
ORDER BY TotalRegistros DESC;

-- Columnas y tipos de datos
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE
    (TABLE_SCHEMA = 'Sales'
     AND TABLE_NAME IN (
        'SalesOrderHeader',
        'SalesOrderDetail',
        'Customer',
        'SalesTerritory'
     ))
    OR
    (TABLE_SCHEMA = 'Production'
     AND TABLE_NAME IN (
        'Product',
        'ProductSubcategory',
        'ProductCategory'
     ))
ORDER BY
    TABLE_SCHEMA,
    TABLE_NAME,
    ORDINAL_POSITION;

-- Periodo histórico de pedidos
SELECT
    COUNT(*) AS TotalPedidos,
    MIN(OrderDate) AS PrimeraFecha,
    MAX(OrderDate) AS UltimaFecha,
    COUNT(DISTINCT CustomerID) AS ClientesUnicos
FROM Sales.SalesOrderHeader;

-- Distribución de pedidos por estado
SELECT
    Status,
    COUNT(*) AS CantidadPedidos
FROM Sales.SalesOrderHeader
GROUP BY Status
ORDER BY Status;
GO

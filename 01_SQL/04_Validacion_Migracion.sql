/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 04_Validacion_Migracion.sql
==================================================
*/

USE AdventureWorks_BI;
GO

WITH Origen AS (
    SELECT
        COUNT(*) AS Registros,
        SUM(d.OrderQty) AS Unidades,
        SUM(d.LineTotal) AS Ingresos

    FROM AdventureWorks2025.Sales.SalesOrderDetail d

    INNER JOIN AdventureWorks2025.Sales.SalesOrderHeader h
        ON d.SalesOrderID = h.SalesOrderID

    WHERE h.Status = 5
),
Destino AS (
    SELECT
        COUNT(*) AS Registros,
        SUM(Cantidad) AS Unidades,
        SUM(ImporteVenta) AS Ingresos

    FROM dbo.VentasAnaliticas
)

SELECT
    o.Registros AS RegistrosOrigen,
    d.Registros AS RegistrosDestino,

    d.Registros - o.Registros
        AS DiferenciaRegistros,

    o.Unidades AS UnidadesOrigen,
    d.Unidades AS UnidadesDestino,

    d.Unidades - o.Unidades
        AS DiferenciaUnidades,

    o.Ingresos AS IngresosOrigen,
    d.Ingresos AS IngresosDestino,

    d.Ingresos - o.Ingresos
        AS DiferenciaIngresos

FROM Origen o
CROSS JOIN Destino d;
GO

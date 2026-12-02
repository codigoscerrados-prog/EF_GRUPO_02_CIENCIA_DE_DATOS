
-- =====================================
-- 01_Diagnostico_Tablas.sql
-- =====================================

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

-- =====================================
-- 02_Auditoria_Calidad.sql
-- =====================================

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

-- =====================================
-- 03_Migracion_Datos.sql
-- =====================================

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

-- =====================================
-- 04_Validacion_Migracion.sql
-- =====================================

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

-- =====================================
-- 05_Indicadores_Generales.sql
-- =====================================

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

-- =====================================
-- 06_Productos_Mas_Vendidos.sql
-- =====================================

USE AdventureWorks_BI;
GO

SELECT TOP 10
    ID_Producto,
    Producto,

    SUM(Cantidad) AS UnidadesVendidas,

    COUNT(DISTINCT ID_Pedido) AS NumeroPedidos,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos

FROM dbo.VentasAnaliticas

GROUP BY ID_Producto, Producto

ORDER BY
    UnidadesVendidas DESC,
    Ingresos DESC;
GO

-- =====================================
-- 07_Productos_Mayores_Ingresos.sql
-- =====================================

USE AdventureWorks_BI;
GO

SELECT TOP 10
    ID_Producto,
    Producto,

    SUM(Cantidad) AS UnidadesVendidas,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos,

    CAST(
        SUM(ImporteVenta) * 1.0 /
        NULLIF(SUM(Cantidad), 0)
        AS DECIMAL(18,2)
    ) AS IngresoPorUnidad

FROM dbo.VentasAnaliticas

GROUP BY ID_Producto, Producto

ORDER BY Ingresos DESC;
GO

-- =====================================
-- 08_Ventas_Categorias.sql
-- =====================================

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

-- =====================================
-- 09_Evolucion_Mensual.sql
-- =====================================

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

-- =====================================
-- 10_Canales_Venta.sql
-- =====================================

USE AdventureWorks_BI;
GO

SELECT
    CanalVenta,

    COUNT(DISTINCT ID_Pedido) AS Pedidos,

    COUNT(DISTINCT ID_Cliente) AS Clientes,

    SUM(Cantidad) AS Unidades,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos,

    CAST(
        SUM(ImporteVenta) * 1.0 /
        NULLIF(COUNT(DISTINCT ID_Pedido), 0)
        AS DECIMAL(18,2)
    ) AS TicketPromedio

FROM dbo.VentasAnaliticas

GROUP BY CanalVenta

ORDER BY Ingresos DESC;
GO

-- =====================================
-- 11_Ventas_Territorio.sql
-- =====================================

USE AdventureWorks_BI;
GO

SELECT
    Pais,
    Territorio,

    COUNT(DISTINCT ID_Pedido) AS Pedidos,

    SUM(Cantidad) AS Unidades,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos

FROM dbo.VentasAnaliticas

GROUP BY Pais, Territorio

ORDER BY Ingresos DESC;
GO

-- =====================================
-- 12_Analisis_Clientes.sql
-- =====================================

USE AdventureWorks_BI;
GO

SELECT TOP 15
    ID_Cliente,
    TipoCliente,

    COUNT(DISTINCT ID_Pedido) AS Pedidos,

    SUM(Cantidad) AS Unidades,

    CAST(
        SUM(ImporteVenta) AS DECIMAL(18,2)
    ) AS Ingresos,

    CAST(
        SUM(ImporteVenta) * 1.0 /
        NULLIF(COUNT(DISTINCT ID_Pedido), 0)
        AS DECIMAL(18,2)
    ) AS TicketPromedio

FROM dbo.VentasAnaliticas

GROUP BY ID_Cliente, TipoCliente

ORDER BY Ingresos DESC;
GO

-- =====================================
-- 13_Analisis_Descuentos.sql
-- =====================================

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

-- =====================================
-- 14_Estadisticas_Descriptivas.sql
-- =====================================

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

-- =====================================
-- 15_Analisis_Pareto.sql
-- =====================================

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

-- =====================================
-- 16_Exportacion_Dataset.sql
-- =====================================

USE AdventureWorks_BI;
GO

-- Dataset analítico para Jupyter Notebook
SELECT
    ID_Detalle,
    ID_Pedido,
    Fecha,
    Anio,
    Mes,
    Trimestre,
    ID_Cliente,
    TipoCliente,
    ID_Producto,
    Producto,
    Categoria,
    Subcategoria,
    Territorio,
    Pais,
    CanalVenta,
    Cantidad,
    PrecioUnitario,
    DescuentoPorcentaje,
    DescuentoImporte,
    ImporteVenta,
    DiasHastaEnvio

FROM dbo.VentasAnaliticas

ORDER BY Fecha, ID_Pedido, ID_Detalle;
GO

-- Guardar el resultado como:
-- AdventureWorks_VentasAnaliticas.csv
--
-- En SSMS:
-- Clic derecho en resultados > Save Results As

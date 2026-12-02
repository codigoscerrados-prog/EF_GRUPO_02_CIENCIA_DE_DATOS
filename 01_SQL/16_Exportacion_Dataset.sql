/*
==================================================
INSTITUTO IDAT
CURSO: INTRODUCCIÓN A LA CIENCIA DE DATOS
EVALUACIÓN FINAL - GRUPO 02
PROYECTO: AMBAR COMPANY
FUENTE: ADVENTUREWORKS2025
DESTINO: ADVENTUREWORKS_BI

ARCHIVO: 16_Exportacion_Dataset.sql
==================================================
*/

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

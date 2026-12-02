# Scripts SQL - Ambar Company

## Información académica

- Institución: IDAT
- Curso: Introducción a la Ciencia de Datos
- Docente: Walter Alberto Palomino Canales
- Grupo: 02
- Periodo: 2026

## Base de datos

- Origen: AdventureWorks2025
- Destino: AdventureWorks_BI
- Tabla analítica: dbo.VentasAnaliticas

## Requisitos

- SQL Server 2025
- SQL Server Management Studio
- AdventureWorks2025 restaurado

## Orden de ejecución

| Script | Descripción |
|---|---|
| 01 | Diagnóstico de tablas y estructura |
| 02 | Auditoría de calidad de datos |
| 03 | Extracción, transformación y migración |
| 04 | Validación de origen y destino |
| 05 | Indicadores generales |
| 06 | Productos más vendidos |
| 07 | Productos con mayores ingresos |
| 08 | Ventas por categorías |
| 09 | Evolución mensual |
| 10 | Canales de venta |
| 11 | Análisis geográfico |
| 12 | Análisis de clientes |
| 13 | Análisis de descuentos |
| 14 | Estadísticas descriptivas |
| 15 | Análisis de Pareto |
| 16 | Exportación del dataset a Python |

## Resultados de referencia

- Registros migrados: 121,317
- Variables: 21
- Pedidos: 31,465
- Clientes: 19,119
- Productos vendidos: 266
- Unidades vendidas: 274,914
- Ingresos migrados: 109,846,381.4250

## Consideraciones

La migración selecciona pedidos con Status = 5.

El script 03 reconstruye la tabla VentasAnaliticas.
No elimina ni modifica la base de origen.

La diferencia monetaria observada durante la
migración fue aproximadamente 0.0251 debido
a la conversión de precisión decimal.

Los resultados corresponden a un caso académico,
no a operaciones reales de Ambar Company.

El script 16 genera el resultado tabular que debe
exportarse a CSV para su procesamiento en Jupyter.

## Fuente oficial

https://github.com/microsoft/sql-server-samples

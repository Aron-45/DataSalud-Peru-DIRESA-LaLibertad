# DataSalud Perú — Arquitectura Analítica Híbrida (DIRESA La Libertad)

Proyecto final del curso de **Base de Datos** orientado a la gestión, validación, modelado multidimensional y análisis escalable de los controles de Crecimiento y Desarrollo (CRED) e infraestructura de establecimientos de salud (IPRESS) en la región 
## Estructura del Repositorio

* `01_SQL_Server_Relacional/` — Scripts de creación, normalización de UBIGEO, limpieza ETL (`332,990` registros validados), indexación cubriente y seguridad RBAC (`Paso2.sql`, `Paso3.sql`, `Paso5.sql`, `Paso5_ConsultasSQL.sql`).
* `02_NoSQL_MongoDB/` — Esquema documental JSON con validación, índices compuestos y pipelines de agregación para interoperabilidad con IPRESS.
* `03_DataWarehouse_PowerBI/` — Modelo estrella (metodología Kimball: `DimTiempo`, `DimUbigeo`, `DimGrupoEdad`, `DimEstablecimiento`, `FactControlesCRED`) y tablero ejecutivo en Power BI.
* `04_BigData_Spark/` — Notebook de Google Colab en PySpark (`DataFrames` y `SparkSQL`), script de benchmark en SQL Server (`Paso7_Medir_SQLServer.sql`) y análisis de escalabilidad.
* `05_Evidencias_Anexos/` — Capturas de ejecución limpia, matriz de trazabilidad y cumplimiento ético (Código de Ética del CIP).

## Resultados de Benchmark (SQL Server vs. Apache Spark)

| Consulta | Descripción | SQL Server Frío (ms) | SQL Server Tibio (ms) | Apache Spark (ms) |
| :--- | :--- | :---: | :---: | :---: |
| **Q1** | Agregación nacional por departamento | 288.0 | 86.9 | *Pendiente Colab* |
| **Q2** | Agregación regional por provincia y mes (La Libertad) | 210.8 | 39.4 | *Pendiente Colab* |
| **Q3** | Consulta crítica selectiva indexada (Ene-2017, UBIGEO 13%) | 90.3 | 1.0 | *Pendiente Colab* |
| **Q4** | Estadística descriptiva por grupo etario CRED | 327.1 | 151.4 | *Pendiente Colab* |

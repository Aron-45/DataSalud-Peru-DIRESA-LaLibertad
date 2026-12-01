/*
 PASO 7 - Medición de tiempos en SQL Server (Q1 a Q4) para comparar con Spark.
 Ejecutar TODO el script de una vez en SSMS, en SU PC (no en producción).
 Requiere permisos sysadmin (usa DBCC DROPCLEANBUFFERS para la medición en frío).
 Por consulta: 1 ejecución en frío + 5 ejecuciones tibias. Cierre otras aplicaciones pesadas.
 Resultado: tabla con el tiempo en frío y la mediana tibia (en ms) -> copiar a SQL_MS del notebook.
*/
USE BD_DIRESA_LA_LIBERTAD;
GO
SET NOCOUNT ON;

IF OBJECT_ID('tempdb..#res') IS NOT NULL DROP TABLE #res;
IF OBJECT_ID('tempdb..#s1') IS NOT NULL DROP TABLE #s1;
IF OBJECT_ID('tempdb..#s2') IS NOT NULL DROP TABLE #s2;
IF OBJECT_ID('tempdb..#s3') IS NOT NULL DROP TABLE #s3;
IF OBJECT_ID('tempdb..#s4') IS NOT NULL DROP TABLE #s4;

CREATE TABLE #res (Consulta varchar(2), Tipo varchar(5), Corrida int, ms decimal(10,2));
-- Tablas "sumidero": evitan devolver resultados a la pantalla durante la medición
CREATE TABLE #s1 (Departamento nvarchar(100), TotalCasos bigint);
CREATE TABLE #s2 (Provincia nvarchar(100), NroMes int, TotalCasos bigint);
CREATE TABLE #s3 (UBIGEO nvarchar(6), Departamento nvarchar(100), Provincia nvarchar(100), Distrito nvarchar(100), TotalCasos bigint);
CREATE TABLE #s4 (GrupoEdadCred nvarchar(100), n_filas int, total_casos bigint, media float, desv_est float, minimo int, maximo int);

DECLARE @q TABLE (id varchar(2), texto nvarchar(max));
INSERT @q VALUES
('Q1', N'INSERT INTO #s1 SELECT Departamento, SUM(Casos) AS TotalCasos FROM dbo.DAT_CRED_Validado GROUP BY Departamento ORDER BY TotalCasos DESC'),
('Q2', N'INSERT INTO #s2 SELECT Provincia, NroMes, SUM(Casos) AS TotalCasos FROM dbo.DAT_CRED_Validado WHERE UBIGEO LIKE ''13%'' GROUP BY Provincia, NroMes ORDER BY Provincia, NroMes'),
('Q3', N'INSERT INTO #s3 SELECT UBIGEO, Departamento, Provincia, Distrito, SUM(Casos) AS TotalCasos FROM dbo.DAT_CRED_Validado WHERE Anio = 2017 AND NroMes = 1 AND UBIGEO LIKE ''13%'' GROUP BY UBIGEO, Departamento, Provincia, Distrito ORDER BY TotalCasos DESC'),
('Q4', N'INSERT INTO #s4 SELECT GrupoEdadCred, COUNT(*), SUM(Casos), AVG(CAST(Casos AS FLOAT)), STDEV(Casos), MIN(Casos), MAX(Casos) FROM dbo.DAT_CRED_Validado GROUP BY GrupoEdadCred ORDER BY GrupoEdadCred');

DECLARE @id varchar(2), @texto nvarchar(max), @i int, @t0 datetime2(7), @ms decimal(10,2), @trunc nvarchar(100);

DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT id, texto FROM @q ORDER BY id;
OPEN c;
FETCH NEXT FROM c INTO @id, @texto;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @i = 0;
    WHILE @i <= 5                       -- corrida 0 = frío; corridas 1..5 = tibio
    BEGIN
        SET @trunc = N'TRUNCATE TABLE #s' + RIGHT(@id, 1);
        EXEC (@trunc);
        IF @i = 0
        BEGIN
            CHECKPOINT;
            DBCC DROPCLEANBUFFERS WITH NO_INFOMSGS;
        END;

        SET @t0 = SYSDATETIME();
        EXEC sys.sp_executesql @texto;
        SET @ms = DATEDIFF_BIG(MICROSECOND, @t0, SYSDATETIME()) / 1000.0;

        INSERT #res VALUES (@id, CASE WHEN @i = 0 THEN 'frio' ELSE 'tibio' END, @i, @ms);
        SET @i += 1;
    END;
    FETCH NEXT FROM c INTO @id, @texto;
END;
CLOSE c; DEALLOCATE c;

-- 1) RESUMEN: copiar estos valores al diccionario SQL_MS del notebook
;WITH tib AS (
    SELECT DISTINCT Consulta,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ms) OVER (PARTITION BY Consulta) AS tibio_ms
    FROM #res WHERE Tipo = 'tibio'
), fr AS (
    SELECT Consulta, ms AS frio_ms FROM #res WHERE Tipo = 'frio'
)
SELECT fr.Consulta, CAST(fr.frio_ms AS decimal(10,1)) AS frio_ms, CAST(tib.tibio_ms AS decimal(10,1)) AS tibio_ms
FROM fr JOIN tib ON tib.Consulta = fr.Consulta
ORDER BY fr.Consulta;

-- 2) DETALLE de todas las corridas (para adjuntar como evidencia)
SELECT Consulta, Tipo, Corrida, ms FROM #res ORDER BY Consulta, Corrida;
GO

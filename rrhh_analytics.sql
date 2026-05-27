-- ================================================
-- PROYECTO: Análisis de Recursos Humanos
-- Autor: Martin Lauro
-- Base de datos: SQL Server
-- ================================================

-- 1. CREAR BASE DE DATOS
CREATE DATABASE rrhh_analytics;
GO
USE rrhh_analytics;
GO

-- ================================================
-- 2. CREAR TABLAS
-- ================================================

CREATE TABLE departamentos (
    id_departamento  INT PRIMARY KEY IDENTITY(1,1),
    nombre           VARCHAR(50) NOT NULL,
    ubicacion        VARCHAR(50)
);

CREATE TABLE puestos (
    id_puesto        INT PRIMARY KEY IDENTITY(1,1),
    nombre           VARCHAR(50) NOT NULL,
    nivel            VARCHAR(20) CHECK (nivel IN ('Junior','Semi-Senior','Senior','Gerencia')),
    salario_minimo   DECIMAL(10,2),
    salario_maximo   DECIMAL(10,2)
);

CREATE TABLE empleados (
    id_empleado      INT PRIMARY KEY IDENTITY(1,1),
    nombre           VARCHAR(50) NOT NULL,
    apellido         VARCHAR(50) NOT NULL,
    id_departamento  INT NOT NULL,
    id_puesto        INT NOT NULL,
    fecha_ingreso    DATE NOT NULL,
    fecha_egreso     DATE NULL,
    salario          DECIMAL(10,2) NOT NULL,
    estado           VARCHAR(20) DEFAULT 'Activo' CHECK (estado IN ('Activo','Inactivo')),
    pais             VARCHAR(30) DEFAULT 'Argentina',
    FOREIGN KEY (id_departamento) REFERENCES departamentos(id_departamento),
    FOREIGN KEY (id_puesto)       REFERENCES puestos(id_puesto)
);

CREATE TABLE ausencias (
    id_ausencia      INT PRIMARY KEY IDENTITY(1,1),
    id_empleado      INT NOT NULL,
    fecha            DATE NOT NULL,
    tipo             VARCHAR(30) CHECK (tipo IN ('Enfermedad','Vacaciones','Personal','Injustificada')),
    dias             INT NOT NULL,
    FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado)
);

-- ================================================
-- 3. INSERTAR DATOS
-- ================================================

INSERT INTO departamentos (nombre, ubicacion) VALUES
('Tecnología',       'Buenos Aires'),
('Ventas',           'Buenos Aires'),
('Finanzas',         'Córdoba'),
('Operaciones',      'Rosario'),
('Recursos Humanos', 'Buenos Aires');

INSERT INTO puestos (nombre, nivel, salario_minimo, salario_maximo) VALUES
('Analista de Datos',    'Semi-Senior', 350000,  600000),
('Desarrollador',        'Semi-Senior', 400000,  700000),
('Gerente de Ventas',    'Gerencia',    700000, 1200000),
('Analista Contable',    'Junior',      250000,  400000),
('Operador Logístico',   'Junior',      200000,  350000),
('RRHH Generalista',     'Junior',      230000,  380000),
('Director de Finanzas', 'Gerencia',    900000, 1500000);

INSERT INTO empleados (nombre, apellido, id_departamento, id_puesto, fecha_ingreso, fecha_egreso, salario, estado, pais) VALUES
('Lucas',    'García',     1, 1, '2022-03-01', NULL,         480000, 'Activo',   'Argentina'),
('Martina',  'López',      1, 2, '2021-06-15', NULL,         550000, 'Activo',   'Argentina'),
('Santiago', 'Pérez',      2, 3, '2020-01-10', NULL,         850000, 'Activo',   'Argentina'),
('Valentina','Rodríguez',  3, 4, '2023-02-01', NULL,         310000, 'Activo',   'Argentina'),
('Mateo',    'Fernández',  4, 5, '2021-09-20', NULL,         280000, 'Activo',   'Argentina'),
('Sofía',    'Martínez',   5, 6, '2022-11-01', NULL,         260000, 'Activo',   'Argentina'),
('Nicolás',  'González',   3, 7, '2019-05-15', NULL,        1100000, 'Activo',   'Argentina'),
('Camila',   'Torres',     1, 1, '2023-04-01', NULL,         420000, 'Activo',   'Argentina'),
('Andres',   'Ruiz',       2, 3, '2021-03-10', '2025-08-30', 780000, 'Inactivo', 'Argentina'),
('Isabella', 'Díaz',       1, 2, '2022-07-01', '2025-11-15', 500000, 'Inactivo', 'Argentina'),
('Carlos',   'Moreno',     4, 5, '2020-12-01', NULL,         295000, 'Activo',   'Argentina'),
('Laura',    'Jiménez',    5, 6, '2023-08-15', NULL,         270000, 'Activo',   'Argentina'),
('Pablo',    'Romero',     1, 1, '2024-01-10', NULL,         380000, 'Activo',   'España'),
('Ana',      'Sánchez',    2, 3, '2023-06-01', NULL,         920000, 'Activo',   'España');

INSERT INTO ausencias (id_empleado, fecha, tipo, dias) VALUES
(1,  '2026-01-15', 'Enfermedad',     2),
(2,  '2026-02-10', 'Vacaciones',    10),
(3,  '2026-01-20', 'Personal',       1),
(4,  '2026-03-05', 'Enfermedad',     3),
(5,  '2026-02-20', 'Injustificada',  1),
(6,  '2026-01-10', 'Vacaciones',    15),
(7,  '2026-03-15', 'Personal',       2),
(8,  '2026-02-05', 'Enfermedad',     1),
(9,  '2026-01-25', 'Vacaciones',    10),
(10, '2026-02-15', 'Enfermedad',     4),
(11, '2026-03-20', 'Personal',       1),
(12, '2026-01-30', 'Injustificada',  2),
(13, '2026-02-25', 'Vacaciones',     5),
(14, '2026-03-10', 'Enfermedad',     2);

-- ================================================
-- 4. VIEWS
-- ================================================

GO
CREATE VIEW vw_nomina AS
SELECT
    e.id_empleado,
    e.nombre + ' ' + e.apellido   AS empleado,
    d.nombre                       AS departamento,
    p.nombre                       AS puesto,
    p.nivel,
    e.salario,
    e.fecha_ingreso,
    e.fecha_egreso,
    e.estado,
    e.pais,
    DATEDIFF(MONTH, e.fecha_ingreso, ISNULL(e.fecha_egreso, GETDATE())) AS antiguedad_meses
FROM empleados e
JOIN departamentos d ON e.id_departamento = d.id_departamento
JOIN puestos p       ON e.id_puesto       = p.id_puesto;

GO

CREATE VIEW vw_ausentismo AS

SELECT
    e.id_empleado,
    e.nombre + ' ' + e.apellido AS empleado,
    d.nombre                     AS departamento,
    a.tipo,
    COUNT(a.id_ausencia)         AS cantidad_ausencias,
    SUM(a.dias)                  AS total_dias
FROM ausencias a
JOIN empleados e     ON a.id_empleado     = e.id_empleado
JOIN departamentos d ON e.id_departamento = d.id_departamento
GROUP BY e.id_empleado, e.nombre, e.apellido, d.nombre, a.tipo;

-- ================================================
-- 5. CONSULTAS DE ANÁLISIS
-- ================================================

-- Costo de nómina por departamento
SELECT
    d.nombre                    AS departamento,
    COUNT(e.id_empleado)        AS cantidad_empleados,
    SUM(e.salario)              AS costo_nomina_mensual,
    AVG(e.salario)              AS salario_promedio,
    MIN(e.salario)              AS salario_minimo,
    MAX(e.salario)              AS salario_maximo
FROM empleados e
JOIN departamentos d ON e.id_departamento = d.id_departamento
WHERE e.estado = 'Activo'
GROUP BY d.nombre
ORDER BY costo_nomina_mensual DESC;

-- Rotación de personal
SELECT
    d.nombre                     AS departamento,
    COUNT(e.id_empleado)         AS bajas,
    CAST(COUNT(e.id_empleado) * 100.0 /
        (SELECT COUNT(*) FROM empleados) AS DECIMAL(5,2)) AS tasa_rotacion_pct
FROM empleados e
JOIN departamentos d ON e.id_departamento = d.id_departamento
WHERE e.estado = 'Inactivo'
GROUP BY d.nombre
ORDER BY bajas DESC;

-- Ausentismo por departamento
SELECT
    departamento,
    SUM(total_dias)              AS dias_ausencia,
    COUNT(DISTINCT id_empleado)  AS empleados_con_ausencia
FROM vw_ausentismo
GROUP BY departamento
ORDER BY dias_ausencia DESC;

-- Antigüedad promedio por departamento
SELECT
    d.nombre                     AS departamento,
    AVG(DATEDIFF(MONTH, e.fecha_ingreso, GETDATE())) AS antiguedad_promedio_meses,
    AVG(DATEDIFF(MONTH, e.fecha_ingreso, GETDATE())) / 12 AS antiguedad_promedio_anos
FROM empleados e
JOIN departamentos d ON e.id_departamento = d.id_departamento
WHERE e.estado = 'Activo'
GROUP BY d.nombre
ORDER BY antiguedad_promedio_meses DESC;


SELECT * FROM vw_nomina ORDER BY departamento;
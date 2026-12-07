-- SQL Server | TechStore | Pre entrega 3 Script SQL para esquema normalizado y datos iniciales
-- Ejecutar el script completo en SSMS con permisos para crear la base
-- si no existe y para recrear las cuatro tablas del ejercicio.

CREATE DATABASE Ventas_Tech_DB;
GO

USE Ventas_Tech_DB;
GO

-- === SECCIÓN 1: DROP ===
-- Se eliminan primero las tablas que contienen claves foráneas.
DROP TABLE IF EXISTS dbo.ventas;
DROP TABLE IF EXISTS dbo.productos;
DROP TABLE IF EXISTS dbo.clientes;
DROP TABLE IF EXISTS dbo.categorias;
DROP TABLE IF EXISTS dbo.regiones;


-- === SECCIÓN 2: CREATE ===
CREATE TABLE categorias (
    id_categoria INT NOT NULL primary key,
    nombre_categoria VARCHAR(50) NOT NULL,
    descripcion VARCHAR(200) NULL
);

-- Ver tabla
SELECT * FROM categorias;

-- Dimensión geográfica agregada en el Módulo 5.
CREATE TABLE regiones (
    id_region INT NOT NULL primary key,
    nombre_region VARCHAR(50) NOT NULL
);

-- Ver tabla
SELECT * FROM regiones;

CREATE TABLE clientes (
    id_cliente INT NOT NULL primary key,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100) unique,
    ciudad VARCHAR(50) NULL,
    id_region INT NOT NULL foreign key references regiones(id_region),
    fecha_registro DATE NOT NULL
);

-- Ver tabla
SELECT * FROM clientes;

CREATE TABLE productos (
    id_producto INT NOT NULL primary key,
    nombre_producto VARCHAR(100) NOT NULL,
    id_categoria INT NOT NULL foreign key references categorias(id_categoria),
    precio DECIMAL(10,2) NOT NULL,
    stock INT NULL CONSTRAINT DF_productos_stock DEFAULT (0),
    activo BIT NULL CONSTRAINT DF_productos_activo DEFAULT (1)
);

-- Ver tabla
SELECT * FROM productos;

CREATE TABLE ventas (
    id_venta INT NOT NULL primary key,
    id_cliente INT NOT NULL foreign key references clientes(id_cliente),
    id_producto INT NOT NULL foreign key references productos(id_producto),
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    fecha_venta DATE NOT NULL
);

-- Ver tabla
SELECT * FROM ventas;


-- === SECCIÓN 3: INSERT DATA ===
INSERT INTO categorias (id_categoria, nombre_categoria, descripcion) VALUES
    (1, 'Computación', 'Laptops, PCs y monitores'),
    (2, 'Accesorios', 'Periféricos y complementos'),
    (3, 'Audio', 'Auriculares y parlantes'),
    (4, 'Almacenamiento', 'Discos y memorias');

INSERT INTO regiones (id_region, nombre_region) VALUES
    (1, 'Pampeana'),
    (2, 'Cuyo'),
    (3, 'NOA');

INSERT INTO clientes (id_cliente, nombre, email, ciudad, id_region, fecha_registro) VALUES
    (1, 'María López', 'maria@mail.com', 'Buenos Aires', 1, '2024-01-05'),
    (2, 'Carlos Ruiz', 'carlos@mail.com', 'Córdoba', 1, '2024-01-10'),
    (3, 'Ana Gómez', 'ana@mail.com', 'Rosario', 1, '2024-02-01'),
    (4, 'Pedro Sanz', 'pedro@mail.com', 'Mendoza', 2, '2024-02-15'),
    (5, 'Laura Torres', 'laura@mail.com', 'Tucumán', 3, '2024-03-01'),
    -- Clientes registrados en marzo que todavía no compraron (Módulo 5).
    (6, 'Sofía Díaz', 'sofia@mail.com', 'Salta', 3, '2024-03-18'),
    (7, 'Julián Ortiz', 'julian@mail.com', 'San Juan', 2, '2024-03-22');

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
    (1, 'Laptop Pro 15', 1, 1200.00, 15, 1),
    (2, 'Mouse Inalámbrico', 2, 28.00, 80, 1),
    (3, 'Monitor 4K 27', 1, 450.00, 12, 1),
    (4, 'Auriculares BT Pro', 3, 120.00, 35, 1),
    (5, 'SSD Externo 1TB', 4, 130.00, 18, 1),
    (6, 'Teclado Mecánico', 2, 95.00, 40, 1),
        -- Productos incorporados al catálogo que todavía no se vendieron (Módulo 5).
    (7, 'Webcam Full HD', 2, 65.00, 25, 1),
    (8, 'Pendrive 128GB', 4, 22.00, 60, 1);

INSERT INTO ventas (id_venta, id_cliente, id_producto, cantidad, precio_unitario, fecha_venta) VALUES
    ( 1, 1, 1, 2, 1200.00, '2024-03-05'),
    ( 2, 2, 2, 5,   28.00, '2024-03-06'),
    ( 3, 3, 3, 1,  450.00, '2024-03-07'),
    ( 4, 1, 4, 2,  120.00, '2024-03-08'),
    ( 5, 4, 5, 3,  130.00, '2024-03-10'),
    ( 6, 2, 6, 4,   95.00, '2024-03-11'),
    ( 7, 5, 1, 1, 1200.00, '2024-03-12'),
    ( 8, 3, 2, 8,   28.00, '2024-03-13'),
    ( 9, 4, 4, 1,  120.00, '2024-03-14'),
    (10, 5, 3, 2,  450.00, '2024-03-15');


-- === SECCIÓN 4: VALIDACIÓN ===
SELECT * FROM categorias;  -- Esperado: 4 filas.
SELECT * FROM clientes;    -- Esperado: 5 filas.
SELECT * FROM productos;   -- Esperado: 6 filas.
SELECT * FROM ventas;      -- Esperado: 10 filas.

-- Migración MariaDB -> SQL Server 2025 Express.
USE master;
GO
CREATE DATABASE inventario_sqlserver COLLATE Latin1_General_100_CI_AI_SC;
GO
USE inventario_sqlserver;
GO
CREATE TABLE dbo.categorias (
 id_categoria INT IDENTITY(1,1) CONSTRAINT pk_categorias PRIMARY KEY,
 nombre NVARCHAR(100) NOT NULL CONSTRAINT uq_categoria_nombre UNIQUE,
 descripcion NVARCHAR(MAX) NULL
);
CREATE TABLE dbo.proveedores (
 id_proveedor INT IDENTITY(1,1) CONSTRAINT pk_proveedores PRIMARY KEY,
 nombre NVARCHAR(150) NOT NULL,
 telefono NVARCHAR(20) NULL,
 correo NVARCHAR(100) NULL
);
CREATE TABLE dbo.clientes (
 id_cliente INT IDENTITY(1,1) CONSTRAINT pk_clientes PRIMARY KEY,
 nombre NVARCHAR(150) NOT NULL,
 cedula NVARCHAR(10) NULL,
 correo NVARCHAR(100) NULL,
 activo SMALLINT NOT NULL DEFAULT 1 CONSTRAINT chk_cliente_activo CHECK (activo BETWEEN -128 AND 127)
);
CREATE UNIQUE INDEX uq_clientes_cedula ON dbo.clientes(cedula) WHERE cedula IS NOT NULL;
CREATE TABLE dbo.productos (
 id_producto INT IDENTITY(1,1) CONSTRAINT pk_productos PRIMARY KEY,
 id_categoria INT NOT NULL,
 id_proveedor INT NOT NULL,
 nombre NVARCHAR(150) NOT NULL,
 precio DECIMAL(10,2) NOT NULL CONSTRAINT chk_producto_precio CHECK (precio >= 0),
 stock INT NOT NULL DEFAULT 0 CONSTRAINT chk_producto_stock CHECK (stock >= 0),
 estado NVARCHAR(8) NOT NULL DEFAULT N'ACTIVO' CONSTRAINT chk_producto_estado CHECK (estado IN (N'ACTIVO',N'INACTIVO')),
 fecha_registro DATETIME2(0) NULL DEFAULT SYSUTCDATETIME(),
 CONSTRAINT fk_producto_categoria FOREIGN KEY(id_categoria) REFERENCES dbo.categorias(id_categoria),
 CONSTRAINT fk_producto_proveedor FOREIGN KEY(id_proveedor) REFERENCES dbo.proveedores(id_proveedor)
);
CREATE TABLE dbo.ventas (
 id_venta INT IDENTITY(1,1) CONSTRAINT pk_ventas PRIMARY KEY,
 id_cliente INT NOT NULL,
 fecha DATETIME2(0) NULL DEFAULT SYSUTCDATETIME(),
 total DECIMAL(12,2) NOT NULL DEFAULT 0,
 CONSTRAINT fk_venta_cliente FOREIGN KEY(id_cliente) REFERENCES dbo.clientes(id_cliente)
);
CREATE TABLE dbo.detalle_venta (
 id_detalle INT IDENTITY(1,1) CONSTRAINT pk_detalle_venta PRIMARY KEY,
 id_venta INT NOT NULL,
 id_producto INT NOT NULL,
 cantidad INT NOT NULL CONSTRAINT chk_detalle_cantidad CHECK (cantidad > 0),
 precio_unitario DECIMAL(10,2) NOT NULL CONSTRAINT chk_detalle_precio CHECK (precio_unitario >= 0),
 subtotal AS CAST(cantidad*precio_unitario AS DECIMAL(12,2)) PERSISTED,
 CONSTRAINT fk_detalle_venta FOREIGN KEY(id_venta) REFERENCES dbo.ventas(id_venta),
 CONSTRAINT fk_detalle_producto FOREIGN KEY(id_producto) REFERENCES dbo.productos(id_producto)
);
GO

SET IDENTITY_INSERT dbo.categorias ON;
INSERT INTO dbo.categorias(id_categoria,nombre,descripcion) VALUES
(1,N'Computación',N'Equipos'),
(2,N'Periféricos',N'Accesorios'),
(3,N'Redes',N'Conectividad'),
(4,N'Almacenamiento',N'Discos'),
(5,N'Oficina',N'Suministros');
SET IDENTITY_INSERT dbo.categorias OFF;

SET IDENTITY_INSERT dbo.proveedores ON;
INSERT INTO dbo.proveedores(id_proveedor,nombre,telefono,correo) VALUES
(1,N'Proveedor Andino',N'0990000001',N'p1@example.com'),
(2,N'Tecnología Costa',N'0990000002',N'p2@example.com'),
(3,N'Red Digital',N'0990000003',N'p3@example.com'),
(4,N'Discos Ecuador',N'0990000004',N'p4@example.com'),
(5,N'Oficina Central',N'0990000005',NULL);
SET IDENTITY_INSERT dbo.proveedores OFF;

SET IDENTITY_INSERT dbo.clientes ON;
INSERT INTO dbo.clientes(id_cliente,nombre,cedula,correo,activo) VALUES
(1,N'Cliente 01',N'0000000001',N'cliente1@example.com',1),
(2,N'Cliente 02',N'0000000002',N'cliente2@example.com',1),
(3,N'Cliente 03',N'0000000003',N'cliente3@example.com',1),
(4,N'Cliente 04',N'0000000004',N'cliente4@example.com',1),
(5,N'Cliente 05',N'0000000005',N'cliente5@example.com',1),
(6,N'Cliente 06',N'0000000006',N'cliente6@example.com',1),
(7,N'Cliente 07',N'0000000007',N'cliente7@example.com',1),
(8,N'Cliente 08',N'0000000008',N'cliente8@example.com',1),
(9,N'Cliente 09',N'0000000009',N'cliente9@example.com',1),
(10,N'Cliente 10',N'0000000010',N'cliente10@example.com',0);
SET IDENTITY_INSERT dbo.clientes OFF;

SET IDENTITY_INSERT dbo.productos ON;
INSERT INTO dbo.productos(id_producto,id_categoria,id_proveedor,nombre,precio,stock,estado,fecha_registro) VALUES
(1,1,1,N'Laptop',650, 30,N'ACTIVO','2026-12-24T04:05:36'),
(2,1,1,N'Monitor',150, 31,N'ACTIVO','2026-12-24T04:05:36'),
(3,1,1,N'Mini PC',350, 32,N'ACTIVO','2026-12-24T04:05:36'),
(4,1,1,N'Tablet',220, 33,N'ACTIVO','2026-12-24T04:05:36'),
(5,2,2,N'Teclado',25, 34,N'ACTIVO','2026-12-24T04:05:36'),
(6,2,2,N'Ratón',15, 35,N'ACTIVO','2026-12-24T04:05:36'),
(7,2,2,N'Cámara web',40, 36,N'ACTIVO','2026-12-24T04:05:36'),
(8,2,2,N'Audífonos',35, 37,N'ACTIVO','2026-12-24T04:05:36'),
(9,3,3,N'Router',60, 38,N'ACTIVO','2026-12-24T04:05:36'),
(10,3,3,N'Switch',45, 39,N'ACTIVO','2026-12-24T04:05:36'),
(11,3,3,N'Cable de red',5, 40,N'ACTIVO','2026-12-24T04:05:36'),
(12,3,3,N'Adaptador WiFi',20, 41,N'ACTIVO','2026-12-24T04:05:36'),
(13,4,4,N'SSD 500 GB',55, 42,N'ACTIVO','2026-12-24T04:05:36'),
(14,4,4,N'SSD 1 TB',90, 43,N'ACTIVO','2026-12-24T04:05:36'),
(15,4,4,N'Disco externo',75, 44,N'ACTIVO','2026-12-24T04:05:36'),
(16,4,4,N'Memoria USB',12, 45,N'ACTIVO','2026-12-24T04:05:36'),
(17,5,5,N'Papel A4',6, 46,N'ACTIVO','2026-12-24T04:05:36'),
(18,5,5,N'Grapadora',8, 47,N'ACTIVO','2026-12-24T04:05:36'),
(19,5,5,N'Calculadora',18, 48,N'ACTIVO','2026-12-24T04:05:36'),
(20,5,5,N'Carpeta',3, 49,N'INACTIVO','2026-12-24T04:05:36');
SET IDENTITY_INSERT dbo.productos OFF;

SET IDENTITY_INSERT dbo.ventas ON;
INSERT INTO dbo.ventas(id_venta,id_cliente,fecha) VALUES
(1,1,'2026-12-01T10:00:00'),
(2,2,'2026-12-02T10:00:00'),
(3,3,'2026-12-03T10:00:00'),
(4,4,'2026-12-04T10:00:00'),
(5,5,'2026-12-05T10:00:00'),
(6,6,'2026-12-06T10:00:00'),
(7,7,'2026-12-07T10:00:00'),
(8,8,'2026-12-08T10:00:00'),
(9,9,'2026-12-09T10:00:00'),
(10,10,'2026-12-10T10:00:00');
SET IDENTITY_INSERT dbo.ventas OFF;

SET IDENTITY_INSERT dbo.detalle_venta ON;
INSERT INTO dbo.detalle_venta(id_detalle,id_venta,id_producto,cantidad,precio_unitario) VALUES
(1,1,1,1,650),
(2,2,2,2,150),
(3,3,3,3,350),
(4,4,4,1,220),
(5,5,5,2,25),
(6,6,6,3,15),
(7,7,7,1,40),
(8,8,8,2,35),
(9,9,9,3,60),
(10,10,10,1,45),
(11,1,11,2,5),
(12,2,12,3,20),
(13,3,13,1,55),
(14,4,14,2,90),
(15,5,15,3,75),
(16,6,16,1,12),
(17,7,17,2,6),
(18,8,18,3,8),
(19,9,19,1,18),
(20,10,20,2,3),
(21,1,1,3,650),
(22,2,2,1,150),
(23,3,3,2,350),
(24,4,4,3,220),
(25,5,5,1,25);
SET IDENTITY_INSERT dbo.detalle_venta OFF;

UPDATE v SET total=(SELECT COALESCE(SUM(d.subtotal),0) FROM dbo.detalle_venta d WHERE d.id_venta=v.id_venta) FROM dbo.ventas v;
GO
CREATE INDEX idx_producto_nombre ON dbo.productos(nombre);
CREATE INDEX idx_venta_fecha ON dbo.ventas(fecha);
CREATE INDEX idx_producto_categoria ON dbo.productos(id_categoria);
CREATE INDEX idx_producto_proveedor ON dbo.productos(id_proveedor);
CREATE INDEX idx_venta_cliente ON dbo.ventas(id_cliente);
CREATE INDEX idx_detalle_venta ON dbo.detalle_venta(id_venta);
CREATE INDEX idx_detalle_producto ON dbo.detalle_venta(id_producto);

GO
CREATE VIEW dbo.vista_inventario AS
SELECT p.id_producto,p.nombre,c.nombre AS categoria,p.stock,p.precio,p.stock*p.precio AS valor FROM dbo.productos p INNER JOIN dbo.categorias c ON p.id_categoria=c.id_categoria;
GO
CREATE OR ALTER PROCEDURE dbo.consultar_ventas_cliente @p_cliente INT AS
BEGIN
 SET NOCOUNT ON;
 SELECT * FROM dbo.ventas WHERE id_cliente=@p_cliente ORDER BY fecha;
END;
GO
CREATE TRIGGER dbo.trg_detalle_insert ON dbo.detalle_venta AFTER INSERT AS
BEGIN
 SET NOCOUNT ON;
 UPDATE v SET total=v.total+i.importe
 FROM dbo.ventas v INNER JOIN
 (SELECT id_venta,CAST(SUM(subtotal) AS DECIMAL(28,2)) AS importe
  FROM inserted GROUP BY id_venta) i ON v.id_venta=i.id_venta;
END;
GO
CREATE TRIGGER dbo.trg_detalle_delete ON dbo.detalle_venta AFTER DELETE AS
BEGIN
 SET NOCOUNT ON;
 UPDATE v SET total=v.total-d.importe
 FROM dbo.ventas v INNER JOIN
 (SELECT id_venta,CAST(SUM(subtotal) AS DECIMAL(28,2)) AS importe
  FROM deleted GROUP BY id_venta) d ON v.id_venta=d.id_venta;
END;
GO
CREATE TRIGGER dbo.trg_detalle_update ON dbo.detalle_venta AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 UPDATE v SET total=v.total+cambios.importe
 FROM dbo.ventas v INNER JOIN
 (SELECT id_venta,CAST(SUM(diferencia) AS DECIMAL(28,2)) AS importe
  FROM (SELECT id_venta,subtotal AS diferencia FROM inserted
        UNION ALL SELECT id_venta,-subtotal FROM deleted) movimientos
  GROUP BY id_venta) cambios ON v.id_venta=cambios.id_venta;
END;
GO

-- Consultas de control (75 filas; ventas 6737; inventario 63458).
SELECT 'categorias' AS tabla,COUNT(*) AS registros FROM dbo.categorias
UNION ALL
SELECT 'proveedores' AS tabla,COUNT(*) AS registros FROM dbo.proveedores
UNION ALL
SELECT 'clientes' AS tabla,COUNT(*) AS registros FROM dbo.clientes
UNION ALL
SELECT 'productos' AS tabla,COUNT(*) AS registros FROM dbo.productos
UNION ALL
SELECT 'ventas' AS tabla,COUNT(*) AS registros FROM dbo.ventas
UNION ALL
SELECT 'detalle_venta' AS tabla,COUNT(*) AS registros FROM dbo.detalle_venta;
SELECT (SELECT SUM(total) FROM dbo.ventas) AS total_ventas,(SELECT SUM(stock*precio) FROM dbo.productos) AS valor_inventario;
SELECT id_detalle,cantidad,precio_unitario,subtotal FROM dbo.detalle_venta ORDER BY id_detalle;
SELECT fecha_registro,COUNT(*) AS productos FROM dbo.productos GROUP BY fecha_registro;
SELECT * FROM dbo.vista_inventario ORDER BY id_producto;
SELECT COUNT(*) AS ventas_inconsistentes FROM dbo.ventas v WHERE v.total<>(SELECT COALESCE(SUM(d.subtotal),0) FROM dbo.detalle_venta d WHERE d.id_venta=v.id_venta);
EXEC dbo.consultar_ventas_cliente @p_cliente=1;

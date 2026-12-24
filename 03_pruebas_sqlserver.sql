-- Ejecutar sobre inventario_sqlserver con autocommit y sin transacciones ajenas.
-- Pruebas temporales y restauración. DBeaver: seleccionar cada EXEC completo.
USE inventario_sqlserver;
GO
EXEC(N'
SET NOCOUNT ON;
DECLARE @antes DECIMAL(12,2), @insertado DECIMAL(12,2),
 @actualizado DECIMAL(12,2), @eliminado DECIMAL(12,2);
IF @@TRANCOUNT <> 0 THROW 50001, ''Hay una transaccion abierta'', 1;
BEGIN TRY
 BEGIN TRANSACTION;
 SELECT @antes=total FROM dbo.ventas WHERE id_venta=1;
 SET IDENTITY_INSERT dbo.detalle_venta ON;
 INSERT INTO dbo.detalle_venta(id_detalle,id_venta,id_producto,cantidad,precio_unitario)
 VALUES(-1,1,11,2,5.25),(-2,1,11,1,5.25);
 SET IDENTITY_INSERT dbo.detalle_venta OFF;
 SELECT @insertado=total FROM dbo.ventas WHERE id_venta=1;
 UPDATE dbo.detalle_venta SET cantidad=cantidad+1 WHERE id_detalle IN (-1,-2);
 SELECT @actualizado=total FROM dbo.ventas WHERE id_venta=1;
 DELETE FROM dbo.detalle_venta WHERE id_detalle IN (-1,-2);
 SELECT @eliminado=total FROM dbo.ventas WHERE id_venta=1;
 ROLLBACK TRANSACTION;
 SELECT @antes AS total_original,@insertado AS despues_insert,
 @actualizado AS despues_update,@eliminado AS despues_delete,
 total AS total_restaurado FROM dbo.ventas WHERE id_venta=1;
END TRY
BEGIN CATCH
 IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
 SET IDENTITY_INSERT dbo.detalle_venta OFF;
 THROW;
END CATCH;
');
GO
EXEC(N'
SET NOCOUNT ON;
DECLARE @check_resultado NVARCHAR(100), @fk_resultado NVARCHAR(100);
IF @@TRANCOUNT <> 0 THROW 50001, ''Hay una transaccion abierta'', 1;
BEGIN TRY
 BEGIN TRANSACTION;
 UPDATE dbo.productos SET precio=-1 WHERE id_producto=1;
 ROLLBACK TRANSACTION;
 SET @check_resultado=N''FALLO: aceptado'';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER()<>547 THROW;
 SET @check_resultado=N''CORRECTO: rechazado'';
END CATCH;
BEGIN TRY
 BEGIN TRANSACTION;
 UPDATE dbo.productos SET id_categoria=9999 WHERE id_producto=1;
 ROLLBACK TRANSACTION;
 SET @fk_resultado=N''FALLO: aceptado'';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER()<>547 THROW;
 SET @fk_resultado=N''CORRECTO: rechazado'';
END CATCH;
SELECT N''Precio negativo'' AS prueba,@check_resultado AS resultado
UNION ALL SELECT N''Categoria inexistente'',@fk_resultado;
');
GO
SELECT (SELECT COUNT(*) FROM dbo.detalle_venta) AS detalles,
 (SELECT SUM(total) FROM dbo.ventas) AS total_ventas,
 (SELECT SUM(stock*precio) FROM dbo.productos) AS valor_inventario;
SELECT COUNT(*) AS ventas_inconsistentes FROM dbo.ventas v
 WHERE v.total<>(SELECT COALESCE(SUM(d.subtotal),0) FROM dbo.detalle_venta d WHERE d.id_venta=v.id_venta);

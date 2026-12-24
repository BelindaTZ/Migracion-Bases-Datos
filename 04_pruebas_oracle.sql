-- Ejecutar como INVENTARIO_ORACLE. En DBeaver, seleccionar cada bloque
DECLARE
 v_antes NUMBER(12,2); v_insertado NUMBER(12,2);
 v_actualizado NUMBER(12,2); v_eliminado NUMBER(12,2);
 v_restaurado NUMBER(12,2); resultado SYS_REFCURSOR;
BEGIN
 SAVEPOINT prueba_triggers;
 SELECT total INTO v_antes FROM ventas WHERE id_venta=1;
 INSERT INTO detalle_venta(id_detalle,id_venta,id_producto,cantidad,precio_unitario)
 VALUES(-1,1,11,2,5.25),(-2,1,11,1,5.25);
 SELECT total INTO v_insertado FROM ventas WHERE id_venta=1;
 UPDATE detalle_venta SET cantidad=cantidad+1 WHERE id_detalle IN (-1,-2);
 SELECT total INTO v_actualizado FROM ventas WHERE id_venta=1;
 DELETE FROM detalle_venta WHERE id_detalle IN(-1,-2);
 SELECT total INTO v_eliminado FROM ventas WHERE id_venta=1;
 ROLLBACK TO prueba_triggers;
 SELECT total INTO v_restaurado FROM ventas WHERE id_venta=1;
 OPEN resultado FOR SELECT v_antes AS total_original,v_insertado AS despues_insert,
  v_actualizado AS despues_update,v_eliminado AS despues_delete,v_restaurado AS total_restaurado FROM dual;
 DBMS_SQL.RETURN_RESULT(resultado);
EXCEPTION WHEN OTHERS THEN
 ROLLBACK TO prueba_triggers;
 RAISE;
END;
/
DECLARE
 v_check_resultado VARCHAR2(100); v_fk_resultado VARCHAR2(100);
 v_check_codigo NUMBER; v_fk_codigo NUMBER;
 resultado SYS_REFCURSOR;
BEGIN
 SAVEPOINT prueba_integridad;
 BEGIN
  UPDATE productos SET precio=-1 WHERE id_producto=1;
  v_check_resultado:='FALLO: valor aceptado';
 EXCEPTION WHEN OTHERS THEN
  v_check_codigo:=SQLCODE;
  IF SQLCODE=-2290 THEN v_check_resultado:='CORRECTO: rechazado';
  ELSE RAISE; END IF;
 END;
 ROLLBACK TO prueba_integridad;
 BEGIN
  UPDATE productos SET id_categoria=9999 WHERE id_producto=1;
  v_fk_resultado:='FALLO: referencia aceptada';
 EXCEPTION WHEN OTHERS THEN
  v_fk_codigo:=SQLCODE;
  IF SQLCODE=-2291 THEN v_fk_resultado:='CORRECTO: rechazado';
  ELSE RAISE; END IF;
 END;
 ROLLBACK TO prueba_integridad;
 OPEN resultado FOR SELECT 'Precio negativo' AS prueba,v_check_resultado AS resultado,v_check_codigo AS codigo_error FROM dual
 UNION ALL SELECT 'Categoria inexistente',v_fk_resultado,v_fk_codigo FROM dual;
 DBMS_SQL.RETURN_RESULT(resultado);
EXCEPTION WHEN OTHERS THEN
 ROLLBACK TO prueba_integridad;
 RAISE;
END;
/
SELECT (SELECT COUNT(*) FROM detalle_venta) AS detalles,
 (SELECT SUM(total) FROM ventas) AS total_ventas,
 (SELECT SUM(stock*precio) FROM productos) AS valor_inventario FROM dual;
SELECT COUNT(*) AS ventas_inconsistentes FROM ventas v
 WHERE v.total<>(SELECT COALESCE(SUM(d.subtotal),0) FROM detalle_venta d WHERE d.id_venta=v.id_venta);

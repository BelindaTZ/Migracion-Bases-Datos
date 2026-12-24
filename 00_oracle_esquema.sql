-- Ejecutar como SYSTEM en FREEPDB1, una sola vez.
-- Reemplazar obligatoriamente el valor de ejemplo por una contraseña local propia.
CREATE USER inventario_oracle IDENTIFIED BY "CAMBIAR_POR_CLAVE_PROPIA"
 DEFAULT TABLESPACE USERS TEMPORARY TABLESPACE TEMP QUOTA 100M ON USERS;
GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE VIEW,
 CREATE PROCEDURE, CREATE TRIGGER TO inventario_oracle;
SELECT username,account_status,default_tablespace FROM dba_users WHERE username='INVENTARIO_ORACLE';

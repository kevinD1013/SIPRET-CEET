-- Las tres cuentas no tienen los mismos permisos. MySQL genera sus claves.
-- Ejecutar como root después de DDL y DML.
USE bd_prestamo_equipos;

-- 7. PERMISOS BÁSICOS DE MYSQL
-- Vistas sencillas para no mostrar todos los datos privados al usuario de prueba.
CREATE VIEW catalogo_disponible AS
SELECT codigo, marca, modelo, caracteristicas, id_categoria FROM equipos WHERE estado = 'Disponible';
CREATE VIEW historial_ana AS
SELECT id_prestamo, fecha_prestamo, fecha_estimada, fecha_real, estado
FROM prestamos WHERE id_usuario = 3;

-- Cuentas de laboratorio. MySQL genera sus claves al ejecutarlas; no las guardes en el repositorio.
-- Se usan nombres distintos a los del proyecto avanzado para evitar mezclar permisos.
CREATE USER 'admin_basico'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
CREATE USER 'almacen_basico'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
CREATE USER 'usuario_basico'@'localhost' IDENTIFIED BY RANDOM PASSWORD;

GRANT SELECT ON bd_prestamo_equipos.* TO 'admin_basico'@'localhost';
GRANT INSERT, UPDATE ON bd_prestamo_equipos.equipos TO 'admin_basico'@'localhost';
GRANT INSERT, UPDATE ON bd_prestamo_equipos.categorias_equipo TO 'admin_basico'@'localhost';
GRANT INSERT, UPDATE ON bd_prestamo_equipos.usuarios TO 'admin_basico'@'localhost';

GRANT SELECT ON bd_prestamo_equipos.equipos TO 'almacen_basico'@'localhost';
GRANT SELECT ON bd_prestamo_equipos.categorias_equipo TO 'almacen_basico'@'localhost';
GRANT SELECT (id_usuario,id_rol,nombre,documento,estado) ON bd_prestamo_equipos.usuarios TO 'almacen_basico'@'localhost';
GRANT SELECT, INSERT, UPDATE ON bd_prestamo_equipos.prestamos TO 'almacen_basico'@'localhost';
GRANT SELECT, INSERT ON bd_prestamo_equipos.detalle_prestamo TO 'almacen_basico'@'localhost';
GRANT SELECT, INSERT ON bd_prestamo_equipos.devoluciones TO 'almacen_basico'@'localhost';
GRANT UPDATE (estado) ON bd_prestamo_equipos.equipos TO 'almacen_basico'@'localhost';

-- Usuario de demostración: solo consulta el catálogo y el historial de Ana.
-- Las solicitudes se registran mediante almacén en este ejemplo académico.
GRANT SELECT ON bd_prestamo_equipos.catalogo_disponible TO 'usuario_basico'@'localhost';
GRANT SELECT ON bd_prestamo_equipos.historial_ana TO 'usuario_basico'@'localhost';
-- Ejemplo de retirar un permiso (no ejecutar en la instalación):
-- REVOKE SELECT ON bd_prestamo_equipos.historial_ana FROM 'usuario_basico'@'localhost';
SHOW GRANTS FOR 'admin_basico'@'localhost';
SHOW GRANTS FOR 'almacen_basico'@'localhost';
SHOW GRANTS FOR 'usuario_basico'@'localhost';


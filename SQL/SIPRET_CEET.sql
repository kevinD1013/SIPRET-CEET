-- SIPRET-CEET | ADSO IV | Archivo principal
-- Abre y ejecuta este archivo una sola vez en una instancia de práctica de MySQL 8.4.
-- No ejecutes encima de una base existente llamada bd_prestamo_equipos.
-- Si ejecutas este archivo, no ejecutes también los anexos.
-- Para estudiar, lee las secciones 1 a 3. La sección 5 agrega las reglas automáticas.
-- MySQL muestra claves generadas para las cuentas de laboratorio. No las compartas.

-- 1. CREAR LA BASE Y LAS TABLAS
CREATE DATABASE bd_prestamo_equipos CHARACTER SET utf8mb4;
USE bd_prestamo_equipos;

CREATE TABLE roles (
 id_rol INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(40) NOT NULL UNIQUE
);
CREATE TABLE usuarios (
 id_usuario INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_rol INT UNSIGNED NOT NULL,
 documento VARCHAR(20) NOT NULL UNIQUE,
 nombre VARCHAR(100) NOT NULL,
 tipo_institucional ENUM('Aprendiz','Instructor') NULL,
 correo VARCHAR(120) NOT NULL UNIQUE,
 telefono VARCHAR(20) NOT NULL,
 estado ENUM('Activo','Sancionado') NOT NULL DEFAULT 'Activo',
 cuenta_mysql VARCHAR(32) NULL UNIQUE,
 FOREIGN KEY (id_rol) REFERENCES roles(id_rol) ON DELETE RESTRICT
);
CREATE TABLE categorias_equipo (
 id_categoria INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(60) NOT NULL UNIQUE
);
CREATE TABLE equipos (
 id_equipo INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_categoria INT UNSIGNED NOT NULL,
 codigo VARCHAR(30) NOT NULL UNIQUE,
 serial VARCHAR(60) NOT NULL UNIQUE,
 marca VARCHAR(50) NOT NULL,
 modelo VARCHAR(60) NOT NULL,
 caracteristicas VARCHAR(250) NOT NULL,
 estado ENUM('Disponible','Prestado','En Mantenimiento','Dado de Baja') NOT NULL DEFAULT 'Disponible',
 FOREIGN KEY (id_categoria) REFERENCES categorias_equipo(id_categoria) ON DELETE RESTRICT,
 INDEX idx_catalogo (estado,id_categoria,marca)
);
CREATE TABLE prestamos (
 id_prestamo INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_usuario INT UNSIGNED NOT NULL,
 id_responsable INT UNSIGNED NULL,
 fecha_solicitud DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 fecha_prestamo DATETIME NOT NULL,
 fecha_estimada DATETIME NOT NULL,
 fecha_real DATETIME NULL,
 ambiente VARCHAR(80) NOT NULL,
 observaciones VARCHAR(250) NULL,
 estado ENUM('Pendiente','Activo','Devuelto','Rechazado') NOT NULL DEFAULT 'Pendiente',
 fecha_confirmacion DATETIME NULL,
 FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON DELETE RESTRICT,
 FOREIGN KEY (id_responsable) REFERENCES usuarios(id_usuario) ON DELETE RESTRICT,
 CHECK (fecha_estimada > fecha_prestamo),
 CHECK (fecha_real IS NULL OR fecha_real >= fecha_prestamo),
 CHECK ((estado='Devuelto' AND fecha_real IS NOT NULL) OR (estado<>'Devuelto' AND fecha_real IS NULL)),
 INDEX idx_vencimiento (estado,fecha_estimada),
 INDEX idx_usuario_estado (id_usuario,estado,fecha_estimada)
);
CREATE TABLE detalle_prestamo (
 id_detalle INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_prestamo INT UNSIGNED NOT NULL,
 id_equipo INT UNSIGNED NOT NULL,
 FOREIGN KEY (id_prestamo) REFERENCES prestamos(id_prestamo) ON DELETE RESTRICT,
 FOREIGN KEY (id_equipo) REFERENCES equipos(id_equipo) ON DELETE RESTRICT,
 UNIQUE (id_prestamo,id_equipo)
);
CREATE TABLE devoluciones (
 id_devolucion INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 id_detalle INT UNSIGNED NOT NULL UNIQUE,
 id_responsable INT UNSIGNED NOT NULL,
 fecha_entrega DATETIME NOT NULL,
 estado_fisico ENUM('Óptimo','Con novedad leve','Dañado') NOT NULL,
 reporta_falla BOOLEAN NOT NULL DEFAULT FALSE,
 observaciones VARCHAR(250) NULL,
 FOREIGN KEY (id_detalle) REFERENCES detalle_prestamo(id_detalle) ON DELETE RESTRICT,
 FOREIGN KEY (id_responsable) REFERENCES usuarios(id_usuario) ON DELETE RESTRICT,
 CHECK (reporta_falla IN (0,1)),
 CHECK (estado_fisico<>'Dañado' OR reporta_falla=1)
);

-- 2. AGREGAR DATOS Y PROBAR LAS CONSULTAS
-- 2. INSERTAR DATOS DE PRUEBA
INSERT INTO roles(id_rol,nombre) VALUES (1,'Administrador'),(2,'Responsable de Almacén'),(3,'Usuario');
INSERT INTO categorias_equipo(id_categoria,nombre) VALUES (1,'Portátil'),(2,'Proyector'),(3,'Tableta'),(4,'Cámara'),(5,'Kit de red');
INSERT INTO usuarios(id_usuario,id_rol,documento,nombre,tipo_institucional,correo,telefono,estado,cuenta_mysql) VALUES
(1,1,'DEMO001','Laura Torres',NULL,'admin@example.invalid','3000000001','Activo','admin_basico'),
(2,2,'DEMO002','Carlos Rojas',NULL,'almacen@example.invalid','3000000002','Activo','almacen_basico'),
(3,3,'DEMO003','Ana Pérez','Aprendiz','ana@example.invalid','3000000003','Activo','usuario_basico'),
(4,3,'DEMO004','Luis Gómez','Aprendiz','luis@example.invalid','3000000004','Activo',NULL),
(5,3,'DEMO005','Sara Díaz','Instructor','sara@example.invalid','3000000005','Activo',NULL),
(6,3,'DEMO006','Diego Ruiz','Aprendiz','diego@example.invalid','3000000006','Activo',NULL),
(7,3,'DEMO007','Paula Mora','Instructor','paula@example.invalid','3000000007','Activo',NULL),
(8,3,'DEMO008','Juan León','Aprendiz','juan@example.invalid','3000000008','Activo',NULL),
(9,3,'DEMO009','Elena Gil','Aprendiz','elena@example.invalid','3000000009','Activo',NULL),
(10,3,'DEMO010','Mateo Cruz','Aprendiz','mateo@example.invalid','3000000010','Activo',NULL),
(11,3,'DEMO011','Valeria Soto','Instructor','valeria@example.invalid','3000000011','Sancionado',NULL),
(12,3,'DEMO012','Andrés Silva','Aprendiz','andres@example.invalid','3000000012','Activo',NULL);
INSERT INTO equipos(id_equipo,id_categoria,codigo,serial,marca,modelo,caracteristicas) VALUES
(1,1,'PT-001','SN001','Lenovo','ThinkPad E14','16 GB RAM, SSD 512 GB'),
(2,1,'PT-002','SN002','HP','ProBook 440','8 GB RAM, SSD 256 GB'),
(3,1,'PT-003','SN003','Dell','Latitude 5420','16 GB RAM, SSD 512 GB'),
(4,2,'PR-001','SN004','Epson','EB-X49','HDMI, 3600 lúmenes'),
(5,2,'PR-002','SN005','BenQ','MS550','HDMI, 3600 lúmenes'),
(6,2,'PR-003','SN006','Epson','EX3260','HDMI, 3300 lúmenes'),
(7,3,'TB-001','SN007','Samsung','Galaxy Tab A8','64 GB, Wi-Fi'),
(8,3,'TB-002','SN008','Lenovo','Tab M10','64 GB, Wi-Fi'),
(9,3,'TB-003','SN009','Samsung','Galaxy Tab A9','64 GB, Wi-Fi'),
(10,4,'CA-001','SN010','Canon','EOS 2000D','24 MP'),
(11,4,'CA-002','SN011','Nikon','D3500','24 MP'),
(12,4,'CA-003','SN012','Sony','Alpha 6000','24 MP'),
(13,5,'KR-001','SN013','TP-Link','Kit básico','Switch y cables UTP'),
(14,5,'KR-002','SN014','Cisco','Kit práctica','Router y cables UTP'),
(15,5,'KR-003','SN015','D-Link','Kit laboratorio','Switch y patch cords');

-- Se guarda una fecha de referencia para todos los datos de prueba.
SET @fecha_base = NOW();
-- Los préstamos históricos tienen fecha real de devolución.
INSERT INTO prestamos (id_prestamo, id_usuario, id_responsable, fecha_solicitud,
 fecha_prestamo, fecha_estimada, fecha_real, ambiente, observaciones, estado, fecha_confirmacion) VALUES
(1,3,2,@fecha_base - INTERVAL 10 DAY,@fecha_base - INTERVAL 10 DAY,@fecha_base - INTERVAL 9 DAY,@fecha_base - INTERVAL 9 DAY,'A-201','Clase de software','Devuelto',@fecha_base - INTERVAL 10 DAY),
(2,4,2,@fecha_base - INTERVAL 8 DAY,@fecha_base - INTERVAL 8 DAY,@fecha_base - INTERVAL 7 DAY,@fecha_base - INTERVAL 7 DAY,'A-202','Práctica','Devuelto',@fecha_base - INTERVAL 8 DAY),
(3,5,2,@fecha_base - INTERVAL 6 DAY,@fecha_base - INTERVAL 6 DAY,@fecha_base - INTERVAL 5 DAY,@fecha_base - INTERVAL 5 DAY,'Auditorio','Presentación','Devuelto',@fecha_base - INTERVAL 6 DAY),
(4,6,2,@fecha_base - INTERVAL 5 DAY,@fecha_base - INTERVAL 5 DAY,@fecha_base - INTERVAL 4 DAY,@fecha_base - INTERVAL 4 DAY,'A-301','Redes','Devuelto',@fecha_base - INTERVAL 5 DAY),
(5,7,2,@fecha_base - INTERVAL 4 DAY,@fecha_base - INTERVAL 4 DAY,@fecha_base - INTERVAL 3 DAY,@fecha_base - INTERVAL 3 DAY,'A-203','Audiovisual','Devuelto',@fecha_base - INTERVAL 4 DAY),
(6,8,2,@fecha_base - INTERVAL 3 DAY,@fecha_base - INTERVAL 3 DAY,@fecha_base - INTERVAL 2 DAY,@fecha_base - INTERVAL 2 DAY,'A-204','Consulta','Devuelto',@fecha_base - INTERVAL 3 DAY),
(7,9,2,@fecha_base - INTERVAL 2 DAY,@fecha_base - INTERVAL 2 DAY,@fecha_base - INTERVAL 1 DAY,@fecha_base - INTERVAL 1 DAY,'A-205','Presentación','Devuelto',@fecha_base - INTERVAL 2 DAY),
(8,3,2,@fecha_base - INTERVAL 1 HOUR,@fecha_base - INTERVAL 1 HOUR,@fecha_base + INTERVAL 3 HOUR,NULL,'A-201','Desarrollo','Activo',@fecha_base - INTERVAL 1 HOUR),
(9,10,2,@fecha_base - INTERVAL 1 DAY,@fecha_base - INTERVAL 1 DAY,@fecha_base - INTERVAL 1 HOUR,NULL,'A-302','Préstamo vencido','Activo',@fecha_base - INTERVAL 1 DAY),
(10,12,2,@fecha_base - INTERVAL 1 HOUR,@fecha_base - INTERVAL 1 HOUR,@fecha_base + INTERVAL 2 HOUR,NULL,'A-303','Práctica','Activo',@fecha_base - INTERVAL 1 HOUR),
(11,4,NULL,@fecha_base,@fecha_base + INTERVAL 1 HOUR,@fecha_base + INTERVAL 4 HOUR,NULL,'A-202','Solicitud por validar','Pendiente',NULL);

-- Un préstamo puede incluir varios equipos.
INSERT INTO detalle_prestamo (id_detalle, id_prestamo, id_equipo) VALUES
(1,1,1),(2,1,4),(3,2,2),(4,2,7),(5,3,4),
(6,4,13),(7,4,14),(8,5,10),(9,6,1),(10,7,5),
(11,8,1),(12,8,4),(13,9,8),(14,10,13),(15,11,3);

-- Devoluciones históricas: 10 equipos devueltos.
INSERT INTO devoluciones (id_detalle, id_responsable, fecha_entrega, estado_fisico, reporta_falla, observaciones) VALUES
(1,2,@fecha_base - INTERVAL 9 DAY,'Óptimo',0,NULL),
(2,2,@fecha_base - INTERVAL 9 DAY,'Óptimo',0,NULL),
(3,2,@fecha_base - INTERVAL 7 DAY,'Óptimo',0,NULL),
(4,2,@fecha_base - INTERVAL 7 DAY,'Con novedad leve',0,'Marca superficial'),
(5,2,@fecha_base - INTERVAL 5 DAY,'Óptimo',0,NULL),
(6,2,@fecha_base - INTERVAL 4 DAY,'Óptimo',0,NULL),
(7,2,@fecha_base - INTERVAL 4 DAY,'Óptimo',0,NULL),
(8,2,@fecha_base - INTERVAL 3 DAY,'Dañado',1,'Falla de encendido'),
(9,2,@fecha_base - INTERVAL 2 DAY,'Óptimo',0,NULL),
(10,2,@fecha_base - INTERVAL 1 DAY,'Óptimo',0,NULL);

-- Los equipos de préstamos activos quedan prestados.
UPDATE equipos SET estado = 'Prestado' WHERE id_equipo IN (1,4,8,13);
UPDATE equipos SET estado = 'En Mantenimiento' WHERE id_equipo = 10;

-- 3. CRUD: crear, consultar, actualizar y eliminar un registro de prueba.
INSERT INTO categorias_equipo (id_categoria, nombre) VALUES (99,'Prueba');
SELECT * FROM categorias_equipo WHERE id_categoria = 99;
UPDATE categorias_equipo SET nombre = 'Prueba editada' WHERE id_categoria = 99;
SELECT * FROM categorias_equipo WHERE id_categoria = 99;
DELETE FROM categorias_equipo WHERE id_categoria = 99;
SELECT * FROM categorias_equipo;

-- 4. CONSULTAS SOLICITADAS EN LA GUÍA
-- Consulta 1: listado de equipos disponibles ordenado por categoría.
SELECT c.nombre AS categoria, e.codigo, e.marca, e.modelo
FROM equipos e
INNER JOIN categorias_equipo c ON e.id_categoria = c.id_categoria
WHERE e.estado = 'Disponible'
ORDER BY c.nombre, e.codigo;

-- Cantidad de equipos disponibles agrupados por categoría.
SELECT c.nombre AS categoria, COUNT(*) AS disponibles
FROM equipos e
INNER JOIN categorias_equipo c ON e.id_categoria = c.id_categoria
WHERE e.estado = 'Disponible'
GROUP BY c.nombre;

-- Consulta 2: préstamos activos y vencidos que aún no se devuelven.
SELECT u.nombre AS solicitante, e.codigo, e.marca,
       p.fecha_prestamo, p.fecha_estimada,
       CASE WHEN p.fecha_estimada < NOW() THEN 'Vencido' ELSE 'Activo' END AS situacion
FROM prestamos p
INNER JOIN usuarios u ON p.id_usuario = u.id_usuario
INNER JOIN detalle_prestamo d ON p.id_prestamo = d.id_prestamo
INNER JOIN equipos e ON d.id_equipo = e.id_equipo
LEFT JOIN devoluciones v ON d.id_detalle = v.id_detalle
WHERE p.estado = 'Activo' AND v.id_devolucion IS NULL;

-- Consulta 3: equipos más solicitados.
SELECT e.codigo, e.marca, COUNT(*) AS total_solicitudes
FROM detalle_prestamo d
INNER JOIN equipos e ON d.id_equipo = e.id_equipo
INNER JOIN prestamos p ON d.id_prestamo = p.id_prestamo
WHERE p.estado <> 'Rechazado'
GROUP BY e.codigo, e.marca
ORDER BY total_solicitudes DESC;

-- Consulta 4: devolver el préstamo 10, que tiene un solo equipo (13).
SELECT * FROM prestamos WHERE id_prestamo = 10;
SELECT * FROM equipos WHERE id_equipo = 13;
START TRANSACTION;
SET @fecha_entrega = NOW();
INSERT INTO devoluciones (id_detalle,id_responsable,fecha_entrega,estado_fisico,reporta_falla,observaciones)
VALUES (14,2,@fecha_entrega,'Óptimo',0,'Entrega sin daños');
UPDATE prestamos SET fecha_real = @fecha_entrega, estado = 'Devuelto' WHERE id_prestamo = 10;
UPDATE equipos SET estado = 'Disponible' WHERE id_equipo = 13;
COMMIT;
SELECT * FROM prestamos WHERE id_prestamo = 10;
SELECT * FROM equipos WHERE id_equipo = 13;

-- 5. CONSULTAS ADICIONALES
-- Préstamos de los últimos siete días.
SELECT * FROM prestamos WHERE fecha_prestamo BETWEEN NOW() - INTERVAL 7 DAY AND NOW();
-- Filtros del catálogo.
SELECT * FROM equipos WHERE estado = 'Disponible' AND marca = 'Dell' AND caracteristicas LIKE '%16 GB%';
-- Historial de un equipo, incluso si aún no se ha devuelto.
SELECT e.codigo, p.id_prestamo, p.fecha_prestamo, v.fecha_entrega, v.estado_fisico
FROM equipos e
INNER JOIN detalle_prestamo d ON e.id_equipo = d.id_equipo
INNER JOIN prestamos p ON d.id_prestamo = p.id_prestamo
LEFT JOIN devoluciones v ON d.id_detalle = v.id_detalle
WHERE e.id_equipo = 1;
-- Novedades técnicas.
SELECT * FROM devoluciones WHERE estado_fisico <> 'Óptimo';
-- Usuarios sancionados.
SELECT * FROM usuarios WHERE estado = 'Sancionado';
-- Usuarios con préstamos vencidos.
SELECT DISTINCT u.id_usuario, u.nombre
FROM usuarios u INNER JOIN prestamos p ON u.id_usuario = p.id_usuario
WHERE p.estado = 'Activo' AND p.fecha_estimada < NOW();

-- 6. REGLAS DE NEGOCIO: consultas de validación antes de prestar.
-- Si no devuelve registros, el usuario 11 NO puede solicitar.
SELECT id_usuario, nombre FROM usuarios WHERE id_usuario = 11 AND estado = 'Activo' AND id_rol = 3;
-- Si devuelve registros, el usuario 10 NO puede solicitar.
SELECT * FROM prestamos WHERE id_usuario = 10 AND estado = 'Activo' AND fecha_estimada < NOW();
-- Si no devuelve registros, el equipo 1 NO se puede prestar.
SELECT * FROM equipos WHERE id_equipo = 1 AND estado = 'Disponible';
-- Ejemplo de eliminación prohibida por llave foránea (ejecutar por separado):
-- DELETE FROM equipos WHERE id_equipo = 1;
-- En esta versión el responsable comprueba las consultas ANTES de registrar o confirmar.
-- Solicitud 11: el solicitante y TODOS los equipos deben pasar estas revisiones.
SELECT p.id_prestamo, u.nombre, u.estado
FROM prestamos p INNER JOIN usuarios u ON p.id_usuario = u.id_usuario
WHERE p.id_prestamo = 11 AND p.estado = 'Pendiente';
SELECT e.codigo, e.estado
FROM detalle_prestamo d INNER JOIN equipos e ON d.id_equipo = e.id_equipo
WHERE d.id_prestamo = 11;
SELECT * FROM prestamos WHERE id_usuario = 4 AND estado = 'Activo' AND fecha_estimada < NOW();
-- Si el usuario está activo, no hay vencidos, todos los equipos están disponibles
-- y la fecha estimada todavía es futura, ejecutar al entregar físicamente estas instrucciones JUNTAS (ejemplo opcional):
-- START TRANSACTION;
-- UPDATE prestamos SET estado='Activo', id_responsable=2, fecha_prestamo=NOW(), fecha_confirmacion=NOW() WHERE id_prestamo=11;
-- UPDATE equipos SET estado='Prestado' WHERE id_equipo=3;
-- COMMIT;
-- Si devuelve con falla, actualizar el equipo a 'En Mantenimiento', no a 'Disponible'.
-- Para varios equipos, devolver cada detalle y cerrar el préstamo solo al entregar todos.

-- 8. COMPROBAR CANTIDAD DE REGISTROS
SELECT COUNT(*) AS total_usuarios FROM usuarios;
SELECT COUNT(*) AS total_equipos FROM equipos;
SELECT COUNT(*) AS total_prestamos FROM prestamos;
SELECT COUNT(*) AS total_detalles FROM detalle_prestamo;
SELECT COUNT(*) AS total_devoluciones FROM devoluciones;
-- FIN. Las reglas de negocio no son automáticas en esta versión didáctica.

-- 3. CREAR LAS CUENTAS Y DAR PERMISOS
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

-- 4. REVISAR LAS REGLAS CON CONSULTAS
-- Usuario sancionado: debe mostrar cero filas.
SELECT * FROM usuarios WHERE id_usuario=11 AND estado='Activo';
-- Usuario con préstamo vencido: debe mostrar el préstamo 9.
SELECT * FROM prestamos WHERE id_usuario=10 AND estado='Activo' AND fecha_estimada<NOW();
-- Equipo prestado: debe mostrar cero filas.
SELECT * FROM equipos WHERE id_equipo=1 AND estado='Disponible';
-- Inconsistencias: debe mostrar cero filas (equipos activos no devueltos y no prestados).
SELECT e.codigo,e.estado FROM equipos e
INNER JOIN detalle_prestamo d ON e.id_equipo=d.id_equipo
INNER JOIN prestamos p ON d.id_prestamo=p.id_prestamo
LEFT JOIN devoluciones v ON d.id_detalle=v.id_detalle
WHERE p.estado='Activo' AND v.id_devolucion IS NULL AND e.estado<>'Prestado';
-- Duplicidad de equipos en préstamos activos: debe mostrar cero filas.
SELECT d.id_equipo, COUNT(*) AS total FROM detalle_prestamo d
INNER JOIN prestamos p ON d.id_prestamo=p.id_prestamo
LEFT JOIN devoluciones v ON d.id_detalle=v.id_detalle
WHERE p.estado='Activo' AND v.id_devolucion IS NULL
GROUP BY d.id_equipo HAVING COUNT(*)>1;
-- Los siguientes ejemplos generan error intencional. Quitar -- y ejecutar uno a la vez.
-- DELETE FROM equipos WHERE id_equipo=1; -- FK: tiene historial.
-- INSERT INTO categorias_equipo (nombre) VALUES ('Portátil'); -- UNIQUE: ya existe.
-- UPDATE prestamos SET fecha_estimada=fecha_prestamo WHERE id_prestamo=8; -- CHECK: fecha inválida.
-- Las tres primeras comprobaciones requieren que almacén respete el resultado.

-- 5. AUTOMATIZAR SOLICITUDES, ENTREGAS Y DEVOLUCIONES
DELIMITER $$

-- Un préstamo nuevo debe comenzar como solicitud de un usuario habilitado.
CREATE TRIGGER validar_solicitud
BEFORE INSERT ON prestamos FOR EACH ROW
BEGIN
    IF NEW.estado <> 'Pendiente' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El préstamo nuevo debe empezar pendiente';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM usuarios
        WHERE id_usuario = NEW.id_usuario AND id_rol = 3 AND estado = 'Activo'
    ) OR EXISTS (
        SELECT 1 FROM prestamos
        WHERE id_usuario = NEW.id_usuario AND estado = 'Activo' AND fecha_estimada < NOW()
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solicitante no habilitado o con préstamo vencido';
    END IF;
END$$

-- Al confirmar, los equipos pasan a Prestado. Si alguno no está disponible, no se guarda el cambio.
CREATE TRIGGER confirmar_prestamo
BEFORE UPDATE ON prestamos FOR EACH ROW
BEGIN
    DECLARE total_equipos INT;
    IF NEW.estado = 'Activo' AND OLD.estado <> 'Activo' THEN
        IF OLD.estado <> 'Pendiente' OR NOT EXISTS (
            SELECT 1 FROM usuarios WHERE id_usuario = NEW.id_responsable
            AND id_rol = 2 AND estado = 'Activo'
        ) OR NEW.fecha_estimada <= NOW() THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Se necesita una solicitud pendiente, almacén habilitado y plazo vigente';
        END IF;
        IF NOT EXISTS (
            SELECT 1 FROM usuarios WHERE id_usuario = NEW.id_usuario AND id_rol = 3 AND estado = 'Activo'
        ) OR EXISTS (
            SELECT 1 FROM prestamos
            WHERE id_usuario = NEW.id_usuario AND id_prestamo <> OLD.id_prestamo
              AND estado = 'Activo' AND fecha_estimada < NOW()
        ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solicitante no habilitado o con préstamo vencido';
        END IF;
        SELECT COUNT(*) INTO total_equipos FROM detalle_prestamo WHERE id_prestamo = OLD.id_prestamo;
        IF total_equipos = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Agrega al menos un equipo';
        END IF;
        UPDATE equipos e JOIN detalle_prestamo d ON d.id_equipo = e.id_equipo
        SET e.estado = 'Prestado'
        WHERE d.id_prestamo = OLD.id_prestamo AND e.estado = 'Disponible';
        IF ROW_COUNT() <> total_equipos THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hay un equipo que no está disponible';
        END IF;
        SET NEW.fecha_prestamo = NOW(), NEW.fecha_confirmacion = NOW();
    END IF;
END$$

-- Solo se pueden añadir equipos disponibles a una solicitud pendiente.
CREATE TRIGGER validar_detalle
BEFORE INSERT ON detalle_prestamo FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM prestamos WHERE id_prestamo = NEW.id_prestamo AND estado = 'Pendiente')
       OR NOT EXISTS (SELECT 1 FROM equipos WHERE id_equipo = NEW.id_equipo AND estado = 'Disponible') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Selecciona un equipo disponible para una solicitud pendiente';
    END IF;
END$$

-- RF-04: cambia el estado al devolver cada equipo y cierra al recibir el último.
CREATE TRIGGER aplicar_devolucion
AFTER INSERT ON devoluciones FOR EACH ROW
BEGIN
    DECLARE v_prestamo INT UNSIGNED;
    DECLARE v_equipo INT UNSIGNED;
    DECLARE v_inicio DATETIME;
    DECLARE v_cierre DATETIME;
    DECLARE v_estado VARCHAR(12);
    SELECT p.id_prestamo, d.id_equipo, p.fecha_prestamo, p.estado
      INTO v_prestamo, v_equipo, v_inicio, v_estado
    FROM detalle_prestamo d JOIN prestamos p ON p.id_prestamo = d.id_prestamo
    WHERE d.id_detalle = NEW.id_detalle FOR UPDATE;
    IF v_estado <> 'Activo' OR NEW.fecha_entrega < v_inicio OR NEW.fecha_entrega > NOW()
       OR NOT EXISTS (
            SELECT 1 FROM usuarios WHERE id_usuario = NEW.id_responsable AND id_rol = 2 AND estado = 'Activo'
       ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Revisa el estado, la fecha y el responsable de la devolución';
    END IF;
    UPDATE equipos
    SET estado = IF(NEW.reporta_falla = 1, 'En Mantenimiento', 'Disponible')
    WHERE id_equipo = v_equipo;
    IF NOT EXISTS (
        SELECT 1 FROM detalle_prestamo d
        LEFT JOIN devoluciones v ON v.id_detalle = d.id_detalle
        WHERE d.id_prestamo = v_prestamo AND v.id_devolucion IS NULL
    ) THEN
        SELECT MAX(v.fecha_entrega) INTO v_cierre
        FROM devoluciones v JOIN detalle_prestamo d ON d.id_detalle = v.id_detalle
        WHERE d.id_prestamo = v_prestamo;
        UPDATE prestamos SET estado = 'Devuelto', fecha_real = v_cierre
        WHERE id_prestamo = v_prestamo;
    END IF;
END$$

-- Tomamos el id del usuario conectado. Así no puede pedir a nombre de otra persona.
CREATE PROCEDURE solicitar_equipo(
    IN p_equipo INT UNSIGNED, IN p_inicio DATETIME, IN p_fin DATETIME,
    IN p_ambiente VARCHAR(80), IN p_observaciones VARCHAR(250)
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_usuario INT UNSIGNED;
    DECLARE v_solicitud INT UNSIGNED;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    SELECT MAX(id_usuario) INTO v_usuario FROM usuarios
    WHERE cuenta_mysql = SUBSTRING_INDEX(USER(), '@', 1) AND id_rol = 3;
    IF v_usuario IS NULL OR p_inicio < NOW() OR p_ambiente IS NULL OR TRIM(p_ambiente) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cuenta solicitante, fecha futura y ambiente son obligatorios';
    END IF;
    INSERT INTO prestamos(id_usuario, fecha_prestamo, fecha_estimada, ambiente, observaciones)
    VALUES (v_usuario, p_inicio, p_fin, p_ambiente, p_observaciones);
    SET v_solicitud = LAST_INSERT_ID();
    INSERT INTO detalle_prestamo(id_prestamo, id_equipo) VALUES(v_solicitud, p_equipo);
    COMMIT;
    SELECT v_solicitud AS solicitud_creada;
END$$

CREATE PROCEDURE agregar_equipo_solicitud(IN p_solicitud INT UNSIGNED, IN p_equipo INT UNSIGNED)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_solicitud INT UNSIGNED;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    SELECT p.id_prestamo INTO v_solicitud
    FROM prestamos p JOIN usuarios u ON u.id_usuario = p.id_usuario
    WHERE p.id_prestamo = p_solicitud AND p.estado = 'Pendiente' AND u.estado = 'Activo'
      AND u.cuenta_mysql = SUBSTRING_INDEX(USER(), '@', 1) FOR UPDATE;
    IF v_solicitud IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo puedes modificar tus solicitudes pendientes';
    END IF;
    INSERT INTO detalle_prestamo(id_prestamo, id_equipo) VALUES (v_solicitud, p_equipo);
    COMMIT;
END$$

DELIMITER ;
CREATE SQL SECURITY DEFINER VIEW mi_historial AS
SELECT p.id_prestamo, p.fecha_prestamo, p.fecha_estimada, p.fecha_real, p.estado
FROM prestamos p JOIN usuarios u ON u.id_usuario = p.id_usuario
WHERE u.cuenta_mysql = SUBSTRING_INDEX(USER(), '@', 1);

REVOKE SELECT ON bd_prestamo_equipos.historial_ana FROM 'usuario_basico'@'localhost';
GRANT SELECT ON bd_prestamo_equipos.mi_historial TO 'usuario_basico'@'localhost';
GRANT EXECUTE ON PROCEDURE bd_prestamo_equipos.solicitar_equipo TO 'usuario_basico'@'localhost';
GRANT EXECUTE ON PROCEDURE bd_prestamo_equipos.agregar_equipo_solicitud TO 'usuario_basico'@'localhost';

-- 6. PROBAR LA DEVOLUCIÓN PARCIAL SIN GUARDAR CAMBIOS
START TRANSACTION;

-- El préstamo 8 tiene dos equipos. Al devolver el primero sigue activo.
SELECT id_prestamo, estado, fecha_real FROM prestamos WHERE id_prestamo = 8;
INSERT INTO devoluciones
    (id_detalle, id_responsable, fecha_entrega, estado_fisico, reporta_falla)
VALUES (11, 2, NOW(), 'Óptimo', 0);
SELECT id_prestamo, estado, fecha_real FROM prestamos WHERE id_prestamo = 8;
SELECT codigo, estado FROM equipos WHERE id_equipo IN (1, 4) ORDER BY id_equipo;

-- El segundo vuelve con falla. El préstamo se cierra automáticamente.
INSERT INTO devoluciones
    (id_detalle, id_responsable, fecha_entrega, estado_fisico, reporta_falla)
VALUES (12, 2, NOW(), 'Dañado', 1);
SELECT id_prestamo, estado, fecha_real FROM prestamos WHERE id_prestamo = 8;
SELECT codigo, estado FROM equipos WHERE id_equipo IN (1, 4) ORDER BY id_equipo;

ROLLBACK;

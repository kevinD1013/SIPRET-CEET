-- Practica con cuatro casos: catálogo, vencidos, equipos más pedidos y devolución.
-- Ejecutar después del DDL, una sola vez.
USE bd_prestamo_equipos;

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

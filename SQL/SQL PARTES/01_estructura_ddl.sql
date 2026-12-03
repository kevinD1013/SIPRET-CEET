-- Empieza aquí: crea las siete tablas, sus llaves y las reglas de cada dato.
-- SIPRET-CEET | SQL básico | ADSO IV trimestre
-- Usar una base nueva. Probado con MySQL 8.4.13.
-- Si ya existe bd_prestamo_equipos, no ejecutar encima del proyecto anterior.
-- Esta versión académica utiliza operaciones manuales y no procedimientos.
-- Esta base es de práctica; el prototipo no está conectado a ella.

-- 1. CREAR BASE DE DATOS Y TABLAS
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



/* =====================================================
   CREACIÓN Y SELECCIÓN DE BASE DE DATOS
   ===================================================== */

DROP DATABASE IF EXISTS barrio_db;

CREATE DATABASE barrio_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_general_ci;

USE barrio_db;

/* =====================================================
   ELIMINACIÓN DE TABLAS (PARA EVITAR ERROR 1050)
   ===================================================== */

DROP TABLE IF EXISTS visita;
DROP TABLE IF EXISTS solicitud_recurso;
DROP TABLE IF EXISTS recurso;
DROP TABLE IF EXISTS solicitud;
DROP TABLE IF EXISTS usuario;
DROP TABLE IF EXISTS vivienda;
DROP TABLE IF EXISTS residente;
DROP TABLE IF EXISTS estado;
DROP TABLE IF EXISTS tipo_solicitud;

/* =====================================================
   TABLAS MAESTRAS
   ===================================================== */

-- 1. Tipos de solicitud
CREATE TABLE tipo_solicitud (
    tipo_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT
);

-- 2. Estados de solicitud
CREATE TABLE estado (
    estado_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

-- 3. Residentes
CREATE TABLE residente (
    residente_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    correo VARCHAR(100)
);

-- 4. Viviendas
CREATE TABLE vivienda (
    vivienda_id INT AUTO_INCREMENT PRIMARY KEY,
    direccion VARCHAR(200) NOT NULL,
    barrio VARCHAR(100),
    bloque VARCHAR(20),
    piso VARCHAR(10),
    residente_id INT,
    FOREIGN KEY (residente_id) REFERENCES residente(residente_id)
        ON DELETE SET NULL
);

/* =====================================================
   USUARIOS DEL SISTEMA
   ===================================================== */

CREATE TABLE usuario (
    usuario_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    nombre_completo VARCHAR(120),
    rol ENUM('admin','coordinador','tecnico','recepcion') DEFAULT 'tecnico'
);

/* =====================================================
   TABLAS PRINCIPALES
   ===================================================== */

CREATE TABLE solicitud (
    solicitud_id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    vivienda_id INT,
    residente_id INT,
    tipo_id INT,
    estado_id INT,
    descripcion TEXT,
    prioridad ENUM('baja','media','alta') DEFAULT 'media',
    fecha_cierre DATETIME NULL,

    FOREIGN KEY (vivienda_id) REFERENCES vivienda(vivienda_id) ON DELETE SET NULL,
    FOREIGN KEY (residente_id) REFERENCES residente(residente_id) ON DELETE SET NULL,
    FOREIGN KEY (tipo_id) REFERENCES tipo_solicitud(tipo_id) ON DELETE RESTRICT,
    FOREIGN KEY (estado_id) REFERENCES estado(estado_id) ON DELETE RESTRICT
);

/* =====================================================
   RECURSOS Y ASIGNACIONES (M:N)
   ===================================================== */

CREATE TABLE recurso (
    recurso_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    tipo VARCHAR(50),
    estado_recurso VARCHAR(50)
);

CREATE TABLE solicitud_recurso (
    asign_id INT AUTO_INCREMENT PRIMARY KEY,
    solicitud_id INT NOT NULL,
    recurso_id INT NOT NULL,
    usuario_id INT NULL,
    fecha_asignacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    fecha_finalizacion DATETIME NULL,
    observaciones TEXT,

    FOREIGN KEY (solicitud_id) REFERENCES solicitud(solicitud_id) ON DELETE CASCADE,
    FOREIGN KEY (recurso_id) REFERENCES recurso(recurso_id) ON DELETE RESTRICT,
    FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id) ON DELETE SET NULL
);

/* =====================================================
   HISTORIAL DE VISITAS
   ===================================================== */

CREATE TABLE visita (
    visita_id INT AUTO_INCREMENT PRIMARY KEY,
    solicitud_id INT NOT NULL,
    usuario_id INT NULL,
    fecha_visita DATETIME NOT NULL,
    resultado TEXT,
    costo DECIMAL(10,2) DEFAULT 0,

    FOREIGN KEY (solicitud_id) REFERENCES solicitud(solicitud_id) ON DELETE CASCADE,
    FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id) ON DELETE SET NULL
);

/* =====================================================
   ÍNDICES
   ===================================================== */

CREATE INDEX idx_solicitud_estado ON solicitud(estado_id);
CREATE INDEX idx_solicitud_tipo   ON solicitud(tipo_id);
CREATE INDEX idx_visita_solicitud ON visita(solicitud_id);
CREATE INDEX idx_codigo_solicitud ON solicitud(codigo);

/* =====================================================
   INSERTS DE DATOS
   ===================================================== */

-- Tipos de solicitud
INSERT INTO tipo_solicitud (nombre, descripcion) VALUES
('Alumbrado público', 'Fallas en luminarias o postes de luz'),
('Recolección de basuras', 'Acumulación o falta de recolección'),
('Poda de árboles', 'Ramas peligrosas o árboles que afectan la vía'),
('Baches en la vía', 'Huecos o daños en la capa asfáltica'),
('Ruido excesivo', 'Reportes de ruido en horas no permitidas');

-- Estados
INSERT INTO estado (nombre) VALUES
('Registrada'),
('En proceso'),
('Asignada'),
('En visita'),
('Resuelta'),
('Cerrada');

-- Residentes
INSERT INTO residente (nombre, telefono, correo) VALUES
('Carlos Rojas', '3112223344', 'carlos.rojas@mail.com'),
('Ana Torres', '3109988776', 'ana.torres@mail.com'),
('Edwin Ospina', '3205566778', 'edwin.ospina@mail.com'),
('María López', '3115558899', 'maria.lopez@mail.com'),
('Jorge Pérez', '3137788990', 'jorge.perez@mail.com');

-- Viviendas
INSERT INTO vivienda (direccion, barrio, bloque, piso, residente_id) VALUES
('Calle 10 #15-22', 'El Prado', 'A', '2', 1),
('Carrera 7 #20-05', 'El Prado', 'B', '1', 2),
('Calle 12 #18-40', 'El Porvenir', 'C', '3', 3),
('Calle 8 #10-55', 'El Centro', 'D', '2', 4),
('Carrera 4 #14-22', 'La Esperanza', 'E', '1', 5);

-- Usuarios
INSERT INTO usuario (username, nombre_completo, rol) VALUES
('admin1', 'Administrador General', 'admin'),
('coord1', 'Coordinador Zonal', 'coordinador'),
('tec1', 'Tecnico Alumbrado', 'tecnico'),
('tec2', 'Tecnico Vías', 'tecnico'),
('recep1', 'Operador Mesa de Ayuda', 'recepcion');

-- Recursos
INSERT INTO recurso (nombre, tipo, estado_recurso) VALUES
('Camioneta 4x4', 'Vehículo', 'Disponible'),
('Kit de herramientas eléctricas', 'Herramienta', 'Disponible'),
('Cuadrilla de poda', 'Personal', 'Ocupado'),
('Motoguadaña', 'Equipo', 'Disponible'),
('Camión de recolección', 'Vehículo', 'Disponible');

-- Solicitudes
INSERT INTO solicitud (codigo, vivienda_id, residente_id, tipo_id, estado_id, descripcion, prioridad) VALUES
('SOL-001', 1, 1, 1, 1, 'Poste de luz no funciona frente a la vivienda.', 'alta'),
('SOL-002', 2, 2, 2, 1, 'Acumulación de basura hace más de una semana.', 'media'),
('SOL-003', 3, 3, 3, 1, 'Árbol con ramas peligrosas cerca de cables.', 'alta'),
('SOL-004', 4, 4, 4, 1, 'Hueco grande en la vía principal.', 'alta'),
('SOL-005', 5, 5, 5, 1, 'Ruido excesivo en horas de la noche.', 'media'),
('SOL-006', 1, 1, 1, 2, 'Otra falla de alumbrado.', 'baja'),
('SOL-007', 2, 2, 4, 2, 'Pequeños baches cerca de la esquina.', 'media'),
('SOL-008', 3, 3, 3, 3, 'Solicitud repetida poda.', 'media'),
('SOL-009', 4, 4, 2, 3, 'Basura acumulada por festividad.', 'alta'),
('SOL-010', 5, 5, 1, 2, 'Zona oscura peligrosa.', 'alta');

-- Asignación de recursos
INSERT INTO solicitud_recurso (solicitud_id, recurso_id, usuario_id, observaciones) VALUES
(1, 1, 3, 'Se asigna camioneta para inspección del poste'),
(1, 2, 3, 'Se asigna kit de herramientas'),
(3, 3, 2, 'Cuadrilla de poda programada'),
(4, 4, 4, 'Se asigna motoguadaña para despeje de vía'),
(2, 5, 2, 'Camión de recolección asignado'),
(7, 1, 4, 'Visita preliminar programada'),
(8, 3, 2, 'Poda en proceso'),
(10, 1, 3, 'Revisión de alumbrado en zona peligrosa');

-- Visitas
INSERT INTO visita (solicitud_id, usuario_id, fecha_visita, resultado, costo) VALUES
(1, 3, '2025-01-10 09:00:00', 'Se confirmó daño en luminaria.', 0),
(1, 3, '2025-01-12 14:00:00', 'Reemplazo de bombillo completado.', 45.00),
(3, 2, '2025-01-11 08:00:00', 'Poda prioritaria requerida.', 0),
(4, 4, '2025-01-09 10:30:00', 'Hueco requiere mezcla asfáltica.', 120.00),
(7, 4, '2025-01-15 16:00:00', 'Bache menor reparado.', 30.00),
(10, 3, '2025-01-18 19:00:00', 'Iluminación parcialmente restablecida.', 60.00);

/* ============================================================
   CONSULTAS
   ============================================================ */

-- 1. Solicitudes con su tipo y estado
SELECT s.solicitud_id, s.codigo, ts.nombre AS tipo, e.nombre AS estado
FROM solicitud s
JOIN tipo_solicitud ts ON s.tipo_id = ts.tipo_id
JOIN estado e ON s.estado_id = e.estado_id;

-- 2. Solicitudes con datos del residente y vivienda
SELECT s.codigo, r.nombre AS residente, v.direccion, v.barrio
FROM solicitud s
JOIN residente r ON s.residente_id = r.residente_id
JOIN vivienda v ON s.vivienda_id = v.vivienda_id;

-- 3. Usuario asignado a recursos
SELECT s.codigo, u.nombre_completo AS asignado_a, sr.observaciones
FROM solicitud s
JOIN solicitud_recurso sr ON s.solicitud_id = sr.solicitud_id
JOIN usuario u ON sr.usuario_id = u.usuario_id;

-- 4. Recursos asignados
SELECT s.codigo, r.nombre AS recurso, r.tipo, sr.fecha_asignacion
FROM solicitud s
JOIN solicitud_recurso sr ON s.solicitud_id = sr.solicitud_id
JOIN recurso r ON sr.recurso_id = r.recurso_id;

-- 5. Historial visitas
SELECT s.codigo, v.fecha_visita, v.resultado, v.costo
FROM solicitud s
JOIN visita v ON s.solicitud_id = v.solicitud_id
ORDER BY v.fecha_visita;

-- 6. Técnico de cada visita
SELECT s.codigo, u.nombre_completo AS tecnico, v.fecha_visita, v.resultado
FROM visita v
JOIN solicitud s ON v.solicitud_id = s.solicitud_id
JOIN usuario u ON v.usuario_id = u.usuario_id;

-- 7. Total solicitudes por tipo
SELECT ts.nombre AS tipo_solicitud, COUNT(*) AS total
FROM solicitud s
JOIN tipo_solicitud ts ON s.tipo_id = ts.tipo_id
GROUP BY ts.nombre;

-- 8. Total solicitudes por estado
SELECT e.nombre AS estado, COUNT(*) AS total
FROM solicitud s
JOIN estado e ON s.estado_id = e.estado_id
GROUP BY e.nombre;

-- 9. Costo total por solicitud
SELECT s.codigo, SUM(v.costo) AS costo_total
FROM solicitud s
JOIN visita v ON s.solicitud_id = v.solicitud_id
GROUP BY s.codigo;

-- 10. Última visita por solicitud
SELECT s.codigo, v.fecha_visita, v.resultado
FROM solicitud s
JOIN visita v ON s.solicitud_id = v.solicitud_id
WHERE v.fecha_visita = (
    SELECT MAX(v2.fecha_visita)
    FROM visita v2
    WHERE v2.solicitud_id = s.solicitud_id
);

/* ============================================================
   FUNCIÓN 1 DEL DBA: USUARIOS Y ROLES
   ============================================================ */

CREATE USER IF NOT EXISTS 'usuario_consulta'@'%' IDENTIFIED BY 'Segura123*';
GRANT SELECT ON barrio_db.* TO 'usuario_consulta'@'%';

/* ============================================================
   FUNCIÓN 2 DEL DBA: BACKUP LÓGICO
   ============================================================ */

CREATE TABLE IF NOT EXISTS solicitud_backup LIKE solicitud;
INSERT INTO solicitud_backup SELECT * FROM solicitud;

/* ============================================================
   FUNCIÓN 3 DEL DBA: OPTIMIZACIÓN (ÍNDICES)
   ============================================================ */

-- YA SE CREÓ EL ÍNDICE idx_codigo_solicitud ARRIBA

/* ============================================================
   FUNCIÓN 4 DEL DBA: MONITOREO
   ============================================================ */

SELECT 
    'tipo_solicitud', COUNT(*) FROM tipo_solicitud
UNION ALL
SELECT 'estado', COUNT(*) FROM estado
UNION ALL
SELECT 'residente', COUNT(*) FROM residente
UNION ALL
SELECT 'vivienda', COUNT(*) FROM vivienda
UNION ALL
SELECT 'usuario', COUNT(*) FROM usuario
UNION ALL
SELECT 'solicitud', COUNT(*) FROM solicitud
UNION ALL
SELECT 'recurso', COUNT(*) FROM recurso
UNION ALL
SELECT 'solicitud_recurso', COUNT(*) FROM solicitud_recurso
UNION ALL
SELECT 'visita', COUNT(*) FROM visita;

/* ============================================================
   FUNCIÓN 5 DEL DBA: PROCEDIMIENTO AUTOMÁTICO
   ============================================================ */

DELIMITER $$

CREATE PROCEDURE cerrar_solicitud(IN p_codigo VARCHAR(30))
BEGIN
    UPDATE solicitud
    SET estado_id = (SELECT estado_id FROM estado WHERE nombre = 'Cerrada'),
        fecha_cierre = NOW()
    WHERE codigo = p_codigo;
END $$

DELIMITER ;

CALL cerrar_solicitud('SOL-005');










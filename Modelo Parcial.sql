-- ============================================================
-- BASE DE DATOS: Sistema de Reservas de Hotel
-- ============================================================
CREATE DATABASE IF NOT EXISTS hotel_db;
USE hotel_db;

-- ============================================================
-- TABLA: tipoHabitacion
-- ============================================================
CREATE TABLE tipoHabitacion (
    idTipoHabitacion INT AUTO_INCREMENT PRIMARY KEY,
    nombreTipo VARCHAR(100) NOT NULL,
    descripcion TEXT,
    capacidadMaxima INT NOT NULL,
    precioPorNoche DECIMAL(10,2) NOT NULL
);

-- ============================================================
-- TABLA: habitacion
-- ============================================================
CREATE TABLE habitacion (
    idHabitacion INT PRIMARY KEY,
    idTipoHabitacion INT NOT NULL,
    piso INT,
    estado ENUM('disponible', 'ocupada', 'mantenimiento') DEFAULT 'disponible',
    FOREIGN KEY (idTipoHabitacion) REFERENCES tipoHabitacion(idTipoHabitacion)
);

-- ============================================================
-- TABLA: huesped
-- ============================================================
CREATE TABLE huesped (
    idHuesped INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    dni VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(150),
    telefono VARCHAR(50),
    fechaNacimiento DATE
);

-- ============================================================
-- TABLA: reserva
-- ============================================================
CREATE TABLE reserva (
    idReserva INT AUTO_INCREMENT PRIMARY KEY,
    idHuesped INT NOT NULL,
    idHabitacion INT NOT NULL,
    fechaReserva DATE NOT NULL,
    fechaEntradaPrevista DATE NOT NULL,
    fechaSalidaPrevista DATE NOT NULL,
    fechaCheckIn DATETIME,
    fechaCheckOut DATETIME,
    estadoReserva ENUM('pendiente', 'confirmada', 'cancelada', 'finalizada') DEFAULT 'pendiente',
    montoTotal DECIMAL(10,2) DEFAULT 0.00,
    FOREIGN KEY (idHuesped) REFERENCES huesped(idHuesped),
    FOREIGN KEY (idHabitacion) REFERENCES habitacion(idHabitacion)
);

-- ============================================================
-- TABLA: servicio
-- ============================================================
CREATE TABLE servicio (
    idServicio INT AUTO_INCREMENT PRIMARY KEY,
    nombreServicio VARCHAR(150) NOT NULL,
    precio DECIMAL(10,2) NOT NULL
);

-- ============================================================
-- TABLA: consumo
-- ============================================================
CREATE TABLE consumo (
    idConsumo INT AUTO_INCREMENT PRIMARY KEY,
    idReserva INT NOT NULL,
    idServicio INT NOT NULL,
    cantidad INT DEFAULT 1,
    fechaConsumo DATETIME NOT NULL,
    precioCobrado DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (idReserva) REFERENCES reserva(idReserva),
    FOREIGN KEY (idServicio) REFERENCES servicio(idServicio)
);

-- ============================================================
-- DATOS DE EJEMPLO
-- ============================================================

-- Tipos de habitación
INSERT INTO tipoHabitacion (nombreTipo, descripcion, capacidadMaxima, precioPorNoche) VALUES
('Single', 'Cama individual, vista interna', 1, 45000.00),
('Doble', 'Cama queen o dos twins', 2, 70000.00),
('Triple', 'Tres camas singles o king + single', 3, 90000.00),
('Suite', 'Suite con living y vista al mar', 4, 150000.00);

-- Habitaciones
INSERT INTO habitacion (idHabitacion, idTipoHabitacion, piso, estado) VALUES
(101, 2, 1, 'disponible'),
(102, 2, 1, 'disponible'),
(103, 1, 1, 'mantenimiento'),
(201, 3, 2, 'disponible'),
(202, 3, 2, 'ocupada'),
(301, 4, 3, 'disponible'),
(302, 4, 3, 'ocupada');

-- Huéspedes
INSERT INTO huesped (nombre, apellido, dni, email, telefono, fechaNacimiento) VALUES
('María', 'Gómez', '30111222', 'maria.gomez@mail.com', '+54 9 223 555111', '1988-03-12'),
('Juan', 'Pérez', '28123456', 'juan.perez@mail.com', '+54 9 223 555222', '1990-11-05'),
('Lucía', 'Martínez', '33123123', 'lucia.mtz@mail.com', '+54 9 223 555333', '1995-07-21'),
('Diego', 'Fernández', '27111222', 'diego.fer@mail.com', '+54 9 223 555444', '1985-01-17'),
('Sofía', 'López', '34123456', 'sofia.lopez@mail.com', '+54 9 223 555555', '1992-04-09');

-- Reservas
INSERT INTO reserva (idHuesped, idHabitacion, fechaReserva, fechaEntradaPrevista, fechaSalidaPrevista, estadoReserva, montoTotal)
VALUES
(1, 101, '2025-10-01', '2025-10-10', '2025-10-15', 'confirmada', 350000.00),
(2, 102, '2025-10-05', '2025-10-20', '2025-10-25', 'pendiente', 350000.00),
(3, 201, '2025-10-03', '2025-10-12', '2025-10-14', 'finalizada', 180000.00);

-- Servicios
INSERT INTO servicio (nombreServicio, precio) VALUES
('Desayuno buffet', 8000.00),
('Lavandería', 12000.00),
('Spa y masajes', 25000.00),
('Room Service', 15000.00);

-- Consumos
INSERT INTO consumo (idReserva, idServicio, cantidad, fechaConsumo, precioCobrado) VALUES
(1, 1, 2, '2025-10-11 08:30:00', 16000.00),
(1, 4, 1, '2025-10-12 21:00:00', 15000.00),
(2, 2, 1, '2025-10-21 10:00:00', 12000.00),
(3, 3, 1, '2025-10-13 17:30:00', 25000.00);



-- 1) Consultar Habitación 

DELIMITER $$
CREATE PROCEDURE sp_ConsultarHabitacion(IN p_idHabitacion INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error: Ocurrió un problema técnico al consultar la habitación' AS Mensaje;
    END;

    IF NOT EXISTS (SELECT 1 FROM habitacion WHERE idHabitacion = p_idHabitacion) THEN
        SELECT 'Error: La habitación no existe' AS Mensaje;
    ELSE
       
        SELECT 
            h.piso, 
            h.estado, 
            t.nombreTipo, 
            t.capacidadMaxima, 
            t.precioPorNoche
        FROM habitacion h
        JOIN tipohabitacion t ON h.idTipoHabitacion = t.idTipoHabitacion
        WHERE h.idHabitacion = p_idHabitacion;
    END IF;
END$$

DELIMITER ;

-- 2) Habitaciones Más Usadas

DELIMITER $$
CREATE PROCEDURE sp_HabitacionesMasUsadas()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error: No se pudo generar el reporte de habitaciones.' AS Mensaje;
    END;

    SELECT 
        r.idHabitacion, 
        h.piso, 
        COUNT(r.idReserva) AS TotalReservas
    FROM reserva r
    JOIN habitacion h ON r.idHabitacion = h.idHabitacion
    GROUP BY r.idHabitacion, h.piso
    HAVING COUNT(r.idReserva) > 3
    ORDER BY TotalReservas DESC;
END$$
DELIMITER ;

-- 3) Registrar consumo

DELIMITER $$
CREATE PROCEDURE sp_RegistrarConsumo(
    IN p_idReserva INT,
    IN p_idServicio INT,
    IN p_cantidad INT,
    OUT p_mensaje VARCHAR(100)
)
BEGIN
    
    DECLARE v_precioServicio DECIMAL(10,2);
    DECLARE v_precioCobrado DECIMAL(10,2);

    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_mensaje = 'Error: No se pudo registrar el consumo. Verifique los IDs.';
    END;

    
    IF NOT EXISTS (SELECT 1 FROM reserva WHERE idReserva = p_idReserva) THEN
        SET p_mensaje = 'Error: La reserva indicada no existe.';
    ELSEIF NOT EXISTS (SELECT 1 FROM servicio WHERE idServicio = p_idServicio) THEN
        SET p_mensaje = 'Error: El servicio indicado no existe.';
    ELSEIF p_cantidad <= 0 THEN
        SET p_mensaje = 'Error: La cantidad debe ser mayor a 0.';
    ELSE
        
        SELECT precio INTO v_precioServicio 
        FROM servicio 
        WHERE idServicio = p_idServicio;

        
        SET v_precioCobrado = v_precioServicio * p_cantidad;

        
        INSERT INTO consumo (idReserva, idServicio, cantidad, fechaConsumo, precioCobrado)
        VALUES (p_idReserva, p_idServicio, p_cantidad, NOW(), v_precioCobrado);

        
        SET p_mensaje = 'Consumo registrado exitosamente';
    END IF;
END$$

DELIMITER ;

-- 4) Subconsulta (Promedio)

SELECT 
    nombreTipo, 
    descripcion, 
    precioPorNoche
FROM tipohabitacion
WHERE precioPorNoche > (
    SELECT AVG(precioPorNoche) 
    FROM tipohabitacion
);

-- 5) Subconsulta (No Registrados)

SELECT 
    nombreServicio, 
    precio
FROM servicio
WHERE idServicio NOT IN (
    SELECT DISTINCT idServicio 
    FROM consumo
);

-- 6) Subconsulta Correlacionada

SELECT 
    h.nombre,
    h.apellido,
    (
        SELECT COALESCE(SUM(c.precioCobrado), 0)
        FROM consumo c
        INNER JOIN reserva r ON c.idReserva = r.idReserva
        WHERE r.idHuesped = h.idHuesped
    ) AS TotalGastado
FROM huesped h;	
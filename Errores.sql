-- ===================================================================
-- Manejo de Errores MySQL
-- ===================================================================
CREATE DATABASE Errores;
USE Errores;

CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100),
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE auditoria_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    mensaje VARCHAR(255),
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


INSERT INTO usuarios (nombre, email) VALUES ('Juan Perez', 'juan.perez@dominio.com');


-- ===================================================================
-- EJERCICIO 1:
--
-- Objetivo: Crear un SP para registrar un usuario que se detenga
-- si el email ya existe.
-- ===================================================================
DELIMITER $$

CREATE PROCEDURE RegistrarUsuario(IN p_nombre VARCHAR(100), IN p_email VARCHAR(100))
BEGIN
    DECLARE error_email_existente CONDITION FOR 1062;  -- clave duplicada

    -- Handler: si ocurre error 1062 (email duplicado), registrar y detener
    DECLARE EXIT HANDLER FOR error_email_existente
    BEGIN
        INSERT INTO auditoria_logs (mensaje)
        VALUES ('ERROR: El email ya existe en la tabla usuarios.');
    END;

    -- Intento insertar
    INSERT INTO usuarios (nombre, email)
    VALUES (p_nombre, p_email);

END $$

DELIMITER ;



-- ===================================================================
-- EJERCICIO 2: 
--
-- Objetivo: Crear un SP que intente borrar una tabla.
-- Si la tabla no existe, debe informarlo pero CONTINUAR con la ejecución.
-- ===================================================================
DELIMITER $$

CREATE PROCEDURE BorrarTablaSegura()
BEGIN
    -- Handler que ignora el error 1051 (table doesn't exist) y continúa
    DECLARE CONTINUE HANDLER FOR 1051
    BEGIN
        INSERT INTO auditoria_logs (mensaje)
        VALUES ('Aviso: La tabla que se intentó borrar no existe.');
    END;

    DROP TABLE tabla_inexistente;

    INSERT INTO auditoria_logs (mensaje)
    VALUES ('Continuó después del DROP.');

END $$

DELIMITER ;



-- ===================================================================
-- EJERCICIO 3: 
--
-- Objetivo: Crear un SP que haga una división.
-- Debe frenar ante cualquier error grave.
-- ===================================================================
DELIMITER $$

CREATE PROCEDURE DivisionSegura(IN a INT, IN b INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        INSERT INTO auditoria_logs (mensaje)
        VALUES ('ERROR: Ocurrió un error durante la división.');
    END;

    SELECT a / b AS resultado;

END $$

DELIMITER ;




-- ===================================================================
-- EJERCICIO 4: Múltiples Handlers 
--
-- Objetivo: Crear un SP que intente dos operaciones riesgosas.
-- Debe registrar ambos errores en la tabla "auditoria_logs"
-- y continuar la ejecución 
-- ===================================================================
DELIMITER $$

CREATE PROCEDURE MultiplesRiesgos()
BEGIN
    -- Handler genérico que continúa y registra cualquier error
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        INSERT INTO auditoria_logs (mensaje)
        VALUES ('Error detectado y registrado.');
    END;

    -- Riesgo 1: dividir por cero
    SELECT 10 / 0;

    -- Riesgo 2: borrar tabla inexistente
    DROP TABLE tabla_que_no_existe;

    INSERT INTO auditoria_logs (mensaje)
    VALUES ('SP completado con errores capturados.');

END $$

DELIMITER ;

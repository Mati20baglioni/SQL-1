CREATE DATABASE Procedimientos;
USE Procedimientos;

CREATE TABLE empleados (
id INT PRIMARY KEY,
nombre VARCHAR(50),
salario DECIMAL(10,2)
);

INSERT INTO empleados VALUES (1, 'Juan Pérez', 3500);
INSERT INTO empleados VALUES (2, 'Ana Gómez', 4200);
INSERT INTO empleados VALUES (3, 'Carlos Ruiz', 5000);

-- Crea un procedimiento almacenado llamado ObtenerSalario que reciba como parámetro de
-- entrada un ID de empleado y devuelva su salario.
DELIMITER $$

CREATE PROCEDURE ObtenerSalario(IN p_id INT)
BEGIN
    SELECT salario
    FROM empleados
    WHERE id = p_id;
END $$

DELIMITER ;
CALL ObtenerSalario(2);

-- Ejercicio 2: Procedimiento con Parámetro de Salida
-- Consigna:
-- Crea un procedimiento llamado CalcularDescuento que reciba un precio y devuelva el
-- precio con un descuento del 10% en un parámetro de salida.
DELIMITER $$

CREATE PROCEDURE CalcularDescuento(
    IN p_precio DECIMAL(10,2),
    OUT p_precio_final DECIMAL(10,2)
)
BEGIN
    SET p_precio_final = p_precio * 0.90;
END $$

DELIMITER ;
SET @final = 0;
CALL CalcularDescuento(100, @final);
SELECT @final;

-- Ejercicio 3: Procedimiento con Parámetro INOUT
-- Consigna:
-- Crea un procedimiento llamado DuplicarNumero que reciba un número como parámetro
-- INOUT y lo duplique.
DELIMITER $$

CREATE PROCEDURE DuplicarNumero(INOUT p_numero INT)
BEGIN
    SET p_numero = p_numero * 2;
END $$

DELIMITER ;
SET @n = 15;
CALL DuplicarNumero(@n);
SELECT @n;   -- devuelve 30

-- Ejercicio 4: Procedimiento con Condicional IF
-- Consigna:
-- Crea un procedimiento llamado VerificarEdad que reciba una edad y devuelva en un
-- parámetro de salida si la persona es "Menor de edad" (menos de 18 años) o "Mayor de
-- edad" (18 o más).
DELIMITER $$

CREATE PROCEDURE VerificarEdad(
    IN p_edad INT,
    OUT p_resultado VARCHAR(20)
)
BEGIN
    IF p_edad < 18 THEN
        SET p_resultado = 'Menor de edad';
    ELSE
        SET p_resultado = 'Mayor de edad';
    END IF;
END $$

DELIMITER ;
SET @msg = '';
CALL VerificarEdad(20, @msg);
SELECT @msg;

-- Guía de Ejercicios – Intro MySQL (DDL)

-- Parte 1 – Base de datos
-- 1. Crear una base de datos llamada ventas_practica.
-- 2. Activarla con USE.

CREATE DATABASE ventas_practica;
USE ventas_practica;

-- Parte 2 – Crear tablas:

-- 3. Crear la tabla productos con los siguientes campos:
-- ○ id entero, autoincremental, PK
-- ○ nombre texto hasta 100, obligatorio
-- ○ precio decimal con 2 decimales, obligatorio
-- ○ stock entero, obligatorio

CREATE TABLE productos(
	id INT PRIMARY KEY AUTO_INCREMENT,
	nombre VARCHAR(100) NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL
);

-- 4. Crear la tabla clientes:
-- ○ id entero, autoincremental, PK
-- ○ dni texto hasta 15, único
-- ○ nombre texto hasta 80, obligatorio
-- ○ apellido texto hasta 80, obligatorio

CREATE TABLE clientes(
	id INT PRIMARY KEY AUTO_INCREMENT,
    dni VARCHAR(15) UNIQUE,
    nombre VARCHAR(80) NOT NULL,
    apellido VARCHAR(80) NOT NULL
);


-- 5. Crear la tabla ventas:
-- ○ id entero, autoincremental, PK
-- ○ cliente_id entero (FK a clientes)
-- ○ producto_id entero (FK a productos)
-- ○ fecha_venta tipo DATE

CREATE TABLE ventas(
	id INT PRIMARY KEY AUTO_INCREMENT,
    cliente_id INT,
    producto_id INT,
    fecha_venta DATE,
    FOREIGN KEY(cliente_id) REFERENCES clientes(id),
    FOREIGN KEY(producto_id) REFERENCES productos(id)
);


-- Parte 3 – Modificación de estructura

-- 6. Agregar la columna email en la tabla clientes (único).
ALTER TABLE clientes ADD COLUMN email VARCHAR(20) UNIQUE;


-- 7. Cambiar el nombre de la columna apellido de clientes a apellido_cliente.
ALTER TABLE clientes RENAME COLUMN apellido TO apellido_cliente;


-- 8. Agregar una restricción CHECK en productos para que el precio sea mayor a 0.
ALTER TABLE productos
ADD CONSTRAINT preciocheck CHECK(precio>0);

-- Parte 4 – Limpieza de datos

-- 9. Insertar al menos 2 clientes y 2 productos de prueba.
INSERT INTO clientes(dni,nombre,apellido_cliente)
VALUES
("42653790","Matias","baglioni"),
("42458790","Lucas","Aguirre");

-- 10. Vaciar la tabla ventas con TRUNCATE.
TRUNCATE TABLE ventas;

-- 11. Eliminar la tabla ventas con DROP.
DROP TABLE ventas;

-- 12. Cambiar el nombre de la tabla clientes a compradores.
ALTER TABLE clientes
RENAME TO compradores;
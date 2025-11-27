-- PRACTICA SUBCONSULTAS: 
CREATE DATABASE SubConsultas;
USE SubConsultas;
CREATE TABLE alumnos ( 
	id_alumno INT AUTO_INCREMENT PRIMARY KEY, 
	nombre    VARCHAR(50) NOT NULL, 
	apellido  VARCHAR(50) NOT NULL, 
	dni       VARCHAR(12), 
	ciudad    VARCHAR(60), 
	pais      VARCHAR(40) DEFAULT 'Argentina' 
); 

CREATE TABLE materias ( 
	id_materia INT AUTO_INCREMENT PRIMARY KEY, 
	nombre VARCHAR(100) NOT NULL, 
	cuatrimestre TINYINT, 
	area VARCHAR(50) 
); 

CREATE TABLE inscripciones ( 
	id_inscripcion INT AUTO_INCREMENT PRIMARY KEY, 
	id_alumno  INT NOT NULL, 
	id_materia INT NOT NULL, 
    nota DECIMAL(4,1) NULL, 
	estado ENUM('regular','libre','promocion','cursando') NOT NULL DEFAULT 'cursando', 
	FOREIGN KEY (id_alumno)  REFERENCES alumnos(id_alumno), 
	FOREIGN KEY (id_materia) REFERENCES materias(id_materia) 
);

-- 3) Datos
INSERT INTO alumnos (nombre, apellido, dni, ciudad) VALUES 
('Emiliano','Martinez','30000001','Mar del Plata'), 
('Franco','Armani','30000002','Casilda'), 
('Geronimo','Rulli','30000003','La Plata'), 
('Nahuel','Molina','30000004','Embalse'), 
('Gonzalo','Montiel','30000005','Gonzalez Catan'), 
('Cristian','Romero','30000006','Cordoba'), 
('German','Pezzella','30000007','Bahia Blanca'), 
('Nicolas','Otamendi','30000008','El Talar'), 
('Lisandro','Martinez','30000009','Gualeguay'), 
('Nicolas','Tagliafico','30000010','Rafael Calzada'), 
('Marcos','Acuna','30000011','Zapala'), 
('Juan','Foyth','30000012','La Plata'), 
('Enzo','Fernandez','30000013','San Martin'), 
('Rodrigo','De Paul','30000014','Sarandi'), 
('Leandro','Paredes','30000015','San Justo'), 
('Exequiel','Palacios','30000016','Famailla'), 
('Alexis','Mac Allister','30000017','Santa Rosa'), 
('Guido','Rodriguez','30000018','Saavedra'), 
('Thiago','Almada','30000019','Ciudad Evita'), 
('Angel','Di Maria','30000020','Rosario'), 
('Lionel','Messi','30000021','Rosario'), 
('Lautaro','Martinez','30000022','Bahia Blanca'), 
('Julian','Alvarez','30000023','Calchin'), 
('Paulo','Dybala','30000024','Laguna Larga'), 
('Angel','Correa','30000025','Rosario'), 
('Nicolas','Gonzalez','30000026','Belgrano');  

INSERT INTO materias (nombre, cuatrimestre, area) VALUES 
('Programacion I', 1, 'Programacion'), 
('Arquitectura y Sistemas Operativos', 1, 'Sistemas'), 
('Matematica', 1, 'Matematica'), 
('Organizacion Empresarial', 1, 'Gestion'), 
('Ingles I', 1, 'Idiomas'), 
('Programacion II', 2, 'Programacion'), 
('Probabilidad y Estadistica', 2, 'Matematica'), 
('Base de Datos I', 2, 'Bases de Datos'), 
('Ingles II', 2, 'Idiomas'), 
('Programacion III', 3, 'Programacion'), 
('Base de Datos II', 3, 'Bases de Datos'), 
('Metodologia de Sistemas I', 3, 'Sistemas'), 
('Programacion IV', 4, 'Programacion'), 
('Metodologia de Sistemas II', 4, 'Sistemas'), 
('Gestion de Desarrollo de Software', 4, 'Gestion'), 
('Legislacion', 4, 'Gestion'); 

INSERT INTO inscripciones (id_alumno, id_materia, estado, nota) VALUES 
(21, 1, 'promocion', 9.5),   
(20, 1, 'promocion', 8.5),   
(1,  1, 'regular',   7.0), 
(2,  1, 'regular',   6.0), 
(3,  1, 'cursando',  NULL), 
(4,  3, 'cursando',  NULL), 
(5,  3, 'regular',   6.5), 
(6,  8, 'regular',   7.5),  
(7,  8, 'cursando',  NULL), 
(8,  8, 'cursando',  NULL), 
(9, 11, 'regular',   8.0),   
(10,11, 'regular',   7.0), 
(11,11, 'cursando',  NULL), 
(12, 2, 'cursando',  NULL),  
(13, 7, 'regular',   7.0),   
(14,10, 'regular',   6.0),   
(15,14, 'cursando',  NULL),  
(16,15, 'cursando',  NULL),  
(17,16, 'cursando',  NULL),  
(18, 9, 'regular',   8.0),    
(19, 6, 'regular',   7.0),   
(22, 6, 'regular',   6.0), 
(23, 8, 'regular',   8.5),   
(24,13, 'cursando',  NULL), 
(25, 1, 'regular',   6.5), 
(26, 1, 'cursando',  NULL);

-- =========================================================
-- EJERCICIOS DE SUBCONSULTAS 
-- =========================================================

-- 1) Notas mayores al promedio general de notas registradas
--    (Subconsulta escalar en WHERE)
SELECT 
nota
FROM inscripciones
WHERE nota>(
SELECT
AVG(inscripciones.nota) AS Promedio
FROM inscripciones
);

-- 2) Alumnos que alcanzaron la nota máxima del sistema
--    (Subconsulta escalar para MAX)

SELECT 
    id_alumno,
    id_curso,
    nota
FROM inscripciones
WHERE nota = (
    SELECT MAX(nota)
    FROM inscripciones
);

-- 3) Materias con más inscripciones que el promedio de inscripciones por materia
--    (Subconsulta con tabla derivada dentro de HAVING)

SELECT 
    m.id_materia,
    m.nombre,
    COUNT(i.id_inscripcion) AS cantidad_inscripciones
FROM materias m
LEFT JOIN inscripciones i 
    ON m.id_materia = i.id_materia
GROUP BY 
    m.id_materia, m.nombre
HAVING 
    COUNT(i.id_inscripcion) >
    (
        SELECT AVG(contador)
        FROM (
            SELECT COUNT(*) AS contador
            FROM inscripciones
            GROUP BY id_materia
        ) AS sub
    );


-- 4) Inscripciones con nota superior al promedio de quienes promocionaron
--    (Subconsulta escalar filtrando por estado)

SELECT 
nota
FROM inscripciones
WHERE nota > (
    SELECT AVG(nota)
    FROM inscripciones
    WHERE estado = 'promocion'
);

-- 5) Materias en las que no hay alumnos cursando actualmente
--    (Subconsulta con NOT IN)

SELECT 
nombre
FROM materias
WHERE id_materia NOT IN (
    SELECT id_materia
    FROM inscripciones
    WHERE estado = 'cursando'
);



-- 6) Alumnos que viven en la misma ciudad que "Lionel Messi"
--    (Subconsulta escalar para obtener la ciudad de Messi)
SELECT 
nombre,
apellido
FROM alumnos
WHERE ciudad = (
    SELECT ciudad
    FROM alumnos
    WHERE nombre = 'Lionel' AND apellido = 'Messi'
);

-- 7) Alumnos con más inscripciones que el promedio de inscripciones por alumno
--    (Subconsulta con tabla derivada dentro de HAVING)
SELECT 
    alumnos.id_alumno,
    alumnos.nombre,
    alumnos.apellido,
    COUNT(inscripciones.id_inscripcion) AS cantidad_inscripciones
FROM alumnos
LEFT JOIN inscripciones 
    ON inscripciones.id_alumno = alumnos.id_alumno
GROUP BY alumnos.id_alumno, alumnos.nombre, alumnos.apellido
HAVING COUNT(inscripciones.id_inscripcion) >
       (
           SELECT AVG(cantidad)
           FROM (
               SELECT COUNT(*) AS cantidad
               FROM inscripciones
               GROUP BY id_alumno
           ) AS sub
       );


-- 8) Materias donde aparece la nota mínima registrada (no nula)
--    (Subconsulta escalar MIN + IN)
SELECT 
    nombre
FROM materias
WHERE id_materia IN (
    SELECT id_materia
    FROM inscripciones
    WHERE nota = (
        SELECT MIN(nota)
        FROM inscripciones
        WHERE nota IS NOT NULL
    )
);


-- 9) Alumnos que nunca promocionaron
--    (Subconsulta con NOT IN)
SELECT 
    id_alumno,
    nombre,
    apellido
FROM alumnos
WHERE id_alumno NOT IN (
    SELECT id_alumno
    FROM inscripciones
    WHERE estado = 'promocion'
);


-- 10) Listar todos los alumnos que pertenecen a la(s) ciudad(es) con mayor cantidad de alumnos
--     (Dos niveles de subconsulta: primero el máximo conteo por ciudad; luego las ciudades que alcanzan ese máximo)

SELECT 
    nombre,
    apellido,
    ciudad
FROM alumnos
WHERE ciudad IN (
    SELECT ciudad
    FROM (
        SELECT ciudad, COUNT(*) AS cantidad
        FROM alumnos
        GROUP BY ciudad
        HAVING COUNT(*) = (
            SELECT MAX(cantidad)
            FROM (
                SELECT ciudad, COUNT(*) AS cantidad
                FROM alumnos
                GROUP BY ciudad
            ) AS t2
        )
    ) AS t1
);

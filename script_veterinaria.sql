
--1. Creación de la Base de Datos
CREATE DATABASE clinica_veterinaria;

--2. Creación de Tablas (Integridad Referencial)
-- Tabla Dueño
CREATE TABLE Dueno (
    id_dueno SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(200),
    telefono VARCHAR(20)
);

-- Tabla Mascota
CREATE TABLE Mascota (
    id_mascota SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    tipo VARCHAR(50), -- Ejemplo: Perro, Gato
    fecha_nacimiento DATE,
    id_dueno INT REFERENCES Dueno(id_dueno) ON DELETE CASCADE
);

-- Tabla Profesional
CREATE TABLE Profesional (
    id_profesional SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    especialidad VARCHAR(100)
);

-- Tabla Atención
CREATE TABLE Atencion (
    id_atencion SERIAL PRIMARY KEY,
    fecha_atencion DATE DEFAULT CURRENT_DATE,
    descripcion TEXT,
    id_mascota INT REFERENCES Mascota(id_mascota) ON DELETE CASCADE,
    id_profesional INT REFERENCES Profesional(id_profesional)
);


--3. Inserción de Datos de Ejemplo
-- Dueños
INSERT INTO Dueno (nombre, direccion, telefono) VALUES
('Juan Pérez', 'Calle Falsa 123', '555-1234'),
('Ana Gómez', 'Avenida Siempre Viva 456', '555-5678'),
('Carlos Ruiz', 'Calle 8 de Octubre 789', '555-8765');

-- Mascotas
INSERT INTO Mascota (nombre, tipo, fecha_nacimiento, id_dueno) VALUES
('Rex', 'Perro', '2020-05-10', 1),
('Luna', 'Gato', '2019-02-20', 2),
('Fido', 'Perro', '2021-03-15', 3);

-- Profesionales
INSERT INTO Profesional (nombre, especialidad) VALUES
('Dr. Martínez', 'Veterinario'),
('Dr. Pérez', 'Especialista en dermatología'),
('Dr. López', 'Cardiólogo veterinario');

-- Atenciones
INSERT INTO Atencion (fecha_atencion, descripcion, id_mascota, id_profesional) VALUES
('2025-03-01', 'Chequeo general', 1, 1),
('2025-03-05', 'Tratamiento dermatológico', 2, 2),
('2025-03-07', 'Consulta cardiológica', 3, 3);

--4. Consultas Requeridas

--A. Obtener todos los dueños y sus mascotas
SELECT d.nombre AS Dueno, m.nombre AS Mascota, m.tipo
FROM Dueno d
JOIN Mascota m ON d.id_dueno = m.id_dueno;

--B. Atenciones con detalles del profesional
SELECT a.id_atencion, a.fecha_atencion, m.nombre AS Mascota, p.nombre AS Veterinario, a.descripcion
FROM Atencion a
JOIN Mascota m ON a.id_mascota = m.id_mascota
JOIN Profesional p ON a.id_profesional = p.id_profesional;

--C. Cantidad de atenciones por profesional
SELECT p.nombre, COUNT(a.id_atencion) AS total_atenciones
FROM Profesional p
LEFT JOIN Atencion a ON p.id_profesional = a.id_profesional
GROUP BY p.nombre;

--D. Actualizar dirección y eliminar atención
-- Actualizar
UPDATE Dueno SET direccion = 'Nueva Calle 456' WHERE nombre = 'Juan Pérez';

-- Eliminar (Atención con ID 2)
DELETE FROM Atencion WHERE id_atencion = 2;

--5. Transacción Completa
BEGIN;

-- 1. Insertar nueva mascota para el dueño 1
INSERT INTO Mascota (nombre, tipo, fecha_nacimiento, id_dueno) 
VALUES ('Bolt', 'Perro', '2023-01-01', 1);

-- 2. Registrar atención para esa nueva mascota (usamos currval o una subconsulta)
INSERT INTO Atencion (fecha_atencion, descripcion, id_mascota, id_profesional)
VALUES (CURRENT_DATE, 'Vacunación inicial', (SELECT id_mascota FROM Mascota WHERE nombre = 'Bolt' LIMIT 1), 1);

-- 3. Actualizar teléfono del dueño
UPDATE Dueno SET telefono = '555-0000' WHERE id_dueno = 1;

COMMIT;
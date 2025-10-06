-- CREACIÓN DE TABLAS 

-- TABLA REGION
CREATE TABLE REGION (
id_region NUMBER PRIMARY KEY,
nom_region VARCHAR2(50) NOT NULL,
CONSTRAINT uk_region UNIQUE (nom_region)
);

-- TABLA COMUNA
CREATE TABLE COMUNA (
id_comuna NUMBER PRIMARY KEY,
nom_comuna VARCHAR2(50) NOT NULL,
id_region NUMBER NOT NULL,
CONSTRAINT fk_comuna_region FOREIGN KEY (id_region) REFERENCES REGION(id_region),
CONSTRAINT uk_comuna UNIQUE (nom_comuna)
);

-- TABLA AFP 
CREATE TABLE AFP (
id_afp NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 210 INCREMENT BY 6),
nom_afp VARCHAR2(50) NOT NULL,
CONSTRAINT pk_afp PRIMARY KEY (id_afp)
);

-- TABLA SALUD 
CREATE TABLE SALUD (
id_salud NUMBER PRIMARY KEY,
nom_salud VARCHAR2(50) NOT NULL
);

-- TABLA MEDIO_PAGO
CREATE TABLE MEDIO_PAGO (
id_pago NUMBER PRIMARY KEY,
nom_pago VARCHAR2(50) NOT NULL,
CONSTRAINT uk_medio_pago UNIQUE (nom_pago)
);

-- TABLA CATEGORIA
CREATE TABLE CATEGORIA (
id_categoria NUMBER PRIMARY KEY,
nom_categoria VARCHAR2(50) NOT NULL,
CONSTRAINT uk_categoria UNIQUE (nom_categoria)
);

-- TABLA EMPLEADO 
CREATE TABLE EMPLEADO (
id_empleado NUMBER PRIMARY KEY,
nom_empleado VARCHAR2(30) NOT NULL,
ape_paterno VARCHAR2(30) NOT NULL,
ape_materno VARCHAR2(30),
sueldo_base NUMBER(10,2) NOT NULL,
bono_jefatura NUMBER(10,2),
activo CHAR(1) CHECK (activo IN ('S','N')),
id_afp NUMBER NOT NULL,
id_salud NUMBER NOT NULL,
id_comuna NUMBER NOT NULL,
CONSTRAINT empleado_fk_afp    FOREIGN KEY (id_afp) REFERENCES AFP(id_afp),
CONSTRAINT empleado_fk_salud  FOREIGN KEY (id_salud) REFERENCES SALUD(id_salud),
CONSTRAINT empleado_fk_comuna FOREIGN KEY (id_comuna)REFERENCES COMUNA(id_comuna)
);

-- TABLA ADMINISTRATIVO
CREATE TABLE ADMINISTRATIVO (
id_administrativo NUMBER PRIMARY KEY,
id_empleado NUMBER UNIQUE NOT NULL,
bono_jefatura NUMBER(10,2),
CONSTRAINT fk_empleado_administrativo FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

-- TABLA MARCA 
CREATE TABLE MARCA (
id_marca NUMBER PRIMARY KEY,
nom_marca VARCHAR2(50) NOT NULL
);

-- TABLA VENDEDOR 
CREATE TABLE VENDEDOR (
id_vendedor NUMBER PRIMARY KEY,
id_empleado NUMBER UNIQUE NOT NULL,
comision NUMBER(4,2),
CONSTRAINT fk_empleado_vendedor FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

-- TABLA VENTA 
CREATE TABLE VENTA (
id_venta NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 5050 INCREMENT BY 3),
fecha_venta DATE NOT NULL,
total_venta NUMBER(12,2),
id_pago NUMBER NOT NULL,
id_vendedor NUMBER NOT NULL,
CONSTRAINT fk_pago_venta FOREIGN KEY (id_pago) REFERENCES MEDIO_PAGO(id_pago),
CONSTRAINT fk_vendedor_venta FOREIGN KEY (id_vendedor) REFERENCES VENDEDOR(id_vendedor)
);

-- TABLA PROVEEDOR 
CREATE TABLE PROVEEDOR (
id_proveedor NUMBER PRIMARY KEY,
nom_proveedor VARCHAR2(50) NOT NULL,
correo_proveedor VARCHAR2(100) NOT NULL,
id_comuna NUMBER NOT NULL,
CONSTRAINT fk_comuna_proveedor FOREIGN KEY (id_comuna) REFERENCES COMUNA(id_comuna)
);

-- TABLA PRODUCTO 
CREATE TABLE PRODUCTO (
id_producto NUMBER PRIMARY KEY,
nom_producto VARCHAR2(50) NOT NULL,
precio_producto NUMBER(10,2) NOT NULL,
stock_producto NUMBER NOT NULL,
id_categoria NUMBER NOT NULL,
id_marca NUMBER NOT NULL,
id_proveedor NUMBER NOT NULL,
CONSTRAINT fk_categoria_producto FOREIGN KEY (id_categoria) REFERENCES CATEGORIA(id_categoria),
CONSTRAINT fk_marca_producto FOREIGN KEY (id_marca) REFERENCES MARCA(id_marca),
CONSTRAINT fk_proveedor_producto FOREIGN KEY (id_proveedor) REFERENCES PROVEEDOR(id_proveedor)
);

ALTER TABLE VENTA
ADD CONSTRAINT pk_venta PRIMARY KEY (id_venta);

-- DETALLE_VENTA 
CREATE TABLE DETALLE_VENTA (
id_venta NUMBER NOT NULL,
id_producto NUMBER NOT NULL,
cantidad_producto NUMBER NOT NULL,
CONSTRAINT pk_detalle PRIMARY KEY (id_venta, id_producto),
CONSTRAINT fk_venta_detalle_venta FOREIGN KEY (id_venta) REFERENCES VENTA(id_venta),
CONSTRAINT fk_producto_detalle_venta FOREIGN KEY (id_producto) REFERENCES PRODUCTO(id_producto)
);

-- ALTER TABLE

-- TABLA EMPLEADO: sueldo base mínimo 400.000
ALTER TABLE EMPLEADO
ADD CONSTRAINT empleado_ck_sueldo_min
CHECK (sueldo_base >= 400000);

-- TABLA VENDEDOR: comisión entre 0 y 0.25
ALTER TABLE VENDEDOR
ADD CONSTRAINT vendedor_ck_comision_rango
CHECK (comision BETWEEN 0 AND 0.25);

-- TABLA PRODUCTO: stock mínimo 3
ALTER TABLE PRODUCTO
ADD CONSTRAINT producto_ck_stock_min
CHECK (stock_producto >= 3);

-- TABLA PROVEEDOR: correo único
ALTER TABLE PROVEEDOR
ADD CONSTRAINT proveedor_uk_correo
UNIQUE (correo_proveedor);

-- TABLA MARCA: nombre único
ALTER TABLE MARCA
ADD CONSTRAINT marca_uk_nombre
UNIQUE (nom_marca);

-- TABLA DETALLE_VENTA: cantidad > 0
ALTER TABLE DETALLE_VENTA
ADD CONSTRAINT detalle_ck_cantidad_positiva
CHECK (cantidad_producto > 0);


-- SECUENCIAS Y POBLAMIENTO 

-- Secuencia SALUD
CREATE SEQUENCE seq_salud START WITH 2050 INCREMENT BY 10;

-- Secuencia EMPLEADO
CREATE SEQUENCE seq_empleado START WITH 750 INCREMENT BY 3;

-- Poblamiento REGION
INSERT INTO REGION (id_region, nom_region) VALUES (1, 'Metropolitana');
INSERT INTO REGION (id_region, nom_region) VALUES (2, 'Biobío');

-- Poblamiento COMUNA
INSERT INTO COMUNA (id_comuna, nom_comuna, id_region) VALUES (1, 'Santiago',     1);
INSERT INTO COMUNA (id_comuna, nom_comuna, id_region) VALUES (2, 'Concepción',   2);

-- poblamiento AFP 
INSERT INTO AFP (nom_afp) VALUES ('AFP Habitat');
INSERT INTO AFP (nom_afp) VALUES ('AFP Provida');

-- Poblamiento SALUD 
INSERT INTO SALUD (id_salud, nom_salud) VALUES (seq_salud.NEXTVAL, 'Fonasa');           
INSERT INTO SALUD (id_salud, nom_salud) VALUES (seq_salud.NEXTVAL, 'Isapre Colmena');   

-- Poblamiento MEDIO_PAGO
INSERT INTO MEDIO_PAGO (id_pago, nom_pago) VALUES (1, 'Efectivo');
INSERT INTO MEDIO_PAGO (id_pago, nom_pago) VALUES (2, 'Transferencia');
INSERT INTO MEDIO_PAGO (id_pago, nom_pago) VALUES (3, 'Tarjeta Crédito');

-- Poblamiento CATEGORIA
INSERT INTO CATEGORIA (id_categoria, nom_categoria) VALUES (1, 'Abarrotes');
INSERT INTO CATEGORIA (id_categoria, nom_categoria) VALUES (2, 'Lácteos');

-- Poblamiento MARCA
INSERT INTO MARCA (id_marca, nom_marca) VALUES (1, 'Colun');
INSERT INTO MARCA (id_marca, nom_marca) VALUES (2, 'Soprole');

-- Poblamiento PROVEEDOR TER)
INSERT INTO PROVEEDOR (id_proveedor, nom_proveedor, correo_proveedor, id_comuna) VALUES (1, 'Distribuidora Sur',   'sur@proveedor.cl', 1);
INSERT INTO PROVEEDOR (id_proveedor, nom_proveedor, correo_proveedor, id_comuna) VALUES (2, 'Alimentos del Norte', 'norte@proveedor.cl',  2);

-- Poblamiento PRODUCTO 
INSERT INTO PRODUCTO (id_producto, nom_producto, precio_producto, stock_producto, id_categoria, id_marca, id_proveedor) VALUES (1, 'Leche Entera', 1200, 50, 2, 1, 1); 
INSERT INTO PRODUCTO (id_producto, nom_producto, precio_producto, stock_producto, id_categoria, id_marca, id_proveedor) VALUES (2, 'Arroz Grado 1', 1500, 40, 1, 2, 2);        

-- Poblamiento EMPLEADO 
INSERT INTO EMPLEADO (id_empleado, nom_empleado, ape_paterno, ape_materno, sueldo_base, bono_jefatura, activo, id_afp, id_salud, id_comuna) VALUES (seq_empleado.NEXTVAL, 'Juan',  'Pérez', 'Gómez', 500000, 50000, 'S', 210, 2050, 1);  
INSERT INTO EMPLEADO (id_empleado, nom_empleado, ape_paterno, ape_materno, sueldo_base, bono_jefatura, activo, id_afp, id_salud, id_comuna) VALUES (seq_empleado.NEXTVAL, 'María', 'López', 'Rojas', 700000,   NULL, 'S', 216, 2060, 2);  

-- Poblamiento VENDEDOR 
INSERT INTO VENDEDOR (id_vendedor, id_empleado, comision) VALUES (1, 750, 0.10);
INSERT INTO VENDEDOR (id_vendedor, id_empleado, comision) VALUES (2, 753, 0.20);

-- Poblamiento VENTA 
INSERT INTO VENTA (fecha_venta, total_venta, id_pago, id_vendedor) VALUES (SYSDATE, 2400, 1, 1);
INSERT INTO VENTA (fecha_venta, total_venta, id_pago, id_vendedor) VALUES (SYSDATE, 3000, 2, 2);

-- Poblamiento DETALLE_VENTA 
INSERT INTO DETALLE_VENTA (id_venta, id_producto, cantidad_producto) VALUES (5050, 1, 2);
INSERT INTO DETALLE_VENTA (id_venta, id_producto, cantidad_producto) VALUES (5053, 2, 3);



-- Informe 1 (bono jefatura): columnas y orden 

SELECT e.id_empleado AS "IDENTIFICADOR",
e.nom_empleado || ' ' || e.ape_paterno || ' ' || e.ape_materno AS "NOMBRE COMPLETO",
e.sueldo_base AS "SALARIO",
e.bono_jefatura AS "BONIFICACION",
(e.sueldo_base + e.bono_jefatura) AS "SALARIO SIMULADO"
FROM EMPLEADO e
WHERE e.activo = 'S'
AND e.bono_jefatura IS NOT NULL
ORDER BY "SALARIO SIMULADO" DESC, e.ape_paterno DESC;


-- Informe 2 (rango sueldos): columnas y orden 

SELECT e.nom_empleado || ' ' || e.ape_paterno || ' ' || e.ape_materno AS "EMPLEADO",
e.sueldo_base AS "SUELDO",
(e.sueldo_base * 0.08) AS "POSIBLE AUMENTO",
(e.sueldo_base * 1.08) AS "SALARIO SIMULADO"
FROM EMPLEADO e
WHERE e.sueldo_base BETWEEN 550000 AND 800000
ORDER BY e.sueldo_base ASC;





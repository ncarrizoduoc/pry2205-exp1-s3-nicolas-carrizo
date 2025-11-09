-- Caso 1
SELECT
    -- Rut del cliente formateado con puntos, guion y digito verificador
    TO_CHAR(NUMRUT_CLI, '99G999G999') || '-' || DVRUT_CLI AS "RUT Cliente",
    -- Nombre completo del cliente
    INITCAP(NOMBRE_CLI) || ' ' || INITCAP(APPATERNO_CLI) || ' ' || INITCAP(APMATERNO_CLI) AS "Nombre Completo Cliente",
    -- Direccion del cliente
    INITCAP(DIRECCION_CLI) AS "Dirección Cliente",
    -- Renta del cliente formateada para incluir el signo peso y separar miles con puntos
    TO_CHAR(RENTA_CLI, '$99G999G999') AS "Renta Cliente",
    -- Celular del cliente formateado para incluir separacion con guiones
    TO_CHAR(CELULAR_CLI, '09G999G9999','NLS_NUMERIC_CHARACTERS = ''.-'' ') AS "Celular Cliente",
    -- Renta del cliente, se clasifica por tramos usando CASE
    (CASE
        WHEN RENTA_CLI > 500000 THEN 'TRAMO 1'
        WHEN RENTA_CLI BETWEEN 400000 AND 500000 THEN 'TRAMO 2'
        WHEN RENTA_CLI BETWEEN 200000 AND 399999 THEN 'TRAMO 3'
        WHEN RENTA_CLI < 200000 THEN 'TRAMO 4'
    END) AS "Trama Renta Cliente" 
FROM CLIENTE
-- Se filtran los clientes por rango de renta (usando variables de sustitucion) y se consideran solo los que tengan celular
WHERE (RENTA_CLI BETWEEN &RENTA_MINIMA AND &RENTA_MAXIMA) AND CELULAR_CLI IS NOT NULL
-- Se ordenan los datos ascendentemente por nombre completo del cliente
ORDER BY "Nombre Completo Cliente" ASC;

-- Caso 2
SELECT 
    -- Categoria del empleado
    E.ID_CATEGORIA_EMP AS "CODIGO_CATEGORIA",
    -- Descripcion de la categoria del empleado (se obtiene de la tabla CATEGORIA_EMPLEADO usando JOIN)
    INITCAP(C.DESC_CATEGORIA_EMP) AS "DESCRIPCION_CATEGORIA",
    -- Cantidad de empleados por categoria
    COUNT(*) AS "CANTIDAD_EMPLEADOS",
    -- Descripcion de la sucursal (se obtiene desde la tabla SUCURSAL usando JOIN)
    INITCAP(S.DESC_SUCURSAL) AS "SUCURSAL",
    -- Sueldo promedio por categoria de empleados en una sucursal, se formatea para incluir el signo peso y separar miles con puntos
    TO_CHAR(ROUND(AVG(E.SUELDO_EMP)), '$99G999G999') AS "SUELDO_PROMEDIO"
FROM EMPLEADO E 
    -- Se unen las tablas EMPLEADO, CATEGORIA_EMPLEADO Y SUCURSAL
    INNER JOIN CATEGORIA_EMPLEADO C ON E.ID_CATEGORIA_EMP = C.ID_CATEGORIA_EMP
    INNER JOIN SUCURSAL S ON E.ID_SUCURSAL = S.ID_SUCURSAL
-- Los datos se agrupan por categoria del empleado y sucursal
GROUP BY E.ID_CATEGORIA_EMP, C.DESC_CATEGORIA_EMP, S.DESC_SUCURSAL
-- Solo se consideran las categorias de empleado que cumplan con un sueldo promedio minimo (se usa variable de sustitucion)
HAVING AVG(E.SUELDO_EMP) >= &SUELDO_PROMEDIO_MINIMO
-- Los grupos se ordenan por sueldo promedio de manera descendente
ORDER BY "SUELDO_PROMEDIO" DESC;

-- Caso 3
SELECT
    -- Codigo del tipo de propiedad
    UPPER(ID_TIPO_PROPIEDAD) AS "CODIGO_TIPO",
    -- Tipo de propiedad segun codigo (se usa DECODE para asginar un nombre a cada codigo)
    DECODE(UPPER(ID_TIPO_PROPIEDAD),
        'A', 'CASA',
        'B', 'DEPARTAMENTO',
        'C', 'LOCAL',
        'D', 'PARCELA SIN CASA',
        'E', 'PARCELA CON CASA') AS "DESCRIPCION_TIPO",
    -- Cantidad de propiedades por tipo
    COUNT(*) AS "TOTAL_PROPIEDADES",
    -- Promedio de valor de arriendo por tipo de propiedad, se redondea y se formatea para mostrar signo peso y separar miles con puntos
    TO_CHAR(ROUND(AVG(VALOR_ARRIENDO)),'$99G999G999') AS "PROMEDIO_ARRIENDO",
    -- Superficie promedio por tipo de propiedad, se redondea a dos decimales
    TO_CHAR(ROUND(AVG(SUPERFICIE), 2), '999D99') AS "PROMEDIO_SUPERFICIE",
    -- Valor promedio de arriendo por metro cuadrado por tipo de propiedad, se redondea y formatea para mostrar signo peso y separar miles por puntos
    TO_CHAR(ROUND(AVG(VALOR_ARRIENDO / SUPERFICIE)), '$999G999') AS "VALOR_ARRIENDO_M2",
    -- Clasificacion del valor de arriendo por metro cuadrado (se usa CASE para definir los tramos)
    (CASE
        WHEN ROUND(AVG(VALOR_ARRIENDO / SUPERFICIE)) < 5000 THEN 'Económico'
        WHEN ROUND(AVG(VALOR_ARRIENDO / SUPERFICIE)) BETWEEN 5000 AND 10000 THEN 'Medio'
        WHEN ROUND(AVG(VALOR_ARRIENDO / SUPERFICIE)) > 10000 THEN 'Alto'
    END) AS "CLASIFICACION"
FROM PROPIEDAD
-- Las propiedades se agrupan por tipo
GROUP BY ID_TIPO_PROPIEDAD
-- Se consideran solo grupos con promedio de valor de arriendo por metro cuadrado superior a 1000
HAVING AVG(VALOR_ARRIENDO / SUPERFICIE) > 1000
-- Se ordenan por valor de arriendo por metro cuadrado de manera descendete
ORDER BY "VALOR_ARRIENDO_M2" DESC;

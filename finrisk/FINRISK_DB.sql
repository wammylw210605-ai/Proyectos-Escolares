-- =====================================================================
-- FINRISK DB
-- Sistema de análisis y gestión del riesgo de volatilidad de materias
-- primas en el mercado financiero mexicano
-- Motor: SQLite 3.25 o superior (compatible con Google Colab)
-- Frecuencia de los datos: mensual
--
-- Notas de compatibilidad con SQLite:
--   * No existen procedimientos almacenados. Su función la cumplen las
--     vistas, las consultas parametrizadas desde Python y los triggers.
--   * No se usan funciones matemáticas (LN, SQRT, EXP) porque dependen de
--     cómo se compiló la biblioteca. Los logaritmos y las raíces se
--     calculan en Python; el SQL se limita a AVG, MIN, MAX, COUNT, SUM y
--     funciones de ventana (LAG, ROW_NUMBER).
--   * Los periodos se guardan como texto 'AAAA-MM'.
-- =====================================================================

PRAGMA foreign_keys = ON;

-- ---------------------------------------------------------------------
-- 1. CATÁLOGOS
-- ---------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS fuente (
    id_fuente       INTEGER PRIMARY KEY,
    nombre          TEXT NOT NULL UNIQUE,
    organismo       TEXT NOT NULL,
    url             TEXT NOT NULL,
    descripcion     TEXT,
    fecha_consulta  TEXT CHECK (fecha_consulta IS NULL OR fecha_consulta GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]')
);

CREATE TABLE IF NOT EXISTS mercado_referencia (
    id_mercado   INTEGER PRIMARY KEY,
    nombre       TEXT NOT NULL UNIQUE,
    descripcion  TEXT,
    -- Se distingue spot, futuro, benchmark e índice. Mientras no se haya
    -- verificado la descripción oficial de la serie, queda 'por_verificar'.
    tipo_precio  TEXT NOT NULL DEFAULT 'por_verificar'
                 CHECK (tipo_precio IN ('spot','futuro','benchmark','indice','por_verificar'))
);

CREATE TABLE IF NOT EXISTS materia_prima (
    id_materia      INTEGER PRIMARY KEY,
    clave           TEXT NOT NULL UNIQUE,
    nombre          TEXT NOT NULL,
    unidad_precio   TEXT NOT NULL,           -- unidad en que cotiza el precio en USD
    columna_origen  TEXT NOT NULL,           -- nombre de la serie en el archivo de origen
    id_mercado      INTEGER NOT NULL REFERENCES mercado_referencia (id_mercado),
    id_fuente       INTEGER NOT NULL REFERENCES fuente (id_fuente),
    activa          INTEGER NOT NULL DEFAULT 1 CHECK (activa IN (0,1))
);

-- ---------------------------------------------------------------------
-- 2. DATOS HISTÓRICOS (mensuales)
-- ---------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS precio_mensual (
    id_materia  INTEGER NOT NULL REFERENCES materia_prima (id_materia),
    periodo     TEXT NOT NULL CHECK (periodo GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]'),
    precio_usd  REAL NOT NULL CHECK (precio_usd > 0),
    PRIMARY KEY (id_materia, periodo)
) WITHOUT ROWID;

CREATE TABLE IF NOT EXISTS tipo_cambio_mensual (
    periodo          TEXT PRIMARY KEY CHECK (periodo GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]'),
    usd_mxn          REAL NOT NULL CHECK (usd_mxn > 0),   -- pesos por dólar, promedio del mes
    n_observaciones  INTEGER NOT NULL CHECK (n_observaciones > 0),
    id_fuente        INTEGER NOT NULL REFERENCES fuente (id_fuente)
);

-- Los rendimientos se guardan en porcentaje.
CREATE TABLE IF NOT EXISTS rendimiento_mensual (
    id_materia       INTEGER NOT NULL REFERENCES materia_prima (id_materia),
    periodo          TEXT NOT NULL CHECK (periodo GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]'),
    rend_log_usd     REAL NOT NULL,
    rend_log_mxn     REAL NOT NULL,
    rend_simple_mxn  REAL NOT NULL,
    PRIMARY KEY (id_materia, periodo)
) WITHOUT ROWID;

CREATE TABLE IF NOT EXISTS estadistica_descriptiva (
    id_materia   INTEGER NOT NULL REFERENCES materia_prima (id_materia),
    moneda       TEXT NOT NULL CHECK (moneda IN ('USD','MXN')),
    estadistico  TEXT NOT NULL,
    valor        REAL,
    PRIMARY KEY (id_materia, moneda, estadistico)
) WITHOUT ROWID;

CREATE TABLE IF NOT EXISTS indicador_volatilidad (
    id_materia     INTEGER NOT NULL REFERENCES materia_prima (id_materia),
    periodo        TEXT NOT NULL CHECK (periodo GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]'),
    moneda         TEXT NOT NULL CHECK (moneda IN ('USD','MXN')),
    ventana_meses  INTEGER NOT NULL CHECK (ventana_meses > 1),
    vol_mensual    REAL NOT NULL CHECK (vol_mensual >= 0),   -- en porcentaje
    vol_anualizada REAL NOT NULL CHECK (vol_anualizada >= 0),
    PRIMARY KEY (id_materia, periodo, moneda, ventana_meses)
) WITHOUT ROWID;

CREATE TABLE IF NOT EXISTS correlacion (
    id_materia_a  INTEGER NOT NULL REFERENCES materia_prima (id_materia),
    id_materia_b  INTEGER NOT NULL REFERENCES materia_prima (id_materia),
    moneda        TEXT NOT NULL CHECK (moneda IN ('USD','MXN')),
    rho           REAL NOT NULL CHECK (rho BETWEEN -1.0000001 AND 1.0000001),
    periodo_ini   TEXT NOT NULL,
    periodo_fin   TEXT NOT NULL,
    n_obs         INTEGER NOT NULL CHECK (n_obs > 2),
    PRIMARY KEY (id_materia_a, id_materia_b, moneda),
    CHECK (id_materia_a < id_materia_b)
) WITHOUT ROWID;

-- ---------------------------------------------------------------------
-- 3. PARTICIPANTES, CARTERAS Y POSICIONES
-- ---------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS participante (
    id_participante  INTEGER PRIMARY KEY,
    nombre           TEXT NOT NULL UNIQUE,
    tipo             TEXT NOT NULL CHECK (tipo IN ('empresa','inversionista')),
    es_hipotetico    INTEGER NOT NULL CHECK (es_hipotetico IN (0,1)),
    descripcion      TEXT
);

CREATE TABLE IF NOT EXISTS empresa (
    id_participante  INTEGER PRIMARY KEY REFERENCES participante (id_participante) ON DELETE CASCADE,
    sector           TEXT NOT NULL,
    giro             TEXT
);

CREATE TABLE IF NOT EXISTS inversionista (
    id_participante  INTEGER PRIMARY KEY REFERENCES participante (id_participante) ON DELETE CASCADE,
    perfil           TEXT NOT NULL CHECK (perfil IN ('individual','institucional'))
);

CREATE TRIGGER IF NOT EXISTS trg_empresa_tipo
BEFORE INSERT ON empresa
WHEN (SELECT tipo FROM participante WHERE id_participante = NEW.id_participante) <> 'empresa'
BEGIN
    SELECT RAISE(ABORT, 'El participante no es de tipo empresa');
END;

CREATE TRIGGER IF NOT EXISTS trg_inversionista_tipo
BEFORE INSERT ON inversionista
WHEN (SELECT tipo FROM participante WHERE id_participante = NEW.id_participante) <> 'inversionista'
BEGIN
    SELECT RAISE(ABORT, 'El participante no es de tipo inversionista');
END;

CREATE TABLE IF NOT EXISTS cartera (
    id_cartera       INTEGER PRIMARY KEY,
    id_participante  INTEGER NOT NULL REFERENCES participante (id_participante) ON DELETE CASCADE,
    nombre           TEXT NOT NULL,
    moneda_base      TEXT NOT NULL DEFAULT 'MXN' CHECK (moneda_base = 'MXN'),
    UNIQUE (id_participante, nombre)
);

-- direccion 'larga': el participante gana cuando el precio sube (productor, tenedor).
-- direccion 'corta': el participante pierde cuando el precio sube (consumidor, posición vendida).
-- cantidad: en la unidad de precio de la materia prima (barriles, onzas troy, toneladas métricas).
CREATE TABLE IF NOT EXISTS posicion (
    id_posicion  INTEGER PRIMARY KEY,
    id_cartera   INTEGER NOT NULL REFERENCES cartera (id_cartera) ON DELETE CASCADE,
    id_materia   INTEGER NOT NULL REFERENCES materia_prima (id_materia),
    direccion    TEXT NOT NULL CHECK (direccion IN ('larga','corta')),
    cantidad     REAL NOT NULL CHECK (cantidad > 0),
    descripcion  TEXT,
    UNIQUE (id_cartera, id_materia, direccion)
);

-- ---------------------------------------------------------------------
-- 4. RIESGO Y ESCENARIOS DE ESTRÉS
-- ---------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS escenario_estres (
    id_escenario  INTEGER PRIMARY KEY,
    nombre        TEXT NOT NULL UNIQUE,
    descripcion   TEXT,
    es_supuesto   INTEGER NOT NULL DEFAULT 1 CHECK (es_supuesto = 1)   -- nunca son observaciones históricas
);

CREATE TABLE IF NOT EXISTS escenario_choque (
    id_escenario  INTEGER NOT NULL REFERENCES escenario_estres (id_escenario) ON DELETE CASCADE,
    id_materia    INTEGER NOT NULL REFERENCES materia_prima (id_materia),
    choque_pct    REAL NOT NULL CHECK (choque_pct > -100),
    PRIMARY KEY (id_escenario, id_materia)
) WITHOUT ROWID;

CREATE TABLE IF NOT EXISTS resultado_var (
    id_resultado     INTEGER PRIMARY KEY AUTOINCREMENT,
    alcance          TEXT NOT NULL CHECK (alcance IN ('materia','cartera')),
    id_materia       INTEGER REFERENCES materia_prima (id_materia),
    id_cartera       INTEGER REFERENCES cartera (id_cartera),
    metodo           TEXT NOT NULL CHECK (metodo IN ('historico','parametrico')),
    nivel_confianza  REAL NOT NULL CHECK (nivel_confianza > 0.5 AND nivel_confianza < 1),
    horizonte_meses  INTEGER NOT NULL DEFAULT 1 CHECK (horizonte_meses >= 1),
    periodo_ini      TEXT NOT NULL,
    periodo_fin      TEXT NOT NULL,
    n_obs            INTEGER NOT NULL CHECK (n_obs > 2),
    var_pct          REAL NOT NULL,          -- pérdida como porcentaje del valor expuesto
    var_mxn          REAL,                   -- solo para carteras
    ic_inf_pct       REAL,                   -- límite inferior del intervalo bootstrap (95 %)
    ic_sup_pct       REAL,                   -- límite superior
    fecha_calculo    TEXT NOT NULL DEFAULT (date('now')),
    CHECK ((alcance = 'materia'  AND id_materia IS NOT NULL AND id_cartera IS NULL)
        OR (alcance = 'cartera' AND id_cartera IS NOT NULL AND id_materia IS NULL))
);

CREATE TABLE IF NOT EXISTS resultado_estres (
    id_escenario    INTEGER NOT NULL REFERENCES escenario_estres (id_escenario) ON DELETE CASCADE,
    id_posicion     INTEGER NOT NULL REFERENCES posicion (id_posicion) ON DELETE CASCADE,
    periodo_corte   TEXT NOT NULL,
    exposicion_mxn  REAL NOT NULL,           -- con signo: positiva si es larga, negativa si es corta
    pyg_mxn         REAL NOT NULL,           -- ganancia (+) o pérdida (-) bajo el escenario
    PRIMARY KEY (id_escenario, id_posicion)
) WITHOUT ROWID;

-- ---------------------------------------------------------------------
-- 5. ÍNDICES
-- ---------------------------------------------------------------------

CREATE INDEX IF NOT EXISTS idx_precio_periodo      ON precio_mensual (periodo);
CREATE INDEX IF NOT EXISTS idx_rend_periodo        ON rendimiento_mensual (periodo);
CREATE INDEX IF NOT EXISTS idx_vol_periodo         ON indicador_volatilidad (periodo, ventana_meses);
CREATE INDEX IF NOT EXISTS idx_cartera_particip    ON cartera (id_participante);
CREATE INDEX IF NOT EXISTS idx_posicion_cartera    ON posicion (id_cartera);
CREATE INDEX IF NOT EXISTS idx_posicion_materia    ON posicion (id_materia);
CREATE INDEX IF NOT EXISTS idx_var_materia         ON resultado_var (id_materia, metodo, nivel_confianza);
CREATE INDEX IF NOT EXISTS idx_var_cartera         ON resultado_var (id_cartera, metodo, nivel_confianza);
CREATE INDEX IF NOT EXISTS idx_estres_posicion     ON resultado_estres (id_posicion);

-- ---------------------------------------------------------------------
-- 6. VISTAS
-- ---------------------------------------------------------------------

-- Último mes para el que existen precios de todas las materias activas y tipo de cambio.
CREATE VIEW IF NOT EXISTS v_ultimo_periodo AS
SELECT MAX(t.periodo) AS periodo
FROM tipo_cambio_mensual t
WHERE (SELECT COUNT(*)
       FROM precio_mensual p
       JOIN materia_prima m ON m.id_materia = p.id_materia
       WHERE p.periodo = t.periodo AND m.activa = 1)
    = (SELECT COUNT(*) FROM materia_prima WHERE activa = 1);

-- Precio en pesos: precio en USD por tipo de cambio promedio mensual.
CREATE VIEW IF NOT EXISTS v_precio_mxn AS
SELECT p.id_materia, m.clave, p.periodo, p.precio_usd, t.usd_mxn,
       p.precio_usd * t.usd_mxn AS precio_mxn
FROM precio_mensual p
JOIN materia_prima m        ON m.id_materia = p.id_materia
JOIN tipo_cambio_mensual t  ON t.periodo = p.periodo;

-- Exposición en pesos al último periodo disponible, con signo.
CREATE VIEW IF NOT EXISTS v_exposicion_actual AS
SELECT pa.id_participante, pa.nombre AS participante, pa.es_hipotetico,
       c.id_cartera, c.nombre AS cartera,
       po.id_posicion, m.id_materia, m.clave, po.direccion, po.cantidad, m.unidad_precio,
       v.periodo AS periodo_valuacion, v.precio_mxn,
       CASE po.direccion WHEN 'larga' THEN 1.0 ELSE -1.0 END * po.cantidad * v.precio_mxn AS exposicion_mxn
FROM posicion po
JOIN cartera c         ON c.id_cartera = po.id_cartera
JOIN participante pa   ON pa.id_participante = c.id_participante
JOIN materia_prima m   ON m.id_materia = po.id_materia
CROSS JOIN v_ultimo_periodo u
JOIN v_precio_mxn v    ON v.id_materia = po.id_materia AND v.periodo = u.periodo;

-- Resultado de cada escenario de estrés agregado por participante.
CREATE VIEW IF NOT EXISTS v_estres_por_participante AS
SELECT e.nombre AS escenario, pa.nombre AS participante, pa.es_hipotetico,
       SUM(r.exposicion_mxn) AS exposicion_mxn,
       SUM(r.pyg_mxn)        AS pyg_mxn
FROM resultado_estres r
JOIN escenario_estres e ON e.id_escenario = r.id_escenario
JOIN posicion po        ON po.id_posicion = r.id_posicion
JOIN cartera c          ON c.id_cartera = po.id_cartera
JOIN participante pa    ON pa.id_participante = c.id_participante
GROUP BY e.id_escenario, pa.id_participante;

-- Resumen por materia prima de los rendimientos mensuales en pesos.
CREATE VIEW IF NOT EXISTS v_resumen_rendimientos AS
SELECT m.clave,
       COUNT(*)                     AS n_obs,
       MIN(r.periodo)               AS primer_periodo,
       MAX(r.periodo)               AS ultimo_periodo,
       AVG(r.rend_log_mxn)          AS media_log_mxn,
       MIN(r.rend_log_mxn)          AS minimo_log_mxn,
       MAX(r.rend_log_mxn)          AS maximo_log_mxn,
       (AVG(r.rend_log_mxn * r.rend_log_mxn) - AVG(r.rend_log_mxn) * AVG(r.rend_log_mxn))
         * COUNT(*) / (COUNT(*) - 1) AS varianza_muestral_log_mxn
FROM rendimiento_mensual r
JOIN materia_prima m ON m.id_materia = r.id_materia
GROUP BY m.id_materia
HAVING COUNT(*) > 1;

-- ---------------------------------------------------------------------
-- 7. DATOS DE CATÁLOGO (no son datos de mercado)
-- ---------------------------------------------------------------------

INSERT OR IGNORE INTO fuente (id_fuente, nombre, organismo, url, descripcion) VALUES
 (1, 'World Bank Commodity Price Data (The Pink Sheet)', 'World Bank, Prospects Group',
     'https://www.worldbank.org/en/research/commodity-markets',
     'Precios mensuales nominales en dólares estadounidenses. El archivo mensual se descarga desde la página de mercados de materias primas.'),
 (2, 'Banxico SIE, serie SF43718 (tipo de cambio FIX)', 'Banco de México',
     'https://www.banxico.org.mx/SieAPIRest/service/v1/',
     'Tipo de cambio pesos por dólar, fecha de determinación (FIX), frecuencia diaria. El promedio mensual lo calcula el notebook.');

-- tipo_precio se basa en la descripción oficial de cada serie en el Pink Sheet (lectura del autor).
INSERT OR IGNORE INTO mercado_referencia (id_mercado, nombre, descripcion, tipo_precio) VALUES
 (1, 'Mercado internacional de petróleo crudo (referencia WTI)', 'Serie WTI del Pink Sheet', 'spot'),
 (2, 'Mercado internacional de oro',                              'Serie de oro del Pink Sheet', 'spot'),
 (3, 'Mercado internacional de plata',                            'Serie de plata del Pink Sheet', 'benchmark'),
 (4, 'Mercado internacional de cobre',                            'Serie de cobre del Pink Sheet', 'benchmark');

INSERT OR IGNORE INTO materia_prima (id_materia, clave, nombre, unidad_precio, columna_origen, id_mercado, id_fuente) VALUES
 (1, 'WTI',   'Petróleo crudo WTI', '$/bbl', 'Crude oil, WTI', 1, 1),
 (2, 'ORO',   'Oro',                '$/toz', 'Gold',           2, 1),
 (3, 'PLATA', 'Plata',              '$/toz', 'Silver',         3, 1),
 (4, 'COBRE', 'Cobre',              '$/mt',  'Copper',         4, 1);

-- Participantes HIPOTÉTICOS para demostrar el sistema. No representan a empresas reales.
INSERT OR IGNORE INTO participante (id_participante, nombre, tipo, es_hipotetico, descripcion) VALUES
 (1, 'Minera Sierra Alta (hipotética)',          'empresa',       1, 'Empresa minera ficticia con producción esperada de plata y oro'),
 (2, 'Industrias Cobre del Bajío (hipotética)',  'empresa',       1, 'Manufacturera ficticia que consume cobre como insumo'),
 (3, 'Energía del Golfo (hipotética)',           'empresa',       1, 'Empresa energética ficticia con producción de crudo'),
 (4, 'Inversionista Alfa (hipotético)',          'inversionista', 1, 'Inversionista individual ficticio con tenencia de metales preciosos'),
 (5, 'Fondo Diversificado Delta (hipotético)',   'inversionista', 1, 'Inversionista institucional ficticio con exposición equilibrada a las cuatro materias primas');

INSERT OR IGNORE INTO empresa (id_participante, sector, giro) VALUES
 (1, 'Minería',      'Extracción de plata y oro'),
 (2, 'Manufactura',  'Transformación de cobre'),
 (3, 'Energía',      'Extracción de petróleo crudo');

INSERT OR IGNORE INTO inversionista (id_participante, perfil) VALUES
 (4, 'individual'),
 (5, 'institucional');

INSERT OR IGNORE INTO cartera (id_cartera, id_participante, nombre) VALUES
 (1, 1, 'Producción esperada de doce meses'),
 (2, 2, 'Consumo anual de insumos'),
 (3, 3, 'Producción esperada de crudo'),
 (4, 4, 'Tenencia de metales'),
 (5, 5, 'Cartera de pesos iguales');

-- Cantidades hipotéticas en la unidad de cada materia prima.
-- La cartera 5 se llena desde el notebook, porque sus cantidades dependen del último precio cargado.
INSERT OR IGNORE INTO posicion (id_posicion, id_cartera, id_materia, direccion, cantidad, descripcion) VALUES
 (1, 1, 3, 'larga', 1500000, 'Onzas troy de plata'),
 (2, 1, 2, 'larga',   15000, 'Onzas troy de oro'),
 (3, 2, 4, 'corta',    4000, 'Toneladas métricas de cobre que necesita comprar'),
 (4, 3, 1, 'larga', 2000000, 'Barriles de crudo'),
 (5, 4, 2, 'larga',     800, 'Onzas troy de oro'),
 (6, 4, 3, 'larga',   30000, 'Onzas troy de plata');

-- Escenarios de estrés. Los porcentajes son supuestos del proyecto, no observaciones.
INSERT OR IGNORE INTO escenario_estres (id_escenario, nombre, descripcion) VALUES
 (1, 'Caída del petróleo del 10 %',      'Supuesto: el precio del WTI baja 10 %'),
 (2, 'Caída de la plata del 15 %',       'Supuesto: el precio de la plata baja 15 %'),
 (3, 'Caída del cobre del 12 %',         'Supuesto: el precio del cobre baja 12 %'),
 (4, 'Caída del oro del 8 %',            'Supuesto: el precio del oro baja 8 %'),
 (5, 'Caída simultánea de las cuatro',   'Supuesto: las cuatro caídas anteriores ocurren al mismo tiempo');

INSERT OR IGNORE INTO escenario_choque (id_escenario, id_materia, choque_pct) VALUES
 (1, 1, -10), (2, 3, -15), (3, 4, -12), (4, 2, -8),
 (5, 1, -10), (5, 3, -15), (5, 4, -12), (5, 2, -8);

-- =====================================================================
-- FIN DEL ESQUEMA. A partir de aquí: CONSULTAS PRINCIPALES
-- Se ejecutan después de cargar los datos con el notebook. Sobre una base
-- vacía devuelven cero filas.
-- =====================================================================

-- Consulta 1: cobertura_de_datos
-- Número de meses cargados por materia prima frente a los meses esperados entre su primer y último periodo.
SELECT m.clave,
       COUNT(*)        AS meses_cargados,
       MIN(p.periodo)  AS primer_periodo,
       MAX(p.periodo)  AS ultimo_periodo,
       (CAST(substr(MAX(p.periodo), 1, 4) AS INTEGER) - CAST(substr(MIN(p.periodo), 1, 4) AS INTEGER)) * 12
         + CAST(substr(MAX(p.periodo), 6, 2) AS INTEGER) - CAST(substr(MIN(p.periodo), 6, 2) AS INTEGER) + 1
         AS meses_esperados
FROM precio_mensual p
JOIN materia_prima m ON m.id_materia = p.id_materia
GROUP BY m.id_materia
ORDER BY m.id_materia;

-- Consulta 2: precios_sin_tipo_de_cambio
-- Precios cuyo mes no tiene tipo de cambio. El resultado debe estar vacío.
SELECT p.id_materia, p.periodo
FROM precio_mensual p
LEFT JOIN tipo_cambio_mensual t ON t.periodo = p.periodo
WHERE t.periodo IS NULL;

-- Consulta 3: precio_en_pesos_ultimo_periodo
-- Precio de cada materia prima en dólares y en pesos al último periodo disponible.
SELECT v.clave, v.periodo, v.precio_usd, v.usd_mxn, ROUND(v.precio_mxn, 2) AS precio_mxn
FROM v_precio_mxn v
CROSS JOIN v_ultimo_periodo u
WHERE v.periodo = u.periodo
ORDER BY v.id_materia;

-- Consulta 4: rendimiento_acumulado
-- Rendimiento acumulado entre el primer y el último periodo, en dólares y en pesos.
SELECT m.clave,
       p0.periodo AS desde,
       p1.periodo AS hasta,
       ROUND((p1.precio_usd / p0.precio_usd - 1) * 100, 2) AS rend_acum_usd_pct,
       ROUND((p1.precio_mxn / p0.precio_mxn - 1) * 100, 2) AS rend_acum_mxn_pct
FROM materia_prima m
JOIN v_precio_mxn p0 ON p0.id_materia = m.id_materia
     AND p0.periodo = (SELECT MIN(periodo) FROM v_precio_mxn WHERE id_materia = m.id_materia)
JOIN v_precio_mxn p1 ON p1.id_materia = m.id_materia
     AND p1.periodo = (SELECT MAX(periodo) FROM v_precio_mxn WHERE id_materia = m.id_materia)
ORDER BY m.id_materia;

-- Consulta 5: rendimiento_simple_con_lag
-- Rendimiento simple mensual en pesos calculado en SQL con LAG. Sirve para contrastar el cálculo hecho en Python.
SELECT id_materia, periodo,
       (precio_mxn / LAG(precio_mxn) OVER (PARTITION BY id_materia ORDER BY periodo) - 1) * 100
         AS rend_simple_mxn_sql
FROM v_precio_mxn
ORDER BY id_materia, periodo;

-- Consulta 6: resumen_de_rendimientos
-- Conteo, promedio, mínimo, máximo y varianza muestral de los rendimientos logarítmicos en pesos.
SELECT * FROM v_resumen_rendimientos ORDER BY clave;

-- Consulta 7: cinco_peores_meses
-- Los cinco peores rendimientos mensuales en pesos de cada materia prima.
SELECT clave, periodo, ROUND(rend_simple_mxn, 2) AS rend_simple_mxn_pct
FROM (SELECT m.clave, r.periodo, r.rend_simple_mxn,
             ROW_NUMBER() OVER (PARTITION BY r.id_materia ORDER BY r.rend_simple_mxn ASC) AS pos
      FROM rendimiento_mensual r
      JOIN materia_prima m ON m.id_materia = r.id_materia)
WHERE pos <= 5
ORDER BY clave, pos;

-- Consulta 8: volatilidad_ultimo_periodo
-- Volatilidad móvil y anualizada al último periodo calculado.
SELECT m.clave, v.moneda, v.ventana_meses, v.periodo,
       ROUND(v.vol_mensual, 2) AS vol_mensual_pct, ROUND(v.vol_anualizada, 2) AS vol_anualizada_pct
FROM indicador_volatilidad v
JOIN materia_prima m ON m.id_materia = v.id_materia
WHERE v.periodo = (SELECT MAX(periodo) FROM indicador_volatilidad)
ORDER BY m.id_materia, v.moneda, v.ventana_meses;

-- Consulta 9: exposiciones_por_participante
-- Posiciones y exposición en pesos de cada participante al último periodo.
SELECT participante, cartera, clave, direccion, cantidad, unidad_precio,
       periodo_valuacion, ROUND(precio_mxn, 2) AS precio_mxn, ROUND(exposicion_mxn, 0) AS exposicion_mxn
FROM v_exposicion_actual
ORDER BY id_participante, id_posicion;

-- Consulta 10: exposicion_por_materia
-- Exposición larga, corta y neta por materia prima.
SELECT clave,
       ROUND(SUM(CASE WHEN exposicion_mxn > 0 THEN exposicion_mxn ELSE 0 END), 0) AS expo_larga_mxn,
       ROUND(SUM(CASE WHEN exposicion_mxn < 0 THEN exposicion_mxn ELSE 0 END), 0) AS expo_corta_mxn,
       ROUND(SUM(exposicion_mxn), 0) AS expo_neta_mxn
FROM v_exposicion_actual
GROUP BY clave
ORDER BY clave;

-- Consulta 11: insertar_resultados_de_estres
-- Calcula la ganancia o pérdida de cada posición bajo cada escenario y la guarda en resultado_estres.
INSERT OR REPLACE INTO resultado_estres (id_escenario, id_posicion, periodo_corte, exposicion_mxn, pyg_mxn)
SELECT ch.id_escenario, x.id_posicion, x.periodo_valuacion, x.exposicion_mxn,
       x.exposicion_mxn * ch.choque_pct / 100.0
FROM v_exposicion_actual x
JOIN escenario_choque ch ON ch.id_materia = x.id_materia;

-- Consulta 12: estres_por_participante
-- Resultado de cada escenario de estrés por participante.
SELECT escenario, participante, ROUND(exposicion_mxn, 0) AS exposicion_mxn, ROUND(pyg_mxn, 0) AS pyg_mxn
FROM v_estres_por_participante
ORDER BY escenario, pyg_mxn;

-- Consulta 13: participante_mas_afectado_por_escenario
-- Participante con la mayor pérdida en cada escenario.
SELECT escenario, participante, ROUND(pyg_mxn, 0) AS pyg_mxn
FROM (SELECT escenario, participante, pyg_mxn,
             ROW_NUMBER() OVER (PARTITION BY escenario ORDER BY pyg_mxn ASC) AS pos
      FROM v_estres_por_participante)
WHERE pos = 1
ORDER BY escenario;

-- Consulta 14: var_calculado
-- Value at Risk guardado en la base, por materia prima y por cartera.
SELECT r.alcance,
       COALESCE(m.clave, c.nombre) AS objeto,
       r.metodo, r.nivel_confianza, r.horizonte_meses, r.n_obs,
       ROUND(r.var_pct, 2) AS var_pct, ROUND(r.var_mxn, 0) AS var_mxn,
       ROUND(r.ic_inf_pct, 2) AS ic_inf_pct, ROUND(r.ic_sup_pct, 2) AS ic_sup_pct
FROM resultado_var r
LEFT JOIN materia_prima m ON m.id_materia = r.id_materia
LEFT JOIN cartera c       ON c.id_cartera = r.id_cartera
ORDER BY r.alcance, objeto, r.nivel_confianza, r.metodo;


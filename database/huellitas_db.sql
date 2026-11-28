-- ============================================================
--  Huellitas Radar · Base de datos PostgreSQL
--  Uso:
--    createdb -U postgres huellitas_db
--    psql -U postgres -d huellitas_db -f huellitas_db.sql
-- ============================================================

DROP TABLE IF EXISTS reportes_mascotas;

CREATE TABLE reportes_mascotas (
    id                SERIAL PRIMARY KEY,
    nombre_mascota    VARCHAR(100)     NOT NULL,
    descripcion       TEXT             NOT NULL DEFAULT '',
    recompensa        INTEGER          NOT NULL DEFAULT 0 CHECK (recompensa >= 0),
    lleva_collar      BOOLEAN          NOT NULL DEFAULT FALSE,
    fecha_extravio    DATE             NOT NULL,
    foto_base64       TEXT,                       -- imagen en Base64 (o URL http)
    latitud           DOUBLE PRECISION,
    longitud          DOUBLE PRECISION,
    nombre_contacto   VARCHAR(120)     NOT NULL DEFAULT '',
    telefono_contacto VARCHAR(30)      NOT NULL DEFAULT '',
    fecha_registro    TIMESTAMP        NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_reportes_fecha_registro ON reportes_mascotas (fecha_registro DESC);

-- Registros de prueba (sin foto: la app muestra el respaldo visual)
INSERT INTO reportes_mascotas
    (nombre_mascota, descripcion, recompensa, lleva_collar, fecha_extravio,
     foto_base64, latitud, longitud, nombre_contacto, telefono_contacto)
VALUES
    ('Max',
     'Golden retriever de 3 años, pelaje dorado, muy amigable. Se escapó del parque cerca de Plaza Grande. Responde a su nombre.',
     1500, TRUE, CURRENT_DATE - 2,
     NULL, 20.9674, -89.5926, 'Ana Martínez', '9991234567'),
    ('Luna',
     'Gata siamesa de ojos azules, tímida y pequeña. Salió por la ventana en Francisco de Montejo. No trae collar.',
     500, FALSE, CURRENT_DATE - 5,
     NULL, 21.0190, -89.6270, 'Carlos Pérez', '9997654321');

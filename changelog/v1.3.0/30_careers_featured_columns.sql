--liquibase formatted sql

--changeset luminia-architect:30-careers-featured-columns runInTransaction:true splitStatements:false
--comment: Agrega columnas editoriales is_featured y featured_order a careers y marca 8 carreras emblemáticas balanceadas en RIASEC con mentor activo
ALTER TABLE careers
    ADD COLUMN IF NOT EXISTS is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS featured_order INTEGER;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'chk_careers_featured_order_positive'
    ) THEN
        ALTER TABLE careers
            ADD CONSTRAINT chk_careers_featured_order_positive
            CHECK (featured_order IS NULL OR featured_order > 0);
    END IF;
END $$;

UPDATE careers
SET is_featured = TRUE,
    featured_order = v.ord
FROM (VALUES
    ('Ingeniería de Software', 1),
    ('Medicina Humana', 2),
    ('Psicología', 3),
    ('Administración de Empresas', 4),
    ('Diseño Gráfico', 5),
    ('Arquitectura', 6),
    ('Derecho', 7),
    ('Ingeniería Industrial', 8)
) AS v(career_name, ord)
WHERE careers.name = v.career_name
  AND EXISTS (
      SELECT 1
      FROM career_mentor_archetypes m
      WHERE m.career_id = careers.id
        AND m.is_active = TRUE
  );

--rollback ALTER TABLE careers DROP CONSTRAINT IF EXISTS chk_careers_featured_order_positive;
--rollback ALTER TABLE careers DROP COLUMN IF EXISTS featured_order;
--rollback ALTER TABLE careers DROP COLUMN IF EXISTS is_featured;

--changeset luminia-architect:30-idx-careers-featured-order runInTransaction:false
--comment: Indice parcial para listar carreras populares curadas sin bloqueo de escritura en produccion
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_careers_featured_order
    ON careers (featured_order ASC, id ASC)
    WHERE is_featured = TRUE;

--rollback DROP INDEX IF EXISTS idx_careers_featured_order;

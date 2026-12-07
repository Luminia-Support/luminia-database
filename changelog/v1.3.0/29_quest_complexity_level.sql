--liquibase formatted sql

--changeset luminia-architect:v1.3.0-29-quest-complexity-level runInTransaction:true splitStatements:false
--comment: Nivel de complejidad elegido por el estudiante (EXPLORER, PRACTICAL, PRO) en user_career_simulations

ALTER TABLE user_career_simulations
    ADD COLUMN IF NOT EXISTS complexity_level VARCHAR(20) DEFAULT NULL;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'chk_user_career_simulations_complexity_level'
    ) THEN
        ALTER TABLE user_career_simulations
            ADD CONSTRAINT chk_user_career_simulations_complexity_level
            CHECK (complexity_level IS NULL OR complexity_level IN ('EXPLORER', 'PRACTICAL', 'PRO'));
    END IF;
END $$;

--rollback ALTER TABLE user_career_simulations DROP CONSTRAINT IF EXISTS chk_user_career_simulations_complexity_level;
--rollback ALTER TABLE user_career_simulations DROP COLUMN IF EXISTS complexity_level;

--liquibase formatted sql

--changeset luminia-architect:28-swipe-cards-simple-explanation runInTransaction:true
--comment: Agrega columna nullable simple_explanation (<=200 chars) para ayuda contextual en lenguaje cotidiano para adolescentes

ALTER TABLE vocational_swipe_cards
    ADD COLUMN IF NOT EXISTS simple_explanation VARCHAR(200) DEFAULT NULL;

--rollback ALTER TABLE vocational_swipe_cards DROP COLUMN IF EXISTS simple_explanation;

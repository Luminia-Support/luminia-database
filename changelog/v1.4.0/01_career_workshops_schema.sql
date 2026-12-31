--liquibase formatted sql

--changeset luminia-architect:01-career-workshops-schema runInTransaction:true
--comment: Esquema para Talleres de Carrera (Generales 4-8 ep., def 8, 0 llaves) y Especializaciones (3-6 ep., def 5, 1+ llave)

CREATE TABLE IF NOT EXISTS career_workshops (
    id UUID PRIMARY KEY,
    career_id INTEGER NOT NULL REFERENCES careers(id) ON DELETE RESTRICT,
    parent_workshop_id UUID NULL,
    workshop_type VARCHAR(20) NOT NULL CHECK (workshop_type IN ('GENERAL', 'SPECIALIZATION')),
    slug VARCHAR(120) NOT NULL UNIQUE,
    title VARCHAR(180) NOT NULL,
    subtitle VARCHAR(260),
    summary TEXT,
    specialization_tag VARCHAR(80),
    badge_name VARCHAR(120) NOT NULL,
    episode_count SMALLINT NOT NULL DEFAULT 8 CHECK (episode_count >= 3 AND episode_count <= 8),
    estimated_minutes SMALLINT NOT NULL DEFAULT 25 CHECK (estimated_minutes > 0),
    key_cost SMALLINT NOT NULL DEFAULT 0 CHECK (key_cost >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'DRAFT' CHECK (status IN ('DRAFT', 'PUBLISHED', 'ARCHIVED')),
    riasec_weights JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_by VARCHAR(128),
    updated_by VARCHAR(128),
    published_at TIMESTAMPTZ NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT uk_career_workshops_id_career UNIQUE (id, career_id),
    CONSTRAINT chk_workshop_not_self_parent CHECK (parent_workshop_id IS NULL OR parent_workshop_id <> id),
    CONSTRAINT fk_workshop_parent_same_career
        FOREIGN KEY (parent_workshop_id, career_id)
        REFERENCES career_workshops (id, career_id),
    CONSTRAINT chk_workshop_type_rules CHECK (
        (workshop_type = 'GENERAL' AND parent_workshop_id IS NULL AND episode_count BETWEEN 4 AND 8 AND key_cost = 0)
        OR
        (workshop_type = 'SPECIALIZATION' AND parent_workshop_id IS NOT NULL AND episode_count BETWEEN 3 AND 6 AND key_cost >= 1)
    )
);

-- Garantiza como maximo 1 Taller GENERAL publicado por carrera
CREATE UNIQUE INDEX IF NOT EXISTS uk_career_workshops_published_general
    ON career_workshops (career_id)
    WHERE workshop_type = 'GENERAL' AND status = 'PUBLISHED';

CREATE INDEX IF NOT EXISTS idx_career_workshops_career_status
    ON career_workshops (career_id, status, workshop_type);

CREATE INDEX IF NOT EXISTS idx_career_workshops_parent
    ON career_workshops (parent_workshop_id, status)
    WHERE parent_workshop_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS workshop_episodes (
    id UUID PRIMARY KEY,
    workshop_id UUID NOT NULL REFERENCES career_workshops(id) ON DELETE CASCADE,
    episode_number SMALLINT NOT NULL CHECK (episode_number >= 1 AND episode_number <= 8),
    episode_type VARCHAR(20) NOT NULL CHECK (episode_type IN ('CONTENT', 'CHALLENGE', 'THERMOMETER')),
    title VARCHAR(180) NOT NULL,
    teaser VARCHAR(280),
    content_json JSONB NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_workshop_episodes_number UNIQUE (workshop_id, episode_number)
);

-- Garantiza como maximo 1 episodio CHALLENGE y 1 THERMOMETER por taller
CREATE UNIQUE INDEX IF NOT EXISTS uk_workshop_single_challenge
    ON workshop_episodes (workshop_id)
    WHERE episode_type = 'CHALLENGE';

CREATE UNIQUE INDEX IF NOT EXISTS uk_workshop_single_thermometer
    ON workshop_episodes (workshop_id)
    WHERE episode_type = 'THERMOMETER';

CREATE TABLE IF NOT EXISTS user_workshop_enrollments (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL,
    workshop_id UUID NOT NULL REFERENCES career_workshops(id) ON DELETE RESTRICT,
    status VARCHAR(20) NOT NULL DEFAULT 'IN_PROGRESS' CHECK (status IN ('IN_PROGRESS', 'COMPLETED')),
    current_episode SMALLINT NOT NULL DEFAULT 1 CHECK (current_episode >= 1 AND current_episode <= 8),
    current_step SMALLINT NOT NULL DEFAULT 0 CHECK (current_step >= 0 AND current_step <= 9),
    keys_spent SMALLINT NOT NULL DEFAULT 0 CHECK (keys_spent >= 0),
    xp_earned INTEGER NOT NULL DEFAULT 0 CHECK (xp_earned >= 0 AND xp_earned <= 1000),
    challenge_response TEXT,
    challenge_eval_mode VARCHAR(20) CHECK (challenge_eval_mode IS NULL OR challenge_eval_mode IN ('AI', 'SELF_CHECK')),
    ai_feedback_json JSONB,
    thermometer_json JSONB,
    affinity_level VARCHAR(16) CHECK (affinity_level IS NULL OR affinity_level IN ('HIGH', 'MEDIUM', 'LOW')),
    traits_awarded JSONB,
    started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMPTZ NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT uk_user_workshop_enrollment UNIQUE (user_id, workshop_id)
);

CREATE INDEX IF NOT EXISTS idx_user_workshop_enrollments_user_status
    ON user_workshop_enrollments (user_id, status, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_user_workshop_enrollments_completed
    ON user_workshop_enrollments (user_id, completed_at DESC)
    WHERE status = 'COMPLETED';

CREATE INDEX IF NOT EXISTS idx_user_workshop_enrollments_ai_evals
    ON user_workshop_enrollments (user_id)
    WHERE challenge_eval_mode = 'AI';

CREATE TABLE IF NOT EXISTS user_workshop_episode_progress (
    id UUID PRIMARY KEY,
    enrollment_id UUID NOT NULL REFERENCES user_workshop_enrollments(id) ON DELETE CASCADE,
    episode_id UUID NOT NULL REFERENCES workshop_episodes(id),
    episode_number SMALLINT NOT NULL,
    dynamics_answers_json JSONB,
    closure_response TEXT,
    xp_earned INTEGER NOT NULL DEFAULT 0 CHECK (xp_earned >= 0),
    completed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_workshop_episode_progress UNIQUE (enrollment_id, episode_id)
);

CREATE INDEX IF NOT EXISTS idx_workshop_episode_progress_order
    ON user_workshop_episode_progress (enrollment_id, episode_number ASC);

--rollback DROP TABLE IF EXISTS user_workshop_episode_progress CASCADE;
--rollback DROP TABLE IF EXISTS user_workshop_enrollments CASCADE;
--rollback DROP TABLE IF EXISTS workshop_episodes CASCADE;
--rollback DROP TABLE IF EXISTS career_workshops CASCADE;

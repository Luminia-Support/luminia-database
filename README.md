# Luminia Database - Gobernanza y Migraciones de Base de Datos

Módulo centralizado y desacoplado para la gestión del ciclo de vida, esquema DDL, cargas maestras y reversiones (*rollback*) de la base de datos PostgreSQL de **Luminia**.

---

## 🚀 Arquitectura y Tecnologías

* **Motor**: PostgreSQL 16 con extensiones `uuid-ossp`, `postgis`, `pgvector` y `pg_trgm` (Azure Database for PostgreSQL Flexible Server).
  * `uuid-ossp`, `postgis` y `vector` se habilitan en `v1.0.0/01_extensions.sql`.
  * `pg_trgm` (búsquedas trigram con índices GIN) se habilita en `v1.2.0/01_performance_indexes.sql` y `v1.3.0/21_scalability_indexes.sql`.
* **Herramienta de Migración**: [Liquibase Formatted SQL](https://docs.liquibase.com/concepts/changelogs/sql-format.html).
* **Estrategia de Rollback**: Simetría obligatoria (`--rollback`) en el 100% de los *changesets*.
* **Automatización CI/CD**: Workflows de GitHub Actions para validación en PRs y despliegue continuo con Rollback automático.

---

## 📁 Estructura del Proyecto

```text
luminia-database/
├── .github/workflows/
│   ├── db-pr-validation.yml             # CI: Validación y test de rollback en PRs
│   └── db-deploy.yml                    # CD: Despliegue y Rollback automático en Azure
├── changelog/
│   ├── db.changelog-master.yaml         # Orquestador maestro
│   ├── v1.0.0/                          # Esquema inicial (5 migraciones)
│   │   ├── 01_extensions.sql            # uuid-ossp, postgis, vector
│   │   ├── 02_user_profiles_schema.sql  # user_profiles, family_relationships, vocational_profiles, chat_sessions
│   │   ├── 03_academic_catalog.sql      # countries, institution_types, institutions, campuses, careers, pathways
│   │   ├── 04_indexes.sql               # GIST (espacial), HNSW (vectorial), FKs
│   │   └── 05_seed_reference_data.sql   # Semillas base (PE, Universidad, Instituto)
│   ├── v1.1.0/                          # Gamificación, Retos Diarios y Simulaciones (2 migraciones)
│   │   ├── 01_gamification_schema.sql   # user_gamification, daily_sparks, daily_spark_responses, user_career_simulations
│   │   └── 02_seed_daily_sparks.sql     # Retos diarios base con rotación semanal
│   ├── v1.2.0/                          # Rendimiento, Micro-Swipes y Mentorías (13 migraciones)
│   │   ├── 01_performance_indexes.sql   # Extensión pg_trgm, índices GIN trigram y compuestos
│   │   ├── 02_pathways_duration_and_gamification_version.sql
│   │   ├── 03_user_selected_careers.sql
│   │   ├── 04_drop_deprecated_selected_career_ids.sql
│   │   ├── 05_micro_swipes_and_dual_baseline.sql
│   │   ├── 06_mentorship_reverse_shadowing.sql
│   │   ├── 07_seed_vocational_swipe_cards.sql
│   │   ├── 08_add_participant_count_to_daily_sparks.sql
│   │   ├── 09_mentorship_jsonb_simplification.sql
│   │   ├── 10_drop_careers_demand_and_salary.sql
│   │   ├── 11_add_xp_earned_to_daily_spark_responses.sql
│   │   ├── 12_user_career_simulations_lifecycle.sql
│   │   └── 13_drop_mentorship_sessions_riasec_impact.sql
│   └── v1.3.0/                          # Escala, Administración, Outbox, Suscripciones y Mentoría (29 migraciones)
│       ├── 01_daily_sparks_age_tiers.sql            # Retos diarios segmentados por edad (age_tier)
│       ├── 02_seed_daily_sparks_junior.sql
│       ├── 03_admin_audit_logs.sql                  # Auditoría administrativa (admin_audit_logs)
│       ├── 04_add_traits_awarded_to_daily_spark_responses.sql
│       ├── 05_ensure_careers_columns.sql
│       ├── 06_outbox_events.sql                     # Outbox transaccional (outbox_events)
│       ├── 07_recalculate_gamification_levels.sql
│       ├── 08_careers_geographic_scope_index.sql
│       ├── 09_admin_users_table.sql                 # Personal administrativo (admin_users)
│       ├── 10_user_deck_sessions_and_theme_tags.sql # Sesiones de mazos (user_deck_sessions) y theme_tag
│       ├── 11_seed_expanded_vocational_swipe_cards.sql
│       ├── 12_seed_initial_vocational_swipe_cards.sql
│       ├── 13_separate_general_and_thematic_cards.sql
│       ├── 14_drop_messages_json.sql
│       ├── 15_registration_quota_and_verification.sql # Cupos (platform_registration_config) y verificación
│       ├── 16_user_subscriptions_mvp.sql            # Suscripciones (platform_subscription_config)
│       ├── 17_add_email_verification_config.sql
│       ├── 18_mentorship_daily_limit_config.sql
│       ├── 19_seed_daily_sparks_2026_2027.sql
│       ├── 20_phase1_outbox_and_quota.sql           # user_profile_outbox_events y mejoras de cuota
│       ├── 21_scalability_indexes.sql               # Índices de escalabilidad y GIN pg_trgm en user_profiles
│       ├── 22_vocational_test_feedback.sql          # Feedback del test vocacional (vocational_test_feedback)
│       ├── 23_vocational_feedback_snooze_and_xp50.sql
│       ├── 24_quest_scenario_context_and_deduplication.sql # scenario_metadata y deduplicación de quests
│       ├── 25_seed_career_mentor_archetypes.sql     # 71 arquetipos de mentores (Reverse Shadowing)
│       ├── 26_outbox_scalability_and_traits_idempotency.sql # traits_delta_idempotency e índices de outbox
│       ├── 27_vocational_feedback_analytics_indexes.sql # Índices analíticos para feedback vocacional
│       ├── 28_swipe_cards_simple_explanation.sql    # simple_explanation en vocational_swipe_cards
│       └── 29_quest_complexity_level.sql            # complexity_level en user_career_simulations
├── config/
│   ├── liquibase.properties.template    # Plantilla de variables de conexión (default DB_NAME: luminia_db)
│   └── liquibase.docker.properties
├── scripts/
│   ├── migrate.sh                       # Aplica todos los cambios pendientes (update)
│   ├── rollback.sh                      # Revierte N cambios (rollback-count N)
│   ├── status.sh                        # Muestra estado de migraciones
│   └── test-rollback-local.sh           # Test completo: UP -> ROLLBACK -> UP
├── Dockerfile                           # Imagen ligera para pipelines
└── README.md
```

---

## 🔐 Configuración de Secretos en GitHub (Repository Secrets)

Para que los workflows de CI/CD puedan autenticarse contra la base de datos de Azure (o cualquier entorno remoto), se deben configurar los siguientes **Repository Secrets** en GitHub:

1. Ve a tu repositorio en GitHub: **Settings** -> **Secrets and variables** -> **Actions** -> **New repository secret**.
2. Agrega los siguientes secretos:

| Nombre del Secreto | Descripción | Ejemplo / Valor |
| :--- | :--- | :--- |
| `DB_HOST` | Hostname del servidor Azure PostgreSQL Flexible Server | `psql-luminia-prod-xxxxx.postgres.database.azure.com` |
| `DB_PORT` | Puerto de conexión a PostgreSQL *(Opcional, por defecto `5432`)* | `5432` |
| `DB_NAME` | Nombre de la base de datos relacional | `luminia_db3` *(default prod en Terraform; `luminia_db` en `liquibase.properties.template`)* |
| `DB_USER` | Usuario administrador de la base de datos | `luminia_admin` *(default prod en Terraform; `postgres` en plantilla local)* |
| `DB_PASSWORD` | Contraseña del usuario administrador | `TuPasswordSeguro123!` |

---

## 🔄 Flujos Automatizados en GitHub Actions

### 1. Validación en Pull Requests (`db-pr-validation.yml`)
* **Disparador**: Al abrir o actualizar un PR que modifique archivos en `changelog/**`, `config/**`, `scripts/**` o `.github/workflows/db-pr-validation.yml`.
* **Proceso**:
  1. Levanta un contenedor de servicio efímero `pgvector/pgvector:pg16` dentro del runner de GitHub e instala `postgresql-16-postgis-3`.
  2. Ejecuta `liquibase update-testing-rollback`.
  3. Aplica todos los changesets (`UP`), ejecuta todos los scripts de reversión (`ROLLBACK`), y vuelve a aplicar los cambios (`UP`).
* **Garantía**: Si algún script SQL tiene error de sintaxis o carece de script de rollback simétrico, el PR queda **bloqueado automáticamente**.

### 2. Despliegue Continuo con Rollback (`db-deploy.yml`)
* **Disparador**:
  * `Push` a la rama `main` modificando `changelog/**`, `config/**`, `scripts/**` o `.github/workflows/db-deploy.yml`.
  * Manualmente mediante **`workflow_dispatch`** (pestaña *Actions* en GitHub).
* **Proceso**:
  1. Crea un **Checkpoint Tag** en Liquibase (`release-${{ github.sha }}`) antes de alterar la BD.
  2. Ejecuta `liquibase update`.
  3. **Auto-Rollback**: Si la migración falla, el step `Automated Rollback on Failure` revierte automáticamente los cambios hasta el checkpoint previo.

### 3. Reversión Manual desde GitHub Actions UI
1. Ve a la pestaña **Actions** en GitHub.
2. Selecciona el workflow **"Database CD - Deploy & Automated Rollback"**.
3. Haz clic en **Run workflow**.
4. En el selector *Acción de base de datos a ejecutar*, elige **`rollback-last`** y presiona **Run workflow**.

---

## 🛠️ Guía Rápida de Uso Local

### 1. Variables de Entorno
Los scripts en `scripts/*.sh` usan `DB_NAME="${DB_NAME:-luminia_db3}"` por defecto, mientras que `config/liquibase.properties.template` define `luminia_db` como fallback. Configura las variables antes de ejecutar los scripts según tu entorno local:
```bash
export DB_HOST=localhost
export DB_PORT=5432
export DB_NAME=luminia_db3
export DB_USER=postgres
export DB_PASSWORD=postgres
```

### 2. Aplicar Migraciones (`UPDATE`)
Aplica todos los cambios pendientes a la base de datos:
```bash
./scripts/migrate.sh
```

### 3. Revertir Cambios (`ROLLBACK`)
Para revertir el último changeset o un número específico:
```bash
# Revertir 1 changeset:
./scripts/rollback.sh 1

# Revertir los últimos 3 changesets:
./scripts/rollback.sh 3
```

### 4. Probar Simetría de Rollback (`TEST INTEGRAL`)
Valida que todos los scripts suban y bajen de forma limpia en tu entorno local:
```bash
./scripts/test-rollback-local.sh
```

---

## 📝 Reglas de Oro para Nuevas Migraciones

1. **Directiva `--rollback` Obligatoria**: Todo nuevo `--changeset` debe incluir obligatoriamente su sentencia de reversión correspondiente.
2. **Inmutabilidad**: Nunca editar un archivo de versión ya desplegado en producción (ej. `v1.0.0/`, `v1.1.0/`, `v1.2.0/`, `v1.3.0/`). Los cambios se agregan en nuevos archivos ordenados y registrados en `changelog/db.changelog-master.yaml`.
3. **Idempotencia**: Usar `CREATE TABLE IF NOT EXISTS`, `ON CONFLICT DO UPDATE`, `DROP ... IF EXISTS`.
4. **Embeddings & Vectores**:
   * Las cargas masivas de datos maestros (`careers`) pueden incluir vectores pre-calculados (`'[-0.01, ...]'::vector(1536)`).
   * Nuevas carreras creadas por APIs o sin vector pueden sincronizarse mediante los endpoints de administración de embeddings en `luminia-ms-main`.

# AksharaPlay Database Schema (SQLite MVP)

All schema changes are managed by Alembic migrations in `backend/alembic/versions/`.

## Core Tables (11 Required)

1. `languages` — Multilingual registry (`en`, `ta`, `hi`, ready for `ml`, `te`, `kn`) with font family, TTS locale, and STT support metadata.
2. `parents` — Parent accounts (email, Argon2id password hash, display name, role, reset token hash & expiry).
3. `children` — Minimal child profiles (`parent_id`, `nickname`, `age` 5–10, `avatar_key`, `preferred_language_code`, unique `login_code`, Argon2id `pin_hash`, level, daily goals, streak, stars, points).
4. `consents` — Verifiable parental consent records required before creating child profiles.
5. `activities` — Validated multilingual learning items for all four games (`letter_sound`, `word_building`, `letter_tracing`, `read_aloud`).
6. `attempts` — Raw attempts with unique `client_attempt_id` for idempotent offline sync.
7. `progress` — Aggregate child progress per language (`UNIQUE(child_id, language_code)`).
8. `skill_progress` — Rolling-window adaptive state per `(child_id, language_code, game_type)`.
9. `achievements` — Catalog of the 6 badges (*First Step*, *Letter Explorer*, *Sound Detective*, *Word Builder*, *Reading Star*, *Learning Champion*).
10. `child_achievements` — Earned badges (`UNIQUE(child_id, achievement_id)` prevents duplicates).
11. `sync_records` — Audit and idempotency log for offline sync batches (`client_batch_id`).

## Supporting & Future-Ready Tables

- `revoked_tokens` — Stores SHA-256 hashes of revoked JWT `jti` claims so logout invalidates tokens server-side.
- `teachers` & `teacher_child_links` — Schema-only preparation for a future teacher dashboard requiring explicit parent approval (`parent_approved = true`).

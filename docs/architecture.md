# AksharaPlay Architecture

## High-Level System

AksharaPlay uses a modular, offline-first client-server architecture:

1. **Flutter Client (`frontend/`)** — Android-first, Material 3, Riverpod state management, Drift (SQLite) local persistence, `flutter_secure_storage` for tokens, bundled multilingual assets (`en`, `ta`, `hi`), and Noto Unicode fonts (`NotoSans`, `NotoSansTamil`, `NotoSansDevanagari`).
2. **FastAPI Backend (`backend/`)** — Layered modular monolith with `auth`, `profiles`, `games`, `attempts`, `progress`, `rewards`, `adaptive`, `analytics`, `sync`, and `content` modules.
3. **Database** — SQLite via SQLAlchemy + Alembic migrations for MVP; schema is designed for straightforward migration to PostgreSQL.

## Extensibility

- **Languages:** Adding Malayalam (`ml`), Telugu (`te`), or Kannada (`kn`) requires a language row, bundled Noto font, and curated JSON dataset in `backend/app/datasets/` and `frontend/assets/datasets/`.
- **Teacher Dashboard / Web App:** Role-based access control includes `teacher` and `teacher_child_links` tables requiring explicit parent approval before any teacher can access a child's learning records.

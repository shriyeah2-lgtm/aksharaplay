# AksharaPlay

**Learn at Your Pace. Play Your Way.**

AksharaPlay is a low-cost, offline-first, gamified, multilingual mobile learning app (Android-first, web-ready) designed to support children aged **5–10** who experience reading and writing difficulties (such as dyslexia-related challenges) across **English, Tamil, and Hindi** — extensible to Malayalam, Telugu, and Kannada.

> **Important Non-Medical Disclaimer:** AksharaPlay is an educational practice tool, **not** a medical or diagnostic product. It never diagnoses dyslexia or presents scores as clinical assessments. If reading or writing difficulties persist, parents should consult a qualified educator or specialist.

---

## Problem & Solution

**Problem:** Many children in India with dyslexia-related reading and writing difficulties lack affordable, personalised, regional-language support tools.

**Solution:** AksharaPlay combines four calm, multisensory games, an explainable rule-based adaptive engine, duplicate-proof backend rewards, a real-data parent insights dashboard, and offline-first SQLite sync — all built exclusively with free, open-source tools.

---

## Key Features

- **Multilingual Learning (`en`, `ta`, `hi`):** Switching languages changes the actual learning content (validated datasets, audio, Unicode Noto fonts) — not just UI labels.
- **Four Functional Games:**
  1. **Letter-Sound Matching** — hear the sound, pick the matching letter, hints, positive feedback.
  2. **Word Building** — image clue, drag-and-drop & tap-friendly movable tiles, beginner/intermediate levels, hints.
  3. **Letter Tracing** — large letter watermark, dotted formation guide, finger drawing canvas, gentle visual coverage feedback (no clinical handwriting claims).
  4. **Read-Aloud** — words & short sentences, reference audio, device STT where supported, gentle accent-safe feedback, plus offline/Tamil listen-and-match alternative reading activity.
- **Explainable Rule-Based Adaptive Engine:** Evaluates a rolling window of the last 5 attempts per `(child, language, game_type)`. Never changes difficulty on a single answer; speed is never used to penalize.
- **Backend-Only Gamification:** Effort stars, points, levels, streaks, daily goals, and 6 duplicate-proof badges (*First Step*, *Letter Explorer*, *Sound Detective*, *Word Builder*, *Reading Star*, *Learning Champion*).
- **Parent Dashboard:** Child selection, create/edit/delete child profiles, PIN reset, real-data `fl_chart` weekly activity & skill accuracy charts, activity history, weak letters/words in plain non-medical language, and practical next-step recommendations.
- **Offline-First Sync:** Bundled datasets + Drift SQLite offline queue + `connectivity_plus` detection + idempotent batch sync (`client_batch_id` & `client_attempt_id`) with clear status badges (`Saved locally` / `Pending sync` / `Synced`).
- **Privacy & Security:** Parental consent required first, minimal child data, Argon2id password/PIN hashing, JWT auth with server-side logout revocation, strict parent-child ownership checks on every endpoint, zero voice recording storage.

---

## Repository Structure

```text
aksharaplay/
├── backend/       # FastAPI, Pydantic v2, SQLAlchemy 2.0, Alembic, SQLite, Pytest
├── frontend/      # Flutter (Material 3), Riverpod, Drift SQLite, Noto fonts, Tests
├── docs/          # Architecture, API, schema, privacy, demo script, limitations
├── .env.example
├── .gitignore
└── README.md
```

---

## Quick Setup

### 1. Backend (FastAPI)

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
alembic upgrade head
python -m app.seed
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

- Interactive Swagger docs: `http://localhost:8000/docs`
- Health check: `http://localhost:8000/health`

### 2. Frontend (Flutter)

```powershell
cd frontend
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

- Default backend URL for Android emulator: `http://10.0.2.2:8000`
- Change backend URL anytime inside **Settings & Privacy** (e.g., use your computer's LAN IP when testing on a physical phone).

### 3. Build Android Debug APK

```powershell
cd frontend
flutter build apk --debug
```

---

## Testing

```powershell
# Backend tests (auth, consent, RBAC, ownership, adaptive, rewards, sync)
cd backend
.\.venv\Scripts\pytest.exe

# Frontend analysis & tests (welcome screen + Drift offline queue)
cd frontend
flutter analyze
flutter test
```

---

## Synthetic Demo Accounts

| Role | Credentials | Language |
| :--- | :--- | :--- |
| Parent | `parent.demo@aksharaplay.local` / `DemoParent123!` | All |
| Child 1 (Aarav, 7) | Play Code: `PLAY24` / PIN: `1234` | English |
| Child 2 (Kavi, 8) | Play Code: `TAM123` / PIN: `4321` | Tamil |

See [docs/demo-script.md](docs/demo-script.md) for a 3–4 minute hackathon demo flow.

---

## Honest Limitations & Docs

- [docs/architecture.md](docs/architecture.md)
- [docs/api.md](docs/api.md)
- [docs/database-schema.md](docs/database-schema.md)
- [docs/privacy-and-safety.md](docs/privacy-and-safety.md)
- [docs/limitations.md](docs/limitations.md)

### Future Work
- Native-educator validation & expansion to **Malayalam (`ml`), Telugu (`te`), and Kannada (`kn`)**.
- Teacher Dashboard & Web App (schema prepped in `teachers` / `teacher_child_links`, gated by explicit parent approval).
- Pre-recorded studio human audio packs for 100% consistent offline regional pronunciation.
- SMTP email delivery for password recovery.

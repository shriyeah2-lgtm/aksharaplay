# AksharaPlay REST API Reference

Interactive Swagger documentation is available at `http://localhost:8000/docs` when the backend is running.

## Endpoints

### Health
- `GET /health`

### Authentication (`/auth`)
- `POST /auth/parent/register`
- `POST /auth/parent/login`
- `POST /auth/parent/logout` *(revokes active JWT server-side)*
- `POST /auth/parent/password-reset/request`
- `POST /auth/parent/password-reset/confirm`
- `POST /auth/child/login` *(unique login code + PIN)*

### Parent Consents & Children (`/children`) — Parent JWT
- `POST /children/consents`
- `GET /children/consents`
- `GET /children`
- `POST /children` *(requires active parental consent)*
- `GET /children/{child_id}`
- `PATCH /children/{child_id}`
- `DELETE /children/{child_id}`
- `POST /children/{child_id}/reset-pin`

### Child Learning & Games (`/learning`) — Child JWT
- `GET /learning/languages`
- `PATCH /learning/language`
- `GET /learning/dashboard`
- `GET /learning/activities?language=&game_type=&difficulty=`
- `GET /learning/recommended`
- `POST /learning/attempts` *(idempotent via `client_attempt_id`)*
- `GET /learning/rewards`

### Parent Analytics (`/parent`) — Parent JWT + Ownership Verification
- `GET /parent/children/{child_id}/overview`
- `GET /parent/children/{child_id}/analytics`
- `GET /parent/children/{child_id}/history`
- `GET /parent/children/{child_id}/weak-areas`
- `GET /parent/children/{child_id}/recommendations`

### Offline Sync (`/sync`) — Child JWT
- `POST /sync/push` *(idempotent batch sync via `client_batch_id` & `client_attempt_id`)*
- `GET /sync/pull?language=`
- `GET /sync/status`

# Privacy, Safety & Non-Medical Guardrails

## Core Principles

1. **Educational Support Only:** AksharaPlay never diagnoses dyslexia or presents any metric as a medical or clinical result. If reading or writing difficulties persist, the Parent Dashboard suggests consulting a qualified educator or specialist.
2. **Parental Consent First:** A parent must register and explicitly accept the consent policy (`consents` table) before creating or managing child profiles.
3. **Minimal Child Data:** Child profiles store only nickname, age (5–10), avatar key, preferred language, unique login code, hashed PIN, and learning records. No email, phone number, address, or full legal name is collected for children.
4. **No Stored Voice Recordings:** Speech recognition (where supported and consented) uses the device OS speech engine. Voice recordings are never saved to disk or uploaded to the backend.
5. **Security Controls:**
   - Passwords and child PINs are hashed using **Argon2id**.
   - JWT tokens use an environment-supplied secret and expire appropriately.
   - Every parent endpoint verifies ownership (`child.parent_id == current_parent.id`).
   - Every child endpoint is strictly scoped to `current_child.id`.
6. **Synthetic Demo Data:** Repository seed scripts and tests use synthetic placeholder profiles only.
7. **Indian Child-Data Privacy Alignment:** Designed around purpose limitation, data minimization, verifiable parental consent, and user-friendly transparency.

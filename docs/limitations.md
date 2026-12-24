# AksharaPlay Honest Limitations & Future Work

## Known MVP Limitations

1. **Speech Recognition (STT) & Regional Languages:**
   - **English (`en`)** and **Hindi (`hi`)** use the device OS speech engine (`speech_to_text`), which varies across Android devices, accents, microphones, and often requires internet access.
   - **Tamil (`ta`)** speech recognition is frequently unavailable or inconsistent offline on Android devices. Read-Aloud transparently notes this and provides an interactive **listen-and-match / self-check reading activity** instead.
   - No voice recordings are stored on-device or uploaded to the backend.
2. **TTS Voice Packs:** `flutter_tts` relies on installed Android system voices (`en-IN`, `ta-IN`, `hi-IN`). Devices without Tamil or Hindi voice packs may need to download them from Android Accessibility/TTS settings.
3. **Dataset Review:** Initial English, Tamil, and Hindi datasets are authored separately (no unchecked machine translation) for the hackathon MVP and should be reviewed by native-language educators and special educators before wider deployment.
4. **Letter Tracing Feedback:** Measures gentle visual stroke coverage relative to guide paths — explicitly **not** a clinical handwriting assessment or dyslexia screening.
5. **Password Recovery Email:** Without a configured SMTP server, password reset operates in local dev mode (returns the reset token in the API response for testing).
6. **Teacher Dashboard:** Only the database schema (`teachers`, `teacher_child_links` with `parent_approved` gate) is prepared in MVP; teacher UI and routes are future work.
7. **Database:** SQLite is used for the hackathon MVP; the SQLAlchemy + Alembic layer supports switching `DATABASE_URL` to PostgreSQL for multi-instance production hosting.

## Future Work

- Native-educator validation and expansion to **Malayalam (`ml`), Telugu (`te`), and Kannada (`kn`)**.
- Teacher Dashboard & Web App (strictly gated by parent approval).
- Pre-recorded studio human pronunciation audio packs bundled for 100% consistent offline playback.
- SMTP integration for real password recovery emails.

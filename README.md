# Shortlist

*"Read the shortlisted. Aim to be shortlisted."*

Exam-filtered daily news, AI interview-style discussion, and spaced-repetition revision for UPSC & MPSC aspirants (English, Hindi, Marathi).

---

## 1. Setup

### Backend (Cloudflare Worker + D1)
```bash
cd worker
npm install
npx wrangler login
npx wrangler d1 migrations apply shortlist-db --remote
npx wrangler secret bulk .dev.vars   # GEMINI_API_KEY, ADMIN_PASSWORD
npx wrangler deploy
```

### Flutter App (Android)
1. Place `google-services.json` in `app/android/app/google-services.json` (gitignored).
2. Ensure `app/android/key.properties` and `app/android/shortlist-release.jks` exist (gitignored).
3. Run:
   ```bash
   cd app
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   flutter gen-l10n
   flutter test
   ```

---

## 2. Daily Routine (Admin)

1. The Worker Cron runs every **30 minutes** (`*/30 * * * *`) to fetch enabled sources (PIB active by default), deduplicate, and generate EN/HI/MR drafts via Gemini.
2. Open **`https://shortlist-worker.talikotesanskardeep.workers.dev/admin`** and sign in.
3. Review each **Draft**:
   - Verify facts against the original source link.
   - Check EN/HI/MR text (`summary + why_it_matters <= 500` chars).
   - Confirm `image_url` (WebP `< 100 KB`) and `image_credit`.
   - Click **Approve** (or **Reject**). `must-read` items automatically trigger an FCM push (max 3/day, none 10 PM–7 AM IST).

---

## 3. Shipping Updates

### Dart-only Changes (Shorebird Patch)
- Applies on next app restart without a new APK.
- Run:
  ```bash
  ./scripts/patch.sh
  ```

### Native / Manifest / Flutter Version Changes (GitHub Release APK)
- Users are prompted at launch and must tap **Install**.
- Run:
  ```bash
  ./scripts/release.sh v1.0.1 2 1.0.1 "Release notes"
  ```

---

## 4. Keystore Backup (Critical)
Back up **`app/android/shortlist-release.jks`** and **`app/android/key.properties`** in an encrypted password manager or offline drive. **Never commit them to Git.** Losing the keystore prevents updating installed APKs.

# Mubnex AI — Complete Android App & Centralized Admin Portal
**Made by Mubashar Ali**

## Is Package Mein Kya Shamil Hai?
1. `mubnex_flutter_app/` — Complete Flutter Android App source code (Zero API keys inside APK).
2. `mubnex_backend_portal/` — Node.js Backend Proxy + Main Admin Portal (API Key sirf 1 dafa enter karein, har mobile par chalegi + Users/Location Security Monitor + Remote Update Push).
3. `.github/workflows/build-apk.yml` — Free 1-Click Cloud APK Builder (bina Android Studio install kiye GitHub se ready `Mubnex-release.apk` download karein).

---

## Step 1: Main Admin Portal & Backend Chalayein (API Key Sirf 1 Dafa Enter Karein)
1. Terminal mein `mubnex_backend_portal` folder kholein:
   ```bash
   cd mubnex_backend_portal
   npm install
   npm start
   ```
2. Browser mein kholein: `http://localhost:4000` (Default Admin Password: `Mubashar@Admin2026` — aap `ADMIN_PASSWORD` env variable se change kar sakte hain).
3. Portal mein apni **Gemini / OpenAI API Key** aur **Voice TTS Key** sirf 1 dafa enter karke **Save** karein.
4. Production ke liye is folder ko **Render.com**, **Railway.app**, ya kisi VPS par deploy kar dein aur uska HTTPS URL copy kar lein (e.g. `https://mubnex-api.onrender.com`).

---

## Step 2: Android `.apk` File Banayein (2 Aasan Tareeqe)

### Tareeqa A — Bina Android Studio ke Free Cloud Build (Recommended)
1. GitHub.com par aik naya repository banayein (e.g. `mubnex-ai`).
2. Is ZIP ki tamam files (including `.github/workflows/build-apk.yml`) upload/push kar dein.
3. `mubnex_flutter_app/lib/services/backend_api_service.dart` mein `baseUrl` ko apne deployed backend URL par set kar dein.
4. GitHub repository ke **Actions** tab mein jayein → **Build Mubnex Android APK** par click karein → **Run workflow**.
5. 3–5 minutes mein ready-to-install **`Mubnex-release.apk`** Artifacts section se download kar lein!

### Tareeqa B — Apne PC par Android Studio / Flutter se
```bash
cd mubnex_flutter_app
flutter create . --platforms=android
flutter pub get
flutter build apk --release
```
Aapki APK file yahan ban jayegi:
`mubnex_flutter_app/build/app/outputs/flutter-apk/app-release.apk`

---

## Step 3: Remote Auto-Update (Sabke Mobile par Automatic Upgrade)
- **Instant OTA Updates (Shorebird):** `shorebird init` aur `shorebird patch android` run karein — UI aur logic updates bina naya APK download kiye har user ke phone par live ho jayenge.
- **In-App APK Auto-Updater:** Admin Portal ke **Remote Upgrade** section mein naya version number (e.g. `1.1.0`) aur naye APK ka download link paste karke **Broadcast** karein — har user ke phone par app open hote hi automatic upgrade prompt aa jayega.

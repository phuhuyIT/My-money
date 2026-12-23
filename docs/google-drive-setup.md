# Google Drive Backup Setup (`com.mymoney.app`)

MyMoney stores encrypted backups (`ledger.db.enc`, `manifest.json.enc`, and `receipt_<hash>.enc`) inside your private Google Drive `appDataFolder` — no external server required.

Because Google OAuth validates your app's package name and signing certificate SHA-1, complete this 5-minute setup once before using Google Drive Sign-In on your phone:

1. **Create a Google Cloud Project**
   - Go to [Google Cloud Console](https://console.cloud.google.com/) and create a new project (e.g. `MyMoney Personal`).
2. **Enable Google Drive API**
   - Navigate to **APIs & Services → Library**, search for **Google Drive API**, and click **Enable**.
3. **Configure OAuth Consent Screen**
   - Go to **APIs & Services → OAuth consent screen**.
   - Choose **External** (leave in **Testing** mode — no Google app verification needed for personal use!).
   - Under **Test users**, add your own Gmail address.
   - Add scope: `https://www.googleapis.com/auth/drive.appdata`.
4. **Get Your Android Signing SHA-1 Fingerprint**
   - For debug builds (default `~/.android/debug.keystore`):
     ```bash
     source "scripts/env.sh"
     keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android | grep SHA1
     ```
   - For release builds, run `keytool -list -v -keystore <your-release-keystore.jks> -alias <your-alias>` and copy the `SHA1` fingerprint.
5. **Create the Android OAuth Client ID**
   - Go to **APIs & Services → Credentials → + Create Credentials → OAuth client ID**.
   - Application type: **Android**
   - Package name: `com.mymoney.app`
   - SHA-1 certificate fingerprint: paste the SHA-1 from Step 4.
   - Save. (No `google-services.json` file is strictly required for `google_sign_in` + `googleapis` with Android Client ID matching, though keep the project in Google Cloud active.)

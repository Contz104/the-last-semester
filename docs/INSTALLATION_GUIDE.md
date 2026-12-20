# INSTALLATION GUIDE — THE LAST SEMESTER (v1.0.0)
**Studio:** Starless Studio | **Platforms:** Windows PC (64-bit) & Android

---

## 1. Windows PC (Windows 10 / 11, 64-bit)

### Installation & Launch
1. Download `TheLastSemester_Windows_v1.0.0.zip`.
2. Right-click the ZIP file and select **Extract All…** to any folder on your PC (for example, `C:\Games\TheLastSemester`).
3. Open the extracted folder and make sure both files sit together:
   - `TheLastSemester.exe`
   - `TheLastSemester.pck`
4. Double-click **`TheLastSemester.exe`** to start the game.
   - *Windows SmartScreen note:* Because this indie release is unsigned, Windows Defender SmartScreen may display *"Windows protected your PC"* on first launch. Click **More info → Run anyway** if you downloaded directly from the official Starless Studio itch.io page.

### Save Data & Settings Location (Windows)
- Stored automatically in: `%APPDATA%\Godot\app_userdata\The Last Semester\`
  - `saves/` — Manual slots (`slot_1.json`–`slot_12.json`), `autosave.json`, `quicksave.json`
  - `settings.json` — Audio volumes, text settings, window settings, and independent UI/Dialogue language preferences
  - `meta.json` — Permanent Gallery unlocks & custom player name history

---

## 2. Android (Android 7.0+ Smartphones & Tablets)

### Installing the APK
1. Download `TheLastSemester_Android_v1.0.0.apk` onto your Android device.
2. Open your device's **Files** / **My Files** app and tap `TheLastSemester_Android_v1.0.0.apk`.
3. If prompted, enable **Install unknown apps** for your browser or file manager in Android Settings.
4. Tap **Install**, then launch **The Last Semester** from your home screen or app drawer.

> **Important Note on APK Signing:** The current `v1.0.0` APK in `release/android/TheLastSemester_Android_v1.0.0.apk` is signed with **Godot's development/debug keystore** (no private release keystore was configured yet). Android phones allow sideload installation for testing and direct distribution; however, before publishing a long-term release build (or uploading to Google Play), the developer should sign a release APK using a private keystore (see below).

### Save Data Location (Android)
- Stored automatically inside the app's private persistent storage (`user://` managed by Android).
- Uninstalling the app removes local save data; upgrading with the same signing certificate preserves saves.

---

## 3. Developer Guide — Creating a Private Release Keystore (Android)

To produce an officially release-signed APK for public distribution:

1. Generate your private keystore (keep the file and passwords strictly private; **never** commit them to Git):
   ```powershell
   keytool -genkey -v -keystore starless_release.keystore -alias starless_release -keyalg RSA -keysize 2048 -validity 10000
   ```
2. Open the project in **Godot 4.6.2** → **Project → Export… → Android**.
3. Under **Keystore**, set:
   - `Release` → path to `starless_release.keystore`
   - `Release User` → `starless_release`
   - `Release Password` → your private password
4. Click **Export Project…**, uncheck **Export With Debug**, and save to `release/android/TheLastSemester_Android_v1.0.0.apk`.
5. Verify signing with:
   ```powershell
   D:\AndroidSDK\build-tools\35.0.1\apksigner.bat verify --print-certs release\android\TheLastSemester_Android_v1.0.0.apk
   ```

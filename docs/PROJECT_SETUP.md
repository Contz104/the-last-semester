# THE LAST SEMESTER — Project Setup & Export Guide

## 1. Opening & Running the Project in Godot 4

1. Install **Godot Engine 4.6.2 (Standard / GDScript)**.
2. Open the Godot Project Manager, click **Import**, and select:
   - `d:\projectVN\project-vn\project.godot`
3. Press **F5** (or click **Run Project**) to launch the Main Menu (`res://scenes/main_menu/main_menu.tscn`).

### Controls (Windows PC)
- `Space` / `Enter` / Left Mouse Click: Advance dialogue / Confirm
- `Escape`: Open/close menu / Cancel
- `Ctrl`: Hold to skip read dialogue
- `A`: Toggle Auto dialogue
- `H`: Open Dialogue History
- `F5` / `F9`: Quick Save / Quick Load input actions

### Controls (Android)
- Tap anywhere on stage: Advance dialogue
- Tap choice / footer buttons: Select choice, open History, Auto, Skip, Save, Load, Settings, Menu
- Android Back button: Close active overlay or toggle Pause Menu

---

## 2. Windows Desktop Export

The **Windows Desktop** preset is configured in `export_presets.cfg`:
- **Output:** `exports/windows/TheLastSemester.exe`
- **Architecture:** `x86_64` (Windows 10 & Windows 11)
- **Resource Filter:** `all_resources` + `include_filter="*.json"`

### Steps to Export
1. Verify export templates for **4.6.2.stable** are installed (**Editor → Manage Export Templates…**).
2. Open **Project → Export…**, select **Windows Desktop**, and click **Export Project…**.

---

## 3. Android APK Export

The **Android** preset is configured in `export_presets.cfg`:
- **Output:** `exports/android/TheLastSemester.apk`
- **Package ID:** `com.starlessstudio.thelastsemester`
- **Application Name:** `The Last Semester`
- **Orientation:** Landscape (immersive mode enabled)
- **Architectures:** `arm64-v8a` and `armeabi-v7a`
- **SDK Levels:** Min SDK 24, Target SDK 34
- **Resource Filter:** `all_resources` + `include_filter="*.json"`

### Required Dependencies for Android Debug APK Export
1. **Godot 4.6.2 Export Templates** — Required (`%APPDATA%\Godot\export_templates\4.6.2.stable`).
2. **OpenJDK 17** — Required for APK signing & Gradle/apksigner. Configure `Java SDK Path` in **Editor → Editor Settings → Export → Android**.
3. **Android SDK** (Platform Tools + Build Tools + Android Platform 34) — Configure `Android SDK Path` in **Editor → Editor Settings → Export → Android**.
4. **Android Debug Keystore** — Generate a debug keystore if `%USERPROFILE%\.android\debug.keystore` does not exist:
   ```powershell
   keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore "$env:USERPROFILE\.android\debug.keystore" -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12
   ```
   Then point **Debug Keystore** in Godot Editor Settings to that file (do **not** commit release keystores or credentials into the repository).
5. Open **Project → Export…**, select **Android**, and click **Export Project…** with **Export With Debug** enabled.

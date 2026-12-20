# Phase 1 — Dual-Platform Export Verification Guide

Both export presets are pre-configured in `res://export_presets.cfg` with `include_filter="*.json"` so all data-driven character, ending, and dialogue JSON scripts are packaged into the PCK/APK.

## 1. Windows Desktop Export
1. In Godot Editor, open **Editor → Manage Export Templates…** and ensure **4.6.2.stable** templates are installed.
2. Open **Project → Export…**, select **Windows Desktop**, and click **Export Project…**.
3. Output path: `exports/windows/TheLastSemester.exe`.
4. Run `TheLastSemester.exe` and verify:
   - Main Menu opens in landscape at 1280×720 windowed (scalable to 1920×1080 fullscreen).
   - Starting **New Game** loads `data/dialogue/prologue_01.json` cleanly.

## 2. Android APK Export
1. Install **OpenJDK 17** and **Android SDK** (via Android Studio or `sdkmanager`).
2. In Godot Editor, open **Editor → Editor Settings → Export → Android** and set:
   - `Java SDK Path`
   - `Android SDK Path`
   - `Debug Keystore` (generate with `keytool` if not present)
3. Open **Project → Export…**, select **Android**, and click **Export Project…**.
4. Output path: `exports/android/TheLastSemester.apk` (`com.starlessstudio.thelastsemester`).
5. Install on an Android device via `adb install -r exports/android/TheLastSemester.apk` and verify:
   - App locks to landscape orientation and respects display safe-area cutouts.
   - Touch tapping advances dialogue, selects choices, and opens/closes menus cleanly.
   - Android Back button closes overlays or opens the pause menu.

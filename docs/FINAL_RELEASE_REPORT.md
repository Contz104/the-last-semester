# FINAL RELEASE REPORT — THE LAST SEMESTER (v1.0.0)
**Studio:** Starless Studio  
**Creator:** Contz  
**Version:** `1.0.0`  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`)  
**Date:** December 19, 2026  
**Tagline:** *"Some stories are meant to be remembered, not continued."*

---

## 1. Release Status Overview

| Area | Category | Status Details |
|---|---|---|
| **Version & Branding (`1.0.0`)** | **Completed & Verified** | `project.godot`, `export_presets.cfg`, `MASTER_GDD.md`, Windows `FileVersion 1.0.0.0`, Android `versionName="1.0.0"` (`versionCode=2`), original pixel logos, Windows ICO, Android adaptive icons, and Credits branding verified. |
| **Story, Routes & Endings** | **Completed & Verified** | All 55 dialogue JSONs (`Prologue`, `Common Route + Expansion`, `Aisyah`, `Nadia`, `Farah`, `Sofia`, `Neutral Conclusion`, demos), all 4 tragic endings + 4 epilogues, strict `< 60` route locks, and skip options verified across 16 automated test suites (**501/501 PASS**). |
| **Dual-Language Localization** | **Completed & Verified** | Independent `Interface Language` & `Dialogue Language` (`EN/EN`, `MS/EN`, `EN/MS`, `MS/MS`), 178/178 UI keys, 55/55 natural Malaysian Bahasa Melayu overlays (`45,704` words, 0 Indonesianisms), custom player name substitution verified across dialogue & gallery. |
| **Save & Load System** | **Completed & Verified** | 12 manual slots + Autosave + Quick Save/Load, v1→v2 compatibility, corruption recovery, custom name persistence, permanent `user://meta.json` collection merge, and global language non-overwrite verified. |
| **Windows 64-bit Release Build** | **Completed & Verified** | Exported to `release/windows/TheLastSemester_Windows_v1.0.0/` + `TheLastSemester_Windows_v1.0.0.zip`. Standalone `.exe` verified outside editor (`exit code 0`, 0 errors, 0 warnings, `FileVersion 1.0.0.0`, console wrapper disabled, dev files excluded). |
| **Android APK Export** | **Completed (Debug-Signed; Physical Device Check Pending)** | Exported to `release/android/TheLastSemester_Android_v1.0.0.apk` (`215.9 MB`, `com.starlessstudio.thelastsemester`, `v1.0.0`, `arm64-v8a` + `armeabi-v7a`, `minSdk 24`, `targetSdk 35`, 0 intrusive permissions). Verified via `aapt2` and `apksigner`. Signed with **Godot's debug keystore** (NOT release-signed). |
| **Android Release Signing** | **Blocked — Requires Developer Action** | No private release keystore exists on disk (and private credentials must never be invented). Contz must generate/configure a private release `.keystore` and re-export via `--export-release "Android"` before public production release. |
| **Physical Android Device Test (v1.0.0 APK)** | **Completed in Simulation / Not Tested on Physical Hardware** | No ADB device was connected during Phase 18 (`adb devices` empty). Touch scrolling, enlarged touch targets, DPI-scaled safe areas, and Android VRAM optimizations passed automated Godot tests; physical phone install/launch/resume testing of the v1.0.0 APK must be performed by Contz. |
| **itch.io Distribution Page** | **Completed Draft — Awaiting Developer Publish** | Complete copy-paste store draft prepared in `docs/ITCH_IO_PAGE_DRAFT.md` referencing 8 real live screenshots. **Nothing has been uploaded or published automatically.** |

---

## 2. Distribution Package Contents

### Windows 64-bit Package
- **Folder:** `release/windows/TheLastSemester_Windows_v1.0.0/`
  - `TheLastSemester.exe` (`104,518,144 bytes` / `99.7 MB` — Windows x86_64 release executable, embedded pixel icon, `FileVersion 1.0.0.0`, no console wrapper)
  - `TheLastSemester.pck` (`171,099,160 bytes` / `163.2 MB` — packed game data; `docs/*`, `scripts/utilities/*`, `exports/*`, `release/*` excluded)
  - `README.txt` — Player quick-start guide, controls, save path, language instructions, and AI-assisted artwork note
  - `THIRD_PARTY_LICENSES.txt` — Godot Engine MIT license, Pixelify Sans & Noto Sans SIL OFL 1.1 attributions, and AI-assisted artwork notice
- **Distribution Archive:** `release/windows/TheLastSemester_Windows_v1.0.0.zip`

### Android Package
- **APK:** `release/android/TheLastSemester_Android_v1.0.0.apk` (`226,409,338 bytes` / `215.9 MB`)
  - Package: `com.starlessstudio.thelastsemester` | Version: `1.0.0` (`versionCode 2`)
  - ABIs: `arm64-v8a`, `armeabi-v7a` | SDK: `minSdk 24` – `targetSdk 35`
  - Permissions: None (zero unnecessary permissions)
  - Signing Status: **Debug-signed** (`CN=Godot, OU=Godot Engine, O=Stichting Godot, C=NL`) — ready for sideload testing; requires developer release keystore for production signing.

### Documentation Delivered
- `docs/RELEASE_NOTES_v1.0.0.md`
- `docs/INSTALLATION_GUIDE.md`
- `docs/KNOWN_ISSUES.md`
- `docs/RELEASE_CHECKLIST.md`
- `docs/ITCH_IO_PAGE_DRAFT.md`
- `docs/PHASE_17_QA_REPORT.md`
- `docs/FINAL_RELEASE_REPORT.md`

---

## 3. Summary of Verification Executed

- **Automated Testing:** All **16 / 16** Godot test suites (**501 / 501** assertions, 0 failures) verified passing prior to export (`scripts/utilities/run_all_tests.ps1`).
- **Live Editor/Runtime Check:** Godot 4.6.2 `D3D12 Forward Mobile` startup produced **0 runtime errors and 0 GDScript warnings**.
- **Standalone Windows `.exe` Smoke Test:** Launched `release/windows/TheLastSemester_Windows_v1.0.0/TheLastSemester.exe --quit-after 90 --log-file ...` outside the editor — rendered cleanly on `D3D12 Forward Mobile` and exited with **code `0`** and **0 log errors/warnings**.
- **Android APK Manifest & Signature Verification:** Confirmed package ID, `versionName="1.0.0"`, `versionCode=2`, `arm64-v8a`/`armeabi-v7a`, zero intrusive permissions, and debug certificate fingerprint via Android SDK `aapt2` & `apksigner`.

---

## 4. Known Issues & Remaining Manual Tasks for Developer (Contz)

See `docs/KNOWN_ISSUES.md` for full details. Before publishing publicly on itch.io:
1. **Generate & apply your private Android release keystore** (instructions in `docs/INSTALLATION_GUIDE.md`) and re-export `TheLastSemester_Android_v1.0.0.apk` in release mode.
2. **Install and test the Android v1.0.0 APK on a physical Android phone** (first launch, soft keyboard player naming, touch controls/scrolling, save persistence across restart, background/resume).
3. **Optional manual Windows playthrough check** on `TheLastSemester.exe` (windowed/fullscreen toggle and save persistence on a clean folder).
4. **Create & publish the itch.io page** using `docs/ITCH_IO_PAGE_DRAFT.md`, upload `TheLastSemester_Windows_v1.0.0.zip`, upload the release-signed `TheLastSemester_Android_v1.0.0.apk`, and attach the 8 verified screenshots from `docs/screenshots/`.

---

*THE LAST SEMESTER v1.0.0 — A Starless Studio Production. All 18 roadmap phases complete.*

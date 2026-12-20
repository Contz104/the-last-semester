# RELEASE CHECKLIST — THE LAST SEMESTER (v1.0.0)
**Studio:** Starless Studio | **Creator:** Contz

---

## Completed & Verified
- [x] **Version Metadata (`1.0.0`):** Updated consistently across `project.godot`, `export_presets.cfg` (Windows `1.0.0.0`, Android `versionName="1.0.0"` / `versionCode=2`), and `docs/MASTER_GDD.md`.
- [x] **Full Automated QA Suite:** 16 / 16 test suites passing (**501 / 501** assertions, 0 failures) covering Choices/Affection, Save/Load, Audio, Prologue, Common Route + Expansion, Route Unlock Security, all 4 Heroine Routes (Aisyah, Nadia, Farah, Sofia), Gallery, Pixel UI, Localization, Credits/Mobile Usability, and Phase 17 Asset/Optimization QA.
- [x] **All 55 Story Chapters & Endings Verified:** 0 broken chapter/label/choice jumps, 0 missing backgrounds/CGs/sprites/BGM/SFX, all 4 tragic endings + 4 epilogues + Neutral Conclusion verified.
- [x] **Dual-Language Localization Verified:** Independent Interface & Dialogue languages (`EN/EN`, `MS/EN`, `EN/MS`, `MS/MS`), 178/178 UI keys, 55/55 natural Malaysian Bahasa Melayu dialogue overlays, 0 Indonesianisms, 0 hardcoded `"Aiman"` leaks.
- [x] **Branding & Icons Verified:** Original pixel-art Main Logo, Compact Logo, Windows `windows_icon.ico`, and Android adaptive/launcher icons wired and exported.
- [x] **Live Godot 4.6.2 Runtime Clean:** 0 runtime errors, 0 GDScript compiler warnings.
- [x] **Windows 64-bit Release Build Exported & Verified:** `release/windows/TheLastSemester_Windows_v1.0.0/` (`TheLastSemester.exe`, `TheLastSemester.pck`, `README.txt`, `THIRD_PARTY_LICENSES.txt`) + `TheLastSemester_Windows_v1.0.0.zip`. Standalone `.exe` verified outside editor (`exit code 0`, 0 log errors/warnings, `FileVersion 1.0.0.0`).
- [x] **Development Files Excluded from Export:** `docs/*`, `scripts/utilities/*`, `exports/*`, `release/*` excluded from both `.pck` and `.apk`.
- [x] **Android APK Exported & Manifest Verified:** `release/android/TheLastSemester_Android_v1.0.0.apk` (`com.starlessstudio.thelastsemester`, `v1.0.0`, `arm64-v8a` + `armeabi-v7a`, `minSdk 24`, `targetSdk 35`, 0 intrusive permissions).
- [x] **Release Documentation Prepared:** `RELEASE_NOTES_v1.0.0.md`, `INSTALLATION_GUIDE.md`, `KNOWN_ISSUES.md`, `ITCH_IO_PAGE_DRAFT.md`, `FINAL_RELEASE_REPORT.md`, and updated `DEVELOPMENT_ROADMAP.md`.

---

## Remaining Manual Actions for Developer (Contz) Before Public Publish
- [ ] **Android Release Keystore Signing:** Generate your private release `.keystore` (see `docs/INSTALLATION_GUIDE.md`) and re-export the final release APK with `--export-release "Android"` (current APK is debug-signed).
- [ ] **Physical Android Device Smoke Test:** Install the v1.0.0 APK on a real Android phone and verify first launch, soft keyboard player naming, touch controls/scrolling, audio, language switching, save/load persistence across app restart, and app pause/resume.
- [ ] **Windows Full Manual Walkthrough Spot-Check:** Launch `release/windows/TheLastSemester_Windows_v1.0.0/TheLastSemester.exe` on a clean folder to visually verify windowed/fullscreen toggling and save persistence.
- [ ] **Publish on itch.io:** Create the itch.io project page using `docs/ITCH_IO_PAGE_DRAFT.md`, upload `TheLastSemester_Windows_v1.0.0.zip`, upload the release-signed `TheLastSemester_Android_v1.0.0.apk`, attach the verified screenshots from `docs/screenshots/`, review, and click Publish when ready!

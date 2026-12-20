# KNOWN ISSUES — THE LAST SEMESTER (v1.0.0)
**Last Updated:** December 19, 2026  
**Studio:** Starless Studio

This document honestly lists all known non-blocking limitations and pending developer verification items in **v1.0.0**. No Critical or High-priority gameplay bugs remain open.

---

## 1. Android Build & Signing
- **Debug-Signed APK (Action Required for Final Public Signing):** `release/android/TheLastSemester_Android_v1.0.0.apk` is currently signed with Godot's local debug keystore because no private release keystore credentials exist in this environment. It can be sideloaded on Android devices for testing, but should be re-exported with the developer's private release keystore before final public release.
- **Physical Android Device Verification Pending:** While touch scrolling, enlarged mobile touch targets, DPI-scaled safe areas, and Android VRAM optimizations passed automated Godot input/layout verification (and earlier phone playtest feedback was incorporated), **this exact `v1.0.0` APK has not yet been installed and smoke-tested on a physical Android phone** (no ADB device was connected during Phase 18 export).

## 2. Windows Code Signing
- **Unsigned Executable:** `TheLastSemester.exe` is not Authenticode code-signed (standard for independent itch.io releases). Windows Defender SmartScreen may show a first-run warning until clicked through (*More info → Run anyway*).

## 3. Audio Coverage (Optional Tracks)
- All **9 BGM tracks**, **4 SFX clips**, and **2 Ambient loops** (`campus.wav`, `rain.wav`) exist on disk and play cleanly with zero errors.
- Optional ambient `"dormitory"` cues in `common_ch4_b` / `common_ch4_c` gracefully degrade to quiet silence because `assets/ambient/dormitory.wav` has not been created yet.
- Additional optional GDD BGM categories (`campus_evening`, `campus_night`, `comedy`, `friendship`, `romance`) are not present on disk and are intentionally hidden from the Music Gallery so no broken tracks appear.

## 4. Minor Technical Notes
- **Godot Headless CLI Exit Notice:** When running automated `--headless --script` tests, Godot prints `1–4 resources still in use at exit` due to static `VNTheme` caches; this does not occur in normal game runtime and causes zero errors in the exported executable (`exit code 0`).
- **APK Export Notice (`themed_icon.xml`):** `aapt2 dump badging` emits a benign Godot 4.6 template notice about optional Android 13 monochrome `themed_icon.xml` when `adaptive_monochrome_432x432` is left blank; standard adaptive foreground/background and legacy launcher icons display normally.

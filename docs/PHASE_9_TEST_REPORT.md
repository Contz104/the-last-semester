# PHASE 9 — COMMON ROUTE: PROLOGUE TEST REPORT

**Date:** 2026-12-16  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`)  
**Prologue Title:** *A New Beginning* (`prologue_01.json` → `prologue_02.json` → `prologue_03.json`)  
**Test Suite:** `res://scripts/utilities/test_phase9_prologue.gd`

---

## 1. Automated End-to-End Test Results (Windows Headless — 15/15 Passed)

| Category | Verification Checks | Result |
|---|---|---|
| **JSON Chapter Integrity** | `prologue_01`, `prologue_02`, and `prologue_03` load and parse cleanly | **PASS (3/3)** |
| **Background Asset Audit** | Every `"bg"` across all 3 Prologue chapters (`university_entrance_morning`, `dormitory_exterior_morning`, `dorm_room_304_afternoon`, `main_academic_building_afternoon`, `cafeteria_afternoon`, `university_lake_afternoon`, `library_afternoon`, `faculty_computing`, `student_activity_centre`, `old_academic_building`, `university_lake_evening`, `dormitory_exterior_evening`, `dorm_room_304_night`) resolves to a real imported `1920×1080` texture (`missing: []`) | **PASS (1/1)** |
| **Character Asset Audit** | Every cast member in the Prologue (`aiman`, `daniel`, `hakim`, `aisyah`, `nadia`, `farah`, `mira`, `sofia`) resolves to a real imported transparent PNG (`missing: []`) | **PASS (1/1)** |
| **Full Playthrough** | Complete progression across `prologue_01 → prologue_02 → prologue_03` (96 dialogue lines), all 6 player choices answered | **PASS (2/2)** |
| **Title Cards** | Opening black-screen title card (`"THE LAST SEMESTER"`) and closing transition title card (`"Chapter 1 — The Beginning"`) both fire accurately | **PASS (1/1)** |
| **Affection & Flags** | Warm choices apply balanced `+1` affection per heroine (`aisyah`, `nadia`, `farah`, `sofia`); story flags (`prologue_shared_table_aisyah`, `prologue_accepted_nadia_rivalry`, `prologue_played_along_farah`, `prologue_opened_up_sofia`) persist and trigger conditional banter in `prologue_03` | **PASS (2/2)** |
| **Route Safety** | `RouteManager.current_route` remains `"prologue"`; no unintended route selection triggered | **PASS (1/1)** |
| **Mid-Prologue Save/Load** | Saving mid-prologue after Choice 3 (`slot_12`), resetting runtime state, and reloading restores exact chapter, line index, custom player name, and affection | **PASS (4/4)** |

**Exit Code:** `0` (`passed=15 failed=0`).

---

## 2. Audio & Presentation Verification
- **BGM:** Uses `campus_day` (opening & campus exploration) and `main_menu` (golden-hour Sofia encounter & Room 304 night reflection), with smooth fade-out before the closing title card.
- **Ambient:** Uses `campus` (outdoor/campus scenes) and `rain` (Room 304 night scene).
- **SFX:** Uses `dialogue_advance`, `button_hover`, and `camera_shutter` (Farah's candid photo).
- **Windows Runtime Check:** `main_menu.tscn` and `dialogue_scene.tscn` launch cleanly in Godot `4.6.2.stable` with **0 errors and 0 warnings**.

---

## 3. Android Compatibility Status
- All Prologue scenes, title cards (tap-to-dismiss + auto-advance), choices, and safe-area margins use the existing dual-platform engine.
- **Physical Android Hardware Testing:** **Not yet performed on a physical Android device in Phase 9.** (Ready for verification once an updated debug APK is exported.)

---

## 4. Known Art/Audio Notes
- All 8 Prologue cast members render using their verified transparent PNG base sprites (`neutral.png` fallback for expression variants until additional Phase 7 expression sheets are added).
- All 13 Prologue backgrounds render using real imported `1920×1080` Malaysian campus artwork.

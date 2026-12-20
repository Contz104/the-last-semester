# PHASE 15 — CG & GALLERY SYSTEM ("THE MEMORIES WE KEEP"): TEST & PRODUCTION REPORT
## The Last Semester | Starless Studio

**Date:** 2026-12-17  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`, GDScript)  
**System:** Unified 4-Category Persistent Gallery (*CG Gallery*, *Character Gallery*, *Music Gallery*, *Memories Gallery*) + Queued Unlock Notifications  
**Platforms Targeted:** Windows PC (verified) & Android (cross-platform responsive layout, safe-area & touch targets implemented; **not physically tested on an Android device in Phase 15**)

---

## 1. Gallery Categories Implemented

Accessible from the Main Menu (`GALLERY` opens CG Gallery; `CHARACTERS` opens Character Gallery) via [gallery_overlay.tscn](file:///d:/projectVN/project-vn/scenes/gallery/gallery_overlay.tscn) & [gallery_overlay.gd](file:///d:/projectVN/project-vn/scenes/gallery/gallery_overlay.gd):

1. **CG Gallery** — Category filter pills (`All`, `Prologue`, `Common Route`, `Aisyah`, `Nadia`, `Farah`, `Sofia`), 3-column aspect-preserved 16:9 thumbnail grid, spoiler-free locked cards, full-screen artwork viewer with `Previous` / `Next` navigation (mouse, touch, and `Left`/`Right`/`Esc` keys), and memory cleanup on viewer close.
2. **Character Gallery** — Split selector & profile viewer reusing [characters.json](file:///d:/projectVN/project-vn/data/characters/characters.json) (no duplicate character data) for all **5 Main Characters** (`Aiman Hakimi`, `Aisyah`, `Nadia`, `Farah`, `Sofia`) and **4 Supporting Characters** (`Daniel`, `Hakim`, `Mira`, `Dr. Nadia Rahman`), displaying aspect-preserved portraits, age, course/role, personality, spoiler-free bio, post-ending reflection note (strictly gated until the heroine's ending is completed), seen expressions, and linked unlocked CG artwork shortcuts.
3. **Music Gallery** — Data-driven track viewer ([music_catalog.json](file:///d:/projectVN/project-vn/data/gallery/music_catalog.json)) filtered dynamically through `AudioManager.has_bgm_asset()` so **only tracks actually present on disk** are listed; includes Play/Pause, Stop, Previous/Next track cycling, live progress bar + `MM:SS / MM:SS` timer, live BGM volume slider synced with `AudioManager` & `SaveManager`, and automatic restoration of Main Menu BGM upon leaving the Gallery.
4. **Memories Gallery** — Unified viewer combining:
   - **General Story Memories** ([story_memories.json](file:///d:/projectVN/project-vn/data/gallery/story_memories.json)): `6` curated Prologue & Common Route milestone moments auto-unlocked on chapter load.
   - **Farah — Photography Memories** ([photo_memories.json](file:///d:/projectVN/project-vn/data/gallery/photo_memories.json)): `8` memories (`5` mandatory + `3` optional), directly reusing Phase 13 data.
   - **Sofia — Journal Memories** ([journal_memories.json](file:///d:/projectVN/project-vn/data/gallery/journal_memories.json)): `8` entries (`5` mandatory + `3` optional), directly reusing Phase 14 data.
   - Filter pills (`All Memories`, `Story Moments`, `Farah — Photography`, `Sofia — Journal`), associated 16:9 artwork thumbnails, full-screen viewing, and 100% spoiler-free locked hints.

---

## 2. Actual Collection Counts & Asset Audit

| Gallery Category | Total Defined & Verified | Default New-Profile Unlocked | Default Locked | Data Source |
|---|---:|---:|---:|---|
| **CG Gallery** | **23** (6 Aisyah, 5 Nadia, 6 Farah, 6 Sofia) | 0 | 23 | `data/gallery/cg_catalog.json` + `assets/cg/*.jpg` |
| **Character Gallery** | **9** (5 Main + 4 Supporting) | 1 (`aiman`) | 8 | `data/characters/characters.json` + `assets/characters/*/neutral.png` |
| **Music Gallery** | **9** existing audio files | 1 (`main_menu`) | 8 | `data/gallery/music_catalog.json` filtered by `assets/music/*.wav` |
| **Memories Gallery** | **22** (6 Story + 8 Farah Photo + 8 Sofia Journal) | 0 | 22 | `story_memories.json` + `photo_memories.json` + `journal_memories.json` |
| **Total Collection** | **63** | **2** | **61** | Unified `GalleryManager` + `user://meta.json` |

### Actual Integrated CGs (23/23 Files Verified at `1920×1080`)
- **Aisyah Route (6):** `cg_aisyah_01_library.jpg`, `cg_aisyah_02_baking.jpg`, `cg_aisyah_03_gardening.jpg`, `cg_aisyah_04_evening.jpg`, `cg_aisyah_05_truth.jpg`, `cg_aisyah_06_promise.jpg`.
- **Nadia Route (5):** `cg_nadia_01_lab.jpg`, `cg_nadia_02_night_coding.jpg`, `cg_nadia_03_family_open.jpg`, `cg_nadia_04_emotional.jpg`, `cg_nadia_05_final.jpg`.
- **Farah Route (6):** `cg_farah_01_first_session.jpg`, `cg_farah_02_photo_walk.jpg`, `cg_farah_03_food_hunt.jpg`, `cg_farah_04_emotional.jpg`, `cg_farah_05_together.jpg`, `cg_farah_06_last_photo.jpg`.
- **Sofia Route (6):** `cg_sofia_01_old_building.jpg`, `cg_sofia_02_library.jpg`, `cg_sofia_03_cafe.jpg`, `cg_sofia_04_journal.jpg`, `cg_sofia_05_emotional.jpg`, `cg_sofia_06_empty_page.jpg`.

### Actual Integrated Music Tracks (9/9 Existing Files Verified)
- `main_menu.wav`, `campus_day.wav`, `aisyah.wav`, `nadia.wav`, `farah.wav`, `sofia.wav`, `emotional_piano.wav`, `tragedy.wav`, `epilogue.wav`.

---

## 3. Missing Assets List (Honestly Documented — Zero Invented Assets)

1. **Prologue & Common Route Event CGs (0 files):** No standalone Prologue or Common Route CG illustrations currently exist in `assets/cg/`. Both filter tabs appear cleanly in the CG Gallery and display a polite empty state rather than fake placeholder items.
2. **Optional / Unproduced BGM Tracks (5 categories not on disk):** `campus_evening`, `campus_night`, `comedy`, `friendship`, and `romance` do not currently have audio files in `assets/music/`. Per Phase 15 rules, they are excluded dynamically from the Music Gallery UI until actual audio assets are imported, at which point they will appear automatically with zero script changes.
3. **Final Audio Mastering:** Current `assets/music/*.wav` tracks are temporary synthesized looping themes (planned for final soundtrack replacement before release).

---

## 4. Persistent Collection & Queued Notifications Verification

- **Permanent Storage (`user://meta.json`):** `GalleryManager` stores deduplicated `unlocked_cgs`, `unlocked_music`, `unlocked_characters`, `unlocked_expressions`, `unlocked_photo_memories`, `unlocked_journal_memories`, `unlocked_story_memories`, `completed_endings`, `unlocked_routes`, and `read_lines`.
- **Old-Save Non-Erasure Guarantee:** Loading an older save slot calls `GalleryManager.merge_from_save_snapshot()` which merges historical unlocks without ever deleting newer collectibles earned in later sessions.
- **Queued Unlock Toasts ([unlock_toast_layer.gd](file:///d:/projectVN/project-vn/scripts/ui/unlock_toast_layer.gd)):** Non-blocking `CanvasLayer` (`layer = 95`, `MOUSE_FILTER_IGNORE`) queues sequential notifications (*"New CG Unlocked!"*, *"New Character Profile Unlocked!"*, *"New Music Track Unlocked!"*, *"New Memory Unlocked!"*) so rapid unlocks never overlap or interrupt dialogue input.

---

## 5. Automated & Runtime Test Results (All 12 Suites Passing — 374/374)

| Test Suite / Check | Result | Details |
|---|---|---|
| `scripts/utilities/test_phase15_gallery_system.gd` | **PASS (46/46, Exit 0)** | All 23 CGs exist & load; spoiler-free locked CGs/bios/memories; duplicate unlock prevention; all 9 character portraits & safe missing-portrait fallback; post-ending bio gating; Music Gallery exposes strictly the 9 real tracks on disk; Play/Stop/locked-track blocking/BGM restoration; 22 unified memories & chapter auto-unlocks; queued notification toast system; live `gallery_overlay.tscn` tab switching & full-screen CG viewer Next/Prev/Close memory cleanup; restart persistence (`user://meta.json`) & older-save non-erasure verified. |
| Regression Suites (11 Suites) | **PASS (328/328, Exit 0)** | `test_phase14_sofia_route` (39/39), `test_phase13_farah_route` (33/33), `test_phase12_nadia_route` (35/35), `test_phase11_aisyah_route` (34/34), `test_route_unlock_system` (30/30), `test_phase10_2_expansion` (29/29), `test_phase10_common_route` (17/17), `test_phase9_prologue` (15/15), `test_phase6_audio` (28/28), `test_phase5_save_load` (35/35), `test_phase4_choices_affection` (33/33). |
| Windows Live Runtime Check (`Godot 4.6.2`) | **PASS (0 errors, 0 warnings)** | Verified `res://scenes/gallery/gallery_overlay.tscn` live on `Forward Mobile` with zero errors or warnings. |
| Physical Android Device Testing | **NOT PERFORMED IN PHASE 15** | Safe-area margins, `>= 52–56px` touch targets, `ScrollContainer` drag scrolling, and Android Back handling (`handle_back()`) implemented; physical device testing scheduled for Phase 17. |

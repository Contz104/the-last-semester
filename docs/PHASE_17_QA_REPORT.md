# PHASE 17 — FULL QUALITY ASSURANCE, TESTING & OPTIMIZATION REPORT
## The Last Semester | Starless Studio

**Date:** December 19, 2026  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`)  
**Platforms:** Windows PC + Android  
**Creator:** Contz — Starless Studio

---

## 1. Overall Audit Results (Phases 01–16.3)

A complete static, runtime, asset, localization, and performance audit was conducted across all completed phases (**Phase 01 through Phase 16.3**):

| Phase | System / Content | Audit Status | Notes |
|---|---|---|---|
| 01 | Project Foundation | **PASS** | `project.godot`, 10 Autoloads, 1920×1080 `canvas_items`/`expand`, Windows & Android export presets intact. |
| 02 | Main Menu | **PASS** | All 8 buttons (`New Game`, `Continue`, `Load Game`, `Gallery`, `Characters`, `Settings`, `Credits`, `Exit`), Ken Burns sunset BG, pixel petals, BGM fade-in. |
| 03 | Dialogue Engine | **PASS** | Typewriter, narration, Auto/Skip, History, crossfade BGs, CG display, expression aliasing upgraded in Phase 17. |
| 04 | Choice & Affection + Route Unlock | **PASS** | Independent 4-heroine affection, milestones, `>= 60` configurable thresholds, tie selection, locked-route blocking, Neutral Conclusion. |
| 05 | Save & Load | **PASS** | 12 manual slots + Autosave + Quick Save, v1→v2 migration, corrupted-file recovery, non-destructive gallery & global language preservation. |
| 06 | Audio System | **PASS** | 4 buses (`Master`, `BGM`, `SFX`, `Ambient`), seamless looping, crossfade, pooled SFX; Phase 17 fixed parallel fade-out & stream cleanup. |
| 07 | Character Art | **PASS** | 65/65 transparent PNG sprites across all 9 cast members (`27.84 MB` total on disk). |
| 08 | Background Art | **PASS** | 57/57 `1920×1080` backgrounds & time/weather variations (`26.33 MB` on disk); Phase 17 added alias/base-ID fallback for legacy demo IDs. |
| 09 | Prologue | **PASS** | 3 chapters (`prologue_01..03`), custom player name, Daniel & campus tour, all 4 heroine first encounters, 2 Prologue CGs. |
| 10 & 10.2 | Common Route + Expansion | **PASS** | 13 Common Route chapters + `common_neutral_ending`, optional events with skip/rest options, 3 Common Route CGs. |
| 11 | Aisyah Route (*The Meaning of Time*) | **PASS** | 8 chapters + Epilogue, ending `the_last_promise`, 6/6 CGs, BGM `aisyah.wav`. |
| 12 | Nadia Route (*The Things We Cannot Control*) | **PASS** | 8 chapters + Epilogue, ending `the_unfinished_code`, 5/5 CGs, BGM `nadia.wav`. |
| 13 | Farah Route (*Memories That Stay*) | **PASS** | 8 chapters + Epilogue, ending `the_last_photograph`, 6/6 CGs, 8 Photography Memories, BGM `farah.wav`. |
| 14 | Sofia Route (*The Person Nobody Truly Knew*) | **PASS** | 8 chapters + Epilogue, ending `the_empty_page`, 6/6 CGs, 8 Journal Memories, BGM `sofia.wav`. |
| 15 | CG & Gallery System | **PASS** | 4 unified tabs (28 CGs, 9 Characters, 9 Music tracks, 22 Memories), queued Unlock Toasts (`3.4s`), `user://meta.json` persistence; Phase 17 added Android VRAM thumbnail optimization. |
| 16 | Pixel Art UI Overhaul | **PASS** | Cohesive dark navy/cream/gold pixel-art identity, original logos, Windows ICO & Android adaptive icons, SIL OFL 1.1 `PixelifySans` + `NotoSans`. |
| 16.2 | Bahasa Melayu Localization | **PASS** | Independent `ui_language` & `dialogue_language`, 178 UI keys, 55/55 dialogue sidecars (`45,704` natural Malaysian BM words, 0 Indonesianisms), 0 hardcoded `Aiman` leaks. |
| 16.3 | Credits & Mobile Usability | **PASS** | Bilingual Credits screen (Contz / Starless Studio), responsive Android touch target sizes, universal `TouchScrollController` across all 9 `ScrollContainer`s. |

---

## 2. Automated Test Suite Results (16 / 16 Suites — 501 / 501 Assertions PASS)

All 16 automated Godot headless test suites were executed via [run_all_tests.ps1](file:///d:/projectVN/project-vn/scripts/utilities/run_all_tests.ps1) (preserving player `user://settings.json` and existing saves):

| # | Test Suite | Result | Assertions |
|---|---|---|---:|
| 1 | `test_phase4_choices_affection.gd` | **PASS** | 33 / 33 |
| 2 | `test_phase5_save_load.gd` | **PASS** | 35 / 35 |
| 3 | `test_phase6_audio.gd` | **PASS** | 28 / 28 |
| 4 | `test_phase9_prologue.gd` | **PASS** | 15 / 15 |
| 5 | `test_phase10_common_route.gd` | **PASS** | 17 / 17 |
| 6 | `test_phase10_2_expansion.gd` | **PASS** | 29 / 29 |
| 7 | `test_route_unlock_system.gd` | **PASS** | 30 / 30 |
| 8 | `test_phase11_aisyah_route.gd` | **PASS** | 34 / 34 |
| 9 | `test_phase12_nadia_route.gd` | **PASS** | 35 / 35 |
| 10 | `test_phase13_farah_route.gd` | **PASS** | 33 / 33 |
| 11 | `test_phase14_sofia_route.gd` | **PASS** | 39 / 39 |
| 12 | `test_phase15_gallery_system.gd` | **PASS** | 46 / 46 |
| 13 | `test_phase16_pixel_ui.gd` | **PASS** | 17 / 17 |
| 14 | `test_phase16_2_localization.gd` | **PASS** | 49 / 49 |
| 15 | `test_phase16_3_credits_mobile.gd` | **PASS** | 35 / 35 |
| 16 | **`test_phase17_qa_suite.gd` (NEW)** | **PASS** | **26 / 26** |
| | **TOTAL** | **16 / 16 PASS (100%)** | **501 / 501 (0 FAIL)** |

---

## 3. Bugs Discovered & Fixed in Phase 17

| Severity | Bug Discovered | Root Cause | Fix Implemented | Status |
|---|---|---|---|---|
| **High** | Gallery VRAM spike when all 28 CGs / 22 Memories are unlocked on Android (`~232 MB` uncompressed RGBA textures loaded simultaneously across all 4 tabs) | `_refresh_all()` populated all 4 tabs at once and bound raw `1920×1080` textures directly to small `240–440px` thumbnail cards | Implemented downscaled `480×270` thumbnail cache (`_load_thumbnail_texture()`, **~93.7% VRAM reduction** to `~14.5 MB`, cleared on `_exit_tree()`), lazy active-tab population in `_refresh_all()`, and off-tab card grid release in `switch_tab()`. Full-Screen Viewer still loads untouched `1920×1080` originals. | **FIXED & VERIFIED** |
| **Medium** | `common_neutral_ending.json` referenced `ending_id: "neutral_conclusion"` not present in `data/endings/endings.json` | Neutral conclusion metadata lived only inline in chapter JSON & BM `catalogs.json` | Added `neutral_conclusion` (with `"is_neutral": true`) to `data/endings/endings.json`, preserving separation from the 4 heroine tragic endings (`"record_ending": false`). | **FIXED & VERIFIED** |
| **Medium** | 16 character expression references (e.g., `daniel/smile`, `daniel/smiling`, `aisyah/surprised`) fell back to `neutral.png` even when closer sprites (`daniel/happy.png`, `aisyah/worried.png`) existed | `DialogueEngine.EXPRESSION_ALIASES` only checked a single 1-hop alias string | Upgraded `EXPRESSION_ALIASES` in `scripts/systems/dialogue_engine.gd` to multi-candidate fallback chains (`smile → [smiling, happy]`, `surprised → [worried]`, etc.). | **FIXED & VERIFIED** |
| **Medium** | Legacy Phase 3/4 demo chapters (`demo_choices.json`, `demo_dialogue.json`) referenced 5 pre-Phase-8 background IDs | Filenames were standardized in Phase 8 (`faculty_computing`, `main_academic_building_afternoon`, etc.) | Added `BACKGROUND_ALIASES` + automatic time-suffix base fallback in `DialogueEngine.load_background_texture()` (0 missing backgrounds across all 55 chapters). | **FIXED & VERIFIED** |
| **Medium** | `AudioManager._fade_out_players()` chained multiple player fade-outs sequentially instead of in parallel and left stopped `AudioStream` objects attached in RAM | `tw.chain()` inside a `for` loop on a parallel `Tween`; `old_player.stream` never cleared | Fixed parallel fade-out followed by a single chained callback that stops players and clears `stream = null` across `play_bgm`, `play_ambient`, and `_fade_out_players`. | **FIXED & VERIFIED** |
| **Medium** | Previous `1920×1080` background texture remained bound to hidden `outgoing` `TextureRect` after crossfade | `dialogue_scene.gd` set `outgoing.visible = false` without clearing `outgoing.texture` | Cleared `outgoing.texture = null` on crossfade completion in `scenes/dialogue/dialogue_scene.gd`. | **FIXED & VERIFIED** |
| **Low** | 2 untranslated fallback strings in `gallery_overlay.gd` (`"Illustration Pending"`, `"No music tracks available yet."`) | Hardcoded English strings instead of existing `gallery.cg_pending` / `gallery.music_empty` keys | Wired both strings to `_tr_u(...)`. | **FIXED & VERIFIED** |
| **Low** | 5 GDScript compiler warnings on live startup (`var tr` shadow ×3, unused `_accent_bar`, `var resized` shadow) | Local variable names shadowed base `Object.tr()` / `Control.resized` | Renamed locals (`div_rect`, `icon_rect`, `petal_rect`, `thumb_img`) and removed unused `_accent_bar` → **0 errors, 0 warnings** on live Godot 4.6.2 startup. | **FIXED & VERIFIED** |

*(Also fixed immediately prior to Phase 17 during live phone playtesting: extended `UnlockToastLayer` hold time `2.2s → 3.4s`, added 3rd "Skip both / Tak nak buat" rest options to `common_ch4_b` & `common_ch4_c`, replaced all 5 remaining hardcoded `"Aiman"` lines across EN/BM dialogue with `{player_name}`, dynamically substituted custom player names in Dialogue + Gallery + Character Profiles, and formatted Character Gallery `Age` cleanly as integer `21` instead of `21.0`.)*

---

## 4. Platform Verification Summary

### Windows PC (`Windows 10/11`, `D3D12 Forward Mobile`) — VERIFIED
- **Live GPU Runtime Launch (`main_menu.tscn`):** **0 runtime errors, 0 GDScript warnings.**
- **Automated Suites:** 16 / 16 suites (**501 / 501** assertions) passed.
- **Controls & Display:** Mouse click/hover, keyboard focus navigation, mouse-wheel scrolling, fullscreen & windowed resolution selector (`1920×1080`, `1600×900`, `1280×720`) verified.

### Android — PARTIALLY VERIFIED (Device APK Smoke Test Required Before Release)
- **Verified in Simulation / Code:**
  - `Forward Mobile` renderer, `canvas_items`/`expand` scaling, DPI-scaled safe-area insets (`PlatformManager.get_safe_area_margins()`).
  - Responsive touch button sizing (`PlatformManager.is_touch_layout()`), 2-column Save/Load & CG grids.
  - Universal touch-swipe scrolling (`TouchScrollController`) verified via Godot `InputEventScreenTouch` & `InputEventScreenDrag` over cards, buttons, and `RichTextLabel`s across Credits, Save/Load, Gallery, Settings, and Dialogue History.
  - User-performed live phone playtest feedback from Phase 16.3 (toast duration, optional skip choices, custom player name, touch button size, touch scrolling) resolved and verified.
- **Not Executed by Automated Harness:** Physical Android APK export & on-device testing across multiple physical phone aspect ratios, soft keyboard naming flow, and app background/resume lifecycle must be executed during **Phase 18 (Final Release Export & APK Verification)**.

---

## 5. Localization, Routes, Save/Load & Performance Summary

- **Localization (All 4 Independent Combinations Verified):** `EN/EN`, `MS/EN`, `EN/MS`, `MS/MS` tested across all screens and mid-scene switching. **178 / 178** UI keys matched, **55 / 55** BM dialogue overlays loaded, **0** Indonesian vocabulary hits, **0** hardcoded `"Aiman"` leaks when custom player name is set.
- **Story & Routes:** Complete Prologue + Common Route + all 4 independent heroine routes (`Aisyah`, `Nadia`, `Farah`, `Sofia`) + all 4 tragic endings + all 4 epilogues + Neutral Conclusion verified with **0** broken links and strict `< 60` locked-route enforcement.
- **Save & Load:** 12 manual slots + Autosave + Quick Save, v1→v2 migration, corrupted JSON recovery, custom name persistence, permanent `user://meta.json` collection merge (older saves never erase newer unlocks), and global language non-overwrite all passed without touching user saves.
- **Performance & Asset Footprint:**
  - Total disk asset footprint: **`~75.15 MB`** (`57` BGs `26.33 MB`, `28` CGs `12.24 MB`, `65` sprites `27.84 MB`, `46` UI assets `2.08 MB`, `9` BGM `5.97 MB`, `2` Ambient `0.67 MB`, `4` SFX `0.02 MB`) — very compact for both itch.io PC download and Android APK!
  - Full 55-chapter asset load & validation completed in **`20.8s`** (`~378 ms/chapter` including loading every single background/sprite/CG from disk).
  - Gallery thumbnail VRAM reduced by **~93.7%** on Android (`~232 MB → ~14.5 MB`).

---

## 6. Transparent Asset & Placeholder Inventory (Honest Disclosure)

- **Visual Assets — 100% Complete Original / AI-Assisted Artwork (Zero Placeholders):**
  - 65/65 Character Sprites & Expressions (transparent PNGs, all 9 cast members).
  - 57/57 `1920×1080` Backgrounds & Time/Weather Variations.
  - 28/28 `1920×1080` Event CG Illustrations.
  - 46/46 Pixel Art UI Components, Original Logos, Windows ICO, and Android Adaptive Icons.
- **Audio Assets — Synthesized/Original Core Pack Complete; Optional Extra GDD Tracks Absent (Graceful Silence):**
  - **Present on Disk & Wired:** **9 BGM** tracks (`main_menu`, `campus_day`, `aisyah`, `nadia`, `farah`, `sofia`, `emotional_piano`, `tragedy`, `epilogue`), **4 SFX** (`button_click`, `button_hover`, `camera_shutter`, `dialogue_advance`), **2 Ambient** (`campus`, `rain`). All BGM/SFX referenced by story scripts exist 100% on disk.
  - **Optional Unimported Ambient/BGM Variations:** Extra GDD categories not referenced by current scripts (`campus_evening`, `campus_night`, `comedy`, `friendship`, `romance`, plus optional `dormitory`/`classroom`/`cafeteria`/`library`/`wind` ambient WAVs) are NOT present on disk; `Music Gallery` dynamically hides absent tracks and `AudioManager` handles `"ambient": "dormitory"` safely with clean silence and zero errors.

---

## 7. Remaining Known Issues & Release Readiness Assessment

- **Remaining Known Issues:**
  1. *Low (Headless CLI only):* Godot's `--headless --script` runner prints `1–4 resources still in use at exit` due to static `VNTheme` cached `Font`/`Theme` references held across script exit; harmless at runtime and not present during normal game shutdown.
  2. *Optional Enhancement:* Adding a `dormitory.wav` ambient track (quiet ceiling-fan hum) is optional polish; currently degrades gracefully to silence.
  3. *Pending Phase 18 Verification:* Final signed Windows `.exe` export test and physical Android `.apk` installation/resume/soft-keyboard check across phone devices.

### **Release Readiness Assessment: READY FOR PHASE 18 (FINAL RELEASE PREPARATION)**
No Critical or High-priority bugs remain. All **16 / 16 automated test suites (501 / 501 assertions)** pass, live Windows runtime starts with **0 errors and 0 warnings**, all 55 chapters and 150 visual assets resolve cleanly, and Android memory/touch usability optimizations are verified.

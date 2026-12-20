# PHASE 16.2 — BAHASA MELAYU LOCALIZATION REPORT
## The Last Semester | Starless Studio

**Date:** December 18, 2026  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`)  
**Platforms:** Windows PC (verified live + headless) & Android (architecture/layout compatible; physical Android device testing deferred to Phase 17)  
**Supported Languages:** English (`en`, default) & Bahasa Melayu Malaysia (`ms`)

---

## 1. Executive Summary

Phase 16.2 implements a complete, data-driven **Bahasa Melayu Malaysia** localization system for *The Last Semester* featuring **two completely independent global language settings**:

1. **Interface Language (`ui_language`):** Controls Main Menu, Settings, Save & Load, Gallery (CG / Characters / Music / Memories), Character Profiles, Route Selection prompt, Dialogue HUD controls, Confirmation Dialogs, Unlock Toasts, and System Messages.
2. **Dialogue Language (`dialogue_language`):** Controls Character Dialogue, Narration, Internal Thoughts, Choice Text & Prompts, Title Cards, Chapter Titles, Route Titles, and Ending Titles / Themes / Quotes.

All four combinations (`EN/EN`, `MS/MS`, `MS/EN`, `EN/MS`) work independently and update live without resetting story progression, affection, story flags, save slots, gallery unlocks, or audio settings.

---

## 2. Architecture Overview

- **Autoload:** `LocalizationManager` (`scripts/managers/localization_manager.gd`), registered in `project.godot` right after `PlatformManager`.
- **Non-Destructive Sidecar Overlay Pattern:**
  - Master English story JSONs (`data/dialogue/*.json`) remain completely untouched as the single source of truth for gameplay logic (affection, flags, conditions, expressions, backgrounds, CGs, audio, branching).
  - Bahasa Melayu dialogue translations live in sidecar files at `data/localization/ms/dialogue/<chapter_id>.json`, keyed by entry index (`"0"`, `"1"`, …) and choice option `id`.
  - `LocalizationManager.get_localized_entry()` performs a shallow merge of only text fields (`text`, `prompt`, `overline`, `title`, `subtitle`, `theme`, `quote`, and `choices[id]`), guaranteeing **zero logic duplication** and **automatic English fallback** on any missing key or file.
- **Global Persistence (`user://settings.json`):**
  - Default values on fresh install: `ui_language = "en"`, `dialogue_language = "en"`.
  - Persisted globally via `SaveManager.save_settings()` and restored via `SaveManager.load_settings()`.
  - Loading older save files (`slot_1..12`, `autosave`, `quicksave`) never overwrites the player's current global language settings.
- **Mid-Scene Safe Switching:**
  - `DialogueManager.refresh_current_entry_for_language_change()` connects to `LocalizationManager.dialogue_language_changed` to re-emit the active dialogue line or active choice options immediately without advancing `current_line_index`, duplicating `DialogueManager.history`, or re-firing stage/audio directives.

---

## 3. Translation Coverage & Exact Word Count Audit

Automated QA audit across all 55 dialogue files, UI tables, and catalog tables:

| Scope | English (Master) | Bahasa Melayu (`ms`) | Coverage | Missing / Errors |
|---|---:|---:|---:|---:|
| **Dialogue JSON Files** (`data/dialogue/*.json`) | 55 files | 55 sidecar files | **100%** | 0 |
| **Dialogue & Narration Lines** | 1,418 lines | 1,418 lines | **100%** | 0 |
| **Choice Decision Blocks** | 77 blocks | 77 blocks | **100%** | 0 |
| **Choice Option Texts** | 178 options | 178 options | **100%** | 0 |
| **Title Cards** (`overline`/`title`/`subtitle`) | 45 cards | 45 cards | **100%** | 0 |
| **Total Story Word Count** | **44,636 words** | **45,704 words** | **100%** | 0 |
| **UI Interface Keys** (`ui.json`) | 162 keys | 162 keys | **100%** | 0 |
| **Characters Catalog** (`characters`) | 9 profiles | 9 profiles | **100%** | 0 |
| **Route Titles Catalog** (`routes`) | 4 routes | 4 routes | **100%** | 0 |
| **Endings Catalog** (`endings`) | 5 endings | 5 endings | **100%** | 0 |
| **CG Illustrations Catalog** (`cgs` + `cg_categories`) | 28 CGs + 7 cats | 28 CGs + 7 cats | **100%** | 0 |
| **Music Tracks Catalog** (`music`) | 9 tracks | 9 tracks | **100%** | 0 |
| **Memories Catalog** (Story + Farah Photo + Sofia Journal) | 22 memories | 22 memories | **100%** | 0 |
| **`{player_name}` & UI Placeholder Parity** | 100% matched | 100% matched | **100%** | 0 |
| **Forbidden Indonesian Vocabulary Scan** | — | **0 hits** | **PASS** | 0 |

### Breakdown by Story Arc (55 Files)
- **Prologue (`prologue_01` .. `prologue_03`):** 3 / 3 files translated.
- **Common Route (`common_ch1` .. `common_ch6_a` + `common_neutral_ending`):** 14 / 14 files translated.
- **Aisyah Route — *Makna Masa* (`aisyah_ch1` .. `aisyah_ch8` + `aisyah_epilogue`):** 9 / 9 files translated.
- **Nadia Route — *Perkara Yang Tak Mampu Kita Kawal* (`nadia_ch1` .. `nadia_ch8` + `nadia_epilogue`):** 9 / 9 files translated.
- **Farah Route — *Kenangan Yang Kekal* (`farah_ch1` .. `farah_ch8` + `farah_epilogue`):** 9 / 9 files translated.
- **Sofia Route — *Insan Yang Tiada Siapa Benar-Benar Kenali* (`sofia_ch1` .. `sofia_ch8` + `sofia_epilogue`):** 9 / 9 files translated.
- **Demo / Test Scenes (`demo_dialogue`, `demo_choices`):** 2 / 2 files translated.

---

## 4. Character Voice & Malaysian Bahasa Melayu QA Guidelines

All dialogue was localized into **natural, modern Malaysian Bahasa Melayu (Bahasa Melayu Malaysia)** tailored to Malaysian university students at Universiti Seri Angkasa, Melaka—strictly avoiding stiff textbook translations and Indonesian phrasing (`kamu`, `banget`, `nggak`, `gue`, `bikin`, `gimana`, `kayak`, `doang`, `udah`, `aja`, `kok`, `sih`, `dong`, `deh`, `bisa`, `dosen`, `kamar`, `ngobrol`, `kantor` — **0 occurrences verified**):

- **Aiman Hakimi:** Casual, dry humour, observant (`aku/kau` with Daniel & close peers; polite `saya/awak` with unfamiliar peers & `Dr. Nadia`).
- **Daniel:** Lively, warm roommate banter (`bro`, `weh`, `lah`, `kan`, `je`).
- **Aisyah:** Gentle, warm, soft-spoken (`saya/awak`), considerate even during emotional hardship.
- **Nadia:** Sharp, competitive, sarcastic yet sincere underneath, crisp CS terminology.
- **Farah:** Playful, energetic, teasing, expressive photography enthusiasm that softens in quiet moments.
- **Sofia:** Calm, mature, poetic, reflective, composed phrasing.
- **Hakim & Mira:** Friendly senior warmth (Hakim) and grounded, practical peer support (Mira).
- **Dr. Nadia Rahman:** Professional, composed Malaysian university lecturer register.

---

## 5. Font, Unicode & Layout Verification

- **Bundled Fonts (SIL OFL 1.1):** `PixelifySans.ttf` (headings/buttons/nameplates) and `NotoSans.ttf` (dialogue/narration/choices/descriptions) render all Bahasa Melayu characters, diacritics, punctuation, and em-dashes cleanly.
- **Live Rendered Visual Verification (Windows 10/11, `Forward Mobile`):**
  - `docs/screenshots/phase16_2/bm_01_main_menu.png` — Full BM Main Menu (`PERMAINAN BAHARU`, `SAMBUNG`, `MUAT SIMPANAN`, `GALERI`, `WATAK`, `TETAPAN`, `KELUAR`); zero clipping or button overflow.
  - `docs/screenshots/phase16_2/bm_02_settings_languages.png` — Settings overlay showing the dedicated `Bahasa` section with independent `Bahasa Antara Muka` (`Bahasa Melayu`) and `Bahasa Dialog` (`English`) dropdowns inside a responsive scroll container.
  - `docs/screenshots/phase16_2/bm_03_dialogue_en_ui_ms_dlg.png` — Mixed-mode proof showing English HUD footer controls (`History`, `Auto`, `Skip`, `Save`, `Load`, `Q.Save`, `Q.Load`, `Settings`, `Menu`) paired simultaneously with natural Malaysian Bahasa Melayu dialogue.

---

## 6. Automated Testing & Regression Results

| Test Suite | Result | Assertions |
|---|---|---:|
| **`test_phase16_2_localization.gd` (NEW)** | **PASS** | **49 / 49** |
| `test_phase4_choices_affection.gd` | PASS | 33 / 33 |
| `test_phase5_save_load.gd` | PASS | 35 / 35 |
| `test_phase6_audio.gd` | PASS | 28 / 28 |
| `test_phase9_prologue.gd` | PASS | 15 / 15 |
| `test_phase10_common_route.gd` | PASS | 17 / 17 |
| `test_phase10_2_expansion.gd` | PASS | 29 / 29 |
| `test_route_unlock_system.gd` | PASS | 30 / 30 |
| `test_phase11_aisyah_route.gd` | PASS | 34 / 34 |
| `test_phase12_nadia_route.gd` | PASS | 35 / 35 |
| `test_phase13_farah_route.gd` | PASS | 33 / 33 |
| `test_phase14_sofia_route.gd` | PASS | 39 / 39 |
| `test_phase15_gallery_system.gd` | PASS | 46 / 46 |
| `test_phase16_pixel_ui.gd` | PASS | 17 / 17 |
| **TOTAL (14 / 14 Suites)** | **100% PASS** | **440 / 440** |

### Live Godot Runtime Verification
- Launched `main_menu.tscn` via Godot 4.6.2 (`D3D12 Forward Mobile`): **0 runtime errors**, **0 Phase 16.2 warnings**.
- Named signal callbacks (`_on_ui_language_changed` / `_on_dialogue_language_changed`) used across all UI scenes so freed overlays auto-disconnect cleanly from `LocalizationManager`.

---

## 7. Platform Compatibility & Remaining Notes

- **Windows PC:** Fully verified (headless test suites, live GPU runtime check, and live BM/mixed screenshot layout check).
- **Android:** Architecture, touch-friendly `OptionButton` dropdowns inside a `ScrollContainer`, `user://settings.json` persistence, and bundled Unicode OFL fonts are fully Android-compatible. **No physical Android device test was executed in this phase**; physical Android APK verification is scheduled for Phase 17.
- **Known Non-Blocking Notes:** None for localization. Pre-existing minor GDScript local variable shadow warnings (`var tr` in `pixel_components.gd` and `main_menu.gd`) remain harmless and can be tidied during Phase 17 polish.

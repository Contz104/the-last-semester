# PHASE 11 — AISYAH ROUTE ("THE MEANING OF TIME"): TEST & PRODUCTION REPORT
## The Last Semester | Starless Studio

**Date:** 2026-12-17  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`, GDScript)  
**Route:** Aisyah (*The Childhood Dream* — Theme: *The Meaning of Time*)  
**Ending:** *The Last Promise* (`the_last_promise`)  
**Platforms Targeted:** Windows PC (verified) & Android (architecture/assets cross-platform compatible; **not physically tested on an Android device in Phase 11**)

---

## 1. Route Architecture & Entry Verification

Aisyah's Route integrates directly into the existing Phase 4 Route Selection system without modifying Nadia, Farah, or Sofia's routes:

- **Entry Gate:** Accessible via `DialogueManager.select_heroine_route("aisyah")` at the end of `common_ch6.json` (`type: "route_select"`), backed by `RouteManager.can_enter_route("aisyah")`.
- **Progress Preservation:** Affection values, player custom name, previous choices, and Common Route story flags (`prologue_shared_table_aisyah`, `ch4_aisyah_baking_talk`, `ch4_noticed_aisyah_tired`, `ch6_evening_aisyah`, etc.) are preserved intact and trigger conditional callbacks across Chapters 1–8 and the Epilogue.
- **Sibling Routes Untouched:** `nadia_ch1.json`, `farah_ch1.json`, and `sofia_ch1.json` remain uncreated (Phases 12–14) and display the clean Phase 11–14 route-handoff title card.
- **Fixed Tragic Fate:** Choices deepen emotional context, trust, optional scenes, and closing vow callbacks, while Aisyah's medical condition remains medically grounded, non-graphic, and tragic across every playthrough (no false cure or happy-ending bypass).

---

## 2. Implemented Chapters & Epilogue (9 Files)

| File | Chapter Title | Key Story Beats, Motifs & Choices |
|---|---|---|
| `data/dialogue/aisyah_ch1.json` | Chapter 1 — *A Little Closer* | Route introduction card; Daniel's lab teasing; sunlit Central Library study session (**CG Hook 1: `cg_aisyah_01_library`**); Medicine vs CS banter; **Choice `aisyah_ch1_study_pace`**; **Optional Scene 1 (`aisyah_opt_extra_library`)** exploring Dr. Salma & why Aisyah chose Medicine; **Choice `aisyah_ch1_walk_home`**; yellow sticky note callback. |
| `data/dialogue/aisyah_ch2.json` | Chapter 2 — *Sweet Afternoon* | Saturday pandan gula melaka cookie baking at `local_cafe` (**CG Hook 2: `cg_aisyah_02_baking`**); flour-on-eyebrow comedy; introduces her **"Small Good Things" cream notebook** & laminated recipe card; **Choice `aisyah_ch2_baking_style`** (classic swirls vs lopsided starfish); **Optional Scene 2 (`aisyah_opt_gardening`)** repotting courtyard rosemary/mint (**CG Hook 3: `cg_aisyah_03_gardening`**) & establishing herb co-custody (`aisyah_flag_herb_caretaker`). |
| `data/dialogue/aisyah_ch3.json` | Chapter 3 — *Things Left Unsaid* | Missed library sessions; Mira's mention of a Grab ride with a brown folder; spotting Aisyah catching her breath behind `main_academic_building_afternoon` with a pill organizer; **Choice `aisyah_ch3_press_or_respect`** (pressing early vs giving patient space); shared umbrella in monsoon rain (`university_entrance_rain`); Daniel's mature Room 304 advice. |
| `data/dialogue/aisyah_ch4.json` | Chapter 4 — *A Fragile Routine* | Morning nasi lemak & teh tarik; Melaka heritage street cendol & kuih nyonya outing (`melaka_town_street`) with Farah's candid shutter shot; **Optional Scene 3 (`aisyah_opt_evening_walk`)** lakeside sunset walk & Muar childhood memories (**CG Hook 4: `cg_aisyah_04_evening`**); twilight future-plans talk & romantic confession (**Choice `aisyah_ch4_confession_moment`**). |
| `data/dialogue/aisyah_ch5.json` | Chapter 5 — *The Truth* | Rainy walkway dizzy spell; quiet shophouse café revelation (**CG Hook 5: `cg_aisyah_05_truth`**) — sensitive, medically coherent explanation of progressive congenital restrictive cardiomyopathy with secondary pulmonary hypertension (Hospital Melaka / IJN KL follow-ups, no false cure); **Choice `aisyah_ch5_response`** (steady partner vs honest raw grief); quiet dawn reflection in Room 304. |
| `data/dialogue/aisyah_ch6.json` | Chapter 6 — *Borrowed Time* | Aiman accidentally overprotects on campus stairs; Aisyah sets a firm, loving boundary in `old_academic_building`; **Choice `aisyah_ch6_balance`** (respecting her pace vs admitting his fear); **Optional Scene 4 (`aisyah_opt_future_dreams`)** coastal bus trip to `melaka_beach` discussing her medical studies & dreams; joyful ordinary evening at `mamak_restaurant` with Daniel, Hakim, Farah, and Mira. |
| `data/dialogue/aisyah_ch7.json` | Chapter 7 — *A Promise to Remember* | Unhurried campus farewell revisiting the library window seat, thriving Medicine courtyard rosemary, and lakeside sunset boardwalk; Aisyah entrusts her cookie tin & cream "Small Good Things" notebook (blank pages at the back); **Choice `aisyah_ch7_promise_words`** (`aisyah_promise_live_fully` vs `aisyah_promise_keep_writing`); **CG Hook 6: `cg_aisyah_06_promise`**. |
| `data/dialogue/aisyah_ch8.json` | Chapter 8 — *The Last Promise* | Finals week monsoon rain; final dignified veranda visit at her aunt's terrace house (`residential_area`) bringing a fresh sprig of courtyard rosemary; gentle farewell thanking Aiman for an ordinary, radiant semester; respectful non-graphic passing conveyed through dawn phone call, stillness, and Muar burial reflection. |
| `data/dialogue/aisyah_epilogue.json` | Epilogue — *After the Flowers Fade* | Six months later at Universiti Seri Angkasa; watering the thriving repotted rosemary at `faculty_medicine`; sharing homemade pandan cookies with Daniel (`aisyah_cookie_stars` / classic callback); reading Aisyah's final entry in the sunlit Central Library & writing a new page honoring the Chapter 7 vow; triggers official ending `the_last_promise`. |

---

## 3. Dialogue Volume & Honest Playtime Audit

Measured directly from all 9 Aisyah Route JSON files on disk:

| File | Chapter | Lines | Dialogue Words | Choice Words | Total Words | Choices (Options) |
|---|---|---:|---:|---:|---:|---:|
| `aisyah_ch1.json` | Chapter 1 — A Little Closer | 62 | 1,781 | 152 | 1,933 | 3 (7) |
| `aisyah_ch2.json` | Chapter 2 — Sweet Afternoon | 52 | 1,398 | 93 | 1,491 | 2 (4) |
| `aisyah_ch3.json` | Chapter 3 — Things Left Unsaid | 51 | 1,426 | 67 | 1,493 | 1 (2) |
| `aisyah_ch4.json` | Chapter 4 — A Fragile Routine | 45 | 1,262 | 108 | 1,370 | 2 (4) |
| `aisyah_ch5.json` | Chapter 5 — The Truth | 38 | 1,297 | 73 | 1,370 | 1 (2) |
| `aisyah_ch6.json` | Chapter 6 — Borrowed Time | 36 | 1,131 | 117 | 1,248 | 2 (4) |
| `aisyah_ch7.json` | Chapter 7 — A Promise to Remember | 38 | 1,032 | 61 | 1,093 | 1 (2) |
| `aisyah_ch8.json` | Chapter 8 — The Last Promise | 34 | 1,044 | 0 | 1,044 | 0 (0) |
| `aisyah_epilogue.json` | Epilogue — After the Flowers Fade | 22 | 716 | 0 | 716 | 0 (0) |
| **Aisyah Route Total** | **8 Chapters + Epilogue** | **378** | **11,087** | **671** | **11,758** | **12 (25)** |

### Honest Playtime Estimates (at 120 WPM VN reading pace incl. typewriter, transitions & choices)
- **Aisyah Route Alone (Single Playthrough — Path A with all 4 optional scenes, `343` lines):** **~84–92 minutes** (~1.4–1.5 hours).
- **Aisyah Route Alone (Path B skipping optional scenes, `300` lines):** **~72–78 minutes** (~1.2–1.3 hours).
- **Aisyah Route Full Script (100% including alternate branches):** **~92.4 min** (dialogue words) to **~98.0 min** (total words incl. choices).
- **Full Game Playthrough (Prologue + Expanded Common Route + Aisyah Route, `642–661` lines seen / ~20,225–22,294 combined words):** **~2.3 to 2.9 hours** end-to-end!
- **Transparent Note vs. 2–3 Hour Main Route Target:** Aisyah's standalone route currently delivers **~1.4–1.6 hours** of dense, zero-filler storytelling (below 2–3 hours standalone, while a full Prologue → Common Route → Aisyah Ending playthrough lands squarely at **~2.5–3 hours**). Modular sub-chapters (`aisyah_chX_b.json`) can be inserted cleanly later without breaking saves if further length is desired.

---

## 4. CG Illustrations & Audio Asset Status

### CG Illustrations (6/6 Complete & Imported at `1920×1080`)
- All 6 original 16:9 anime CGs for Aisyah's Route have been supplied, normalized to `1920×1080`, imported into Godot (`assets/cg/`), and verified with smooth fade-in presentation and `GalleryManager.unlock_cg()` persistence:

| CG ID | File Path (`assets/cg/`) | Scene | Status |
|---|---|---|---|
| `cg_aisyah_01_library` | `cg_aisyah_01_library.jpg` | Ch. 1 (`aisyah_ch1`) | **Imported (`1920×1080`)** |
| `cg_aisyah_02_baking` | `cg_aisyah_02_baking.jpg` | Ch. 2 (`aisyah_ch2`) | **Imported (`1920×1080`)** |
| `cg_aisyah_03_gardening` | `cg_aisyah_03_gardening.jpg` | Ch. 2 (`aisyah_ch2`, Opt.) | **Imported (`1920×1080`)** |
| `cg_aisyah_04_evening` | `cg_aisyah_04_evening.jpg` | Ch. 4 (`aisyah_ch4`, Opt.) | **Imported (`1920×1080`)** |
| `cg_aisyah_05_truth` | `cg_aisyah_05_truth.jpg` | Ch. 5 (`aisyah_ch5`) | **Imported (`1920×1080`)** |
| `cg_aisyah_06_promise` | `cg_aisyah_06_promise.jpg` | Ch. 7 (`aisyah_ch7`) | **Imported (`1920×1080`)** |

### Audio Assets Added (Temporary Original Synthesized Looping WAVs)
- Generated and imported 4 temporary original looping BGM tracks into `assets/music/` so Aisyah's Route has distinct musical moods immediately (fully replaceable by final composed `.ogg`/`.wav` tracks):
  - `assets/music/aisyah.wav` (warm pastoral major piano)
  - `assets/music/emotional_piano.wav` (tender minor-tinged piano)
  - `assets/music/tragedy.wav` (sparse solemn D-minor theme)
  - `assets/music/epilogue.wav` (bittersweet Cmaj7 resolution)

---

## 5. Automated & Runtime Test Results

| Test Suite / Check | Result | Details |
|---|---|---|
| `scripts/utilities/test_phase11_aisyah_route.gd` | **PASS (36/36, Exit 0)** | All 9 JSONs load cleanly; **0 missing backgrounds**; **0 missing character sprites**; all 4 new BGM tracks play cleanly; `RouteManager.can_enter_route()` verified; sibling routes untouched; Playthrough A (`343` lines, 12 choices, all 4 optional scenes, all 6 CG hooks, mid-Ch. 5 Save/Load restoring exact chapter/line/route/affection/flags/BGM/ambient, ending `the_last_promise` unlocked & persisted); Playthrough B (`300` lines, alternate choices, fixed tragic fate verified); legacy `common_ch6` save handoff into `aisyah_ch1` verified. |
| `scripts/utilities/test_phase10_common_route.gd` | **PASS (17/17, Exit 0)** | Full Prologue + Common Route + Aisyah auto-route handoff (`642` lines), Nadia/Farah/Sofia single winners, tie selection, fallback selection, and mid-Ch. 4 Save/Load all pass. |
| `scripts/utilities/test_phase10_2_expansion.gd` | **PASS (29/29, Exit 0)** | Full expanded chain (`25` chapters total including Aisyah Route, `661` lines), all Common Route optional events, fallback, and legacy save compatibility pass. |
| `scripts/utilities/test_phase6_audio.gd` | **PASS (28/28, Exit 0)** | All 4 audio buses, crossfades, SFX pool, settings persistence, and missing-asset safety remain 100% intact. |
| Windows Live Runtime Check (`Godot 4.6.2`) | **PASS (0 errors, 0 warnings)** | Caught and fixed a `dialogue_scene.gd` variable reference (`_set_slots_visible()`) during live launch; verified clean boot into `dialogue_scene.tscn`. |
| Physical Android Device Testing | **NOT PERFORMED IN PHASE 11** | All JSON dialogue, textures, `.wav` audio, and touch controls remain platform-agnostic; on-device Android APK testing awaits the next Android build test. |

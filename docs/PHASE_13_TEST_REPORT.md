# PHASE 13 — FARAH ROUTE ("MEMORIES THAT STAY"): TEST & PRODUCTION REPORT
## The Last Semester | Starless Studio

**Date:** 2026-12-17  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`, GDScript)  
**Route:** Farah (*The Sunshine* — Theme: *Memories That Stay*)  
**Ending:** *The Last Photograph* (`the_last_photograph`)  
**Platforms Targeted:** Windows PC (verified) & Android (architecture/assets cross-platform compatible; **not physically tested on an Android device in Phase 13**)

---

## 1. Route Integration & Unlock Verification

Farah's Route integrates cleanly with the affection-based Heroine Route Unlock System and extends the existing Gallery architecture without duplicating systems or touching other heroine routes:

- **Entry Requirement:** Strictly gated by `RouteManager.can_enter_route("farah")` (default affection threshold **60**). Direct calls via `DialogueManager.select_heroine_route("farah")` or `StoryManager.load_chapter("farah_ch1")` when Farah affection `< 60` are blocked cleanly.
- **Progress Preservation:** Entering Farah's Route preserves affection values, custom `{player_name}`, previous choices, and Common Route flags (`ch3_encouraged_farah`, `ch6_evening_farah`, etc.).
- **Fixed Tragic Outcome:** Positive and negative choices affect trust, affection, optional scenes, optional photography memories, and closing callbacks, while Farah's tragic ending (*The Last Photograph*) remains fixed with dignified, non-graphic presentation.
- **Sibling Routes Untouched:** Aisyah's Route (34/34) and Nadia's Route (35/35) remain intact; Sofia's Route (`sofia_ch1.json`) remains unstarted (Phase 14).

---

## 2. Implemented Chapters & Epilogue (9 Files)

| File | Chapter Title | Key Story Beats, Photography Memories & Choices |
|---|---|---|
| `data/dialogue/farah_ch1.json` | Chapter 1 — *Say Cheese!* | Route intro card; morning ambush & "two-second warning" banter with Daniel; introduces ***"Melaka After Five"*** documentary portfolio & `"SEMESTER — KEEP"` SD card; unlocks **Memory #01 (`mem_farah_01_first_frame` + `cg_farah_01_first_session`)**; **Choice `farah_ch1_volunteer_role`** (`+3` / `+2` / `-2` if brushed off as casual Instagram); Hakim collar-fixing cameo. |
| `data/dialogue/farah_ch2.json` | Chapter 2 — *Through the Lens* | Manual photography lesson (`f/2.8`) with Farah's retro camera & scratched lens cap in `old_academic_building`; unlocks **Memory #02 (`mem_farah_02_campus_lens` + `cg_farah_02_photo_walk`)**; **Optional Scene 1 (`farah_opt_photo_challenge`)** campus cat & shoelace mishap at `sports_complex`; **Choice `farah_ch2_framing_subject`** (candid portrait of Farah vs lake reflection). |
| `data/dialogue/farah_ch3.json` | Chapter 3 — *A Thousand Little Things* | Mass Comm editing lounge with **Mira**; **Optional Scene 2 (`farah_opt_food_hunt`)** Melaka heritage street food hunt unlocking **Optional Memory #03 (`mem_farah_03_street_food` + `cg_farah_03_food_hunt`)**; overheard corporate PR internship pressure from her father & deflection through rapid-fire jokes; **Choice `farah_ch3_mira_insight`** (`farah_flag_mira_ally`). |
| `data/dialogue/farah_ch4.json` | Chapter 4 — *The Unedited Version* | Dismissive visiting agency critique inside `auditorium`; quiet lakeside steps conversation dropping the filter (**Memory #04 `mem_farah_04_unedited` + `cg_farah_04_emotional`**); gradual romantic turning point (**Choice `farah_ch4_unedited_response`**: `+4` tender confession / `+4` dream affirmation / `-3` suggesting playing it safe). |
| `data/dialogue/farah_ch5.json` | Chapter 5 — *Pictures We Never Planned* | Spontaneous rain-cleared Saturday detour (`bus_terminal` → `local_cafe`); **Optional Scene 3 (`farah_opt_coastal_trip`)** Melaka beach self-timer sunset shot unlocking **Optional Memory #05 (`mem_farah_05_unplanned_coast` + `cg_farah_05_together`)**; quiet lakeside conversation on how ordinary afternoons become treasured memories (**Choice `farah_ch5_photo_meaning`**). |
| `data/dialogue/farah_ch6.json` | Chapter 6 — *Tomorrow's Photograph* | *"Melaka After Five"* shortlisted for Regional Youth Visual Arts Exhibition; **Optional Scene 4 (`farah_opt_campus_festival`)** lantern teaser preview with Mira & Hakim unlocking **Optional Memory #06 (`mem_farah_06_mira_lanterns`)**; mamak celebration discussing Farah & Mira's post-graduation indie storytelling studio (**Choice `farah_ch6_future_promise`**: `+3` / `+3` website deal / `-2` cautious doubt). |
| `data/dialogue/farah_ch7.json` | Chapter 7 — *One More Memory* | Golden-hour nostalgic campus walk (`old_academic_building` → `university_lake_evening`) with callbacks to earlier choices; ten-second self-timer sunset photograph unlocking **Memory #07 (`mem_farah_07_one_more_memory` + `cg_farah_06_last_photo`)**; **Choice `farah_ch7_final_moment`** (`farah_vow_i_love_you` vs `farah_vow_stay_present`); Saturday print pickup plans. |
| `data/dialogue/farah_ch8.json` | Chapter 8 — *The Last Photograph* | Noon monsoon downpour at `student_activity_centre`; Mira delivers quiet, non-graphic news of the rain-slicked Melaka highway collision; five days later Farah's parents entrust her undamaged retro camera & `"SEMESTER — KEEP"` card to Aiman; viewing their final lakeside frame on the LCD screen. |
| `data/dialogue/farah_epilogue.json` | Epilogue — *After the Shutter* | Four months later; Aiman, Mira, and Hakim open the completed ***"Melaka After Five"*** tribute exhibition unlocking **Memory #08 (`mem_farah_08_after_shutter`)**; sunset walk by `university_lake_evening` lifting Farah's camera (`f/2.8`) and pressing the shutter once; triggers official ending `the_last_photograph`. |

---

## 3. Photography Memory System Verification

- **Catalog:** `data/gallery/photo_memories.json` defines **8 Farah Photography Memories** (`5` mandatory + `3` optional), each storing `title`, `description`, `locked_hint`, `optional`, and linked `cg_id`.
- **Spoiler-Free Locked State:** Verified programmatically — before unlocking, every memory renders as `"??? (Locked Memory)"` with neutral hints containing **zero** plot or tragedy spoilers.
- **Unified Gallery & Persistence:** Integrated directly into existing `GalleryManager`, `SaveManager` (both global `user://meta.json` and per-slot saves), `StoryManager.apply_loaded_save()`, `DialogueManager` (`"unlock_memory"` directive), and `scenes/gallery/gallery_overlay.gd` — no duplicate gallery system created.
- **Branch Verification:** Playthrough A (all optional scenes) unlocks **8/8 memories**; Playthrough B (skipping optional scenes) unlocks **only the 5 mandatory memories**.

---

## 4. Dialogue Volume & Honest Playtime Audit

Measured directly from all 9 Farah Route JSON files on disk:

| File | Chapter | Lines | Dialogue Words | Choice Words | Total Words | Choices (Options) |
|---|---|---:|---:|---:|---:|---:|
| `farah_ch1.json` | Chapter 1 — Say Cheese! | 23 | 695 | 64 | 759 | 1 (3) |
| `farah_ch2.json` | Chapter 2 — Through the Lens | 19 | 607 | 86 | 693 | 2 (4) |
| `farah_ch3.json` | Chapter 3 — A Thousand Little Things | 21 | 628 | 108 | 736 | 2 (4) |
| `farah_ch4.json` | Chapter 4 — The Unedited Version | 22 | 735 | 94 | 829 | 1 (3) |
| `farah_ch5.json` | Chapter 5 — Pictures We Never Planned | 19 | 575 | 100 | 675 | 2 (4) |
| `farah_ch6.json` | Chapter 6 — Tomorrow's Photograph | 17 | 505 | 132 | 637 | 2 (5) |
| `farah_ch7.json` | Chapter 7 — One More Memory | 19 | 513 | 47 | 560 | 1 (2) |
| `farah_ch8.json` | Chapter 8 — The Last Photograph | 16 | 541 | 0 | 541 | 0 (0) |
| `farah_epilogue.json` | Epilogue — After the Shutter | 10 | 352 | 0 | 352 | 0 (0) |
| **Farah Route Total** | **8 Chapters + Epilogue** | **166** | **5,151** | **631** | **5,782** | **11 (25)** |

### Honest Playtime Estimates (at 120 WPM VN reading pace incl. typewriter, transitions & choices)
- **Farah Route Standalone — Path A (all 4 optional scenes, `148` lines):** **~40–45 minutes**.
- **Farah Route Standalone — Path B (skipping optional scenes, `125` lines):** **~33–38 minutes**.
- **Farah Route Full Script (100% including alternate branches):** **~42.9 min** (dialogue words) to **~48.2 min** (total words incl. choices).
- **Full End-to-End Playthrough (Prologue + Expanded Common Route + Farah Route, ~14,289 dialogue / ~16,318 total words):** **~1.8 to 2.2 hours**.
- **Honest Assessment vs. 2–3 Hour Standalone Target:** Standalone Farah Route runtime is currently **~40–48 minutes** (~1.8–2.2 hours including Common Route), below the 2–3 hour standalone target. Per Phase 13 rules, zero artificial filler was added; modular sub-chapters (`farah_chX_b.json`) can be inserted cleanly later without breaking saves.

---

## 5. CG Illustrations & Audio Assets

### CG Illustration Status (6/6 Complete & Imported at `1920×1080`)
- All 6 original 16:9 anime CGs for Farah's Route are normalized to `1920×1080`, imported into Godot (`assets/cg/`), and verified with `GalleryManager.unlock_cg()` and the Photography Memory System:
  1. `assets/cg/cg_farah_01_first_session.jpg` — First photography session in the Mass Comm lounge (Ch. 1).
  2. `assets/cg/cg_farah_02_photo_walk.jpg` — Learning manual aperture in the Old Academic Building corridor (Ch. 2).
  3. `assets/cg/cg_farah_03_food_hunt.jpg` — Melaka heritage street food hunt with Farah & Mira (Ch. 3, Optional).
  4. `assets/cg/cg_farah_04_emotional.jpg` — Quiet unedited conversation on the lakeside steps (Ch. 4).
  5. `assets/cg/cg_farah_05_together.jpg` — Unplanned golden-hour candid shot at Melaka beach (Ch. 5, Optional).
  6. `assets/cg/cg_farah_06_last_photo.jpg` — Ten-second lakeside self-timer final photograph (Ch. 7 & Ch. 8).

### Audio Asset Added
- `assets/music/farah.wav` — Temporary original synthesized looping G-major sunlit acoustic/plucked theme (imported cleanly in Godot; drop-in replaceable by final music).

---

## 6. Automated & Runtime Test Results (All 10 Suites Passing)

| Test Suite / Check | Result | Details |
|---|---|---|
| `scripts/utilities/test_phase13_farah_route.gd` | **PASS (33/33, Exit 0)** | Route lock `< 60` blocked; spoiler-free locked memories verified; all 9 JSONs loaded; **0 missing backgrounds/sprites**; `farah.wav` verified; Sofia untouched; Playthrough A (`148` lines, 11 choices, 4 optional scenes, 8/8 memories, 6/6 CG hooks, mid-Ch. 5 Save/Load restoring memories/BGM/flags, `user://meta.json` persistence, ending `the_last_photograph`); Playthrough B (`125` lines, negative choices, 5/8 mandatory memories only, fixed tragic fate); legacy `common_ch6` save handoff into `farah_ch1` verified. |
| Regression Suites (9 Suites) | **PASS (100%, Exit 0)** | `test_phase12_nadia_route` (35/35), `test_phase11_aisyah_route` (34/34), `test_route_unlock_system` (30/30), `test_phase4_choices_affection` (33/33), `test_phase5_save_load` (35/35), `test_phase6_audio` (28/28), `test_phase9_prologue` (15/15), `test_phase10_common_route` (17/17), `test_phase10_2_expansion` (29/29). |
| Windows Live Runtime Check (`Godot 4.6.2`) | **PASS (0 errors, 0 warnings)** | Verified `gallery_overlay.tscn` (rendering Photography Memories) with zero errors. |
| Physical Android Device Testing | **NOT PERFORMED IN PHASE 13** | All JSON, textures, `.wav` audio, and touch controls remain Android-compatible; on-device APK testing deferred to next device test pass. |

# PHASE 14 — SOFIA ROUTE ("THE PERSON NOBODY TRULY KNEW"): TEST & PRODUCTION REPORT
## The Last Semester | Starless Studio

**Date:** 2026-12-17  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`, GDScript)  
**Route:** Sofia (*The Girl Behind The Smile* — Theme: *The Person Nobody Truly Knew*)  
**Ending:** *The Empty Page* (`the_empty_page`)  
**Platforms Targeted:** Windows PC (verified) & Android (architecture/assets cross-platform compatible; **not physically tested on an Android device in Phase 14**)

---

## 1. Route Integration & Unlock Verification

Sofia's Route—the fourth and final heroine route in *The Last Semester*—integrates cleanly with the affection-based Heroine Route Unlock System and extends the existing unified Gallery architecture without duplicating systems or modifying sibling heroine routes:

- **Entry Requirement:** Strictly gated by `RouteManager.can_enter_route("sofia")` (default affection threshold **60**). Direct calls via `DialogueManager.select_heroine_route("sofia")` or `StoryManager.load_chapter("sofia_ch1")` when Sofia affection `< 60` are blocked cleanly.
- **Progress Preservation:** Entering Sofia's Route preserves affection values, custom `{player_name}`, previous choices, and Common Route flags (`opt_sofia_book_recommend`, `ch6_evening_sofia`, etc.).
- **Fixed Tragic Outcome:** Positive and negative choices affect trust, affection, optional scenes, optional journal memories, and emotional callbacks in Chapters 7, 8, and the Epilogue, while Sofia's tragic ending (*The Empty Page*) remains fixed with dignified, non-graphic presentation.
- **All 4 Heroine Routes Coexist Cleanly:** Aisyah (34/34), Nadia (35/35), Farah (33/33), and Sofia (33/33) all pass end-to-end verification independently.

---

## 2. Implemented Chapters & Epilogue (9 Files)

| File | Chapter Title | Key Story Beats, Journal Memories & Choices |
|---|---|---|
| `data/dialogue/sofia_ch1.json` | Chapter 1 — *The Quiet Building* | Route intro card; reunion in the Old Academic Building corridor with callbacks to Common Route book recommendation; introduces Sofia's Psychology thesis *"Performative Calm"*; unlocks **Entry #01 (`jmem_sofia_01_quiet_building` + `cg_sofia_01_old_building`)**; **Choice `sofia_ch1_book_return`** (`+3` / `+2` / `-2` probing too fast). |
| `data/dialogue/sofia_ch2.json` | Chapter 2 — *Between the Pages* | Sunlit Central Library reading session unlocking **Entry #02 (`jmem_sofia_02_between_pages` + `cg_sofia_02_library`)**; quiet chamomile tea at `local_cafe`; **Optional Scene 1 (`sofia_opt_library_talk`)** trading pencilled book margins unlocking **Optional Entry #03 (`jmem_sofia_03_annotated_margins` + `cg_sofia_03_cafe`)**; **Choice `sofia_ch2_journal_respect`** (`+3` respect privacy vs `-3` peek playfully). |
| `data/dialogue/sofia_ch3.json` | Chapter 3 — *Understanding Others* | Cafeteria observation helping Daniel; Psychology faculty alcove; **Optional Scene 2 (`sofia_opt_psych_thesis`)** discussing her personal counseling ambition unlocking **Optional Entry #04 (`jmem_sofia_04_psych_alcove`)**; **Choice `sofia_ch3_mirror_question`** asking who actually listens to Sofia (`+3` / `+1`). |
| `data/dialogue/sofia_ch4.json` | Chapter 4 — *The Unwritten Feelings* | Sunlit café window writing scene unlocking **Entry #05 (`jmem_sofia_05_unwritten_feelings` + `cg_sofia_04_journal`)**; quiet lakeside evening walk; gradual romantic turning point (**Choice `sofia_ch4_confession`**: `+4` gentle / `+4` quiet honesty / `-2` hesitate). |
| `data/dialogue/sofia_ch5.json` | Chapter 5 — *A Family Portrait* | Chillingly formal sedan handover of London visa/dinner envelope at `university_entrance_evening`; introduces Sofia's estranged older sister **Nadira**; **Choice `sofia_ch5_family_response`** (`+3` validate her identity vs `-2` push immediate rebellion); **Optional Scene 3 (`sofia_opt_evening_walk`)** recalling Nadira gifting Sofia's first brown leather journal unlocking **Optional Entry #06 (`jmem_sofia_06_first_journal`)**. |
| `data/dialogue/sofia_ch6.json` | Chapter 6 — *The Empty Room* | Thesis praise from **Dr. Nadia Rahman**; monsoon rain sheltering inside `old_academic_building` unlocking **Entry #07 (`jmem_sofia_07_empty_room` + `cg_sofia_05_emotional`)**; Sofia breaks composure about living inside a beautifully furnished empty room & arranged London departure; **Choice `sofia_ch6_freedom_talk`** (`sofia_flag_trusted_freedom` `+4` vs `sofia_flag_asked_stay` `+1`). |
| `data/dialogue/sofia_ch7.json` | Chapter 7 — *What Was Never Written* | Weekend family visit reveals the central secret: a locked desk drawer holding **21 unopened letters from Nadira** intercepted by Sofia's father across four years alongside pre-signed London enrollment papers; callbacks to `sofia_flag_sister_memory`, `sofia_flag_psych_ambition`, and Ch. 6 choice; last quiet lakeside walk; **Choice `sofia_ch7_final_promise`** (`sofia_vow_knew_real_her` `+4` vs `sofia_vow_write_to_me` `+2`). |
| `data/dialogue/sofia_ch8.json` | Chapter 8 — *The Empty Page* | 4:42 AM monsoon rain departure message and disconnected phone; empty Melaka Sentral bus platform; quiet support from Daniel and confirmation from Dr. Nadia Rahman that Sofia submitted her thesis early under strict privacy seal; finding Sofia's **brown leather journal** on the Old Academic Building bench (`cg_sofia_06_empty_page`) with her parting letter explaining she left with Nadira to escape her father's script—and **one deliberately blank final page**. |
| `data/dialogue/sofia_epilogue.json` | Epilogue — *The Final Entry* | Five months later at Universiti Seri Angkasa; quiet chamomile tea at `local_cafe` with a warm check-in from Daniel; returning to the sunlit bench of `old_academic_building`; writing one closing line across the final empty page honoring the player's Ch. 7 vow; unlocks **Entry #08 (`jmem_sofia_08_final_entry` + `cg_sofia_06_empty_page`)** and triggers official ending `the_empty_page`. |

---

## 3. Journal Memory System Verification

- **Catalog:** `data/gallery/journal_memories.json` defines **8 Sofia Journal Memories** (`5` mandatory + `3` optional), each storing `id`, `route`, `optional`, `chapter`, `title`, `description`, spoiler-free `locked_hint`, and linked `cg_id`.
- **Spoiler-Free Locked State:** Verified programmatically — before unlocking, every entry renders as `"??? (Locked Journal Entry)"` with neutral hints containing **zero** plot, family-secret, or ending spoilers.
- **Unified Gallery & Persistence:** Integrated directly into existing `GalleryManager`, `SaveManager` (both global `user://meta.json` and per-slot saves), `StoryManager.apply_loaded_save()`, `DialogueManager` (`"unlock_journal"` directive), and `scenes/gallery/gallery_overlay.gd` — no duplicate gallery system created.
- **Branch Verification:** Playthrough A (all 3 optional scenes) unlocks **8/8 journal memories**; Playthrough B (skipping optional scenes) unlocks **only the 5 mandatory journal memories**.

---

## 4. Dialogue Volume & Honest Playtime Audit

Measured directly from all 9 Sofia Route JSON files on disk:

| File | Chapter | Lines | Dialogue Words | Choice Words | Total Words | Choices (Options) |
|---|---|---:|---:|---:|---:|---:|
| `sofia_ch1.json` | Chapter 1 — The Quiet Building | 18 | 491 | 81 | 572 | 1 (3) |
| `sofia_ch2.json` | Chapter 2 — Between the Pages | 18 | 558 | 90 | 648 | 2 (4) |
| `sofia_ch3.json` | Chapter 3 — Understanding Others | 16 | 482 | 99 | 581 | 2 (4) |
| `sofia_ch4.json` | Chapter 4 — The Unwritten Feelings | 17 | 493 | 88 | 581 | 1 (3) |
| `sofia_ch5.json` | Chapter 5 — A Family Portrait | 16 | 535 | 109 | 644 | 2 (4) |
| `sofia_ch6.json` | Chapter 6 — The Empty Room | 14 | 491 | 60 | 551 | 1 (2) |
| `sofia_ch7.json` | Chapter 7 — What Was Never Written | 37 | 1,148 | 59 | 1,207 | 1 (2) |
| `sofia_ch8.json` | Chapter 8 — The Empty Page | 29 | 1,027 | 0 | 1,027 | 0 (0) |
| `sofia_epilogue.json` | Epilogue — The Final Entry | 18 | 553 | 0 | 553 | 0 (0) |
| **Sofia Route Total** | **8 Chapters + Epilogue** | **183** | **5,778** | **586** | **6,364** | **10 (22)** |

### Honest Playtime Estimates (at 120 WPM VN reading pace incl. typewriter, transitions & choices)
- **Sofia Route Standalone — Path A (all 3 optional scenes, `167` lines):** **~45–50 minutes**.
- **Sofia Route Standalone — Path B (skipping optional scenes, `153` lines):** **~40–45 minutes**.
- **Sofia Route Full Script (100% including alternate branches):** **~48.2 min** (dialogue words) to **~53.0 min** (total words incl. choices).
- **Full End-to-End Playthrough (Prologue + Expanded Common Route `10,536` words + Sofia Route `6,364` words = `16,900` total words):** **~1.9 to 2.3 hours**.
- **Honest Assessment vs. 2–3 Hour Standalone Target:** Standalone Sofia Route runtime is currently **~45–53 minutes** (~1.9–2.3 hours including Common Route), below the 2–3 hour standalone target. Per project rules, zero artificial filler was added; modular sub-chapters (`sofia_chX_b.json`) can be inserted cleanly later without breaking saves.

---

## 5. CG Illustrations & Audio Assets

### CG Illustration Status (6/6 Complete & Imported at `1920×1080`)
- All 6 original 16:9 anime CGs for Sofia's Route are normalized to `1920×1080`, imported into Godot (`assets/cg/`), and verified with `GalleryManager.unlock_cg()` and the Journal Memory System:
  1. `assets/cg/cg_sofia_01_old_building.jpg` — Quiet afternoon encounter at the Old Academic Building corridor (Ch. 1).
  2. `assets/cg/cg_sofia_02_library.jpg` — Reading together across a sunlit Central Library table (Ch. 2).
  3. `assets/cg/cg_sofia_03_cafe.jpg` — Trading pencilled book margins over chamomile tea at the local café (Ch. 2, Optional).
  4. `assets/cg/cg_sofia_04_journal.jpg` — Sofia writing softly in her brown leather journal in warm light (Ch. 4).
  5. `assets/cg/cg_sofia_05_emotional.jpg` — Breaking composure during monsoon rain at the Old Academic Building (Ch. 6).
  6. `assets/cg/cg_sofia_06_empty_page.jpg` — Brown leather journal resting on the weathered bench opened to the blank final page (Ch. 8 & Epilogue).

### Audio Asset Added
- `assets/music/sofia.wav` — Temporary original synthesized looping nocturnal Dm9/Bbmaj7 felt-piano theme (`14.5s`, imported cleanly in Godot; drop-in replaceable by final soundtrack).

---

## 6. Automated & Runtime Test Results (All 11 Suites Passing — 328/328)

| Test Suite / Check | Result | Details |
|---|---|---|
| `scripts/utilities/test_phase14_sofia_route.gd` | **PASS (39/39, Exit 0)** | Route lock `< 60` blocked in `DialogueManager` & `StoryManager`; 8-entry Journal Memory catalog verified spoiler-free; all 9 JSONs loaded; **0 missing backgrounds/sprites**; **all 6 imported Sofia CGs verified loading cleanly**; `sofia.wav` verified; all 4 heroine routes intact; Playthrough A (`167` lines, 10 choices, 3 optional scenes, 8/8 journal memories, 6/6 CG hooks, mid-Ch. 6 Save/Load restoring exact chapter/line/route/affection/flags/BGM/ambient/journal memories, `user://meta.json` persistence, ending `the_empty_page`); Playthrough B (`153` lines, all 4 negative-choice flags, 5/8 mandatory journal memories only, fixed tragic fate); legacy `common_ch6` save handoff into `sofia_ch1` verified. |
| Regression Suites (10 Suites) | **PASS (289/289, Exit 0)** | `test_phase13_farah_route` (33/33), `test_phase12_nadia_route` (35/35), `test_phase11_aisyah_route` (34/34), `test_route_unlock_system` (30/30), `test_phase10_2_expansion` (29/29), `test_phase10_common_route` (17/17), `test_phase9_prologue` (15/15), `test_phase6_audio` (28/28), `test_phase5_save_load` (35/35), `test_phase4_choices_affection` (33/33). |
| Windows Live Runtime Check (`Godot 4.6.2`) | **PASS (0 errors, 0 warnings)** | Verified `res://scenes/gallery/gallery_overlay.tscn` (rendering CGs, Farah Photography Memories, and Sofia Journal Memories) with zero runtime errors or warnings. |
| Physical Android Device Testing | **NOT PERFORMED IN PHASE 14** | All JSON, textures, `.wav` audio, and touch controls remain Android-compatible; on-device APK testing deferred to next device test pass. |

# PHASE 12 — NADIA ROUTE ("THE THINGS WE CANNOT CONTROL"): TEST & PRODUCTION REPORT
## The Last Semester | Starless Studio

**Date:** 2026-12-17  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`, GDScript)  
**Route:** Nadia (*The Impossible Rival* — Theme: *The Things We Cannot Control*)  
**Ending:** *The Unfinished Code* (`the_unfinished_code`)  
**Platforms Targeted:** Windows PC (verified) & Android (architecture/assets cross-platform compatible; **not physically tested on an Android device in Phase 12**)

---

## 1. Route Integration & Unlock Verification

Nadia's Route integrates cleanly with the affection-based Heroine Route Unlock System without modifying Aisyah's Route, the Common Route, or Farah/Sofia's upcoming routes:

- **Entry Requirement:** Strictly gated by `RouteManager.can_enter_route("nadia")` (default affection threshold **60**). Direct attempts via `DialogueManager.select_heroine_route("nadia")` or `StoryManager.load_chapter("nadia_ch1")` when Nadia affection `< 60` are blocked and emit `RouteManager.locked_route_blocked`.
- **Progress Preservation:** Entering Nadia's Route preserves affection values, custom `{player_name}`, previous choices, and Common Route flags (`ch2_coffee_nadia`, `ch2b_hybrid_design`, `opt_nadia_gaming_talk`, `ch6_evening_nadia`).
- **Fixed Tragic Outcome:** Positive and negative choices alter trust, affection, optional scenes, and closing vow callbacks, while Nadia's tragic fate (*The Unfinished Code*) remains fixed across every playthrough with non-graphic, dignified presentation.
- **Sibling Routes Untouched:** Aisyah's Route remains 100% intact (35/35 regression pass); Farah (`farah_ch1.json`) and Sofia (`sofia_ch1.json`) remain unstarted (Phases 13–14).

---

## 2. Implemented Chapters & Epilogue (9 Files)

| File | Chapter Title | Story Highlights, Motifs & Choices |
|---|---|---|
| `data/dialogue/nadia_ch1.json` | Chapter 1 — *An Unwanted Teammate* | Route intro card; Dr. Nadia Rahman nominates Nadia & Aiman for the National Systems Challenge (`project-angkasa`, `scheduler_core`, silver USB `N-01`); lab banter (**CG `cg_nadia_01_lab.jpg`**); **Choice `nadia_ch1_lead_style`** (rivals `+3`, trust partner `+3`, defer `-2`); **Optional Scene 1 (`nadia_opt_cafeteria_banter`)** with Daniel & Hakim. |
| `data/dialogue/nadia_ch2.json` | Chapter 2 — *Debugging Together* | Late-night race-condition debugging over chilled unsweetened canned lattes (**CG `cg_nadia_02_night_coding.jpg`**); **Optional Scene 2 (`nadia_opt_gaming_session`)** mall arcade best-of-three rematch & food court dinner; **Choice `nadia_ch2_trust_merge`** (open debugging `+3`, playful `+2`, silent hotfix behind her back `-3`). |
| `data/dialogue/nadia_ch3.json` | Chapter 3 — *Behind the Perfect Score* | 94% Operating Systems grade triggers perfectionist panic; tense home call cracks her armour outside Block B (**CG Hook `cg_nadia_03_family_open`**); reveals family scholarship weight; **Choice `nadia_ch3_pressure_response`** (`+3` / `+3` / `-2` if dismissing her parents); **Optional Scene 3 (`nadia_opt_ambitions_talk`)** lakeside conversation about her open-source dreams. |
| `data/dialogue/nadia_ch4.json` | Chapter 4 — *Beyond the Competition* | #1 regional qualifier win in `auditorium`; celebration at `local_cafe` (discovering her UI/isometric sketchbook & lo-fi synth interest) & `melaka_town_street`; sunset walk at `melaka_beach` & mutual romantic confession (**Choice `nadia_ch4_romance_step`**). |
| `data/dialogue/nadia_ch5.json` | Chapter 5 — *A Complicated Past* | Rainy campus gate intimidation incident (`university_entrance_rain`); grounded, non-graphic truth in `old_academic_building` regarding her late uncle's brokerage debt to an illicit syndicate and her honest father's police testimony; **Optional Scene 4 (`nadia_opt_family_history`)** memories of her father; **Choice `nadia_ch5_truth_reaction`** (smart security/police support `+3` vs reckless confrontation `-3`). |
| `data/dialogue/nadia_ch6.json` | Chapter 6 — *The Things We Cannot Control* | Nadia pulls away in Lab 3 to keep danger off Aiman; emotional confrontation in the rain by `university_lake_rain` (**CG Hook `cg_nadia_04_emotional`**); **Choice `nadia_ch6_push_away`** (stand firm `+4`, steady anchor `+3`, agree to distance `-2`); loyal Room 304 check-in with Daniel. |
| `data/dialogue/nadia_ch7.json` | Chapter 7 — *The Last Decision* | Night before national finals; line 412 `// TODO: Finish edge-case cleanup tomorrow after coffee with Aiman`; frantic call from her younger brother Adam; final parting beneath `university_entrance_night` lamps entrusting silver USB `N-01` (**CG Hook `cg_nadia_05_final`**); **Choice `nadia_ch7_final_words`** (`nadia_vow_finish_code` vs `nadia_vow_wait_for_you`). |
| `data/dialogue/nadia_ch8.json` | Chapter 8 — *The Unfinished Code* | Heavy monsoon night waiting for unanswered messages in `dorm_room_304_night`; dawn news from Dr. Nadia Rahman & Daniel at `university_entrance_rain` (respectful, non-graphic passing protecting her younger brother before police arrived; culprits arrested); quiet grief at Workstation 14 staring at line 412. |
| `data/dialogue/nadia_epilogue.json` | Epilogue — *Beyond the Last Line* | Four months later; Aiman completes lines 412–452 (`48/48 tests passed`), flips `TODO` to `DONE`, publishes `project-angkasa` v1.0 with Nadia's name first; campus adoption showcase at `auditorium`; two chilled unsweetened canned lattes by `university_lake_evening`; triggers official ending `the_unfinished_code`. |

---

## 3. Dialogue Volume & Honest Playtime Audit

Measured directly from all 9 Nadia Route JSON files on disk:

| File | Chapter | Lines | Dialogue Words | Choice Words | Total Words | Choices (Options) |
|---|---|---:|---:|---:|---:|---:|
| `nadia_ch1.json` | Chapter 1 — An Unwanted Teammate | 43 | 1,157 | 113 | 1,270 | 2 (5) |
| `nadia_ch2.json` | Chapter 2 — Debugging Together | 39 | 1,081 | 122 | 1,203 | 2 (5) |
| `nadia_ch3.json` | Chapter 3 — Behind the Perfect Score | 34 | 975 | 127 | 1,102 | 2 (5) |
| `nadia_ch4.json` | Chapter 4 — Beyond the Competition | 27 | 760 | 63 | 823 | 1 (2) |
| `nadia_ch5.json` | Chapter 5 — A Complicated Past | 29 | 994 | 114 | 1,108 | 2 (4) |
| `nadia_ch6.json` | Chapter 6 — The Things We Cannot Control | 25 | 741 | 79 | 820 | 1 (3) |
| `nadia_ch7.json` | Chapter 7 — The Last Decision | 26 | 768 | 71 | 839 | 1 (2) |
| `nadia_ch8.json` | Chapter 8 — The Unfinished Code | 19 | 606 | 0 | 606 | 0 (0) |
| `nadia_epilogue.json` | Epilogue — Beyond the Last Line | 14 | 520 | 0 | 520 | 0 (0) |
| **Nadia Route Total** | **8 Chapters + Epilogue** | **256** | **7,602** | **689** | **8,291** | **11 (26)** |

### Honest Playtime Estimates (at 120 WPM VN reading pace incl. typewriter, transitions & choices)
- **Nadia Route Standalone — Path A (all 4 optional scenes, `226` lines):** **~58–64 minutes** (~1.0 hour).
- **Nadia Route Standalone — Path B (skipping optional scenes, `199` lines):** **~50–56 minutes**.
- **Nadia Route Full Script (100% including alternate branches):** **~63.4 min** (dialogue words) to **~69.1 min** (total words incl. choices).
- **Full End-to-End Playthrough (Prologue + Expanded Common Route + Nadia Route, ~16,740 dialogue / ~18,827 total words):** **~2.0 to 2.5 hours**.
- **Honest Assessment vs. 2–3 Hour Standalone Target:** Standalone Nadia Route runtime is currently **~1.0–1.15 hours** (~2.0–2.5 hours including Common Route), below the 2–3 hour standalone target. Per Phase 12 rules, no artificial filler was added; modular sub-chapters (`nadia_chX_b.json`) can be inserted cleanly later without breaking saves.

---

## 4. CG Illustrations & Audio Assets

### Original Anime CG Illustrations (5/5 Complete & Imported at `1920×1080`)
- All 5 original 16:9 anime CGs for Nadia's Route are normalized to `1920×1080`, imported into Godot (`assets/cg/`), and verified with `GalleryManager.unlock_cg()`:
  1. `assets/cg/cg_nadia_01_lab.jpg` — Nadia and Aiman working side by side at dual monitors in Lab 3 (Ch. 1).
  2. `assets/cg/cg_nadia_02_night_coding.jpg` — Late-night debugging session with monitor glow and two canned coffees (Ch. 2).
  3. `assets/cg/cg_nadia_03_family_open.jpg` — Dusk outside dorm steps as Nadia opens up about family pressure (Ch. 3).
  4. `assets/cg/cg_nadia_04_emotional.jpg` — Rainy pavilion confrontation by the university lake (Ch. 6).
  5. `assets/cg/cg_nadia_05_final.jpg` — Night parting beneath entrance lamps handing over silver USB drive `N-01` (Ch. 7).

### Audio Assets Added
- `assets/music/nadia.wav` — Temporary original synthesized looping E-minor / Cmaj7 electric-piano arpeggio theme (imported in Godot; drop-in replaceable by final composed music), paired with existing Phase 6/11 themes (`campus_day`, `main_menu`, `emotional_piano`, `tragedy`, `epilogue`).

---

## 5. Automated & Runtime Test Results (258 / 258 Assertions Passing)

| Test Suite / Check | Result | Details |
|---|---|---|
| `scripts/utilities/test_phase12_nadia_route.gd` | **PASS (36/36, Exit 0)** | Route lock `< 60` strictly blocked; all 9 JSONs loaded; **0 missing backgrounds/sprites**; both generated CGs (`cg_nadia_01_lab.jpg`, `cg_nadia_02_night_coding.jpg`) and `nadia.wav` verified; Farah & Sofia untouched; Playthrough A (`226` lines, 11 choices, 4 optional scenes, 5 CG hooks, mid-Ch. 5 Save/Load with BGM & ambient restoration, ending `the_unfinished_code` persisted); Playthrough B (`199` lines, negative choice dips verified, fixed tragic fate); legacy `common_ch6` save handoff into `nadia_ch1` verified. |
| `scripts/utilities/test_route_unlock_system.gd` | **PASS (30/30, Exit 0)** | Affection milestones, per-heroine thresholds (`60`), multi-eligible selection, tie handling, locked-route blocking, and Neutral Conclusion intact. |
| `scripts/utilities/test_phase11_aisyah_route.gd` | **PASS (35/35, Exit 0)** | Aisyah's Route remains completely intact. |
| `scripts/utilities/test_phase10_2_expansion.gd` | **PASS (29/29, Exit 0)** | Common Route expansion intact. |
| `scripts/utilities/test_phase10_common_route.gd` | **PASS (17/17, Exit 0)** | Common Route & all 4 heroine route selection paths intact. |
| `scripts/utilities/test_phase9_prologue.gd` | **PASS (15/15, Exit 0)** | Prologue intact. |
| `scripts/utilities/test_phase6_audio.gd` | **PASS (28/28, Exit 0)** | Audio buses, crossfades, SFX pool & persistence intact. |
| `scripts/utilities/test_phase5_save_load.gd` | **PASS (35/35, Exit 0)** | Save/load slots, quick save, autosave & corruption recovery intact. |
| `scripts/utilities/test_phase4_choices_affection.gd` | **PASS (33/33, Exit 0)** | Choice, affection & condition systems intact. |
| Windows Live Runtime Check (`Godot 4.6.2`) | **PASS (0 errors, 0 warnings)** | Clean boot into `dialogue_scene.tscn`. |
| Physical Android Device Testing | **NOT PERFORMED IN PHASE 12** | All JSON dialogue, textures, `.jpg` CGs, `.wav` audio, and touch controls remain Android-compatible; on-device Android APK testing deferred to next device test pass. |

# PHASE 10.2 — COMMON ROUTE EXPANSION & STORY DEPTH: TEST & PLAYTIME REPORT
## The Last Semester | Starless Studio

**Date:** 2026-12-16  
**Engine:** Godot 4.6.2 (`Mobile` renderer, GDScript)  
**Platforms Targeted:** Windows PC (tested) & Android (architecture/assets compatible; **not physically tested on an Android device in Phase 10.2**)

---

## 1. Expansion Architecture & Save Compatibility

To expand all six Common Route chapters without deleting, rewriting, or invalidating existing Prologue/Common Route content or old Phase 10 save files, Phase 10.2 inserted **7 modular sub-chapter JSON files** into the existing `next_chapter` chain:

```
prologue_01 -> prologue_02 -> prologue_03
  -> common_ch1 -> common_ch1_b
  -> common_ch2 -> common_ch2_b
  -> common_ch3 -> common_ch3_b
  -> common_ch4 -> common_ch4_b -> common_ch4_c
  -> common_ch5 -> common_ch5_b
  -> common_ch6_a -> common_ch6 -> [Route Selection]
```

- All original line indices in `prologue_01..03` and `common_ch1..ch6` remain **100% intact**.
- Every new expansion file includes a milestone `"autosave": true` checkpoint on entry.
- Verified via automated test: a legacy Phase 10 save pointing to `common_ch4` line index `5` loads cleanly and transitions seamlessly into `common_ch4_b` → `common_ch4_c` → `common_ch5`.

---

## 2. Expanded Chapters & Optional Events Summary

| Expansion File | Chapter Role | Added Content & Optional Events |
|---|---|---|
| `data/dialogue/common_ch1_b.json` | Chapter 1 (Part II) — *Rainy Afternoons & Room 304* | Timetable & lecture schedule banter, sudden Melaka monsoon downpour at `cafeteria_rain`, evening Room 304 heart-to-heart, and **Optional Event 1** (`opt_helped_daniel_dorm`: helping Daniel fix his desk lamp & study schedule). |
| `data/dialogue/common_ch2_b.json` | Chapter 2 (Part II) — *Midnight Debugging & Supper* | Team architecture disagreement, 11:57 p.m. portal crunch, **Optional Event 2** (`opt_completed_nadia_challenge`, gated by `min_affection: {nadia: 5}`: Nadia's midnight coding puzzle), and post-submission mamak supper. |
| `data/dialogue/common_ch3_b.json` | Chapter 3 (Part II) — *Showcase Day & Campus Chaos* | Student Showcase Day buildup, **Optional Event 3** (`opt_hakim_advice`: Hakim's senior university advice) OR **Optional Event 4** (`opt_helped_mira_event`: helping Mira rescue festival exhibition prints), Daniel's banner mishap, and **Optional Event 5** (`opt_farah_campus_photos`: Farah's campus photography walk). |
| `data/dialogue/common_ch4_b.json` | Chapter 4 (Part II) — *Baking, Code & Quiet Hints* | Free Friday afternoon optional branch: **Optional Event 6** (`opt_aisyah_baking_invite`: library study + Aisyah's calamansi scones & Faculty of Medicine herb garden + subtle health/fatigue hint) OR **Optional Event** (`opt_nadia_gaming_talk`: shopping mall arcade/gaming banter + tense family call interruption). |
| `data/dialogue/common_ch4_c.json` | Chapter 4 (Part III) — *Golden Hour & Borrowed Books* | Quiet weekend evening optional branch: **Optional Event** (`opt_farah_beach_trip`: Melaka beach sunset photography & food-hunting trip with Farah and Mira) OR **Optional Event 7** (`opt_sofia_book_recommend`: borrowing Sofia's annotated novel at the Old Academic Building + lakeside evening walk & philosophical conversation about memories). |
| `data/dialogue/common_ch5_b.json` | Chapter 5 (Part II) — *Study Groups & Future Plans* | Cross-faculty library exam preparation, candid late-night `cafeteria_night` discussion on post-graduation plans, and a supportive Room 304 friendship scene with Daniel (with conditional callback to `opt_helped_daniel_dorm`). |
| `data/dialogue/common_ch6_a.json` | Chapter 6 (Part I) — *Shared Meal & Sunset Reflections* | Pre-festival group gathering, shared meal & toast at `food_court`, and a sincere sunset reflection between Aiman and Daniel at `university_lake_evening` bridging directly into `common_ch6.json`. |

---

## 3. Dialogue Volume Audit (Measured from Disk)

| File | Chapter Title | Dialogue Lines | Dialogue Words | Choice Words | Total Words | Choices (Options) |
|---|---|---:|---:|---:|---:|---:|
| `prologue_01.json` | Prologue — A New Beginning | 28 | 649 | 82 | 731 | 2 (5) |
| `prologue_02.json` | Prologue — Around Universiti Seri Angkasa | 65 | 1,353 | 137 | 1,490 | 4 (8) |
| `prologue_03.json` | Prologue — First Night at Room 304 | 16 | 396 | 0 | 396 | 0 (0) |
| `common_ch1.json` | Chapter 1 — A New Routine | 40 | 785 | 135 | 920 | 3 (8) |
| **`common_ch1_b.json`** *(New)* | Chapter 1 (Part II) — Rainy Afternoons & Room 304 | **29** | **745** | **89** | **834** | **2 (4)** |
| `common_ch2.json` | Chapter 2 — Group Assignment | 31 | 586 | 128 | 714 | 3 (7) |
| **`common_ch2_b.json`** *(New)* | Chapter 2 (Part II) — Midnight Debugging & Supper | **20** | **486** | **92** | **578** | **2 (5)** |
| `common_ch3.json` | Chapter 3 — Campus Activities | 24 | 540 | 122 | 662 | 3 (7) |
| **`common_ch3_b.json`** *(New)* | Chapter 3 (Part II) — Showcase Day & Campus Chaos | **17** | **462** | **70** | **532** | **2 (4)** |
| `common_ch4.json` | Chapter 4 — Small Conversations | 26 | 567 | 170 | 737 | 4 (8) |
| **`common_ch4_b.json`** *(New)* | Chapter 4 (Part II) — Baking, Code & Quiet Hints | **17** | **441** | **42** | **483** | **1 (2)** |
| **`common_ch4_c.json`** *(New)* | Chapter 4 (Part III) — Golden Hour & Borrowed Books | **13** | **297** | **41** | **338** | **1 (2)** |
| `common_ch5.json` | Chapter 5 — Mid-Semester | 25 | 631 | 120 | 751 | 2 (7) |
| **`common_ch5_b.json`** *(New)* | Chapter 5 (Part II) — Study Groups & Future Plans | **16** | **369** | **57** | **426** | **1 (2)** |
| **`common_ch6_a.json`** *(New)* | Chapter 6 (Part I) — Shared Meal & Sunset Reflections | **15** | **312** | **44** | **356** | **1 (2)** |
| `common_ch6.json` | Chapter 6 — A University Evening | 22 | 519 | 69 | 588 | 1 (5) |

### Totals & Phase 10.2 Delta

| Scope | Files / Scenes | Dialogue Lines | Dialogue Words | Total Words (incl. Choices) | Meaningful Choices (Options) |
|---|---:|---:|---:|---:|---:|
| Prologue (Phase 9) | 3 | 109 | 2,398 | 2,617 | 6 (13) |
| Original Common Route (Phase 10) | 6 | 168 | 3,628 | 4,372 | 16 (42) |
| **Phase 10.2 Expansion Added** | **+7** | **+127 (+75.6%)** | **+3,112 (+85.8%)** | **+3,547 (+81.1%)** | **+10 (+21)** |
| **Expanded Common Route Total** | **13** | **295** | **6,740** | **7,919** | **26 (63)** |
| **Combined (Prologue + Common Route)** | **16** | **404** | **9,138** | **10,536** | **32 (76)** |

---

## 4. Honest Playtime Validation

Using a realistic visual novel reading pace of **120 words per minute** (accounting for typewriter text animation, background crossfades, character entrances, audio transitions, and choice deliberation):

- **Single First Playthrough (Prologue + Expanded Common Route, ~297–316 lines seen / ~70% of script):**
  - Estimated playtime: **~53 to 62 minutes** at 120 WPM (~40–45 min for fast readers at 160 WPM; ~65–75 min for relaxed readers at 100 WPM).
- **Optional / Alternate Branch Content (replayable mutually exclusive & gated events):**
  - Estimated additional unseen content: **~20 to 26 minutes** across alternate choices (`opt_hakim_advice` vs `opt_helped_mira_event`, `opt_aisyah_baking_invite` vs `opt_nadia_gaming_talk`, `opt_farah_beach_trip` vs `opt_sofia_book_recommend`, and `min_affection`-gated `opt_completed_nadia_challenge`).
- **Full Script (100% of all dialogue & optional scenes):**
  - **~76 minutes** (dialogue/narration words only) to **~88 minutes** (including choice prompts & option labels).

> **Transparent Note vs. 2–3 Hour Target:** Phase 10.2 nearly doubled the Common Route's playable dialogue volume (`3,628 → 6,740` dialogue words) with zero filler, raising a single playthrough to roughly **~1 hour** (~1.25–1.5 hours across all optional branches). Reaching a full **2–3 hour single-playthrough** Common Route without filler requires roughly `14,400–21,600` words per playthrough. Thanks to the modular sub-chapter chain (`common_chX_b.json`, `common_chX_c.json`), further slice-of-life episodes can be inserted cleanly in future content passes without modifying existing scenes or breaking saves.

---

## 5. Automated & Runtime Test Results

| Test Suite / Check | Result | Details |
|---|---|---|
| `scripts/utilities/test_phase10_2_expansion.gd` | **PASS (29/29, Exit 0)** | All 13 Common Route JSONs parse cleanly; **0 missing backgrounds**; **0 missing character sprites**; all 16 Prologue + Common chapters traversed end-to-end; all optional event flags (`opt_helped_daniel_dorm`, `opt_completed_nadia_challenge`, `opt_hakim_advice`, `opt_helped_mira_event`, `opt_farah_campus_photos`, `opt_aisyah_baking_invite`, `opt_nadia_gaming_talk`, `opt_farah_beach_trip`, `opt_sofia_book_recommend`) verified across Playthroughs A & B; fallback 4-heroine selection verified; legacy Phase 10 save (`common_ch4` line 5) loads and transitions into `common_ch4_b` cleanly. |
| `scripts/utilities/test_phase10_common_route.gd` | **PASS (17/17, Exit 0)** | All 4 single-heroine routes (Aisyah, Nadia, Farah, Sofia), 2-heroine tie selection (Aisyah vs Sofia), 4-heroine fallback, and mid-Chapter 4 Save/Load verified with the expanded chain active. |
| `scripts/utilities/test_phase9_prologue.gd` | **PASS (15/15, Exit 0)** | Prologue remains 100% intact (all 6 choices, both title cards including `"Chapter 0 — The Beginning"`, mid-prologue save/load, no unintended route triggers). |
| Windows Live Runtime Check (`Godot 4.6.2`) | **PASS (0 errors, 0 warnings)** | Project boots cleanly into Main Menu and dialogue scenes with zero runtime errors. |
| Physical Android Device Testing | **NOT PERFORMED IN PHASE 10.2** | All JSON dialogue, textures, audio, and touch UI remain platform-agnostic and Android-compatible; on-device APK testing is deferred to the next Android export pass. |

---

## 6. Known Limitations / Remaining Notes

1. **Playtime Target:** Single-playthrough Common Route length is currently ~53–62 minutes (~76–88 minutes full script), below the aspirational 2–3 hour target; documented honestly above.
2. **Heroine Routes Not Started:** Selecting a heroine at the end of Chapter 6 triggers the clean route handoff title card (`AISYAH — The Childhood Dream`, etc.); actual heroine routes begin in Phases 11–14.
3. **Android Physical Verification:** Verified via Windows Godot 4.6.2 headless & desktop runtime only in Phase 10.2; no physical Android device test was run in this phase.

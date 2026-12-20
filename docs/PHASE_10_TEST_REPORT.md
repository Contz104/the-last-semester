# PHASE 10 — COMMON ROUTE: UNIVERSITY LIFE TEST REPORT

**Date:** 2026-12-16  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`)  
**Chapters:** `common_ch1.json` through `common_ch6.json` (linked seamlessly from `prologue_03.json`)  
**Test Suite:** `res://scripts/utilities/test_phase10_common_route.gd`

---

## 1. Automated End-to-End Test Results (Windows Headless — 17/17 Passed)

| Category | Verification Checks | Result |
|---|---|---|
| **JSON Chapter Integrity** | All 6 chapters (`common_ch1` .. `common_ch6`) load and parse cleanly | **PASS (6/6)** |
| **Background Asset Audit** | Every background across Chapters 1–6 resolves to a real imported `1920×1080` texture (`missing: []`) | **PASS (1/1)** |
| **Character Asset Audit** | All 9 cast members (`aiman`, `aisyah`, `nadia`, `farah`, `sofia`, `daniel`, `hakim`, `mira`, `dr_nadia_rahman`) resolve to real imported transparent PNGs (`missing: []`) | **PASS (1/1)** |
| **Mid-Route Save/Load** | Saving mid-Chapter 4 (`slot_11`), resetting runtime state, and reloading restores exact chapter, line index, and custom player name | **PASS (1/1)** |
| **Aisyah Route Eligibility** | Dedicated playthrough achieves `affection=15` (≥ 10), selects `"aisyah"`, and emits `"AISYAH — The Childhood Dream"` handoff title card | **PASS (3/3)** |
| **Nadia Route Eligibility** | Dedicated playthrough achieves `affection=16` (≥ 10) and selects `"nadia"` automatically | **PASS (1/1)** |
| **Farah Route Eligibility** | Dedicated playthrough achieves `affection=18` (≥ 10) and selects `"farah"` automatically | **PASS (1/1)** |
| **Sofia Route Eligibility** | Dedicated playthrough achieves `affection=13` (≥ 10) and selects `"sofia"` automatically | **PASS (1/1)** |
| **Tie-Breaking** | Balanced playthrough tying Aisyah & Sofia at `10–10` triggers the Route Selection choice UI with `["aisyah", "sofia"]` | **PASS (1/1)** |
| **No-Eligible Fallback** | Friend/neutral playthrough keeping all heroines `< 10` triggers the 4-heroine fallback selection UI (`["aisyah", "nadia", "farah", "sofia"]`) without softlocking | **PASS (1/1)** |

**Exit Code:** `0` (`passed=17 failed=0`).

---

## 2. Story Scope & Pacing Note
- Full Prologue (`prologue_01`–`03`) + Common Route (`common_ch1`–`06`) spans **9 linked chapter JSON files**, **23 player decision points** (6 in Prologue + 17 in Chapters 1–6), conditional dialogue callbacks across chapters, milestone autosaves, and all 4 heroine setups (without prematurely revealing their Phase 11–14 tragedies).
- Current first-playthrough script length is a clean, tight playable vertical arc (~194+ dialogue lines per playthrough path plus alternate branches); additional optional slice-of-life scenes can be appended to any chapter JSON later to expand total playtime toward the full 2–3 hour production target.

---

## 3. Windows & Android Compatibility
- **Windows Runtime Check:** `main_menu.tscn` and `dialogue_scene.tscn` launch cleanly in Godot `4.6.2.stable` with **0 errors and 0 warnings**.
- **Android Hardware Testing:** **Not yet performed on physical Android hardware in Phase 10.** (All 6 chapters, touch-friendly choices, and route selection UI use the verified dual-platform engine and are ready for testing in the next APK export.)

# THE LAST SEMESTER
## OFFICIAL DEVELOPMENT ROADMAP

**Version:** 1.1  
**Engine:** Godot 4  
**Platforms:** Windows PC + Android  
**Total Phases:** 18  
**Development Method:** Sequential Phase Development

---

## PHASE 1 — PROJECT FOUNDATION
- **Objectives:** Establish the complete Godot project structure.
- **Tasks:** Create Godot 4 project; configure project name & icon placeholder; configure landscape reference resolution (1920×1080) & responsive display settings; select renderer suitable for Windows & Android; create required folders; set up initial main scene; configure fonts; establish UI scaling; prepare Windows & Android export configurations; verify both platform configurations.
- **Testing:** Run project on Windows; create basic Android test build; verify landscape orientation & UI scaling.
- **Deliverable:** Functional dual-platform project foundation.

## PHASE 2 — MAIN MENU
- **Objectives:** Create the complete main menu.
- **Tasks:** Main menu background, game title, New Game, Continue, Load Game, Gallery, Characters, Settings, Exit buttons, menu navigation, button animations, scene transitions, main menu BGM.
- **Testing:** Mouse interaction, touchscreen interaction, button navigation, multiple screen sizes.
- **Deliverable:** Complete main menu.

## PHASE 3 — VISUAL NOVEL DIALOGUE ENGINE
- **Objectives:** Build the main dialogue system.
- **Tasks:** Dialogue box, character nameplate, character portrait display, expression switching, background display, text reveal animation, click/tap-to-continue, auto dialogue, skip dialogue, dialogue history, dialogue progression, background transitions, character entrance/exit animations.
- **Testing:** Long dialogue, text wrapping, expression changes, mouse & touch input, UI scaling.
- **Deliverable:** Fully functional dialogue engine.

## PHASE 4 — CHOICE AND AFFECTION SYSTEM
- **Objectives:** Create branching dialogue and relationship tracking.
- **Tasks:** Choice interface, multiple dialogue branches, affection tracking for four heroines, conditional dialogue, relationship milestones, route eligibility, route selection logic, tie-breaking logic, route state persistence preparation.
- **Testing:** Test every choice, affection calculations, route selection, conditional dialogue.
- **Deliverable:** Functional branching narrative system.

## PHASE 5 — SAVE AND LOAD SYSTEM *(Completed — Verified on Windows)*
- **Objectives:** Create reliable persistent game progression.
- **Tasks:** 12 manual save slots + Quick Save + Autosave (chapter transitions, route selection, milestones), save dialogue position, current chapter/scene, route, location, playtime, portrait/badge, affection values, player name, flags, recorded choices, unlocked CGs, completed endings, settings, Continue functionality, `save_version: 2` with `v1` migration, overwrite/delete/unsaved-load confirmations, and safe non-destructive handling of corrupted/missing saves.
- **Testing:** Automated 35/35 test suite (`scripts/utilities/test_phase5_save_load.gd`) & test report (`docs/PHASE_5_TEST_REPORT.md`); physical Android device verification pending next APK build.
- **Deliverable:** Complete save/load system.

## PHASE 6 — AUDIO SYSTEM *(Completed — Verified on Windows)*
- **Objectives:** Build complete audio management.
- **Tasks:** Dedicated `Master`, `BGM`, `SFX`, and `Ambient` buses; extended `AudioManager` with dual-player BGM & Ambient crossfading, seamless looping, 8-player concurrent SFX pool, 14 BGM categories + aliases, 7 Ambient categories, Master/BGM/SFX/Ambient sliders + Mute toggle in Settings with persistence, `"ambient"` dialogue directives, and save/load BGM + Ambient restoration.
- **Testing:** Automated 28/28 test suite (`scripts/utilities/test_phase6_audio.gd`) & test report (`docs/PHASE_6_TEST_REPORT.md`); physical Android device verification pending next APK build.
- **Deliverable:** Complete audio system.

## PHASE 7 — CHARACTER ART PRODUCTION
- **Objectives:** Create the original character artwork.
- **Main Characters:** Aiman Hakimi, Aisyah, Nadia, Farah, Sofia.
- **Supporting Characters:** Daniel, Hakim, Mira, Dr. Nadia Rahman.
- **Tasks:** Character reference sheets, portraits, sprites, multiple expressions, consistency, file naming conventions, asset import configuration.
- **Testing:** Transparent backgrounds, proportions, expressions, image quality on both platforms.
- **Deliverable:** Complete character artwork library.

## PHASE 8 — BACKGROUND ART PRODUCTION *(Completed — 24/24 Locations + 30 Time/Weather Variations Imported)*
- **Objectives:** Create the original game environments.
- **Completed:** All 16 Campus locations (including full 5/5 pixel-aligned Morning/Afternoon/Evening/Night/Rain variations for the 6 priority locations + Room 304 Afternoon & Night) and all 8 External Malaysian locations normalized to `1920×1080` and imported into Godot (`docs/PHASE_8_ART_REPORT.md`).
- **Deliverable:** Complete background artwork library.

## PHASE 9 — COMMON ROUTE: PROLOGUE *(Completed — Verified on Windows)*
- **Objectives:** Implement the opening storyline (*A New Beginning*).
- **Completed:** 3-part playable Prologue (`prologue_01.json`, `prologue_02.json`, `prologue_03.json`; 96 dialogue lines), cinematic opening title card (`THE LAST SEMESTER`) and closing title card (`Chapter 1 — The Beginning`), Aiman's arrival at Universiti Seri Angkasa, Daniel's Room 304 introduction, campus walk (with Hakim & Mira cameos), memorable first encounters with all 4 heroines (Aisyah, Nadia, Farah, Sofia), 6 meaningful choices with flags & balanced `+1` affection, milestone autosaves, and 15/15 automated test verification (`docs/PHASE_9_TEST_REPORT.md`).
- **Deliverable:** Fully playable prologue.

## PHASE 10 — COMMON ROUTE: UNIVERSITY LIFE *(Completed — Verified on Windows)*
- **Objectives:** Complete the shared storyline across 6 chapters (`common_ch1` .. `common_ch6`).
- **Completed:** Chapter 1 (*A New Routine*), Chapter 2 (*Group Assignment*), Chapter 3 (*Campus Activities*), Chapter 4 (*Small Conversations*), Chapter 5 (*Mid-Semester*), and Chapter 6 (*A University Evening*), featuring 16 original Common Route choices, conditional dialogue callbacks, subtle heroine foreshadowing without spoiling routes, milestone autosaves, full route eligibility / tie-breaking / fallback evaluation, and 17/17 automated test verification (`docs/PHASE_10_TEST_REPORT.md`).
- **Phase 10.2 — Common Route Expansion & Story Depth *(Completed — Verified on Windows)*:** Inserted 7 modular expansion chapters (`common_ch1_b`, `common_ch2_b`, `common_ch3_b`, `common_ch4_b`, `common_ch4_c`, `common_ch5_b`, `common_ch6_a`) adding `+127` dialogue lines, `+3,112` dialogue words (`+3,547` total words), `+10` meaningful choices, and 9 optional/branched event sequences (Daniel dorm help, Nadia midnight coding challenge & mall gaming/family moment, Hakim senior advice, Mira event prints, Farah campus photo hunt & Melaka beach sunset, Aisyah baking & herb garden, Sofia borrowed book & lakeside walk) while preserving 100% legacy save compatibility. Verified 29/29 via `scripts/utilities/test_phase10_2_expansion.gd` (plus 17/17 Phase 10 & 15/15 Phase 9 regression passes); honest playtime audit documented in `docs/PHASE_10_2_TEST_REPORT.md`.
- **Deliverable:** Complete expanded common route.

## PHASE 11 — AISYAH ROUTE *(Completed — Verified on Windows)*
- **Story:** *The Childhood Dream* (Theme: *The Meaning of Time*) — Complete 8-chapter route (`aisyah_ch1`..`aisyah_ch8`) plus Epilogue (`aisyah_epilogue`: *After the Flowers Fade*), covering library study sessions, pandan baking, courtyard gardening, subtle health foreshadowing, natural romance, medically sensitive revelation, learning to support without overprotecting, lakeside farewell promise, dignified non-graphic tragic conclusion, and bittersweet six-month epilogue.
- **Ending:** *The Last Promise* (`the_last_promise`, persisted in `GalleryManager`).
- **Completed:** 9 dialogue JSON chapters (`378` lines, `11,087` dialogue words / `11,758` total words, `12` choices / `25` options), 4 optional scenes, **6/6 original `1920×1080` CGs imported** (`cg_aisyah_01_library.jpg` .. `cg_aisyah_06_promise.jpg`), 4 temporary synthesized looping BGM tracks (`aisyah`, `emotional_piano`, `tragedy`, `epilogue`), `RouteManager.can_enter_route()` verification, smooth CG & ending fade transitions, and 35/35 automated test verification (`docs/PHASE_11_TEST_REPORT.md`).
- **Heroine Route Unlock Integration *(Completed — Verified on Windows)*:** Upgraded `AffectionManager` milestones (`0–19` Stranger/Acquaintance, `20–39` Friend, `40–59` Close Friend, `60+` Romantic Interest) separately from per-heroine configurable route thresholds in `RouteManager` (default `60` each), calibrated Common Route affection totals (`Aisyah 86`, `Nadia 97`, `Farah 99`, `Sofia 75`), enforced strict locked-route access blocking in `DialogueManager` & `StoryManager`, updated multi-eligible/tie route selection to show only eligible heroines, added the separate Neutral Conclusion (`common_neutral_ending.json`), and verified 30/30 via `scripts/utilities/test_route_unlock_system.gd` (223/223 assertions passing across all 8 test suites).
- **Deliverable:** Complete Aisyah route + affection-gated route unlock system.

## PHASE 12 — NADIA ROUTE *(Completed — Verified on Windows)*
- **Story:** *The Impossible Rival* (Theme: *The Things We Cannot Control*) — Complete 8-chapter route (`nadia_ch1`..`nadia_ch8`) plus Epilogue (`nadia_epilogue`: *Beyond the Last Line*), covering National Systems Challenge teamwork (`project-angkasa`), late-night debugging, arcade rematches, academic & family pressure, non-graphic criminal conflict fallout, emotional strain, parting at the campus entrance with silver USB `N-01`, dignified tragic ending, and open-source completion epilogue.
- **Ending:** *The Unfinished Code* (`the_unfinished_code`, persisted in `GalleryManager`).
- **Completed:** 9 dialogue JSON chapters (`256` lines, `7,602` dialogue words / `8,291` total words, `11` choices / `26` options including negative trust/affection consequences), 4 optional scenes, **5/5 original `1920×1080` CGs imported** (`cg_nadia_01_lab.jpg` .. `cg_nadia_05_final.jpg`), temporary synthesized looping `nadia.wav` BGM, full Route Unlock System enforcement (`>= 60`), and 36/36 automated test verification (`docs/PHASE_12_TEST_REPORT.md`).
- **Deliverable:** Complete Nadia route.

## PHASE 13 — FARAH ROUTE *(Completed — Verified on Windows)*
- **Story:** *The Sunshine* (Theme: *Memories That Stay*) — Complete 8-chapter route (`farah_ch1`..`farah_ch8`) plus Epilogue (`farah_epilogue`: *After the Shutter*), covering *Melaka After Five* documentary project, manual photography walks, Melaka street food hunting with Mira, dropping her cheerful mask, unplanned coastal memories, exhibition shortlist & indie studio dreams, ten-second sunset self-timer photograph, dignified non-graphic tragic accident aftermath, and tribute exhibition epilogue.
- **Ending:** *The Last Photograph* (`the_last_photograph`, persisted in `GalleryManager`).
- **Completed:** 9 dialogue JSON chapters (`166` lines, `5,151` dialogue words / `5,782` total words, `11` choices / `25` options), 4 optional scenes, spoiler-free **Photography Memory System** (`data/gallery/photo_memories.json`, 8 memories: 5 mandatory + 3 optional, integrated into `GalleryManager`, `SaveManager`, `DialogueManager`, and `gallery_overlay.gd`), **6/6 original `1920×1080` CGs imported** (`cg_farah_01_first_session.jpg` .. `cg_farah_06_last_photo.jpg`), temporary synthesized looping `farah.wav` BGM, full Route Unlock enforcement (`>= 60`), and 33/33 automated test verification (`docs/PHASE_13_TEST_REPORT.md`).
- **Deliverable:** Complete Farah route + Photography Memory System.

## PHASE 14 — SOFIA ROUTE *(Completed — Verified on Windows)*
- **Story:** *The Girl Behind The Smile* (Theme: *The Person Nobody Truly Knew*) — Complete 8-chapter route (`sofia_ch1`..`sofia_ch8`) plus Epilogue (`sofia_epilogue`: *The Final Entry*), covering Old Academic Building reunions, Central Library & chamomile-tea café book discussions, Psychology thesis *"Performative Calm"*, gradual emotional openness, family expectations & estranged sister Nadira's 21 intercepted letters, monsoon shelter breakdown, dignified non-graphic departure leaving her brown leather journal opened to one blank final page, and five-months-later epilogue.
- **Ending:** *The Empty Page* (`the_empty_page`, persisted in `GalleryManager`).
- **Completed:** 9 dialogue JSON chapters (`183` lines, `5,778` dialogue words / `6,364` total words, `10` choices / `22` options including 4 negative affection branches), 3 optional scenes, spoiler-free **Journal Memory System** (`data/gallery/journal_memories.json`, 8 memories: 5 mandatory + 3 optional, integrated into `GalleryManager`, `SaveManager`, `DialogueManager`, and `gallery_overlay.gd`), **6/6 original `1920×1080` CGs imported** (`cg_sofia_01_old_building.jpg` .. `cg_sofia_06_empty_page.jpg`), temporary synthesized looping `sofia.wav` BGM, full Route Unlock enforcement (`>= 60`), and 39/39 automated test verification (328/328 across all 11 suites; `docs/PHASE_14_TEST_REPORT.md`).
- **Deliverable:** Complete Sofia route + Journal Memory System (All 4 Heroine Routes Complete).

## PHASE 15 — CG AND GALLERY SYSTEM *(Completed — Verified on Windows)*
- **System:** *The Memories We Keep* — Complete 4-category Gallery (`scenes/gallery/gallery_overlay.tscn` & `gallery_overlay.gd`) accessible from Main Menu with dark navy/cream/gold styling, live category & overall progress counters, safe-area & touch-friendly controls, and queued non-intrusive unlock notifications (`scripts/ui/unlock_toast_layer.gd`).
- **Completed:**
  - **CG Gallery:** Data-driven `data/gallery/cg_catalog.json` integrating all **23/23** real `1920×1080` CGs (6 Aisyah, 5 Nadia, 6 Farah, 6 Sofia) with route filter pills, spoiler-free locked cards, and full-screen `Previous`/`Next` artwork viewer.
  - **Character Gallery:** All **9/9** cast profiles (5 Main + 4 Supporting) reusing `data/characters/characters.json` with spoiler-free base bios, post-ending `route_bio` gating, portraits, seen expressions, and linked CG viewer shortcuts.
  - **Music Gallery:** Data-driven `data/gallery/music_catalog.json` dynamically exposing strictly the **9/9** existing tracks on disk (`AudioManager.has_bgm_asset()`), with Play/Pause, Stop, Prev/Next, live playback timer, volume slider, and Main Menu BGM restoration.
  - **Memories Gallery:** Unified **22-memory** collection combining **6** General Story Memories (`data/gallery/story_memories.json`, auto-unlocked via `StoryManager.load_chapter`), **8** Farah Photography Memories, and **8** Sofia Journal Memories.
  - **Persistence & Verification:** Permanent unlocks persisted in `user://meta.json` with safe non-erasing merge (`GalleryManager.merge_from_save_snapshot()`) on loading older saves; verified **46/46** in `scripts/utilities/test_phase15_gallery_system.gd` (**374/374** across all 12 suites, 0 live runtime errors; `docs/PHASE_15_TEST_REPORT.md`).
- **Deliverable:** Complete unified CG, Character, Music, and Memories Gallery System.

## PHASE 16 — UI AND PRESENTATION POLISH *(Completed — Verified on Windows)*
- **Visual Identity:** Complete **Original Pixel Art Visual Identity Overhaul** using the official Phase 16 palette (`#172238`, `#101827`, `#F3E9D2`, `#D6B66D`, `#829CB8`, `#C88F98`, `#B5B5B5`) paired intentionally with smooth linear-filtered anime sprites, backgrounds, and CGs.
- **Completed:**
  - **Original Logos & Platform Icons:** Created `logo_main.png`, `logo_compact.png`, `game_icon.png`, multi-res `windows_icon.ico`, and full Android launcher/adaptive icon set wired into `project.godot` and `export_presets.cfg`.
  - **Typography (SIL OFL 1.1):** Bundled `PixelifySans.ttf` (headings/buttons/nameplates) + `NotoSans.ttf` (dialogue/narration/choices) with official `OFL.txt` licenses.
  - **Pixel Component Library (`29` assets):** 9-slice pixel windows, cards, dialogue/nameplate/toast frames, ornamental dividers, buttons, rose-gold choice buttons, sliders, toggles, scrollbars, progress bars, inputs, and icons (`scripts/ui/ui_theme.gd` & `scripts/ui/pixel_components.gd`).
  - **Full GUI Redesign:** Main Menu, Dialogue & Choices/Route Selection/Title Cards/Endings, Save & Load (incl. portrait aspect-overflow fix), 4-tab Gallery, Settings (incl. PC Window Resolution selector), SceneManager branded transitions, and queued Unlock Toasts.
  - **Verification:** **17/17** in `scripts/utilities/test_phase16_pixel_ui.gd` (**391/391** across all 13 suites, 0 live GPU errors) + 5 live rendered screenshots verified (`docs/PHASE_16_UI_REPORT.md`).
- **Deliverable:** Cohesive Pixel Art Visual Identity across every UI screen.

## PHASE 16.2 — BAHASA MELAYU LOCALIZATION SYSTEM *(Completed — Verified on Windows)*
- **Objective:** Full natural Malaysian Bahasa Melayu localization with **two completely independent global settings** (`Interface Language` and `Dialogue Language`, default `English` / `English`).
- **Completed:**
  - **Autoload & Overlay Engine:** Created `LocalizationManager` (`scripts/managers/localization_manager.gd`) registered in `project.godot`, supporting `ui_language` & `dialogue_language` independently (`EN/EN`, `MS/MS`, `MS/EN`, `EN/MS`) with automatic English fallback and zero story logic duplication.
  - **100% Content Localization:** Translated `162/162` UI keys (`data/localization/{en,ms}/ui.json`), all `9` characters, `4` routes, `5` endings, `28` CGs, `9` music tracks, `22` unified memories (`data/localization/ms/catalogs.json`), and all **55 / 55** dialogue JSON sidecars (`1,418` lines, `77` choice blocks / `178` options, `45` title cards, `45,951` BM words, **0 Indonesian vocabulary hits**).
  - **Live UI & Mid-Scene Safety:** Added independent `Interface Language` and `Dialogue Language` dropdowns in `SettingsOverlay`, wired live refresh across Main Menu, Settings, Save & Load, Gallery, Dialogue HUD, and Unlock Toasts, and implemented safe mid-dialogue switching (`DialogueManager.refresh_current_entry_for_language_change()`) without skipping lines or duplicating history.
  - **Verification:** **49/49** in `scripts/utilities/test_phase16_2_localization.gd`, **440/440** across all 14 automated suites, 0 live runtime errors, and 3 live BM/mixed UI screenshots verified (`docs/PHASE_16_2_LOCALIZATION_REPORT.md`).
- **Deliverable:** Complete dual-language (English + Malaysian Bahasa Melayu) localization with independent UI and dialogue controls.

## PHASE 16.3 — CREDITS SCREEN & MOBILE USABILITY POLISH *(Completed — Verified on Windows & Touch Simulation)*
- **Completed:**
  - **Main Menu Credits Screen:** Added `CREDITS` / `KREDIT` button to Main Menu and built bilingual pixel-art [credits_overlay.tscn](file:///d:/projectVN/project-vn/scenes/credits/credits_overlay.tscn) featuring Contz's personal creator note, honest AI-assisted artwork acknowledgement, Development credits, open-source engine/font notices, Special Thanks, and Final Message.
  - **Universal Android Touch Scrolling Fix:** Created [touch_scroll_controller.gd](file:///d:/projectVN/project-vn/scripts/ui/touch_scroll_controller.gd) + `PixelUI.configure_touch_scroll()` fixing `MOUSE_FILTER_STOP` drag blocking across all 9 `ScrollContainer`s (Credits, Settings, Save/Load, all 5 Gallery scrollers, Dialogue History) with smooth kinetic momentum, accidental-tap cancellation on swipe, disabled unwanted horizontal scroll, and preserved Windows mouse-wheel/scrollbar/slider input.
  - **Android Responsive Button Sizing:** Added `PlatformManager.is_touch_layout()` and DPI-scaled safe-area insets to moderately enlarge touch targets and switch Save/Load & Gallery CG grids to 2 columns on Android while preserving Windows PC UI sizing.
  - **Verification:** **29/29** in `scripts/utilities/test_phase16_3_credits_mobile.gd` (**469/469** across all 15 suites, 0 failures) + 4 live rendered screenshots (`docs/PHASE_16_3_REPORT.md`).
- **Deliverable:** Polished Credits screen, smooth universal touch scrolling, and comfortable Android button sizing.

## PHASE 17 — TESTING AND OPTIMIZATION *(Completed — Verified on Windows; APK Device Check in Phase 18)*
- **Completed:**
  - **Full Project & Asset Audit:** Validated all 55 dialogue JSONs, 55 BM overlays, 57 backgrounds, 28 CGs, 65 character sprites, 9 BGM, 4 SFX, 2 Ambient, all `.tscn` / `.gd` resource links, and all 5 conclusions (`0` broken links, `0` missing assets).
  - **Bug Fixes:** Registered `neutral_conclusion` in `data/endings/endings.json`, upgraded `DialogueEngine.EXPRESSION_ALIASES` to multi-hop fallback chains (`daniel/smile → happy`, `aisyah/surprised → worried`), added `BACKGROUND_ALIASES` + base-ID fallback for legacy demo IDs, fixed parallel audio fade-out & `stream = null` cleanup in `AudioManager`, localized 2 remaining fallback strings in `gallery_overlay.gd`, and eliminated all 5 remaining GDScript compiler warnings (**0 errors, 0 warnings** on live Godot 4.6.2 startup).
  - **Android & Windows Optimizations:** Implemented downscaled `480×270` thumbnail caching + lazy active-tab population + off-tab grid release in `GalleryOverlay` (**~93.7% Gallery VRAM reduction** on Android while retaining `1920×1080` in Full-Screen Viewer), plus `outgoing.texture = null` cleanup in `DialogueScene`.
  - **Verification:** Created `scripts/utilities/test_phase17_qa_suite.gd` (**26/26 PASS**); all **16 / 16 automated suites (501 / 501 assertions)** passed with **0 failures** (`docs/PHASE_17_QA_REPORT.md`).
- **Deliverable:** Stable, optimized release candidate ready for Phase 18 export and release preparation.

## PHASE 18 — FINAL RELEASE *(Completed — Windows v1.0.0 Verified; Android Debug-Signed APK Ready for Final Keystore Signing & Publish)*
- **Completed:**
  - **Version `1.0.0` Configuration:** Updated `project.godot`, `export_presets.cfg`, and `MASTER_GDD.md` consistently to `1.0.0` (`versionCode=2`, `FileVersion=1.0.0.0`, dev/test/docs excluded from export).
  - **Windows 64-bit Distribution Build:** Exported `release/windows/TheLastSemester_Windows_v1.0.0/` (`TheLastSemester.exe`, `TheLastSemester.pck`, `README.txt`, `THIRD_PARTY_LICENSES.txt`) + `TheLastSemester_Windows_v1.0.0.zip`; standalone `.exe` verified outside editor (`exit code 0`, `0` errors, `0` warnings).
  - **Android v1.0.0 APK:** Exported `release/android/TheLastSemester_Android_v1.0.0.apk` (`com.starlessstudio.thelastsemester`, `v1.0.0`, `arm64-v8a` + `armeabi-v7a`, `minSdk 24`, `targetSdk 35`, `0` intrusive permissions, verified via `aapt2`/`apksigner`; debug-signed pending developer's private release keystore & physical device check).
  - **Release Docs & itch.io Preparation:** Created `docs/RELEASE_NOTES_v1.0.0.md`, `docs/INSTALLATION_GUIDE.md`, `docs/KNOWN_ISSUES.md`, `docs/RELEASE_CHECKLIST.md`, `docs/ITCH_IO_PAGE_DRAFT.md`, and `docs/FINAL_RELEASE_REPORT.md`.
- **Deliverable:** THE LAST SEMESTER v1.0.0 distribution packages and itch.io release kit for Windows PC and Android.

---

# DEVELOPMENT RULES

1. Complete one phase at a time.
2. Test before moving to the next phase.
3. Do not remove working features when implementing new ones.
4. Maintain existing file structure.
5. Avoid unnecessary script duplication.
6. Use original artwork.
7. Maintain character design consistency.
8. Test Windows and Android throughout development.
9. Fix critical bugs before adding more features.
10. Keep the story and GDD consistent.
11. Do not replace complete story content with short placeholders.
12. Update the GDD when an approved design decision changes.

**Total: 18 Development Phases. — Studio: Starless Studio.**

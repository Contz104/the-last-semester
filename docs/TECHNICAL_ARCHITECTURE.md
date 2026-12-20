# THE LAST SEMESTER — Technical Architecture

**Engine:** Godot 4.6 (`Mobile` Renderer)  
**Language:** GDScript  
**Reference Resolution:** 1920 × 1080 (Landscape, `canvas_items` stretch mode, `expand` aspect)  
**Target Platforms:** Windows 10/11 (x86_64) & Android (arm64-v8a / armeabi-v7a)

---

## 1. Folder Structure

```text
project-vn/
├── project.godot                # Main engine config, autoloads, inputs, display, theme
├── export_presets.cfg           # Windows Desktop & Android export configurations
├── default_bus_layout.tres      # Audio buses: Master, Music, SFX
├── scenes/
│   ├── main_menu/               # Main menu & New Game modal
│   ├── dialogue/                # Core VN gameplay scene (stage, dialogue, choices, history, pause, ending)
│   ├── common_route/            # Common route specific scenes (if needed)
│   ├── heroine_routes/          # Route-specific special scenes
│   ├── gallery/                 # CG, Music, and Character Gallery overlay
│   ├── settings/                # Audio, text speed, auto/skip, text size, fullscreen overlay
│   ├── save_load/               # 12-slot + autosave Save/Load overlay
│   └── ending/                  # Dedicated ending / epilogue presentation scenes
├── scripts/
│   ├── managers/                # Global lifecycle managers (GameManager, SceneManager)
│   ├── systems/                 # Future gameplay subsystems
│   ├── utilities/               # Shared helpers & utilities
│   ├── ui/                      # Runtime UI theme builder (ui_theme.gd)
│   └── *.gd                     # Core autoload singletons (Platform, Audio, Affection, Route, Gallery, Save, Story, Dialogue)
├── data/
│   ├── characters/              # characters.json (profiles, colors, expressions)
│   ├── dialogue/                # Chapter JSON scripts (e.g., prologue_01.json)
│   ├── choices/                 # Optional reusable choice tables
│   └── endings/                 # endings.json (4 tragic endings metadata)
├── assets/
│   ├── characters/<id>/         # Character sprites (<expression>.png/.webp)
│   ├── backgrounds/             # Location backgrounds (<bg_id>.png/.webp)
│   ├── cg/                      # Full-screen CG illustrations
│   ├── music/                   # BGM tracks (.ogg/.wav/.mp3)
│   ├── sfx/                     # Sound effects (.ogg/.wav)
│   ├── fonts/                   # Reusable font resources & custom TTF/OTF fonts
│   └── ui/                      # Shared Theme resource (default_theme.tres) and UI art
├── docs/                        # GDD, Roadmap, Architecture, and Setup documentation
├── exports/
│   ├── windows/                 # Windows Desktop build output
│   └── android/                 # Android APK build output
└── addons/                      # Optional Godot plugins
```

---

## 2. Global Autoload Managers

| Autoload | Script Path | Responsibility |
|---|---|---|
| `PlatformManager` | `res://scripts/platform_manager.gd` | OS detection (Windows vs Android), safe-area margin calculation, fullscreen toggle, Android Back button signal |
| `GameManager` | `res://scripts/managers/game_manager.gd` | High-level game state (`BOOT`, `MAIN_MENU`, `PLAYING`, `PAUSED`, `ENDING`) and pause coordination |
| `SceneManager` | `res://scripts/managers/scene_manager.gd` | Centralized scene switching with `scene_changing` / `scene_changed` lifecycle signals |
| `AudioManager` | `res://scripts/audio_manager.gd` | Dual-player BGM crossfade, SFX player pool, persistent `Music` & `SFX` bus volume |
| `AffectionManager` | `res://scripts/affection_manager.gd` | Hidden affection scores for Aisyah, Nadia, Farah, Sofia + narrative flags |
| `RouteManager` | `res://scripts/route_manager.gd` | Active route state, Common Route affection evaluation & tie-breaking, heroine metadata |
| `GalleryManager` | `res://scripts/gallery_manager.gd` | Cross-save persistent unlocks (CGs, music, expressions, routes, endings, read dialogue lines) |
| `SaveManager` | `res://scripts/save_manager.gd` | Versioned JSON save slots (`user://saves/`), `user://settings.json`, `user://meta.json` |
| `StoryManager` | `res://scripts/story_manager.gd` | Loads JSON character/ending/chapter data, protagonist name customization, stage state snapshots |
| `DialogueManager` | `res://scripts/dialogue_manager.gd` | Runs chapter entries, `{player_name}` interpolation, choices, jumps, auto/skip/history, route select, endings |

---

## 3. Data-Driven Story Architecture

All narrative content lives in `res://data/` as UTF-8 JSON (supporting English and future Bahasa Melayu localization) and is packed into exported builds via `include_filter="*.json"` in `export_presets.cfg`.

Supported chapter entry types in `res://data/dialogue/<chapter_id>.json`:
- `"line"`: Displays dialogue with optional `"speaker"`, `"text"`, `"bg"`, `"cg"`, `"bgm"`, `"sfx"`, `"characters"` (`left`/`center`/`right`/`clear`), `"set_flags"`, `"require_flag"`, `"forbid_flag"`.
- `"choice"`: Presents branching options with `"affection"` deltas, `"set_flags"`, `"jump_label"`, or `"jump_chapter"`.
- `"jump"`: Jumps to a `"target"` label within the chapter or a new `"chapter"`.
- `"route_select"`: Evaluates heroine affection via `RouteManager` and either launches the highest heroine's route or presents a tie-breaker selection UI.
- `"ending"`: Records ending completion in `GalleryManager` and presents the ending overlay.

---

## 4. Dual-Platform Architecture (Windows PC & Android)

- **Single Codebase:** Both Windows and Android run identical scenes, managers, and JSON scripts.
- **Renderer & Textures:** Godot 4 `Mobile` renderer with `S3TC/BPTC` enabled for Windows and `ETC2/ASTC` enabled for Android.
- **Responsive Layout & Safe Areas:** 1920×1080 reference layout using `canvas_items` + `expand` aspect scaling, plus `PlatformManager.apply_safe_area_to_margin()` to avoid display cutouts on Android devices.
- **Input Parity:** Full keyboard/mouse input actions on PC (`advance_dialogue`, `open_menu`, `skip_dialogue`, `auto_dialogue`, `confirm`, `cancel`, `quick_save`, `quick_load`) paired with `emulate_mouse_from_touch=true`, touch-friendly UI buttons, and Android Back button handling (`NOTIFICATION_WM_GO_BACK_REQUEST`).
- **Persistence:** All saves and settings write exclusively to `user://` (Windows AppData / Android internal app storage) with zero dependency on the current working directory.

---

## 5. Save & Load Architecture (Phase 5)

### Storage Locations (`user://`)
- `user://saves/slot_1.json` .. `user://saves/slot_12.json` — 12 manual save slots.
- `user://saves/quicksave.json` — Dedicated Quick Save slot (`F5`/`F9` on PC, `Q.Save`/`Q.Load` on Android/PC).
- `user://saves/autosave.json` — Automatic saves at chapter transitions, route selection, and marked story milestones (never spammed per dialogue line).
- `user://settings.json` — Persistent audio, text speed, auto delay, text size, skip unread, and fullscreen preferences.
- `user://meta.json` — Cross-save unlocks (CGs, music tracks, character expressions, routes, completed endings, read dialogue keys).

### Save Format (`save_version: 2`)
Each save slot stores a UTF-8 JSON object containing:
- `save_version`, `timestamp`, `unix_time`, `playtime_seconds`
- `story`: `player_name`, `chapter_id`, `chapter_title`, `scene_path`, `line_index`, `last_preview_text`, `current_background`, `current_location_display`, `current_cg`, `active_stage_characters`, `lead_character_id`, `lead_character_expression`, `current_bgm`
- `route`: `current_route`, `route_thresholds` (per-heroine unlock thresholds), `eligible_heroines` (snapshot; dynamically recalculated on route evaluation)
- `affection`: `affection` (all 4 heroines), `flags`, `recorded_choices`, `milestones`
- `gallery`: `unlocked_cgs`, `completed_endings`
- `settings_snapshot`: copy of settings at save time

### Versioning & Corruption Recovery
- **Migration:** `_migrate_save()` automatically upgrades `v1` saves to `v2` (backfilling `playtime_seconds` and `gallery`).
- **Corrupted / Invalid Files:** `_read_json_raw()` and `_validate_save_data()` catch malformed JSON, empty files, or missing required keys (`save_version`, `story.chapter_id`). `SaveManager` emits `save_error`, returns `{}` without crashing, **never silently deletes** the corrupted file, flags `corrupted = true` in the slot UI, and skips corrupted slots when resolving **Continue** (`get_most_recent_slot_id()`).

---

## 6. Audio Architecture (Phase 6)

### Dedicated Audio Buses (`default_bus_layout.tres`)
- **Master** (Bus 0) — Global output level & Mute All toggle.
- **BGM** (Bus 1 → Master) — Dual-player crossfading background music.
- **SFX** (Bus 2 → Master) — Fixed 8-player reusable pool for concurrent UI and scene sound effects.
- **Ambient** (Bus 3 → Master) — Dual-player crossfading environmental/weather ambience.

### `AudioManager` API
- **BGM:** `play_bgm(track_id, fade_duration)`, `stop_bgm(fade_duration)`, `pause_bgm(paused)`, `get_current_bgm()`, `resolve_bgm_id(track_id)` (supports all 14 official themes + GDD aliases, seamless looping, no unnecessary restarts).
- **Ambient:** `play_ambient(ambient_id, fade_duration)`, `stop_ambient(fade_duration)`, `pause_ambient(paused)`, `get_current_ambient()`.
- **SFX:** `play_sfx(sfx_id, volume_db, pitch_scale)`, `stop_all_sfx()`.
- **Global & Volumes:** `set_master_volume()`, `set_bgm_volume()`, `set_sfx_volume()`, `set_ambient_volume()`, `set_muted()`, `pause_all()`, `stop_all()`.

### Dialogue Audio Data Format
Dialogue JSON entries support:
- `"bgm": "<track_id>"` (or `"none"` / `"stop"`), optional `"bgm_fade": 1.2`
- `"ambient": "<ambient_id>"` (or `"none"` / `"stop"`), optional `"ambient_fade": 1.5`
- `"sfx": "<sfx_id>"`

### Asset Locations & Requirements
- `res://assets/music/` — `.ogg` (preferred for final builds) / `.wav` / `.mp3`
- `res://assets/ambient/` — `.ogg` (preferred) / `.wav`
- `res://assets/sfx/` — `.wav` / `.ogg`
- Missing audio files fail safely (`false` return, no crash) so scripts can reference planned themes before final audio production is complete.

---

## 7. Heroine Route Unlock System

### Configurable Thresholds & Milestone Separation
- **Relationship Milestones (`AffectionManager.RELATIONSHIP_MILESTONES`):**
  - `0–9`: Stranger, `10–19`: Acquaintance (`0–19` band)
  - `20–39`: Friend
  - `40–59`: Close Friend
  - `60+`: Romantic Interest
- **Per-Heroine Route Unlock Thresholds (`RouteManager`):**
  - Stored independently per heroine in `RouteManager._route_thresholds` (default: `60` for `aisyah`, `nadia`, `farah`, `sofia`; accessed via `get_route_threshold()` / `set_route_threshold()` / `reset_route_thresholds()`).
  - Checked separately from relationship milestones via `RouteManager.is_heroine_eligible(heroine_id)` and `RouteManager.can_enter_route(heroine_id)`.
  - Dialogue JSONs do not hardcode thresholds (`{"type": "route_select"}` delegates directly to `RouteManager`).

### Route Evaluation Rules (`RouteManager.evaluate_route_selection()`)
- **0 eligible heroines (`status: "none_eligible"`):** Triggers `DialogueManager.enter_neutral_conclusion()` → loads `data/dialogue/common_neutral_ending.json` (`route = "neutral"`, `"record_ending": false`, separate from the 4 heroine tragic endings).
- **1 eligible heroine (`status: "selected"`):** Automatically enters that eligible heroine's route via `DialogueManager.select_heroine_route()`.
- **2+ eligible heroines (`status: "multiple_eligible"` or `"tie"`):** Emits `route_selection_requested(eligible)` containing **only** eligible heroines (never auto-picking by array order and never displaying locked heroines).

### Locked Route Access Prevention & Save Compatibility
- `DialogueManager.select_heroine_route(heroine_id)` rejects any heroine failing `RouteManager.can_enter_route(heroine_id)` and emits `RouteManager.locked_route_blocked`.
- `StoryManager.load_chapter(chapter_id)` blocks direct loading of heroine-prefixed chapters (`aisyah_*`, `nadia_*`, `farah_*`, `sofia_*`) when that heroine is locked and not the active saved route.
- `StoryManager.apply_loaded_save()` restores affection, flags, choices, and `route_thresholds` without resetting affection; loading saves from before `common_ch6`'s `route_select` dynamically evaluates eligibility on arrival, and legacy `v1`/`v2` saves inside an active heroine route remain 100% loadable.

### Heroine Route Implementation Status
- **Aisyah Route (Phase 11):** `data/dialogue/aisyah_ch1.json` .. `aisyah_ch8.json` + `aisyah_epilogue.json` → Ending `the_last_promise` (**6/6 CGs imported** in `assets/cg/`).
- **Nadia Route (Phase 12):** `data/dialogue/nadia_ch1.json` .. `nadia_ch8.json` + `nadia_epilogue.json` → Ending `the_unfinished_code` (**5/5 CGs imported** in `assets/cg/`; `assets/music/nadia.wav` imported).
- **Farah Route (Phase 13):** `data/dialogue/farah_ch1.json` .. `farah_ch8.json` + `farah_epilogue.json` → Ending `the_last_photograph` (**6/6 CGs imported** in `assets/cg/`; `assets/music/farah.wav` imported; **Photography Memory System** in `data/gallery/photo_memories.json` integrated with `GalleryManager`, `SaveManager`, `DialogueManager` `"unlock_memory"`, and `gallery_overlay.gd` with spoiler-free locked hints).
- **Sofia Route (Phase 14):** `data/dialogue/sofia_ch1.json` .. `sofia_ch8.json` + `sofia_epilogue.json` → Ending `the_empty_page` (**6/6 CGs imported** in `assets/cg/`; `assets/music/sofia.wav` imported; **Journal Memory System** in `data/gallery/journal_memories.json` integrated with `GalleryManager`, `SaveManager`, `DialogueManager` `"unlock_journal"`, and `gallery_overlay.gd` with spoiler-free locked hints). All 4 independent heroine routes and all **23/23 route CGs** are now complete and verified.

---

## 8. Unified CG & Gallery System (Phase 15)

### Data-Driven Catalogs
- `data/gallery/cg_catalog.json` — Metadata, route categories, spoiler-free `locked_hint`, and paths for all 23 existing CG illustrations (plus clean filter support for future Prologue/Common CGs).
- `data/gallery/music_catalog.json` — Metadata for BGM themes, filtered dynamically at runtime by `AudioManager.has_bgm_asset()` so only audio files genuinely present in `res://assets/music/` appear in the Music Gallery (currently 9 tracks).
- `data/gallery/story_memories.json` — 6 General Story Memories from the Prologue and Common Route, auto-unlocked when `StoryManager.load_chapter()` loads their chapter.
- `data/gallery/photo_memories.json` (8 Farah Photography Memories) & `data/gallery/journal_memories.json` (8 Sofia Journal Memories) — Integrated into the unified Memories Gallery (`22` total memories) with zero data duplication.
- `data/characters/characters.json` — Single source of truth for all 9 Character Gallery profiles (5 Main + 4 Supporting), separating spoiler-free `description` from post-ending `route_bio` (unlocked only when `completed_endings` includes `route_ending_id`).

### Permanent Persistence & Queued Notifications
- `GalleryManager` (`scripts/gallery_manager.gd`) persists all unlocks permanently to `user://meta.json` (deduplicated arrays) and exposes `merge_from_save_snapshot()` so loading an older save slot in `StoryManager.apply_loaded_save()` never erases newer collectibles.
- `UnlockToastLayer` (`scripts/ui/unlock_toast_layer.gd`, `CanvasLayer` `layer = 95`, `MOUSE_FILTER_IGNORE`) queues sequential unlock banners (*New CG / Character Profile / Music Track / Memory Unlocked!*) without overlapping or interrupting dialogue input.
- `scenes/gallery/gallery_overlay.tscn` & `gallery_overlay.gd` provide the 4-category responsive UI, full-screen aspect-preserved artwork viewer (releasing texture memory on close), Music Gallery player (restoring previous BGM on exit), and Windows/Android back navigation (`handle_back()`).

---

## 9. Pixel Art Design System & Presentation Architecture (Phase 16)

- **Centralized Theme (`scripts/ui/ui_theme.gd` — `VNTheme`):** Loads and caches `StyleBoxTexture` 9-slice pixel frames, pixel sliders/toggles/scrollbars/inputs/progress bars, official Phase 16 hex palette constants, and bundled SIL OFL 1.1 fonts (`PixelifySans.ttf` + `NotoSans.ttf`).
- **Reusable Pixel Component Helpers (`scripts/ui/pixel_components.gd` — `PixelUI`):** Provides consistent 9-slice panel styling (`apply_dialogue_frame`, `apply_nameplate_frame`, `apply_window_frame`, `apply_card_frame`, `apply_toast_frame`, `apply_choice_button_style`), ornamental pixel dividers, icons, and lightweight overlay animations.
- **Intentional Dual-Filtering Rule:** Pixel UI assets (`assets/ui/{logos,panels,buttons,pixel,icons}/`) are integer-scaled (`3×`–`8×` nearest-neighbor) and rendered with `CanvasItem.TEXTURE_FILTER_NEAREST` for razor-sharp pixel edges; anime sprites, painted backgrounds, and 16:9 CGs explicitly retain `CanvasItem.TEXTURE_FILTER_LINEAR`.
- **Platform Icons & Export Bindings:** `project.godot` references `assets/ui/logos/game_icon.png`; `export_presets.cfg` binds `assets/ui/logos/windows_icon.ico` (Windows Desktop) and `assets/ui/logos/android/ic_launcher_{192,foreground_432,background_432}.png` (Android).

---

## 10. Independent Localization System (Phase 16.2)

- **Autoload (`scripts/managers/localization_manager.gd` — `LocalizationManager`):** Tracks `ui_language` (`"en"` | `"ms"`) and `dialogue_language` (`"en"` | `"ms"`) independently and emits `ui_language_changed` and `dialogue_language_changed` separately.
- **Data Layout:**
  - `data/localization/en/ui.json` & `data/localization/ms/ui.json` — Interface key-value tables (`162` keys, `{placeholder}` formatting, English fallback).
  - `data/localization/ms/catalogs.json` — Localized metadata for `characters` (`9`), `routes` (`4`), `endings` (`5`), `cg_categories` (`7`), `cgs` (`28`), `music` (`9`), `story_memories` (`6`), `photo_memories` (`8`), and `journal_memories` (`8`).
  - `data/localization/ms/dialogue/<chapter_id>.json` — Non-destructive sidecar overlays for all `55` dialogue files (`1,418` lines, `77` choice blocks / `178` options, `45` title cards). `LocalizationManager.get_localized_entry()` shallow-merges localized text fields while preserving all master gameplay directives (`affection`, `flags`, `conditions`, `bg`, `cg`, `audio`, `jump`).
- **Persistence & Mid-Scene Switching:** Stored globally in `user://settings.json` via `SaveManager` (default `"en"`/`"en"`). Loading save slots never overwrites global language preferences. `DialogueManager.refresh_current_entry_for_language_change()` updates active dialogue lines or active choices live without advancing `current_line_index` or duplicating history.
- **Verification:** `scripts/utilities/test_phase16_2_localization.gd` (**49/49 PASS**) + full 14-suite regression sweep (**440/440 PASS**). See `docs/PHASE_16_2_LOCALIZATION_REPORT.md`.

---

## 11. Credits Overlay & Mobile Usability Architecture (Phase 16.3)

- **Credits Overlay (`scenes/credits/credits_overlay.tscn` & `credits_overlay.gd`):** Bilingual (`en`/`ms`), Phase 16 pixel-art styled scrollable credits panel opened from Main Menu (`%CreditsButton`) with mouse wheel, keyboard (`Up`/`Down`/`PageUp`/`PageDown`), scrollbar drag, and full-area touch swipe support.
- **Universal Touch Scrolling (`scripts/ui/touch_scroll_controller.gd` + `PixelUI.configure_touch_scroll()`):** Attached to all 9 `ScrollContainer`s (Credits, Settings, Save/Load, Gallery ×5, Dialogue History). Enforces `SCROLL_MODE_DISABLED` horizontally, `scroll_deadzone = 16`, recursive `MOUSE_FILTER_PASS` / `MOUSE_FILTER_IGNORE` on non-slider descendants, modal occlusion checks, kinetic momentum scrolling, and post-drag tap suppression so swiping over cards/buttons scrolls reliably without firing unintended clicks.
- **Responsive Touch Target Sizing (`PlatformManager.is_touch_layout()` + `PixelUI.apply_touch_button_size()`):** Applies mobile-specific button heights, horizontal padding, font sizes, DPI-scaled safe-area margins, and 2-column Save/Load & CG grids on Android without altering Windows desktop layout.
- **Verification:** `scripts/utilities/test_phase16_3_credits_mobile.gd` (**29/29 PASS**) + full 15-suite regression sweep (**469/469 PASS**). See `docs/PHASE_16_3_REPORT.md`.

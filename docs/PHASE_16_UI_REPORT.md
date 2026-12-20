# PHASE 16 — UI & PRESENTATION POLISH (PIXEL ART VISUAL IDENTITY OVERHAUL)
## The Last Semester | Starless Studio

**Date:** 2026-12-17  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`, GDScript)  
**Platforms Targeted:** Windows PC (verified live + 13/13 automated suites) & Android (responsive safe-area, touch targets, adaptive launcher icons configured; **not physically tested on an Android device in Phase 16**)

---

## 1. Official Colour Palette

| Colour | Hex | Role |
|---|---|---|
| Dark Navy | `#172238` | Main backgrounds & lifted panels |
| Deep Navy | `#101827` | Primary overlays, dialogue frame & inputs |
| Warm Cream | `#F3E9D2` | Dialogue text, body copy & primary headings |
| Muted Gold | `#D6B66D` | Pixel filigree borders, highlights & active tabs |
| Soft Blue | `#829CB8` | Campus metadata, secondary bevels & narration tint |
| Muted Rose | `#C88F98` | Romantic choice highlights, petals & emotional accents |
| Soft Grey | `#B5B5B5` | Secondary hints & disabled metadata |

---

## 2. Original Logo Variants & Platform Icons (`assets/ui/logos/`)

All logos and icons are 100% original pixel art combining a nostalgic university sunset clock (set to 5:55), an open brown leather journal with a drifting muted-rose petal, twinkling pixel stars, and custom serif pixel lettering (`generate_phase16_pixel_assets.py`):

| Asset | Path | Resolution | Usage / Binding |
|---|---|---|---|
| **Main Title Logo** | `assets/ui/logos/logo_main.png` | `904×304` (4× NEAREST) | Main Menu (`scenes/main_menu/main_menu.tscn`) |
| **Compact Logo** | `assets/ui/logos/logo_compact.png` | `488×144` (4× NEAREST) | Branded Scene Transitions (`scripts/managers/scene_manager.gd`) |
| **Square Game Icon** | `assets/ui/logos/game_icon.png` | `512×512` (8× NEAREST) | `project.godot` (`config/icon`) |
| **Windows ICO** | `assets/ui/logos/windows_icon.ico` | Multi-res `16..256` | `export_presets.cfg` (`Windows Desktop` `application/icon`) |
| **Android Launcher Icons** | `assets/ui/logos/android/ic_launcher_{48,72,96,144,192,512}.png` + `adaptive_{foreground,background}_432.png` | `48..512`, `432×432` | `export_presets.cfg` (`Android` `launcher_icons/*`) |

---

## 3. Typography & SIL Open Font License Verification (`assets/ui/fonts/`)

| Role | Font File | License | Usage |
|---|---|---|---|
| **UI Display / Pixel Headings** | `assets/ui/fonts/PixelifySans.ttf` | **SIL OFL 1.1** (`OFL_PixelifySans.txt`) | Menu buttons, section headings, character nameplates, chapter titles, ending titles, unlock toast headers |
| **Dialogue & Body Copy** | `assets/ui/fonts/NotoSans.ttf` | **SIL OFL 1.1** (`OFL_NotoSans.txt`) | Dialogue box text, narration, choice text, bios, save metadata — full English & Bahasa Melayu Unicode coverage |

---

## 4. Pixel-Art Component Library (`29` 9-Slice & Icon Assets)

Centralized in `scripts/ui/ui_theme.gd` (`VNTheme`) and `scripts/ui/pixel_components.gd` (`PixelUI`) with crisp `TEXTURE_FILTER_NEAREST` pixel borders paired intentionally with smooth `TEXTURE_FILTER_LINEAR` anime character sprites, backgrounds, and CGs:

- **Panels (`assets/ui/panels/`):** `panel_window.png`, `panel_card.png`, `panel_dialogue.png`, `panel_nameplate.png`, `panel_toast.png`, `panel_divider.png`.
- **Buttons (`assets/ui/buttons/`):** `btn_normal.png`, `btn_hover.png`, `btn_pressed.png`, `btn_disabled.png`, `btn_choice_hover.png` (rose-gold highlight).
- **Controls (`assets/ui/pixel/`):** `slider_track.png`, `slider_fill.png`, `slider_grabber.png`, `slider_grabber_hover.png`, `toggle_on.png`, `toggle_off.png`, `scroll_track.png`, `scroll_grabber.png`, `scroll_grabber_hover.png`, `input_normal.png`, `input_focus.png`, `progress_bg.png`, `progress_fill.png`.
- **Icons (`assets/ui/icons/`):** `icon_continue_arrow.png`, `icon_lock.png`, `icon_petal.png`, `icon_selector.png`, `icon_star.png`.

---

## 5. Redesigned Screens & Screenshots (`docs/screenshots/phase16/`)

1. **Main Menu** (`phase16_01_main_menu.png`) — Original pixel logo, pixel divider, subtle drifting pixel petals, pixel button dock with gold selection chevron, pixel New Game modal.
2. **Dialogue Interface** (`phase16_02_dialogue.png`) — Gold-bracketed pixel dialogue box, pixel nameplate, distinct Soft Blue italic narration, rose-gold choice & route-selection buttons, pixel History/Pause/Ending/Title Card overlays.
3. **Gallery System** (`phase16_03_gallery.png`) — Pixel window & card frames across all 4 tabs, gold pixel padlocks, live progress counters, crisp aspect-preserved CG/portrait previews.
4. **Save & Load** (`phase16_04_save_load.png`) — Compact pixel slot cards with properly bounded portrait thumbnails (fixed tall-sprite aspect overflow caught during screenshot QA), overwrite/delete/load confirmations.
5. **Settings** (`phase16_05_settings.png`) — Pixel volume/text sliders, diamond grabbers, pixel toggle switches, and PC Window Resolution dropdown (`1920×1080`, `1600×900`, `1280×720`, hidden automatically on Android).
6. **Transitions & Notifications** — Branded compact pixel logo transition overlay (`SceneManager`) and gold-framed pixel queued unlock toasts (`UnlockToastLayer`).

---

## 6. Verification & Test Results

- **Phase 16 Automated Suite (`scripts/utilities/test_phase16_pixel_ui.gd`):** **PASS — 17/17 (Exit 0)**.
- **Full Regression Sweep (All 13 Suites):** **PASS — 391/391 assertions passed, 0 failed**.
- **Windows Live GPU Rendering (`D3D12 / Forward Mobile`):** **PASS — 0 errors, 0 warnings**; all 5 live screen captures verified visually.
- **Physical Android Device Testing:** **NOT PERFORMED IN PHASE 16** (responsive scaling, safe-area margins, adaptive launcher icons, and touch targets verified via configuration/code; on-device APK testing scheduled for Phase 17).

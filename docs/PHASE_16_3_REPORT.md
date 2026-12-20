# PHASE 16.3 — CREDITS SCREEN & MOBILE USABILITY POLISH REPORT
## The Last Semester | Starless Studio

**Date:** December 19, 2026  
**Engine:** Godot 4.6.2.stable (`Forward Mobile`)  
**Platforms:** Windows PC (verified live + headless) & Android (mobile touch layout + touch-event verification via Godot `InputEventScreenTouch`/`InputEventScreenDrag`; physical Android APK device testing deferred to Phase 17)

---

## 1. Main Menu — Credits Screen

- **Main Menu Integration:** Added `CREDITS` (`KREDIT` in Bahasa Melayu) to [main_menu.tscn](file:///d:/projectVN/project-vn/scenes/main_menu/main_menu.tscn) and [main_menu.gd](file:///d:/projectVN/project-vn/scenes/main_menu/main_menu.gd) between `SETTINGS` and `EXIT GAME`, keeping the existing Phase 16 pixel-art layout clean and uncluttered.
- **Dedicated Pixel-Art Credits Overlay:** Created [credits_overlay.tscn](file:///d:/projectVN/project-vn/scenes/credits/credits_overlay.tscn) & [credits_overlay.gd](file:///d:/projectVN/project-vn/scenes/credits/credits_overlay.gd) with full bilingual support in [en/ui.json](file:///d:/projectVN/project-vn/data/localization/en/ui.json) and [ms/ui.json](file:///d:/projectVN/project-vn/data/localization/ms/ui.json).
- **Content Implemented (Authentic, Zero Fake Credits):**
  - Compact pixel-art title logo + tagline (*"Some stories are meant to be remembered, not continued."*)
  - **Created By:** Contz — Starless Studio
  - **A Personal Note from the Creator:** Contz's verbatim personal message explaining the dream to make a visual novel and honest use of AI-assisted artwork tools (available in both English & natural Malaysian Bahasa Melayu)
  - **Development:** Game Design & Creative Direction, Story Concept & Writing Direction, Character Concepts, Programming & Game Development, UI / UX Direction (Contz) — Project: Starless Studio
  - **AI-Assisted Artwork & Tools:** Transparent acknowledgement of AI-assisted image generation + manual editing/post-processing, plus verified open-source credits (Godot Engine 4 MIT, Pixelify Sans & Noto Sans SIL OFL 1.1)
  - **Special Thanks** & **Final Message**
- **Navigation & Scrolling:** Supports mouse wheel, keyboard (`Up`/`Down`/`PageUp`/`PageDown`), touchscreen finger swipe anywhere over content, scrollbar dragging, Back button, and `Esc` / Android Back (`handle_back()`).

---

## 2. Android Touch Scrolling Root Causes & Fixes

### Root Causes Discovered
1. **`MOUSE_FILTER_STOP` on Nested Scroll Content:** Godot 4 defaults `PanelContainer`, `TextureRect`, `ColorRect`, `RichTextLabel`, and `Button` to `MOUSE_FILTER_STOP`. Inside `SaveLoadOverlay` (slot cards), `GalleryOverlay` (`CgGrid` cards, `CharDetailRoot`, `CharList`, `MusicList`, `MemoriesGrid`), and `DialogueScene` (`HistoryScroll` `RichTextLabel` entries), over 90% of the visible surface swallowed `InputEventScreenDrag` before it could reach the parent `ScrollContainer`—leaving only narrow gaps or the scrollbar draggable.
2. **Default `scroll_deadzone = 0` & Unconstrained Horizontal Scroll:** `HistoryScroll` lacked `horizontal_scroll_mode = DISABLED`, and `ScrollContainer`s had `scroll_deadzone = 0`, causing accidental button clicks or stalled drags over buttons.
3. **Physical-vs-Logical Safe-Area Units:** `PlatformManager.get_safe_area_margins()` previously added raw physical device pixel insets directly to `1920×1080` logical UI margins instead of scaling by `viewport_size / screen_size`.

### Actual Fixes Implemented
- **Reusable Touch Scroll System:**
  - Created [touch_scroll_controller.gd](file:///d:/projectVN/project-vn/scripts/ui/touch_scroll_controller.gd) and `PixelUI.configure_touch_scroll()` / `PixelUI.propagate_scroll_pass_filters()` in [pixel_components.gd](file:///d:/projectVN/project-vn/scripts/ui/pixel_components.gd).
  - Sets `horizontal_scroll_mode = SCROLL_MODE_DISABLED`, `vertical_scroll_mode = SCROLL_MODE_AUTO`, `scroll_deadzone = 16`, and wider touch scrollbars (`22px` on mobile, `14px` on desktop) as an optional secondary control.
  - Recursively assigns `MOUSE_FILTER_PASS` on layout/card containers & buttons, `MOUSE_FILTER_IGNORE` on passive text/images (`Label`, `RichTextLabel` with `scroll_active = false`, `TextureRect`, `ColorRect`, `HSeparator`), and preserves `MOUSE_FILTER_STOP` on `Slider`s and `ScrollBar`s.
  - Intercepts vertical `InputEventScreenDrag` (> `16px` deadzone) anywhere inside the `ScrollContainer` (respecting topmost modal occlusion, sliders, and scrollbar dragging), applies smooth kinetic momentum deceleration, cancels half-pressed buttons so swipes never accidentally trigger taps, and keeps normal short taps 100% clickable.
- **Applied Across All 9 `ScrollContainer`s:**
  1. `CreditsOverlay` (`CreditsScroll`)
  2. `SettingsOverlay` (`SettingsScroll`)
  3. `SaveLoadOverlay` (`Scroll`, re-applied after `_populate_slots()`)
  4. `GalleryOverlay` (`CgScroll`, `CharListScroll`, `CharDetailScroll`, `MusicScroll`, `MemoriesScroll`, re-applied on every dynamic repopulation)
  5. `DialogueScene` (`HistoryScroll`, re-applied on `_open_history()`)

---

## 3. Android Responsive Button Sizing (Preserving Windows PC Layout)

Added `PlatformManager.is_touch_layout()` (plus DPI-scaled safe-area conversion) in [platform_manager.gd](file:///d:/projectVN/project-vn/scripts/platform_manager.gd) and `PixelUI.apply_touch_button_size()` so **Windows PC sizing stays crisp and untouched** while Android receives moderately larger, comfortable touch targets:

| Screen | Control | Windows PC | Android Touch |
|---|---|---:|---:|
| **Main Menu** | Menu buttons / Dock width | `62px` / `440px` | **`74px` / `500px`** (`font 25`) |
| **Main Menu** | New Game modal buttons | `58px` | **`68px`** (`210/250px` wide) |
| **Dialogue Scene** | Footer HUD buttons (`9` buttons) | `48px` (`font 18`) | **`62px`** (`font 21`, wider) |
| **Dialogue Scene** | Choice & Route buttons | `72–74px` (`font 23`) | **`88–90px`** (`font 26`, `840px` wide) |
| **Dialogue Scene** | Pause / History Close / Ending | `54–58px` | **`68–70px`** |
| **Settings** | Dropdowns / Close / Sliders | `50px` / `54px` / `36px` | **`64px` / `68px` / `48px`** |
| **Save / Load** | Close / Slot action / Columns | `56px` / `44px` / `3 cols` | **`68px` / `58px` / `2 cols`** |
| **Gallery** | Tabs & Back / Filters / Cards | `56px` / `44px` / `3 cols` | **`68px` / `56px` / `2 cols`** |
| **Gallery** | Character list / Music / Viewer | `54px` / `48–52px` / `56px` | **`64px` / `60–64px` / `68px`** |
| **Credits** | Back button / Body font | `56px` / `21–22px` | **`68px` / `24px`** |

---

## 4. Verification & Test Results

- **New Phase 16.3 Automated Suite:** [test_phase16_3_credits_mobile.gd](file:///d:/projectVN/project-vn/scripts/utilities/test_phase16_3_credits_mobile.gd) — **29 / 29 PASS** (Credits EN & BM content, Credits touch swipe + keyboard reach-to-bottom + close, desktop vs Android button sizing across all 6 screens, `SaveLoadOverlay` / `GalleryOverlay` / `DialogueScene History` / `CreditsOverlay` synthetic `InputEventScreenTouch` + `InputEventScreenDrag` scrolling directly over cards/text/buttons, `HSlider` preservation, and `1920×1080` boundary check).
- **Full Regression Sweep (`run_all_tests.ps1`):** **15 / 15 suites, 469 / 469 assertions PASS, 0 failures.**
- **Live Rendered Visual Verification (Windows 10/11 `Forward Mobile`):**
  - [p16_3_01_main_menu_credits_btn.png](file:///d:/projectVN/project-vn/docs/screenshots/phase16_3/p16_3_01_main_menu_credits_btn.png) — Main Menu with `CREDITS` button
  - [p16_3_02_credits_top_en.png](file:///d:/projectVN/project-vn/docs/screenshots/phase16_3/p16_3_02_credits_top_en.png) — Credits top (English: Logo, Contz, Personal Note)
  - [p16_3_03_credits_bottom_bm.png](file:///d:/projectVN/project-vn/docs/screenshots/phase16_3/p16_3_03_credits_bottom_bm.png) — Credits scrolled to bottom (Bahasa Melayu: AI Transparency, Special Thanks, Final Message)
  - [p16_3_04_mobile_touch_dialogue_choices.png](file:///d:/projectVN/project-vn/docs/screenshots/phase16_3/p16_3_04_mobile_touch_dialogue_choices.png) — Android touch layout preview with enlarged dialogue footer & choice buttons
- **Android Hardware Status:** Touch input routing, mobile layout sizing, and safe-area scaling are verified via automated touch-event simulation and mobile preview renders on Windows. **Physical Android device testing on an exported APK was not performed in this phase** and remains scheduled for Phase 17.

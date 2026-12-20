extends SceneTree

## Automated Phase 16 Test Suite: Pixel Art Visual Identity Overhaul.
## Verifies original pixel logos, Windows/Android icons, OFL fonts, pixel component library,
## export preset bindings, and clean instantiation of all redesigned UI screens.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase16_pixel_ui.gd

const VNTheme := preload("res://scripts/ui/ui_theme.gd")
const PixelUI := preload("res://scripts/ui/pixel_components.gd")

var _passed: int = 0
var _failed: int = 0

func _init() -> void:
	call_deferred("_run_all_tests")

func _assert(condition: bool, test_name: String) -> void:
	if condition:
		_passed += 1
		print("[PASS] %s" % test_name)
	else:
		_failed += 1
		push_error("[FAIL] %s" % test_name)

func _run_all_tests() -> void:
	# 1. Original Logo Variants & Platform Icons
	var logo_files := [
		"res://assets/ui/logos/logo_main.png",
		"res://assets/ui/logos/logo_compact.png",
		"res://assets/ui/logos/game_icon.png",
		"res://assets/ui/logos/android/ic_launcher_48.png",
		"res://assets/ui/logos/android/ic_launcher_72.png",
		"res://assets/ui/logos/android/ic_launcher_96.png",
		"res://assets/ui/logos/android/ic_launcher_144.png",
		"res://assets/ui/logos/android/ic_launcher_192.png",
		"res://assets/ui/logos/android/ic_launcher_512.png",
		"res://assets/ui/logos/android/ic_launcher_foreground_432.png",
		"res://assets/ui/logos/android/ic_launcher_background_432.png",
	]
	var missing_logos: Array[String] = []
	for p in logo_files:
		if not ResourceLoader.exists(p) or load(p) == null:
			missing_logos.append(p)
	_assert(missing_logos.is_empty(), "All original pixel-art logo variants & Android launcher icons exist and load cleanly (missing: %s)" % str(missing_logos))
	_assert(FileAccess.file_exists("res://assets/ui/logos/windows_icon.ico"), "Windows multi-resolution ICO file exists at assets/ui/logos/windows_icon.ico")

	# Verify project.godot & export_presets.cfg icon integration
	var presets_txt := FileAccess.get_file_as_string("res://export_presets.cfg")
	_assert(presets_txt.contains("res://assets/ui/logos/windows_icon.ico"), "Windows Desktop export preset references windows_icon.ico")
	_assert(presets_txt.contains("res://assets/ui/logos/android/ic_launcher_192.png") and presets_txt.contains("ic_launcher_foreground_432.png"), "Android export preset references launcher & adaptive icon assets")

	# 2. OFL Typography & Licensing
	_assert(ResourceLoader.exists("res://assets/ui/fonts/PixelifySans.ttf") and FileAccess.file_exists("res://assets/ui/fonts/OFL_PixelifySans.txt"), "Pixelify Sans font + SIL OFL license bundled")
	_assert(ResourceLoader.exists("res://assets/ui/fonts/NotoSans.ttf") and FileAccess.file_exists("res://assets/ui/fonts/OFL_NotoSans.txt"), "Noto Sans font + SIL OFL license bundled")
	_assert(VNTheme.get_pixel_font() != null and VNTheme.get_body_font() != null, "VNTheme loads both pixel heading font and readable dialogue body font")

	# 3. Complete Pixel-Art UI Component Library
	var ui_assets := [
		"res://assets/ui/panels/panel_window.png",
		"res://assets/ui/panels/panel_card.png",
		"res://assets/ui/panels/panel_dialogue.png",
		"res://assets/ui/panels/panel_nameplate.png",
		"res://assets/ui/panels/panel_toast.png",
		"res://assets/ui/panels/panel_divider.png",
		"res://assets/ui/buttons/btn_normal.png",
		"res://assets/ui/buttons/btn_hover.png",
		"res://assets/ui/buttons/btn_pressed.png",
		"res://assets/ui/buttons/btn_disabled.png",
		"res://assets/ui/buttons/btn_choice_hover.png",
		"res://assets/ui/pixel/slider_track.png",
		"res://assets/ui/pixel/slider_fill.png",
		"res://assets/ui/pixel/slider_grabber.png",
		"res://assets/ui/pixel/slider_grabber_hover.png",
		"res://assets/ui/pixel/toggle_on.png",
		"res://assets/ui/pixel/toggle_off.png",
		"res://assets/ui/pixel/scroll_track.png",
		"res://assets/ui/pixel/scroll_grabber.png",
		"res://assets/ui/pixel/scroll_grabber_hover.png",
		"res://assets/ui/pixel/input_normal.png",
		"res://assets/ui/pixel/input_focus.png",
		"res://assets/ui/pixel/progress_bg.png",
		"res://assets/ui/pixel/progress_fill.png",
		"res://assets/ui/icons/icon_continue_arrow.png",
		"res://assets/ui/icons/icon_lock.png",
		"res://assets/ui/icons/icon_petal.png",
		"res://assets/ui/icons/icon_selector.png",
		"res://assets/ui/icons/icon_star.png",
	]
	var missing_ui: Array[String] = []
	for p in ui_assets:
		if not ResourceLoader.exists(p) or load(p) == null:
			missing_ui.append(p)
	_assert(missing_ui.is_empty(), "All 29 pixel-art UI component library textures exist and load cleanly (missing: %s)" % str(missing_ui))

	var t := VNTheme.create_theme()
	_assert(t.get_stylebox("panel", "PanelContainer") is StyleBoxTexture, "PanelContainer uses 9-slice pixel StyleBoxTexture")
	_assert(t.get_stylebox("normal", "Button") is StyleBoxTexture and t.get_stylebox("hover", "Button") is StyleBoxTexture, "Button normal & hover use 9-slice pixel StyleBoxTexture")
	_assert(t.get_icon("checked", "CheckButton") != null and t.get_icon("grabber", "HSlider") != null, "Pixel toggles & sliders registered in VNTheme")

	# 4. Instantiate All 5 Redesigned Screens & Verify Crisp Pixel Filtering
	var sm := root.get_node("StoryManager")
	var gm := root.get_node("GalleryManager")
	var audio := root.get_node("AudioManager")
	var meta_backup: Dictionary = gm.serialize()
	gm.deserialize({})

	# A. Main Menu
	var mm_scene := (load("res://scenes/main_menu/main_menu.tscn") as PackedScene).instantiate()
	root.add_child(mm_scene)
	await process_frame
	var logo_node := mm_scene.get_node_or_null("%LogoTexture") as TextureRect
	_assert(logo_node != null and logo_node.texture != null and logo_node.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "Main Menu renders original pixel-art logo with NEAREST filtering")
	mm_scene.queue_free()
	await process_frame

	# B. Dialogue Scene
	sm.start_new_game("Aiman Hakimi", "prologue_01")
	var dlg_scene := (load("res://scenes/dialogue/dialogue_scene.tscn") as PackedScene).instantiate()
	root.add_child(dlg_scene)
	await process_frame
	var dlg_panel := dlg_scene.get_node_or_null("DialogueDock/VBox/DialoguePanel") as PanelContainer
	_assert(dlg_panel != null and dlg_panel.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "Dialogue box uses crisp pixel-art 9-slice frame with NEAREST filtering")
	_assert(dlg_scene.bg_texture_a.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "Background artwork preserves smooth LINEAR filtering alongside pixel UI")
	dlg_scene.queue_free()
	await process_frame

	# C. Save & Load Overlay
	var sl_scene := (load("res://scenes/save_load/save_load_overlay.tscn") as PackedScene).instantiate()
	root.add_child(sl_scene)
	await process_frame
	_assert(sl_scene.slots_grid.get_child_count() >= 12, "Redesigned Save & Load overlay instantiates all save slot cards cleanly")
	sl_scene.queue_free()
	await process_frame

	# D. Gallery Overlay
	var gal_scene := (load("res://scenes/gallery/gallery_overlay.tscn") as PackedScene).instantiate()
	root.add_child(gal_scene)
	await process_frame
	_assert(gal_scene.cg_grid.get_child_count() == 28, "Redesigned Gallery overlay renders all 28 CG cards cleanly")
	gal_scene._on_close_pressed()
	await process_frame

	# E. Settings Overlay
	var set_scene := (load("res://scenes/settings/settings_overlay.tscn") as PackedScene).instantiate()
	root.add_child(set_scene)
	await process_frame
	_assert(set_scene.resolution_option != null and set_scene.resolution_option.item_count == 3, "Redesigned Settings overlay provides PC Window Resolution selector & pixel controls")
	set_scene.queue_free()
	await process_frame

	gm.deserialize(meta_backup)
	audio.stop_all(0.05)

	print("PHASE_16_TEST_SUMMARY passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

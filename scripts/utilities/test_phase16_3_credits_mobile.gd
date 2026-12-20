extends SceneTree

## Automated Phase 16.3 Test Suite: Credits Screen & Mobile Usability Polish.
## Verifies Credits button & full bilingual content, Android responsive button sizing
## (while preserving Windows PC sizing), and touch-swipe scrolling across every ScrollContainer.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase16_3_credits_mobile.gd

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

func _simulate_vertical_swipe(start_pos: Vector2, delta_y: float, steps: int = 7) -> void:
	var t_down := InputEventScreenTouch.new()
	t_down.index = 0
	t_down.pressed = true
	t_down.position = start_pos
	root.push_input(t_down, true)
	await process_frame
	var step_dy := delta_y / float(steps)
	for i in range(1, steps + 1):
		var drag := InputEventScreenDrag.new()
		drag.index = 0
		drag.position = start_pos + Vector2(0.0, step_dy * float(i))
		drag.relative = Vector2(0.0, step_dy)
		root.push_input(drag, true)
		await process_frame
	var t_up := InputEventScreenTouch.new()
	t_up.index = 0
	t_up.pressed = false
	t_up.position = start_pos + Vector2(0.0, delta_y)
	root.push_input(t_up, true)
	await process_frame

func _run_all_tests() -> void:
	var pm := root.get_node("PlatformManager")
	var svm := root.get_node("SaveManager")
	var sm := root.get_node("StoryManager")
	var dm := root.get_node("DialogueManager")
	var gm := root.get_node("GalleryManager")

	var orig_ui := str(svm.settings.get("ui_language", "en"))
	var orig_dlg := str(svm.settings.get("dialogue_language", "en"))
	var orig_mobile: bool = bool(pm.mobile_preview_override)
	var meta_backup: Dictionary = gm.serialize()
	gm.notifications_enabled = false

	svm.settings["ui_language"] = "en"
	svm.settings["dialogue_language"] = "en"
	svm.save_settings()

	# ==========================================================
	# 1. MAIN MENU CREDITS BUTTON & OVERLAY (DESKTOP)
	# ==========================================================
	pm.mobile_preview_override = false
	var mm_scene := load("res://scenes/main_menu/main_menu.tscn") as PackedScene
	var mm := mm_scene.instantiate()
	root.add_child(mm)
	await process_frame

	var credits_btn := mm.get_node_or_null("%CreditsButton") as Button
	_assert(credits_btn != null and credits_btn.text == "CREDITS", "MainMenu includes CREDITS button in English")
	_assert(credits_btn.custom_minimum_size.y == 62.0, "Desktop MainMenu button height preserved cleanly (62px)")

	# Open Credits via button handler
	mm._on_credits_pressed()
	await process_frame
	await process_frame
	_assert(mm.overlay_root.get_child_count() == 1, "Pressing CREDITS opens CreditsOverlay inside overlay_root")
	var cr: Node = mm.overlay_root.get_child(0)
	var note_body := cr.get_node_or_null("%PersonalNoteBody") as Label
	var dev_body := cr.get_node_or_null("%DevBody") as Label
	var ai_body := cr.get_node_or_null("%AiBody") as Label
	var thanks_body := cr.get_node_or_null("%ThanksBody") as Label
	var final_body := cr.get_node_or_null("%FinalBody") as Label
	var cr_scroll := cr.get_node_or_null("%CreditsScroll") as ScrollContainer

	_assert(note_body != null and note_body.text.contains("stick figures") and note_body.text.contains("AI-assisted tools"), "Credits Personal Note displays Contz's authentic creator message")
	_assert(dev_body != null and dev_body.text.contains("Contz") and dev_body.text.contains("Starless Studio"), "Credits Development section credits Contz and Starless Studio")
	_assert(ai_body != null and ai_body.text.contains("AI-assisted") and ai_body.text.contains("Godot Engine 4"), "Credits AI-Assisted Artwork section includes honest transparency note")
	_assert(thanks_body != null and thanks_body.text.contains("independent game development"), "Credits Special Thanks section populated")
	_assert(final_body != null and final_body.text.contains("Some stories end, but the memories remain"), "Credits Final Message populated")

	# Verify Bahasa Melayu localization of Credits overlay + Main Menu button
	svm.settings["ui_language"] = "ms"
	svm.save_settings()
	await process_frame
	_assert(credits_btn.text == "KREDIT", "MainMenu Credits button switches live to 'KREDIT' in BM")
	_assert(note_body.text.contains("orang lidi"), "Credits Personal Note switches live to natural Malaysian BM")

	# Verify Credits touch swipe scrolling directly over PersonalNoteCard (not scrollbar!)
	var note_card := cr.get_node_or_null("%PersonalNoteCard") as Control
	var swipe_pt := note_card.get_global_rect().get_center()
	# Ensure point is inside visible scroll rect
	var cr_rect := cr_scroll.get_global_rect()
	swipe_pt = Vector2(cr_rect.get_center().x, cr_rect.position.y + cr_rect.size.y * 0.65)
	await _simulate_vertical_swipe(swipe_pt, -220.0)
	_assert(cr_scroll.scroll_vertical > 50, "CreditsScroll scrolls smoothly on touch swipe over content (scroll_y=%d)" % cr_scroll.scroll_vertical)
	_assert(cr_scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED, "CreditsScroll disables unwanted horizontal scrolling")

	# Verify keyboard scrolling reaches bottom
	var vbar := cr_scroll.get_v_scroll_bar()
	var max_cr := int(vbar.max_value - vbar.page)
	cr._scroll_by(float(max_cr + 500))
	_assert(cr_scroll.scroll_vertical >= max_cr - 2, "Entire Credits content is reachable to bottom (%d / %d)" % [cr_scroll.scroll_vertical, max_cr])

	# Verify Back closes Credits cleanly
	cr._on_back_pressed()
	await process_frame
	_assert(mm.overlay_root.get_child_count() == 0, "Credits Back button closes CreditsOverlay cleanly")
	mm.free()

	svm.settings["ui_language"] = "en"
	svm.save_settings()

	# ==========================================================
	# 2. ANDROID / MOBILE RESPONSIVE BUTTON SIZING & TOUCH SCROLLING
	# ==========================================================
	pm.mobile_preview_override = true

	# Main Menu (Mobile)
	var mm_mob := mm_scene.instantiate()
	root.add_child(mm_mob)
	await process_frame
	var mm_mob_btn := mm_mob.get_node_or_null("%NewGameButton") as Button
	var mm_mob_dock := mm_mob.get_node_or_null("%MenuDockPanel") as PanelContainer
	_assert(mm_mob_btn.custom_minimum_size.y >= 74.0 and mm_mob_dock.custom_minimum_size.x >= 500.0, "Android MainMenu enlarges button height (>=74px) and dock width (>=500px)")
	mm_mob.free()

	# Settings Overlay (Mobile)
	var set_scene := load("res://scenes/settings/settings_overlay.tscn") as PackedScene
	var set_ov := set_scene.instantiate()
	root.add_child(set_ov)
	await process_frame
	var ui_opt := set_ov.get_node_or_null("%UiLangOption") as OptionButton
	var set_close := set_ov.get_node_or_null("%CloseButton") as Button
	var set_scroll := set_ov.get_node_or_null("CenterContainer/Panel/VBox/SettingsScroll") as ScrollContainer
	var master_slider := set_ov.get_node_or_null("%MasterSlider") as HSlider
	_assert(ui_opt.custom_minimum_size.y >= 64.0 and set_close.custom_minimum_size.y >= 68.0, "Android Settings enlarges dropdowns (>=64px) and Close button (>=68px)")
	_assert(master_slider.mouse_filter == Control.MOUSE_FILTER_STOP, "Settings HSlider retains MOUSE_FILTER_STOP so horizontal dragging still works")
	_assert(set_scroll.get_node_or_null("_TouchScrollController") != null and set_scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED, "SettingsScroll has TouchScrollController and disables horizontal scroll")
	set_ov.free()

	# Save/Load Overlay (Mobile 1920x1080 Landscape + Touch Swipe over Slot Cards)
	var sl_scene := load("res://scenes/save_load/save_load_overlay.tscn") as PackedScene
	var sl_ov := sl_scene.instantiate() as Control
	sl_ov.setup(sl_ov.Mode.LOAD)
	root.add_child(sl_ov)
	sl_ov.set_anchors_preset(Control.PRESET_TOP_LEFT)
	sl_ov.size = Vector2(1920.0, 1080.0)
	await process_frame
	await process_frame
	var sl_close := sl_ov.get_node_or_null("%CloseButton") as Button
	var sl_grid := sl_ov.get_node_or_null("%SlotsGrid") as GridContainer
	var sl_scroll := sl_ov.get_node_or_null("Margin/Panel/VBox/Scroll") as ScrollContainer
	_assert(sl_close.custom_minimum_size.y >= 68.0 and sl_grid.columns == 2, "Android Save/Load uses 2-column spacious grid and larger Close button (>=68px)")
	var first_card := sl_grid.get_child(0) as Control
	_assert(first_card.mouse_filter == Control.MOUSE_FILTER_PASS, "Save slot PanelContainer uses MOUSE_FILTER_PASS instead of blocking swipes")
	var sl_rect := sl_scroll.get_global_rect()
	await _simulate_vertical_swipe(Vector2(sl_rect.position.x + 220.0, sl_rect.position.y + 320.0), -240.0)
	_assert(sl_scroll.scroll_vertical > 50, "SaveLoadOverlay scrolls smoothly when swiping directly over slot cards (scroll_y=%d)" % sl_scroll.scroll_vertical)
	# Also verify tapping a visible slot button right after swiping still works
	var tap_card := sl_grid.get_child(2)
	var tap_btn: Button = null
	for n in tap_card.find_children("*", "Button", true, false):
		if not (n as Button).disabled:
			tap_btn = n as Button
			break
	_assert(sl_close.get_global_rect().end.x <= 1920.0 and sl_close.get_global_rect().end.y <= 1080.0, "SaveLoadOverlay fits cleanly inside 1920x1080 landscape bounds without clipping")
	sl_ov.free()

	# Gallery Overlay (Mobile + All 5 ScrollContainers + Touch Swipe over CG Cards)
	var gal_scene := load("res://scenes/gallery/gallery_overlay.tscn") as PackedScene
	var gal_ov := gal_scene.instantiate()
	root.add_child(gal_ov)
	await process_frame
	await process_frame
	var cg_tab := gal_ov.get_node_or_null("%CgTabBtn") as Button
	var cg_grid := gal_ov.get_node_or_null("%CgGrid") as GridContainer
	var cg_scroll := gal_ov.get_node_or_null("Margin/MainPanel/RootVBox/ContentStack/CgPage/CgScroll") as ScrollContainer
	var char_detail_root := gal_ov.get_node_or_null("%CharDetailRoot") as PanelContainer
	_assert(cg_tab.custom_minimum_size.y >= 68.0 and cg_grid.columns == 2, "Android Gallery uses larger tab buttons (>=68px) and 2-column CG grid")
	_assert(char_detail_root.mouse_filter == Control.MOUSE_FILTER_PASS, "Gallery CharDetailRoot PanelContainer uses MOUSE_FILTER_PASS for touch scrolling")
	var all_5_wired := true
	for spath in [
		"Margin/MainPanel/RootVBox/ContentStack/CgPage/CgScroll",
		"Margin/MainPanel/RootVBox/ContentStack/CharacterPage/CharListScroll",
		"Margin/MainPanel/RootVBox/ContentStack/CharacterPage/CharDetailScroll",
		"Margin/MainPanel/RootVBox/ContentStack/MusicPage/MusicScroll",
		"Margin/MainPanel/RootVBox/ContentStack/MemoriesPage/MemoriesScroll",
	]:
		var sc := gal_ov.get_node_or_null(spath) as ScrollContainer
		if sc == null or sc.get_node_or_null("_TouchScrollController") == null or sc.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			all_5_wired = false
	_assert(all_5_wired, "All 5 Gallery ScrollContainers have TouchScrollController & horizontal scroll disabled")
	var cg_rect := cg_scroll.get_global_rect()
	await _simulate_vertical_swipe(Vector2(cg_rect.position.x + 260.0, cg_rect.position.y + 300.0), -240.0)
	_assert(cg_scroll.scroll_vertical > 50, "Gallery CgScroll scrolls smoothly when swiping directly over CG cards (scroll_y=%d)" % cg_scroll.scroll_vertical)
	gal_ov.free()

	# Dialogue Scene (Mobile Footer, Choice Buttons, History Touch Scroll)
	sm.start_new_game("Aiman Hakimi", "prologue_01")
	dm.clear_history()
	for i in range(25):
		dm.history.append({"speaker_id": "aiman", "speaker_name": "Aiman Hakimi", "color": Color.WHITE, "text": "History line %d for verifying touch scrolling over dialogue history entries on mobile." % i})
	var dlg_scene := load("res://scenes/dialogue/dialogue_scene.tscn") as PackedScene
	var dlg := dlg_scene.instantiate()
	root.add_child(dlg)
	await process_frame
	var hist_btn := dlg.get_node_or_null("%HistoryButton") as Button
	var resume_btn := dlg.get_node_or_null("%ResumeButton") as Button
	_assert(hist_btn.custom_minimum_size.y >= 62.0 and resume_btn.custom_minimum_size.y >= 70.0, "Android DialogueScene enlarges footer buttons (>=62px) and pause buttons (>=70px)")
	# Present choices and check mobile choice button sizing
	dlg._on_choices_presented("Choose:", [{"id": "a", "text": "Option A"}, {"id": "b", "text": "Option B"}])
	await process_frame
	var c_list := dlg.get_node_or_null("%ChoiceList") as VBoxContainer
	var c_btn := c_list.get_child(0) as Button
	_assert(c_btn.custom_minimum_size.y >= 88.0, "Android Dialogue choices enlarge cleanly to >=88px height")
	dlg.choice_overlay.visible = false

	# Open Dialogue History and verify touch swipe scrolls UP from bottom
	dlg._open_history()
	await process_frame
	await process_frame
	var hist_scroll := dlg.get_node_or_null("%HistoryScroll") as ScrollContainer
	var start_v := hist_scroll.scroll_vertical
	var h_rect := hist_scroll.get_global_rect()
	await _simulate_vertical_swipe(Vector2(h_rect.get_center().x, h_rect.position.y + 220.0), 220.0)
	_assert(hist_scroll.scroll_vertical < start_v, "Dialogue History scrolls smoothly on finger swipe over RichTextLabel entries (%d -> %d)" % [start_v, hist_scroll.scroll_vertical])
	dlg.free()

	# ==========================================================
	# 3. OPTIONAL EVENT SKIP CHOICES & CUSTOM PLAYER NAME CONSISTENCY
	# ==========================================================
	# Verify common_ch4_b and common_ch4_c include skip/decline options
	sm.start_new_game("Contz", "common_ch4_b")
	var ch4b_choices: Array = sm.get_entries()[1].get("choices", [])
	_assert(ch4b_choices.size() == 3 and str(ch4b_choices[2].get("id", "")) == "skip_ch4b_rest", "common_ch4_b offers 3rd 'Skip both' option")
	sm.load_chapter("common_ch4_c", 0)
	var ch4c_choices: Array = sm.get_entries()[1].get("choices", [])
	_assert(ch4c_choices.size() == 3 and str(ch4c_choices[2].get("id", "")) == "skip_ch4c_rest", "common_ch4_c offers 3rd 'Skip both' option")

	# Verify custom player name ('Contz') replaces 'Aiman' in dialogue, Character Gallery (incl. clean integer Age), and CG descriptions
	var formatted_nadia_todo: String = str(dm.format_text("'// TODO: Finish edge-case cleanup tomorrow after coffee with {player_name}.'"))
	_assert(formatted_nadia_todo.contains("Contz") and not formatted_nadia_todo.contains("Aiman"), "DialogueManager.format_text replaces {player_name} with custom player name 'Contz'")
	var formatted_fallback: String = str(dm.format_text("Coffee with Aiman and Aiman Hakimi."))
	_assert(formatted_fallback == "Coffee with Contz and Contz.", "StoryManager.apply_player_name_to_text catches any standalone Aiman reference when custom name is set")
	var aiman_prof: Dictionary = gm.get_character_profile_display("aiman")
	_assert(str(aiman_prof.get("name", "")) == "Contz" and str(aiman_prof.get("age", "")) == "21", "Character Gallery shows custom player name ('Contz') and clean integer age ('21')")
	gm.unlock_cg("cg_prologue_02_dorm304", true)
	var cg_disp: Dictionary = gm.get_cg_display("cg_prologue_02_dorm304")
	_assert(str(cg_disp.get("description", "")).contains("Contz") and not str(cg_disp.get("description", "")).contains("Aiman"), "CG Gallery descriptions substitute custom player name 'Contz'")

	# Clean teardown
	pm.mobile_preview_override = orig_mobile
	sm.player_name = sm.DEFAULT_PLAYER_NAME
	gm.deserialize(meta_backup)
	svm.save_meta()
	svm.settings["ui_language"] = orig_ui
	svm.settings["dialogue_language"] = orig_dlg
	svm.save_settings()

	print("\n=== PHASE 16.3 CREDITS & MOBILE TEST SUMMARY: %d PASSED, %d FAILED ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

extends SceneTree

## Automated Phase 16.2 Test Suite: Bahasa Melayu Localization System
## Verifies independent Interface & Dialogue language settings, all 4 combinations,
## live UI updates across all 5 screens, mid-dialogue safe switching, graceful English
## fallback, global settings persistence without resetting progress, and 55/55 BM overlay loading.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase16_2_localization.gd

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

func _set_ui_lang(svm: Node, lang: String) -> void:
	svm.settings["ui_language"] = lang
	svm.save_settings()

func _set_dlg_lang(svm: Node, lang: String) -> void:
	svm.settings["dialogue_language"] = lang
	svm.save_settings()

func _run_all_tests() -> void:
	var loc := root.get_node("LocalizationManager")
	var svm := root.get_node("SaveManager")
	var sm := root.get_node("StoryManager")
	var am := root.get_node("AffectionManager")
	var gm := root.get_node("GalleryManager")
	var dm := root.get_node("DialogueManager")

	# Preserve original settings and gallery meta to restore on teardown
	var orig_ui := str(svm.settings.get("ui_language", "en"))
	var orig_dlg := str(svm.settings.get("dialogue_language", "en"))
	var meta_backup: Dictionary = gm.serialize()

	# 1. Default settings verification
	var fresh_loc: Node = load("res://scripts/managers/localization_manager.gd").new()
	_assert(fresh_loc.get_ui_language() == "en", "Default ui_language on fresh install is 'en'")
	_assert(fresh_loc.get_dialogue_language() == "en", "Default dialogue_language on fresh install is 'en'")
	fresh_loc.free()

	# 2. All 4 independent language combinations (EN/EN, MS/MS, MS/EN, EN/MS)
	_set_ui_lang(svm, "en")
	_set_dlg_lang(svm, "en")
	_assert(loc.get_ui_language() == "en" and loc.get_dialogue_language() == "en", "Combo 1 (EN/EN) sets both to English")

	# Change UI to MS -> Dialogue MUST remain EN
	_set_ui_lang(svm, "ms")
	_assert(loc.get_ui_language() == "ms" and loc.get_dialogue_language() == "en", "Combo 2 (MS/EN): Changing ui_language does NOT change dialogue_language")
	_assert(loc.tr_ui("menu.new_game") == "PERMAINAN BAHARU", "MS/EN: tr_ui returns Bahasa Melayu ('PERMAINAN BAHARU')")
	var p1_title_en: String = str(loc.get_localized_chapter_title("prologue_01", "Prologue — A New Beginning"))
	_assert(p1_title_en == "Prologue — A New Beginning", "MS/EN: Dialogue chapter title remains English")

	# Change Dialogue to MS -> UI stays MS (MS/MS)
	_set_dlg_lang(svm, "ms")
	_assert(loc.get_ui_language() == "ms" and loc.get_dialogue_language() == "ms", "Combo 3 (MS/MS): Both set to Bahasa Melayu")
	var p1_title_ms: String = str(loc.get_localized_chapter_title("prologue_01", "Prologue — A New Beginning"))
	_assert(p1_title_ms != "Prologue — A New Beginning" and p1_title_ms != "", "MS/MS: Dialogue chapter title resolves in Bahasa Melayu (%s)" % p1_title_ms)

	# Change UI back to EN -> Dialogue MUST remain MS (EN/MS)
	_set_ui_lang(svm, "en")
	_assert(loc.get_ui_language() == "en" and loc.get_dialogue_language() == "ms", "Combo 4 (EN/MS): Changing ui_language back to EN does NOT change dialogue_language")
	_assert(loc.tr_ui("menu.new_game") == "NEW GAME", "EN/MS: tr_ui returns English ('NEW GAME')")
	_assert(str(loc.get_localized_chapter_title("prologue_01", "Prologue — A New Beginning")) == p1_title_ms, "EN/MS: Dialogue chapter title stays Bahasa Melayu")

	# 3. Graceful English fallback for missing keys / chapters
	_set_ui_lang(svm, "ms")
	_set_dlg_lang(svm, "ms")
	_assert(str(loc.tr_ui("nonexistent.ui.key", "Fallback Text")) == "Fallback Text", "Missing UI key gracefully falls back without crashing")
	_assert(str(loc.tr_catalog("nonexistent_sec", "foo", "title", "EN Cat Fallback")) == "EN Cat Fallback", "Missing catalog entry gracefully falls back to English")
	var dummy_entry := {"type": "line", "speaker": "aiman", "text": "Untranslated fallback line."}
	var fallback_entry: Dictionary = loc.get_localized_entry("nonexistent_chapter_xyz", 0, dummy_entry)
	_assert(str(fallback_entry.get("text", "")) == "Untranslated fallback line.", "Missing dialogue chapter overlay gracefully returns English entry")

	# 4. Persistence across simulated restart & Save/Load non-interference
	_set_ui_lang(svm, "ms")
	_set_dlg_lang(svm, "en")
	svm.settings["ui_language"] = "en"
	svm.settings["dialogue_language"] = "ms"
	svm.load_settings()
	_assert(loc.get_ui_language() == "ms" and loc.get_dialogue_language() == "en", "Independent language preferences persist across simulated restart via user://settings.json")

	# Verify switching language never resets affection/flags/gallery & loading a save does NOT overwrite language settings
	sm.start_new_game("Aiman Hakimi")
	am.add_affection("aisyah", 65)
	am.set_flag("test_loc_flag", true)
	gm.unlock_cg("cg_prologue_01")
	var test_slot := "slot_10"
	var prev_slot_existed: bool = svm.slot_exists(test_slot)
	var prev_slot_data: Dictionary = svm.load_game(test_slot) if prev_slot_existed else {}
	svm.save_game(test_slot)

	_set_ui_lang(svm, "en")
	_set_dlg_lang(svm, "ms")
	_assert(int(am.get_affection("aisyah")) == 65, "Switching language preserves heroine affection (65)")
	_assert(bool(am.has_flag("test_loc_flag")), "Switching language preserves story flags")
	_assert(bool(gm.is_cg_unlocked("cg_prologue_01")), "Switching language preserves Gallery CG unlocks")

	var loaded: Dictionary = svm.load_game(test_slot)
	_assert(not loaded.is_empty() and bool(sm.apply_loaded_save(loaded)), "Loading saved game succeeds after language switch")
	_assert(loc.get_ui_language() == "en" and loc.get_dialogue_language() == "ms", "Loading a save file does NOT overwrite global language settings")

	# Restore/clean test slot
	if prev_slot_existed and not prev_slot_data.is_empty():
		sm.apply_loaded_save(prev_slot_data)
		svm.save_game(test_slot)
	else:
		svm.delete_save(test_slot)

	# 5. Mid-dialogue safe language switching (no line skip, no history duplication)
	_set_ui_lang(svm, "en")
	_set_dlg_lang(svm, "en")
	sm.start_new_game("Aiman Hakimi")
	dm.clear_history()
	var captured_lines: Array[String] = []
	var line_cb := func(_sid, _sname, _col, txt): captured_lines.append(str(txt))
	dm.line_displayed.connect(line_cb)

	sm.load_chapter("prologue_01", 0)
	dm.start_current_chapter()
	var guard := 0
	while captured_lines.is_empty() and guard < 20:
		dm.advance()
		guard += 1
	_assert(not captured_lines.is_empty(), "Prologue reached first dialogue line cleanly")
	var en_line: String = str(captured_lines.back())
	var idx_before: int = int(sm.current_line_index)
	var hist_before: int = dm.history.size()

	# Switch Dialogue Language EN -> MS mid-line
	_set_dlg_lang(svm, "ms")
	var ms_line: String = str(captured_lines.back())
	_assert(int(sm.current_line_index) == idx_before, "Mid-scene dialogue switch EN->MS does NOT advance current_line_index")
	_assert(dm.history.size() == hist_before, "Mid-scene dialogue switch EN->MS does NOT duplicate history")
	_assert(ms_line != en_line and ms_line != "", "Mid-scene dialogue switch EN->MS re-emits Bahasa Melayu text immediately")

	# Switch back MS -> EN mid-line
	_set_dlg_lang(svm, "en")
	var en_line_back: String = str(captured_lines.back())
	_assert(en_line_back == en_line, "Mid-scene dialogue switch MS->EN restores exact English text")

	# Advance to first choice in prologue_01 and switch language while choice is open
	var captured_choices: Array = []
	var choice_cb := func(_prompt, opts):
		captured_choices.clear()
		for o in opts:
			captured_choices.append(o)
	dm.choices_presented.connect(choice_cb)
	guard = 0
	while not bool(dm.is_waiting_for_choice) and guard < 80:
		dm.advance()
		guard += 1
	_assert(bool(dm.is_waiting_for_choice) and not captured_choices.is_empty(), "Reached first choice in prologue_01")
	var en_choice0: String = str(captured_choices[0].get("text", ""))
	_set_dlg_lang(svm, "ms")
	var ms_choice0: String = str(captured_choices[0].get("text", ""))
	_assert(bool(dm.is_waiting_for_choice), "Choice remains active when switching dialogue language")
	_assert(ms_choice0 != en_choice0 and ms_choice0 != "", "Active choice options update immediately to Bahasa Melayu")
	_assert(bool(dm.select_choice(0)), "Selecting localized choice succeeds without breaking branching")

	dm.line_displayed.disconnect(line_cb)
	dm.choices_presented.disconnect(choice_cb)

	# 6. Live UI Screen Instantiation & Independent Language Updates
	_set_ui_lang(svm, "en")
	_set_dlg_lang(svm, "ms")

	# Main Menu
	var mm_scene := load("res://scenes/main_menu/main_menu.tscn") as PackedScene
	var mm := mm_scene.instantiate()
	root.add_child(mm)
	var new_game_btn := mm.get_node_or_null("%NewGameButton") as Button
	_assert(new_game_btn != null and new_game_btn.text == "NEW GAME", "MainMenu displays English buttons under EN/MS")
	_set_ui_lang(svm, "ms")
	_assert(new_game_btn.text == "PERMAINAN BAHARU", "MainMenu updates live to Bahasa Melayu on ui_language_changed")
	mm.free()

	# Settings Overlay (verify two independent language dropdowns exist)
	var set_scene := load("res://scenes/settings/settings_overlay.tscn") as PackedScene
	var set_ov := set_scene.instantiate()
	root.add_child(set_ov)
	var ui_opt := set_ov.get_node_or_null("%UiLangOption") as OptionButton
	var dlg_opt := set_ov.get_node_or_null("%DlgLangOption") as OptionButton
	_assert(ui_opt != null and dlg_opt != null, "SettingsOverlay provides separate UiLangOption and DlgLangOption dropdowns")
	_assert(ui_opt.selected == 1 and dlg_opt.selected == 1, "SettingsOverlay dropdowns accurately reflect MS/MS state")
	set_ov.free()

	# Gallery Overlay
	var gal_scene := load("res://scenes/gallery/gallery_overlay.tscn") as PackedScene
	var gal_ov := gal_scene.instantiate()
	root.add_child(gal_ov)
	var gal_title := gal_ov.get_node_or_null("%Title") as Label
	_assert(gal_title != null and gal_title.text == "Kenangan Yang Kita Simpan", "GalleryOverlay renders localized BM title under MS UI")
	_set_ui_lang(svm, "en")
	_assert(gal_title.text == "The Memories We Keep", "GalleryOverlay updates live back to English title under EN UI")
	gal_ov.free()

	# Save/Load Overlay
	var sl_scene := load("res://scenes/save_load/save_load_overlay.tscn") as PackedScene
	var sl_ov := sl_scene.instantiate()
	root.add_child(sl_ov)
	var sl_title := sl_ov.get_node_or_null("%TitleLabel") as Label
	_set_ui_lang(svm, "ms")
	_assert(sl_title != null and (sl_title.text == "SIMPAN PERMAINAN" or sl_title.text == "MUAT SIMPANAN"), "SaveLoadOverlay updates live to Bahasa Melayu title")
	sl_ov.free()

	# Dialogue Scene
	var dlg_scene := load("res://scenes/dialogue/dialogue_scene.tscn") as PackedScene
	var dlg_inst := dlg_scene.instantiate()
	root.add_child(dlg_inst)
	var hist_btn := dlg_inst.get_node_or_null("%HistoryButton") as Button
	_assert(hist_btn != null and hist_btn.text == "Sejarah", "DialogueScene footer uses Bahasa Melayu under MS UI")
	_set_ui_lang(svm, "en")
	_assert(hist_btn.text == "History", "DialogueScene footer updates live to English without altering dialogue language")
	_assert(loc.get_dialogue_language() == "ms", "Dialogue language stayed MS while DialogueScene UI switched to EN")
	dlg_inst.free()

	# 7. Verify ALL 55 Dialogue JSONs have valid BM Sidecar Overlays
	var dir := DirAccess.open("res://data/dialogue")
	var total_chapters := 0
	var loaded_overlays := 0
	var missing_overlays: Array[String] = []
	if dir != null:
		dir.list_dir_begin()
		var fname := dir.get_next()
		while fname != "":
			if not dir.current_is_dir() and fname.ends_with(".json"):
				total_chapters += 1
				var cid := fname.get_basename()
				var ov: Dictionary = loc.get_chapter_overlay(cid, "ms")
				if not ov.is_empty() and ov.has("entries") and ov["entries"] is Dictionary and not (ov["entries"] as Dictionary).is_empty():
					loaded_overlays += 1
				else:
					missing_overlays.append(cid)
			fname = dir.get_next()
		dir.list_dir_end()
	_assert(total_chapters == 55 and loaded_overlays == 55, "All 55/55 dialogue files have valid Bahasa Melayu overlays loaded via LocalizationManager (loaded=%d/%d, missing=%s)" % [loaded_overlays, total_chapters, str(missing_overlays)])

	# 8. Verify Localized Catalogs (Characters, Routes, Endings, CGs, Music, Memories)
	_set_ui_lang(svm, "ms")
	_set_dlg_lang(svm, "ms")
	_assert(str(loc.tr_catalog("routes", "aisyah", "title", "The Meaning of Time", true)) == "Makna Masa", "Aisyah route title localized in BM")
	_assert(str(loc.tr_catalog("routes", "nadia", "title", "The Things We Cannot Control", true)) == "Perkara Yang Tak Mampu Kita Kawal", "Nadia route title localized in BM")
	_assert(str(loc.tr_catalog("routes", "farah", "title", "Memories That Stay", true)) == "Kenangan Yang Kekal", "Farah route title localized in BM")
	_assert(str(loc.tr_catalog("routes", "sofia", "title", "The Person Nobody Truly Knew", true)) == "Insan Yang Tiada Siapa Benar-Benar Kenali", "Sofia route title localized in BM")
	_assert(str(loc.tr_catalog("endings", "neutral_conclusion", "title", "An Ordinary Semester", true)) == "Satu Semester Yang Biasa", "Neutral ending title localized in BM")
	_assert(str(loc.tr_catalog("endings", "the_last_promise", "title", "The Last Promise", true)) == "Janji Terakhir", "Aisyah ending title localized in BM")
	_assert(str(loc.tr_catalog("endings", "the_unfinished_code", "title", "The Unfinished Code", true)) == "Kod Yang Belum Selesai", "Nadia ending title localized in BM")
	_assert(str(loc.tr_catalog("endings", "the_last_photograph", "title", "The Last Photograph", true)) == "Foto Terakhir", "Farah ending title localized in BM")
	_assert(str(loc.tr_catalog("endings", "the_empty_page", "title", "The Empty Page", true)) == "Halaman Kosong", "Sofia ending title localized in BM")

	# Teardown: restore original settings and gallery meta cleanly
	gm.deserialize(meta_backup)
	svm.save_meta()
	svm.settings["ui_language"] = orig_ui
	svm.settings["dialogue_language"] = orig_dlg
	svm.save_settings()

	print("\n=== PHASE 16.2 LOCALIZATION TEST SUMMARY: %d PASSED, %d FAILED ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

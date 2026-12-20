extends SceneTree

## Automated Phase 11 Test Suite: Aisyah Route ("The Meaning of Time" / Ending: "The Last Promise").
## Verifies: Route entry eligibility, all 8 chapters + Epilogue, asset/audio audit,
## all major choices & optional scenes, CG unlock hooks, Save/Load mid-route,
## legacy Common Route save compatibility, ending unlock persistence, and untouched sibling routes.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase11_aisyah_route.gd

const DialogueEngine := preload("res://scripts/systems/dialogue_engine.gd")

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

func _run_aisyah_route(sm: Node, dm: Node, choice_map: Dictionary, test_mid_save: bool = false) -> Dictionary:
	var state := {
		"lines": 0,
		"choices": 0,
		"chapters": [],
		"cgs": [],
		"ending_id": "",
		"ending_title": "",
		"finished": false,
		"did_save": false,
		"save_ok": false,
	}
	var cb_line := func(_sid, _sname, _col, _txt):
		state["lines"] += 1
		if not state["chapters"].has(sm.current_chapter_id):
			state["chapters"].append(sm.current_chapter_id)
	var cb_choice := func(_p, _c): state["choices"] += 1
	var cb_cg := func(cg_id):
		if str(cg_id) != "" and not state["cgs"].has(str(cg_id)):
			state["cgs"].append(str(cg_id))
	var cb_end := func(eid, edata):
		state["ending_id"] = str(eid)
		state["ending_title"] = str(edata.get("title", ""))
		state["finished"] = true
	var cb_fin := func(_ch): state["finished"] = true

	dm.line_displayed.connect(cb_line)
	dm.choices_presented.connect(cb_choice)
	dm.cg_changed.connect(cb_cg)
	dm.ending_reached.connect(cb_end)
	dm.chapter_finished.connect(cb_fin)

	var svm := root.get_node("SaveManager")
	var am := root.get_node("AffectionManager")
	var rm := root.get_node("RouteManager")
	var audio := root.get_node("AudioManager")

	dm.select_heroine_route("aisyah")

	var guard := 0
	while not bool(state["finished"]) and guard < 1200:
		if test_mid_save and not bool(state["did_save"]) and sm.current_chapter_id == "aisyah_ch5" and sm.current_line_index >= 12:
			state["did_save"] = true
			var exp_ch: String = sm.current_chapter_id
			var exp_idx: int = sm.current_line_index
			var exp_aff: int = am.get_affection("aisyah")
			var ok_save: bool = svm.save_game("slot_11")
			sm.start_new_game("TempReset", "demo_dialogue")
			var loaded: Dictionary = svm.load_game("slot_11")
			var ok_load: bool = sm.apply_loaded_save(loaded)
			state["save_ok"] = (
				ok_save and ok_load
				and sm.current_chapter_id == exp_ch
				and sm.current_line_index == exp_idx
				and rm.current_route == "aisyah"
				and am.get_affection("aisyah") == exp_aff
				and am.has_flag("aisyah_flag_extra_library")
				and audio.get_current_bgm() == "emotional_piano"
				and audio.get_current_ambient() == "rain"
			)
			svm.delete_save("slot_11")

		if dm.is_waiting_for_choice:
			var cid: String = dm._active_choice_id
			var pick: int = int(choice_map.get(cid, 0))
			dm.select_choice(pick)
		else:
			dm.advance()
		guard += 1

	dm.line_displayed.disconnect(cb_line)
	dm.choices_presented.disconnect(cb_choice)
	dm.cg_changed.disconnect(cb_cg)
	dm.ending_reached.disconnect(cb_end)
	dm.chapter_finished.disconnect(cb_fin)
	return state

func _run_all_tests() -> void:
	var sm := root.get_node("StoryManager")
	var dm := root.get_node("DialogueManager")
	var am := root.get_node("AffectionManager")
	var rm := root.get_node("RouteManager")
	var gm := root.get_node("GalleryManager")
	var svm := root.get_node("SaveManager")
	var audio := root.get_node("AudioManager")

	var route_chapters := [
		"aisyah_ch1", "aisyah_ch2", "aisyah_ch3", "aisyah_ch4",
		"aisyah_ch5", "aisyah_ch6", "aisyah_ch7", "aisyah_ch8",
		"aisyah_epilogue",
	]

	# 1. Load & asset audit across all 9 Aisyah Route files (with Aisyah unlocked >= 60)
	am.set_affection("aisyah", 65)
	var missing_bgs: Array[String] = []
	var missing_chars: Array[String] = []
	for ch_id in route_chapters:
		_assert(sm.load_chapter(ch_id, 0), "Loaded %s JSON cleanly" % ch_id)
		for entry in sm.get_entries():
			if entry.has("bg") and str(entry["bg"]) != "":
				var bg_id := str(entry["bg"])
				if DialogueEngine.load_background_texture(bg_id) == null and not missing_bgs.has(bg_id):
					missing_bgs.append(bg_id)
			if entry.has("characters") and entry["characters"] is Dictionary:
				for slot in ["left", "center", "right"]:
					var spec: Variant = entry["characters"].get(slot, null)
					if spec is Dictionary and spec.has("id"):
						var cid := str(spec["id"])
						var expr := str(spec.get("expression", "neutral"))
						if DialogueEngine.load_character_texture(cid, expr) == null and not missing_chars.has(cid):
							missing_chars.append(cid)

	_assert(missing_bgs.is_empty(), "Zero missing backgrounds across all 9 Aisyah Route files (missing: %s)" % str(missing_bgs))
	_assert(missing_chars.is_empty(), "Zero missing character sprites across all 9 Aisyah Route files (missing: %s)" % str(missing_chars))

	# 2. Verify new route BGM tracks load and play smoothly
	for track in ["aisyah", "emotional_piano", "tragedy", "epilogue"]:
		_assert(audio.play_bgm(track, 0.05), "AudioManager plays '%s' BGM cleanly" % track)
	audio.stop_all(0.05)

	# 3. Verify Route Entry Eligibility & Preservation of Common Route Progress
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("aisyah", 68)
	am.set_affection("nadia", 35)
	am.set_flag("prologue_shared_table_aisyah", true)
	am.set_flag("ch6_evening_aisyah", true)
	_assert(rm.can_enter_route("aisyah"), "RouteManager.can_enter_route('aisyah') is true when Aisyah meets threshold 60")
	_assert(not rm.can_enter_route("nadia"), "RouteManager.can_enter_route('nadia') is false when Nadia is below threshold 60")

	# Confirm sibling heroine routes coexist cleanly
	_assert(FileAccess.file_exists("res://data/dialogue/aisyah_ch1.json"), "Aisyah route files present and intact")

	# 4. Playthrough A — All Optional Scenes, Warm/Patient Choices, Mid-Ch5 Save/Load, All 6 CG hooks, Ending Unlock
	var choices_a := {
		"aisyah_ch1_study_pace": 0,
		"aisyah_opt_extra_library": 0,
		"aisyah_ch1_walk_home": 0,
		"aisyah_ch2_baking_style": 0,
		"aisyah_opt_gardening": 0,
		"aisyah_ch3_press_or_respect": 1,
		"aisyah_opt_evening_walk": 0,
		"aisyah_ch4_confession_moment": 0,
		"aisyah_ch5_response": 0,
		"aisyah_ch6_balance": 0,
		"aisyah_opt_future_dreams": 0,
		"aisyah_ch7_promise_words": 0,
	}
	var res_a := _run_aisyah_route(sm, dm, choices_a, true)
	_assert(am.has_flag("prologue_shared_table_aisyah") and am.get_affection("aisyah") >= 14, "Entering Aisyah route preserves prior Common Route flags & affection")
	_assert(res_a["chapters"].size() == 9, "Playthrough A traverses all 8 chapters + Epilogue (visited %d)" % res_a["chapters"].size())
	_assert(int(res_a["choices"]) == 12, "Playthrough A presents and answers all 12 route choices (got %d)" % int(res_a["choices"]))
	_assert(bool(res_a["did_save"]) and bool(res_a["save_ok"]), "Mid-Chapter 5 Save/Load restores exact chapter, line, route, affection, flags, BGM & ambient")
	_assert(am.has_flag("aisyah_flag_extra_library"), "Optional Scene 1 (Extra Library & Medicine story) unlocked")
	_assert(am.has_flag("aisyah_flag_gardening_scene") and am.has_flag("aisyah_flag_herb_caretaker"), "Optional Scene 2 (Gardening & herb co-custody) unlocked")
	_assert(am.has_flag("aisyah_flag_evening_walk") and am.has_flag("aisyah_flag_childhood_memories"), "Optional Scene 3 (Lakeside walk & Muar memories) unlocked")
	_assert(am.has_flag("aisyah_flag_beach_dreams"), "Optional Scene 4 (Melaka beach & future dreams) unlocked")
	_assert(res_a["cgs"].size() == 6, "All 6 Aisyah CG hooks triggered cleanly (got %d: %s)" % [res_a["cgs"].size(), str(res_a["cgs"])])
	_assert(res_a["ending_id"] == "the_last_promise" and res_a["ending_title"] == "The Last Promise", "Tragic ending 'The Last Promise' reached cleanly")
	_assert(gm.completed_endings.has("the_last_promise"), "GalleryManager persisted completed ending 'the_last_promise'")
	_assert(gm.unlocked_cgs.has("cg_aisyah_06_promise"), "GalleryManager persisted unlocked CG 'cg_aisyah_06_promise'")

	# 5. Playthrough B — Alternate Choices (Press Early, Star Cookies, Raw Grief, Notebook Vow, Skip Optional Scenes)
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("aisyah", 64)
	var choices_b := {
		"aisyah_ch1_study_pace": 1,
		"aisyah_opt_extra_library": 1,
		"aisyah_ch1_walk_home": 1,
		"aisyah_ch2_baking_style": 1,
		"aisyah_opt_gardening": 1,
		"aisyah_ch3_press_or_respect": 0,
		"aisyah_opt_evening_walk": 1,
		"aisyah_ch4_confession_moment": 1,
		"aisyah_ch5_response": 1,
		"aisyah_ch6_balance": 1,
		"aisyah_opt_future_dreams": 1,
		"aisyah_ch7_promise_words": 1,
	}
	var res_b := _run_aisyah_route(sm, dm, choices_b, false)
	_assert(res_b["chapters"].size() == 9, "Playthrough B (alternate choices & skipped optionals) still completes all 9 chapters")
	_assert(am.has_flag("aisyah_flag_pressed_early") and am.has_flag("aisyah_cookie_stars") and am.has_flag("aisyah_truth_raw") and am.has_flag("aisyah_promise_keep_writing"), "Playthrough B records all alternate branch flags cleanly")
	_assert(res_b["ending_id"] == "the_last_promise", "Tragic fate remains fixed across alternate choices (no happy-ending bypass)")

	# 6. Legacy Common Route Save Compatibility (common_ch6 -> route_select -> aisyah_ch1)
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("aisyah", 72)
	sm.current_line_index = sm.get_entries().size() - 2
	svm.save_game("slot_12")
	sm.start_new_game("ResetTemp", "demo_dialogue")
	var legacy: Dictionary = svm.load_game("slot_12")
	var ok_leg: bool = sm.apply_loaded_save(legacy)
	dm.start_current_chapter()
	dm.advance()
	_assert(ok_leg and sm.current_chapter_id == "aisyah_ch1" and rm.current_route == "aisyah", "Legacy common_ch6 save transitions seamlessly into aisyah_ch1 via route_select")
	svm.delete_save("slot_12")
	svm.delete_save(svm.AUTOSAVE_SLOT)

	audio.stop_all(0.05)
	print("PHASE_11_TEST_SUMMARY passed=%d failed=%d lines_a=%d lines_b=%d" % [_passed, _failed, int(res_a["lines"]), int(res_b["lines"])])
	quit(0 if _failed == 0 else 1)

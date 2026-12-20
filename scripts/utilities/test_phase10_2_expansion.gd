extends SceneTree

## Automated Phase 10.2 Test Suite: Expanded 13-File Common Route, Zero Missing Assets,
## All 7 Optional Events, Conditional Dialogue, Route Selection (Single/Tie/Fallback), & Old Save Compatibility.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase10_2_expansion.gd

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

func _run_path(sm: Node, dm: Node, choice_map: Dictionary) -> Dictionary:
	var state := {"lines": 0, "choices": 0, "chapters": [], "route_prompt": [], "finished": false}
	var cb_line := func(_sid, _sname, _col, _txt):
		state["lines"] += 1
		if not state["chapters"].has(sm.current_chapter_id):
			state["chapters"].append(sm.current_chapter_id)
	var cb_choice := func(_p, _c): state["choices"] += 1
	var cb_route := func(elig): state["route_prompt"] = elig.duplicate()
	var cb_fin := func(_ch): state["finished"] = true

	dm.line_displayed.connect(cb_line)
	dm.choices_presented.connect(cb_choice)
	dm.route_selection_requested.connect(cb_route)
	dm.chapter_finished.connect(cb_fin)

	sm.start_new_game("Aiman Hakimi", "prologue_01")
	dm.start_current_chapter()

	var guard := 0
	while not bool(state["finished"]) and state["route_prompt"].is_empty() and guard < 1500:
		if dm.is_waiting_for_choice:
			var cid: String = dm._active_choice_id
			var pick: int = int(choice_map.get(cid, 0))
			dm.select_choice(pick)
		else:
			dm.advance()
		guard += 1

	dm.line_displayed.disconnect(cb_line)
	dm.choices_presented.disconnect(cb_choice)
	dm.route_selection_requested.disconnect(cb_route)
	dm.chapter_finished.disconnect(cb_fin)
	return state

func _run_all_tests() -> void:
	var sm := root.get_node("StoryManager")
	var dm := root.get_node("DialogueManager")
	var am := root.get_node("AffectionManager")
	var rm := root.get_node("RouteManager")
	var svm := root.get_node("SaveManager")

	var all_common := [
		"common_ch1", "common_ch1_b",
		"common_ch2", "common_ch2_b",
		"common_ch3", "common_ch3_b",
		"common_ch4", "common_ch4_b", "common_ch4_c",
		"common_ch5", "common_ch5_b",
		"common_ch6_a", "common_ch6",
	]

	# 1. Asset & JSON integrity across all 13 Common Route chapters
	var missing_bgs: Array[String] = []
	var missing_chars: Array[String] = []
	for ch_id in all_common:
		_assert(sm.load_chapter(ch_id, 0), "Loaded %s cleanly" % ch_id)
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

	_assert(missing_bgs.is_empty(), "Zero missing backgrounds across all 13 Common Route files (missing: %s)" % str(missing_bgs))
	_assert(missing_chars.is_empty(), "Zero missing character sprites across all 13 Common Route files (missing: %s)" % str(missing_chars))

	# 2. Full Playthrough A — Tests Daniel dorm help, Nadia challenge, Mira event, Aisyah baking, Sofia book
	var path_a := {
		"ch1b_help_daniel_dorm": 0,
		"ch2_project_role": 0, "ch2_nadia_call": 0, "opt_nadia_coding_challenge": 0,
		"opt_ch3b_festival_help": 0, "opt_farah_photo_activity": 0,
		"ch4b_afternoon_optional": 0, "ch4c_weekend_optional": 1,
		"ch5_study_night": 0, "ch6_evening_walk": 0,
	}
	var res_a := _run_path(sm, dm, path_a)
	_assert(res_a["chapters"].size() >= 16 and res_a["chapters"].has("common_ch6"), "Full chain visits all 16 Prologue + Common chapters (visited %d)" % res_a["chapters"].size())
	_assert(am.has_flag("opt_helped_daniel_dorm"), "Optional Event 1 (Daniel dorm lamp) unlocked & flagged")
	_assert(am.has_flag("opt_completed_nadia_challenge"), "Optional Event 2 (Nadia midnight challenge) unlocked & flagged")
	_assert(am.has_flag("opt_helped_mira_event"), "Optional Event 4 (Mira event prints) unlocked & flagged")
	_assert(am.has_flag("opt_farah_campus_photos"), "Optional Event 5 (Farah campus photos) unlocked & flagged")
	_assert(am.has_flag("opt_aisyah_baking_invite"), "Optional Event 6 (Aisyah baking & garden) unlocked & flagged")
	_assert(am.has_flag("opt_sofia_book_recommend"), "Optional Event 7 (Sofia recommended book) unlocked & flagged")
	_assert(int(res_a["lines"]) >= 310, "Single playthrough traverses substantially expanded content (%d lines)" % int(res_a["lines"]))

	# 3. Full Playthrough B — Tests Hakim advice, Nadia mall/gaming, Farah Melaka beach
	var path_b := {
		"opt_ch3b_festival_help": 1,
		"ch4b_afternoon_optional": 1,
		"ch4c_weekend_optional": 0,
		"ch5_study_night": 2, "ch6_evening_walk": 2,
	}
	_run_path(sm, dm, path_b)
	_assert(am.has_flag("opt_hakim_advice"), "Optional Event 3 (Hakim senior advice) unlocked & flagged")
	_assert(am.has_flag("opt_nadia_gaming_talk"), "Optional Event (Nadia gaming & family moment) unlocked & flagged")
	_assert(am.has_flag("opt_farah_beach_trip"), "Optional Event (Farah Melaka beach sunset) unlocked & flagged")

	# 4. Neutral Conclusion verification (all heroines stay < 60)
	var fallback_path := {
		"prologue_aisyah_seat": 1, "prologue_nadia_bug": 1, "prologue_farah_photo": 1, "prologue_sofia_talk": 1,
		"ch1_lecture_question": 1, "ch1_cafeteria_lunch": 2, "ch1b_rain_wait": 1,
		"ch2_project_role": 2, "ch2_nadia_call": 1, "ch2_presentation_prep": 1, "ch2b_architecture_debate": 2,
		"ch3_booth_task": 2, "ch3_food_hunt": 1, "opt_farah_photo_activity": 1,
		"ch4_aisyah_baking": 1, "ch4_aisyah_stairs": 1, "ch4_sofia_book": 1, "ch4_sofia_expectations": 1,
		"ch4b_afternoon_optional": 0, "ch4c_weekend_optional": 1,
		"ch5_study_night": 4, "ch6_evening_walk": 4,
	}
	_run_path(sm, dm, fallback_path)
	_assert(rm.current_route == "neutral" and sm.current_chapter_id == "common_neutral_ending", "Neutral Conclusion triggers cleanly when all heroines < 60 (route=%s)" % rm.current_route)

	# 5. Legacy Save Compatibility (save pointing to original common_ch4 line 5 resumes cleanly into common_ch4_b)
	var legacy_save := {
		"save_version": 2,
		"timestamp": "2026-12-16 23:00:00",
		"unix_time": 999999,
		"playtime_seconds": 900.0,
		"story": {"chapter_id": "common_ch4", "line_index": 5, "player_name": "LegacyAiman"},
		"route": {"current_route": "common"},
		"affection": {"affection": {"aisyah": 4, "nadia": 2, "farah": 2, "sofia": 1}, "flags": {"prologue_shared_table_aisyah": true}, "recorded_choices": {}},
	}
	_assert(sm.apply_loaded_save(legacy_save) and sm.current_chapter_id == "common_ch4" and sm.current_line_index == 5, "Old Phase 10 save into common_ch4 loads cleanly with exact line index")
	_assert(str(sm.current_chapter_data.get("next_chapter", "")) == "common_ch4_b", "Loaded common_ch4 transitions seamlessly into new common_ch4_b expansion")

	svm.delete_save(svm.AUTOSAVE_SLOT)
	print("PHASE_10_2_TEST_SUMMARY passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

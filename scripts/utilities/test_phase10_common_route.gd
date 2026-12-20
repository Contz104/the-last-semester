extends SceneTree

## Automated Phase 10 Test Suite: Full Common Route (Chapters 1-6), Asset Audit,
## Conditional Dialogue, Route Eligibility (Single Winner / Tie / Fallback), and Save/Load.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase10_common_route.gd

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

func _run_path(sm: Node, dm: Node, choice_map: Dictionary, test_save_in_ch4: bool = false) -> Dictionary:
	var state := {
		"lines": 0,
		"choices": 0,
		"title_cards": [],
		"route_prompt": [],
		"finished": false,
		"save_ok": true,
		"did_save": false,
	}
	var cb_line := func(_sid, _sname, _col, _txt): state["lines"] += 1
	var cb_choice := func(_p, _c): state["choices"] += 1
	var cb_title := func(_ov, t, _sub, _d): state["title_cards"].append(str(t))
	var cb_route := func(elig): state["route_prompt"] = elig.duplicate()
	var cb_fin := func(_ch): state["finished"] = true

	dm.line_displayed.connect(cb_line)
	dm.choices_presented.connect(cb_choice)
	dm.title_card_requested.connect(cb_title)
	dm.route_selection_requested.connect(cb_route)
	dm.chapter_finished.connect(cb_fin)

	sm.start_new_game("Aiman Hakimi", "prologue_01")
	dm.start_current_chapter()

	var svm := root.get_node("SaveManager")
	var guard := 0
	while not bool(state["finished"]) and state["route_prompt"].is_empty() and guard < 900:
		if dm.is_waiting_for_choice:
			var cid: String = dm._active_choice_id
			var pick: int = int(choice_map.get(cid, 0))
			dm.select_choice(pick)
			if test_save_in_ch4 and not bool(state["did_save"]) and sm.current_chapter_id == "common_ch4":
				state["did_save"] = true
				var expected_ch: String = sm.current_chapter_id
				var expected_idx: int = sm.current_line_index
				var ok_save: bool = svm.save_game("slot_11")
				sm.start_new_game("TempReset", "demo_dialogue")
				var loaded: Dictionary = svm.load_game("slot_11")
				var ok_load: bool = sm.apply_loaded_save(loaded)
				state["save_ok"] = (ok_save and ok_load and sm.current_chapter_id == expected_ch and sm.current_line_index == expected_idx and sm.player_name == "Aiman Hakimi")
				svm.delete_save("slot_11")
		else:
			dm.advance()
		guard += 1

	dm.line_displayed.disconnect(cb_line)
	dm.choices_presented.disconnect(cb_choice)
	dm.title_card_requested.disconnect(cb_title)
	dm.route_selection_requested.disconnect(cb_route)
	dm.chapter_finished.disconnect(cb_fin)
	return state

func _run_all_tests() -> void:
	var sm := root.get_node("StoryManager")
	var dm := root.get_node("DialogueManager")
	var am := root.get_node("AffectionManager")
	var rm := root.get_node("RouteManager")
	var svm := root.get_node("SaveManager")

	# 1. Asset audit across all 6 Common Route chapters
	var missing_bgs: Array[String] = []
	var missing_chars: Array[String] = []
	for ch_id in ["common_ch1", "common_ch2", "common_ch3", "common_ch4", "common_ch5", "common_ch6"]:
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

	_assert(missing_bgs.is_empty(), "All Common Route backgrounds resolve to real imported textures (missing: %s)" % str(missing_bgs))
	_assert(missing_chars.is_empty(), "All Common Route character sprites resolve to real imported PNGs (missing: %s)" % str(missing_chars))

	# 2. Playthrough A — Aisyah Single Winner + Mid-Ch4 Save/Load
	var aisyah_choices := {
		"prologue_aisyah_seat": 0, "prologue_nadia_bug": 1, "prologue_farah_photo": 1, "prologue_sofia_talk": 1,
		"ch1_lecture_question": 1, "ch1_cafeteria_lunch": 0, "ch1_mamak_night": 0,
		"ch2_project_role": 2, "ch2_nadia_call": 1, "ch2_presentation_prep": 1,
		"ch3_booth_task": 2, "ch3_food_hunt": 1,
		"ch4_aisyah_baking": 0, "ch4_aisyah_stairs": 0, "ch4_sofia_book": 1, "ch4_sofia_expectations": 1,
		"ch5_study_night": 0, "ch5_exam_aftermath": 0,
		"ch6_evening_walk": 0,
	}
	var res_a := _run_path(sm, dm, aisyah_choices, true)
	_assert(bool(res_a["did_save"]) and bool(res_a["save_ok"]), "Mid-Chapter 4 Save/Load restores exact chapter, line index, and player name")
	_assert(rm.current_route == "aisyah" and am.get_affection("aisyah") >= 10, "Aisyah playthrough selects Aisyah route automatically (affection=%d)" % am.get_affection("aisyah"))
	_assert(res_a["title_cards"].has("AISYAH — The Childhood Dream"), "Route handoff title card fires for Aisyah")
	_assert(int(res_a["lines"]) > 180, "Full Prologue + Common Route contains substantial playable dialogue (%d lines)" % int(res_a["lines"]))

	# 3. Playthrough B — Nadia Single Winner
	var nadia_choices := {
		"prologue_aisyah_seat": 1, "prologue_nadia_bug": 0, "prologue_farah_photo": 1, "prologue_sofia_talk": 1,
		"ch1_lecture_question": 0, "ch1_cafeteria_lunch": 2, "ch1_mamak_night": 1,
		"ch2_project_role": 0, "ch2_nadia_call": 0, "ch2_presentation_prep": 0,
		"ch3_booth_task": 2, "ch3_food_hunt": 1,
		"ch4_aisyah_baking": 1, "ch4_aisyah_stairs": 1, "ch4_sofia_book": 1, "ch4_sofia_expectations": 1,
		"ch5_study_night": 1, "ch5_exam_aftermath": 0,
		"ch6_evening_walk": 1,
	}
	_run_path(sm, dm, nadia_choices, false)
	_assert(rm.current_route == "nadia" and am.get_affection("nadia") >= 10, "Nadia playthrough selects Nadia route automatically (affection=%d)" % am.get_affection("nadia"))

	# 4. Playthrough C — Farah Single Winner
	var farah_choices := {
		"prologue_aisyah_seat": 1, "prologue_nadia_bug": 1, "prologue_farah_photo": 0, "prologue_sofia_talk": 1,
		"ch1_lecture_question": 1, "ch1_cafeteria_lunch": 1, "ch1_mamak_night": 0,
		"ch2_project_role": 2, "ch2_nadia_call": 1, "ch2_presentation_prep": 1,
		"ch3_booth_task": 0, "ch3_food_hunt": 0, "ch3_farah_ambition": 0,
		"ch4_aisyah_baking": 1, "ch4_aisyah_stairs": 1, "ch4_sofia_book": 1, "ch4_sofia_expectations": 1,
		"ch5_study_night": 2, "ch5_exam_aftermath": 0,
		"ch6_evening_walk": 2,
	}
	_run_path(sm, dm, farah_choices, false)
	_assert(rm.current_route == "farah" and am.get_affection("farah") >= 10, "Farah playthrough selects Farah route automatically (affection=%d)" % am.get_affection("farah"))

	# 5. Playthrough D — Sofia Single Winner
	var sofia_choices := {
		"prologue_aisyah_seat": 1, "prologue_nadia_bug": 1, "prologue_farah_photo": 1, "prologue_sofia_talk": 0,
		"ch1_lecture_question": 1, "ch1_cafeteria_lunch": 2, "ch1_mamak_night": 1,
		"ch2_project_role": 2, "ch2_nadia_call": 1, "ch2_presentation_prep": 1,
		"ch3_booth_task": 2, "ch3_food_hunt": 1,
		"ch4_aisyah_baking": 1, "ch4_aisyah_stairs": 1, "ch4_sofia_book": 0, "ch4_sofia_expectations": 0,
		"ch5_study_night": 3, "ch5_exam_aftermath": 1,
		"ch6_evening_walk": 3,
	}
	_run_path(sm, dm, sofia_choices, false)
	_assert(rm.current_route == "sofia" and am.get_affection("sofia") >= 10, "Sofia playthrough selects Sofia route automatically (affection=%d)" % am.get_affection("sofia"))

	# 6. Playthrough E — Tie Selection (Aisyah 63 vs Sofia 63)
	var tie_choices := {
		"prologue_aisyah_seat": 0, "prologue_nadia_bug": 1, "prologue_farah_photo": 1, "prologue_sofia_talk": 0,
		"ch1_lecture_question": 1, "ch1_cafeteria_lunch": 0, "ch1_mamak_night": 0,
		"ch1b_rain_wait": 1,
		"ch2_project_role": 2, "ch2_nadia_call": 1, "ch2_presentation_prep": 1,
		"ch2b_architecture_debate": 2, "opt_nadia_coding_challenge": 1,
		"ch3_booth_task": 2, "ch3_food_hunt": 1, "opt_farah_photo_activity": 1,
		"ch4_aisyah_baking": 0, "ch4_aisyah_stairs": 0, "ch4_sofia_book": 0, "ch4_sofia_expectations": 0,
		"ch4b_afternoon_optional": 0, "ch4c_weekend_optional": 1,
		"ch5_study_night": 0, "ch5_exam_aftermath": 0,
		"ch6_evening_walk": 3,
	}
	var res_tie := _run_path(sm, dm, tie_choices, false)
	_assert(res_tie["route_prompt"].size() == 2 and res_tie["route_prompt"].has("aisyah") and res_tie["route_prompt"].has("sofia"), "Tie triggers route selection prompt for Aisyah & Sofia (got %s)" % str(res_tie["route_prompt"]))

	# 7. Playthrough F — Neutral Conclusion (No Heroine Reaches Threshold 60)
	var fallback_choices := {
		"prologue_aisyah_seat": 1, "prologue_nadia_bug": 1, "prologue_farah_photo": 1, "prologue_sofia_talk": 1,
		"ch1_lecture_question": 1, "ch1_cafeteria_lunch": 2, "ch1_mamak_night": 0, "ch1b_rain_wait": 1,
		"ch2_project_role": 2, "ch2_nadia_call": 1, "ch2_presentation_prep": 1, "ch2b_architecture_debate": 2,
		"ch3_booth_task": 2, "ch3_food_hunt": 1, "opt_farah_photo_activity": 1,
		"ch4_aisyah_baking": 1, "ch4_aisyah_stairs": 1, "ch4_sofia_book": 1, "ch4_sofia_expectations": 1,
		"ch5_study_night": 4, "ch5_exam_aftermath": 0,
		"ch6_evening_walk": 4,
	}
	_run_path(sm, dm, fallback_choices, false)
	_assert(rm.current_route == "neutral" and sm.current_chapter_id == "common_neutral_ending", "When no heroine reaches threshold 60, Neutral Conclusion triggers cleanly")

	# Clean up autosave from tests
	svm.delete_save(svm.AUTOSAVE_SLOT)

	print("PHASE_10_TEST_SUMMARY passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

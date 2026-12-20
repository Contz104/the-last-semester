extends SceneTree

## Comprehensive Automated Verification Suite: Heroine Route Unlock System
## Tests all 8 automated scenarios from the Route Unlock Task:
## 1. Affection milestones (0-19/20-39/40-59/60+) separate from per-heroine route thresholds (default 60)
## 2. Aisyah >= 60 unlocks Aisyah Route; Aisyah < 60 keeps Aisyah Route locked
## 3. Multiple eligible heroines (e.g. Aisyah 75, Nadia 45, Farah 65, Sofia 30) -> ONLY eligible heroines shown
## 4. No eligible heroines -> Neutral Conclusion triggers (separate from 4 tragic endings)
## 5. Equal affection tie among eligible heroines -> player selection required (never auto-picked)
## 6. Locked heroine route cannot be accessed directly via DialogueManager or StoryManager
## 7. Save/Load preserves affection, flags, choices, thresholds & evaluates eligibility accurately after reload
## 8. Legacy saves remain compatible + full end-to-end Common Route playthroughs reach >= 60 or Neutral Conclusion
## Run with: godot --headless --path . --script res://scripts/utilities/test_route_unlock_system.gd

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

func _run_common_route(sm: Node, dm: Node, choice_map: Dictionary) -> Dictionary:
	var state := {
		"route_prompt": [],
		"entered_chapter": "",
		"ending_id": "",
		"ending_is_neutral": false,
		"finished": false,
	}
	var cb_route := func(elig):
		state["route_prompt"] = elig.duplicate()
		state["finished"] = true
	var cb_end := func(eid, edata):
		state["ending_id"] = str(eid)
		state["ending_is_neutral"] = bool(edata.get("is_neutral", false))
		state["finished"] = true
	var cb_fin := func(_ch): state["finished"] = true

	dm.route_selection_requested.connect(cb_route)
	dm.ending_reached.connect(cb_end)
	dm.chapter_finished.connect(cb_fin)

	sm.start_new_game("Aiman Hakimi", "prologue_01")
	dm.start_current_chapter()

	var guard := 0
	while not bool(state["finished"]) and guard < 1200:
		if sm.current_chapter_id.begins_with("aisyah_") or sm.current_chapter_id.begins_with("nadia_") or sm.current_chapter_id.begins_with("farah_") or sm.current_chapter_id.begins_with("sofia_"):
			state["entered_chapter"] = sm.current_chapter_id
			break
		if dm.is_waiting_for_choice:
			var cid: String = dm._active_choice_id
			var pick: int = int(choice_map.get(cid, 0))
			dm.select_choice(pick)
		else:
			dm.advance()
		guard += 1

	dm.route_selection_requested.disconnect(cb_route)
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

	# ---------------------------------------------------------
	# 1. Relationship Milestones & Separate Per-Heroine Thresholds
	# ---------------------------------------------------------
	rm.reset_route_thresholds()
	_assert(rm.get_route_threshold("aisyah") == 60 and rm.get_route_threshold("nadia") == 60 and rm.get_route_threshold("farah") == 60 and rm.get_route_threshold("sofia") == 60, "Default route unlock threshold is 60 for all four heroines")

	am.reset()
	am.set_affection("aisyah", 0)
	_assert(am.get_milestone_name("aisyah") == "Stranger", "Affection 0 -> Stranger (0-19 band)")
	am.set_affection("aisyah", 15)
	_assert(am.get_milestone_name("aisyah") == "Acquaintance", "Affection 15 -> Acquaintance (0-19 band)")
	am.set_affection("aisyah", 25)
	_assert(am.get_milestone_name("aisyah") == "Friend", "Affection 25 -> Friend (20-39 band)")
	am.set_affection("aisyah", 45)
	_assert(am.get_milestone_name("aisyah") == "Close Friend", "Affection 45 -> Close Friend (40-59 band)")
	am.set_affection("aisyah", 65)
	_assert(am.get_milestone_name("aisyah") == "Romantic Interest", "Affection 65 -> Romantic Interest (60-79 band)")
	am.set_affection("aisyah", 85)
	_assert(am.get_milestone_name("aisyah") == "Romantic Interest", "Affection 85 -> Romantic Interest (80+ band)")

	# Prove milestone and route eligibility checks are strictly separate via per-heroine threshold config
	rm.set_route_threshold("aisyah", 70)
	am.set_affection("aisyah", 65)
	_assert(am.has_reached_milestone("aisyah", "Romantic Interest") and not rm.is_heroine_eligible("aisyah"), "Per-heroine threshold (70) is independent from Romantic Interest milestone (60)")
	_assert(rm.get_route_threshold("nadia") == 60, "Changing Aisyah's threshold does not alter Nadia's threshold")
	rm.reset_route_thresholds()

	# ---------------------------------------------------------
	# 2. Scenario 1 & 2: Aisyah >= 60 (Eligible) vs < 60 (Locked)
	# ---------------------------------------------------------
	am.reset()
	am.set_affection("aisyah", 59)
	_assert(not rm.is_heroine_eligible("aisyah") and not rm.can_enter_route("aisyah"), "Scenario 2: Aisyah affection 59 (< 60) stays locked")

	am.set_affection("aisyah", 60)
	var eval_60: Dictionary = rm.evaluate_route_selection()
	_assert(eval_60["status"] == "selected" and eval_60["selected"] == "aisyah" and eval_60["eligible"] == ["aisyah"], "Scenario 1: Aisyah affection 60 (>= 60) unlocks Aisyah Route")

	# ---------------------------------------------------------
	# 3. Scenario 3: Multiple Eligible Heroines (Exact GDD Example)
	#    Aisyah: 75 (Eligible), Nadia: 45 (Locked), Farah: 65 (Eligible), Sofia: 30 (Locked)
	# ---------------------------------------------------------
	am.reset()
	am.set_affection("aisyah", 75)
	am.set_affection("nadia", 45)
	am.set_affection("farah", 65)
	am.set_affection("sofia", 30)
	var eval_multi: Dictionary = rm.evaluate_route_selection()
	_assert(eval_multi["status"] == "multiple_eligible" and eval_multi["selected"] == "", "Scenario 3: Multiple eligible heroines (75 vs 65) does NOT auto-select")
	_assert(eval_multi["eligible"].size() == 2 and eval_multi["eligible"].has("aisyah") and eval_multi["eligible"].has("farah"), "Scenario 3: Only Aisyah and Farah appear in eligible list (got %s)" % str(eval_multi["eligible"]))
	_assert(not eval_multi["eligible"].has("nadia") and not eval_multi["eligible"].has("sofia"), "Scenario 3: Locked heroines Nadia (45) and Sofia (30) are excluded")

	# ---------------------------------------------------------
	# 4. Scenario 5: Equal Affection Tie Between Eligible Heroines
	# ---------------------------------------------------------
	am.reset()
	am.set_affection("aisyah", 70)
	am.set_affection("sofia", 70)
	am.set_affection("nadia", 40)
	am.set_affection("farah", 20)
	var eval_tie: Dictionary = rm.evaluate_route_selection()
	_assert(eval_tie["status"] == "tie" and eval_tie["selected"] == "", "Scenario 5: Tied eligible heroines (70 vs 70) do NOT auto-pick by array order")
	_assert(eval_tie["eligible"].size() == 2 and eval_tie["eligible"].has("aisyah") and eval_tie["eligible"].has("sofia"), "Scenario 5: Tie selection offers ONLY Aisyah and Sofia (got %s)" % str(eval_tie["eligible"]))

	# ---------------------------------------------------------
	# 5. Scenario 6: Locked Route Access Strictly Blocked
	# ---------------------------------------------------------
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("aisyah", 40)
	var blocked_events: Array[String] = []
	var cb_block := func(hid, _aff, _thr): blocked_events.append(str(hid))
	rm.locked_route_blocked.connect(cb_block)

	var direct_route_ok: bool = dm.select_heroine_route("aisyah")
	var direct_chap_ok: bool = sm.load_chapter("aisyah_ch1", 0)
	rm.locked_route_blocked.disconnect(cb_block)

	_assert(not direct_route_ok and rm.current_route == "common", "Scenario 6: Direct DialogueManager.select_heroine_route('aisyah') blocked when affection < 60")
	_assert(not direct_chap_ok and sm.current_chapter_id == "common_ch6", "Scenario 6: Direct StoryManager.load_chapter('aisyah_ch1') blocked when affection < 60")
	_assert(blocked_events.size() == 2, "Scenario 6: locked_route_blocked signal emitted for both unauthorized attempts")

	# ---------------------------------------------------------
	# 6. Scenario 4: No Eligible Heroines -> Neutral Conclusion
	# ---------------------------------------------------------
	_assert(sm.load_chapter("common_neutral_ending", 0), "Neutral conclusion chapter JSON loads cleanly")
	var missing_neutral_bgs: Array[String] = []
	for e in sm.get_entries():
		if e.has("bg") and str(e["bg"]) != "" and DialogueEngine.load_background_texture(str(e["bg"])) == null:
			missing_neutral_bgs.append(str(e["bg"]))
	_assert(missing_neutral_bgs.is_empty(), "Neutral conclusion has 0 missing backgrounds")

	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("aisyah", 50)
	am.set_affection("nadia", 45)
	am.set_affection("farah", 30)
	am.set_affection("sofia", 25)
	var endings_before: int = gm.completed_endings.size()
	var neutral_seen := {"id": "", "is_neutral": false}
	var cb_n_end := func(eid, edata):
		neutral_seen["id"] = str(eid)
		neutral_seen["is_neutral"] = bool(edata.get("is_neutral", false))
	dm.ending_reached.connect(cb_n_end)
	sm.current_line_index = sm.get_entries().size() - 1
	dm._process_current_entry()
	var n_guard := 0
	while neutral_seen["id"] == "" and n_guard < 40:
		dm.advance()
		n_guard += 1
	dm.ending_reached.disconnect(cb_n_end)

	_assert(rm.current_route == "neutral" and neutral_seen["id"] == "neutral_conclusion" and bool(neutral_seen["is_neutral"]), "Scenario 4: No eligible heroines triggers Neutral Conclusion naturally")
	_assert(gm.completed_endings.size() == endings_before and not gm.completed_endings.has("neutral_conclusion"), "Scenario 4: Neutral Conclusion stays separate from the 4 heroine tragic endings")

	# ---------------------------------------------------------
	# 7. Scenario 7 & 8: Save/Load Compatibility & Re-Evaluation
	# ---------------------------------------------------------
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("aisyah", 75)
	am.set_affection("nadia", 45)
	am.set_affection("farah", 65)
	am.set_affection("sofia", 30)
	am.set_flag("ch6_evening_aisyah", true)
	am.record_choice("ch6_evening_walk", "evening_aisyah")
	sm.current_line_index = sm.get_entries().size() - 2
	var save_ok: bool = svm.save_game("slot_11")

	sm.start_new_game("OtherPlayer", "prologue_01")
	var loaded: Dictionary = svm.load_game("slot_11")
	var apply_ok: bool = sm.apply_loaded_save(loaded)
	var eval_after_load: Dictionary = rm.evaluate_route_selection()
	_assert(save_ok and apply_ok and am.get_affection("aisyah") == 75 and am.get_affection("farah") == 65 and am.get_affection("nadia") == 45 and am.get_affection("sofia") == 30, "Scenario 7: Save & Load preserves all 4 heroine affection values without resetting")
	_assert(am.has_flag("ch6_evening_aisyah") and str(am.get_recorded_choice("ch6_evening_walk")) == "evening_aisyah", "Scenario 7: Save & Load preserves story flags and recorded choices")
	_assert(eval_after_load["status"] == "multiple_eligible" and eval_after_load["eligible"] == ["aisyah", "farah"], "Scenario 7: Loading pre-conclusion save evaluates route eligibility accurately")
	svm.delete_save("slot_11")

	# Scenario 8: Legacy v1 save without route_thresholds still loads cleanly
	var legacy_path: String = svm.get_slot_path("slot_12")
	var f := FileAccess.open(legacy_path, FileAccess.WRITE)
	f.store_string(JSON.stringify({
		"save_version": 1,
		"timestamp": "2026-12-01 10:00:00",
		"unix_time": 1700000000,
		"story": {"player_name": "Legacy Aiman", "chapter_id": "aisyah_ch5", "line_index": 4},
		"route": {"current_route": "aisyah"},
		"affection": {"affection": {"aisyah": 72, "nadia": 10, "farah": 15, "sofia": 8}, "flags": {"legacy_flag": true}, "recorded_choices": {}},
	}))
	f.close()
	var legacy_loaded: Dictionary = svm.load_game("slot_12")
	var legacy_ok: bool = sm.apply_loaded_save(legacy_loaded)
	_assert(legacy_ok and sm.current_chapter_id == "aisyah_ch5" and am.get_affection("aisyah") == 72 and rm.get_route_threshold("aisyah") == 60, "Scenario 8: Legacy v1 save in active heroine route remains 100% compatible")
	svm.delete_save("slot_12")

	# ---------------------------------------------------------
	# 8. Real End-to-End Playthrough Balance Verification
	# ---------------------------------------------------------
	# Playthrough A: Focused Aisyah playthrough -> reaches >= 60 and enters aisyah_ch1
	var p_aisyah := {
		"prologue_aisyah_seat": 0, "prologue_nadia_bug": 1, "prologue_farah_photo": 1, "prologue_sofia_talk": 1,
		"ch1_lecture_question": 1, "ch1_cafeteria_lunch": 0, "ch1b_rain_wait": 0,
		"ch2_project_role": 2, "ch2_nadia_call": 1, "ch2_presentation_prep": 1, "ch2b_architecture_debate": 2,
		"ch3_booth_task": 2, "ch3_food_hunt": 1, "opt_farah_photo_activity": 1,
		"ch4_aisyah_baking": 0, "ch4_aisyah_stairs": 0, "ch4_sofia_book": 1, "ch4_sofia_expectations": 1,
		"ch4b_afternoon_optional": 0, "ch4c_weekend_optional": 0,
		"ch5_study_night": 0, "ch6_evening_walk": 0,
	}
	var res_a := _run_common_route(sm, dm, p_aisyah)
	_assert(res_a["entered_chapter"] == "aisyah_ch1" and am.get_affection("aisyah") >= 60, "End-to-end Aisyah Common Route earns >= 60 (got %d) and enters aisyah_ch1" % am.get_affection("aisyah"))

	# Playthrough B: Multi-eligible (Aisyah 63 & Sofia 63 exact tie!) -> prompts ONLY Aisyah & Sofia
	var p_tie := {
		"prologue_aisyah_seat": 0, "prologue_nadia_bug": 1, "prologue_farah_photo": 1, "prologue_sofia_talk": 0,
		"ch1_lecture_question": 1, "ch1_cafeteria_lunch": 0, "ch1b_rain_wait": 1,
		"ch2_project_role": 2, "ch2_nadia_call": 1, "ch2_presentation_prep": 1, "ch2b_architecture_debate": 2,
		"ch3_booth_task": 2, "ch3_food_hunt": 1, "opt_farah_photo_activity": 1,
		"ch4_aisyah_baking": 0, "ch4_aisyah_stairs": 0, "ch4_sofia_book": 0, "ch4_sofia_expectations": 0,
		"ch4b_afternoon_optional": 0, "ch4c_weekend_optional": 1,
		"ch5_study_night": 0, "ch6_evening_walk": 3,
	}
	var res_tie := _run_common_route(sm, dm, p_tie)
	_assert(res_tie["route_prompt"] == ["aisyah", "sofia"] and am.get_affection("aisyah") == 63 and am.get_affection("sofia") == 63, "End-to-end exact 63-63 tie prompts ONLY Aisyah & Sofia (got %s; A=%d S=%d)" % [str(res_tie["route_prompt"]), am.get_affection("aisyah"), am.get_affection("sofia")])

	# Playthrough C: Neutral/friendship choices -> all heroines < 60 -> Neutral Conclusion
	var p_neutral := {
		"prologue_aisyah_seat": 1, "prologue_nadia_bug": 1, "prologue_farah_photo": 1, "prologue_sofia_talk": 1,
		"ch1_lecture_question": 1, "ch1_cafeteria_lunch": 2, "ch1b_rain_wait": 1,
		"ch2_project_role": 2, "ch2_nadia_call": 1, "ch2_presentation_prep": 1, "ch2b_architecture_debate": 2,
		"ch3_booth_task": 2, "ch3_food_hunt": 1, "opt_farah_photo_activity": 1,
		"ch4_aisyah_baking": 1, "ch4_aisyah_stairs": 1, "ch4_sofia_book": 1, "ch4_sofia_expectations": 1,
		"ch4b_afternoon_optional": 0, "ch4c_weekend_optional": 0,
		"ch5_study_night": 4, "ch6_evening_walk": 4,
	}
	var res_neu := _run_common_route(sm, dm, p_neutral)
	_assert(res_neu["ending_id"] == "neutral_conclusion" and bool(res_neu["ending_is_neutral"]), "End-to-end neutral playthrough triggers Neutral Conclusion cleanly (max_affection < 60)")

	svm.delete_save(svm.AUTOSAVE_SLOT)
	audio.stop_all(0.05)
	print("ROUTE_UNLOCK_TEST_SUMMARY passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

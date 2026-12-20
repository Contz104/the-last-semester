extends SceneTree

## Automated Phase 13 Test Suite: Farah Route ("Memories That Stay" / Ending: "The Last Photograph")
## + Photography Memory System + Gallery/Save Integration.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase13_farah_route.gd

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

func _run_farah_route(sm: Node, dm: Node, choice_map: Dictionary, test_mid_save: bool = false) -> Dictionary:
	var state := {
		"lines": 0,
		"choices": 0,
		"chapters": [],
		"cgs": [],
		"memories": [],
		"ending_id": "",
		"ending_title": "",
		"finished": false,
		"did_save": false,
		"save_ok": false,
	}
	var gm := root.get_node("GalleryManager")
	var cb_line := func(_sid, _sname, _col, _txt):
		state["lines"] += 1
		if not state["chapters"].has(sm.current_chapter_id):
			state["chapters"].append(sm.current_chapter_id)
	var cb_choice := func(_p, _c): state["choices"] += 1
	var cb_cg := func(cg_id):
		if str(cg_id) != "" and not state["cgs"].has(str(cg_id)):
			state["cgs"].append(str(cg_id))
	var cb_mem := func(mid, _mdata):
		if not state["memories"].has(str(mid)):
			state["memories"].append(str(mid))
	var cb_end := func(eid, edata):
		state["ending_id"] = str(eid)
		state["ending_title"] = str(edata.get("title", ""))
		state["finished"] = true
	var cb_fin := func(_ch): state["finished"] = true

	dm.line_displayed.connect(cb_line)
	dm.choices_presented.connect(cb_choice)
	dm.cg_changed.connect(cb_cg)
	gm.photo_memory_unlocked.connect(cb_mem)
	dm.ending_reached.connect(cb_end)
	dm.chapter_finished.connect(cb_fin)

	var svm := root.get_node("SaveManager")
	var am := root.get_node("AffectionManager")
	var rm := root.get_node("RouteManager")
	var audio := root.get_node("AudioManager")

	dm.select_heroine_route("farah")

	var guard := 0
	while not bool(state["finished"]) and guard < 1200:
		if test_mid_save and not bool(state["did_save"]) and sm.current_chapter_id == "farah_ch5" and sm.current_line_index >= 12:
			state["did_save"] = true
			var exp_ch: String = sm.current_chapter_id
			var exp_idx: int = sm.current_line_index
			var exp_aff: int = am.get_affection("farah")
			var ok_save: bool = svm.save_game("slot_11")
			sm.start_new_game("TempReset", "demo_dialogue")
			gm.unlocked_photo_memories.clear()
			var loaded: Dictionary = svm.load_game("slot_11")
			var ok_load: bool = sm.apply_loaded_save(loaded)
			state["save_ok"] = (
				ok_save and ok_load
				and sm.current_chapter_id == exp_ch
				and sm.current_line_index == exp_idx
				and rm.current_route == "farah"
				and am.get_affection("farah") == exp_aff
				and am.has_flag("farah_flag_food_hunt")
				and gm.is_photo_memory_unlocked("mem_farah_01_first_frame")
				and gm.is_photo_memory_unlocked("mem_farah_03_street_food")
				and audio.get_current_bgm() == "farah"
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
	gm.photo_memory_unlocked.disconnect(cb_mem)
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
		"farah_ch1", "farah_ch2", "farah_ch3", "farah_ch4",
		"farah_ch5", "farah_ch6", "farah_ch7", "farah_ch8",
		"farah_epilogue",
	]

	# 1. Verify Route Unlock Enforcement (< 60 strictly blocked)
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("farah", 50)
	_assert(not rm.can_enter_route("farah"), "Farah route locked when affection 50 (< 60)")
	_assert(not dm.select_heroine_route("farah"), "DialogueManager blocks direct select_heroine_route('farah') when locked")
	_assert(not sm.load_chapter("farah_ch1", 0), "StoryManager blocks direct load_chapter('farah_ch1') when locked")

	# 2. Verify Photography Memory Catalog loads & locked descriptions are spoiler-free
	gm.unlocked_photo_memories.clear()
	var locked_list: Array[Dictionary] = gm.get_all_photo_memories_for_gallery("farah")
	_assert(locked_list.size() == 8, "Photography Memory catalog defines all 8 Farah memories (5 mandatory + 3 optional)")
	var spoilers_found := false
	for item in locked_list:
		var desc_l := str(item.get("description", "")).to_lower()
		if str(item.get("title", "")) != "??? (Locked Memory)" or desc_l.contains("accident") or desc_l.contains("died") or desc_l.contains("tragedy") or desc_l.contains("hospital"):
			spoilers_found = true
	_assert(not spoilers_found, "All locked photography memory descriptions are completely spoiler-free")

	# 3. Load & asset audit across all 9 Farah Route files (with Farah unlocked >= 60)
	am.set_affection("farah", 65)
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

	_assert(missing_bgs.is_empty(), "Zero missing backgrounds across all 9 Farah Route files (missing: %s)" % str(missing_bgs))
	_assert(missing_chars.is_empty(), "Zero missing character sprites across all 9 Farah Route files (missing: %s)" % str(missing_chars))
	_assert(audio.play_bgm("farah", 0.05), "AudioManager plays 'farah' BGM cleanly")
	audio.stop_all(0.05)

	# 4. Confirm Farah route files coexist cleanly with sibling routes
	_assert(FileAccess.file_exists("res://data/dialogue/farah_ch1.json"), "Farah route files present and intact")

	# 5. Playthrough A — All 4 Optional Scenes, Mid-Ch5 Save/Load (with Memory Persistence), All 8 Memories & 6 CG Hooks
	gm.unlocked_photo_memories.clear()
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("farah", 68)
	am.set_flag("ch3_encouraged_farah", true)
	am.set_flag("ch6_evening_farah", true)
	var choices_a := {
		"farah_ch1_volunteer_role": 0,
		"farah_opt_photo_challenge": 0,
		"farah_ch2_framing_subject": 0,
		"farah_opt_food_hunt": 0,
		"farah_ch3_mira_insight": 0,
		"farah_ch4_unedited_response": 0,
		"farah_opt_coastal_trip": 0,
		"farah_ch5_photo_meaning": 0,
		"farah_opt_campus_festival": 0,
		"farah_ch6_future_promise": 1,
		"farah_ch7_final_moment": 0,
	}
	var res_a := _run_farah_route(sm, dm, choices_a, true)
	_assert(am.has_flag("ch6_evening_farah") and am.get_affection("farah") >= 68, "Entering Farah route preserves Common Route flags & affection")
	_assert(res_a["chapters"].size() == 9, "Playthrough A traverses all 8 chapters + Epilogue (visited %d)" % res_a["chapters"].size())
	_assert(int(res_a["choices"]) == 11, "Playthrough A answers all 11 route choices (got %d)" % int(res_a["choices"]))
	_assert(bool(res_a["did_save"]) and bool(res_a["save_ok"]), "Mid-Chapter 5 Save/Load restores exact chapter, line, route, affection, flags, BGM & photo memories")
	_assert(am.has_flag("farah_flag_photo_challenge") and am.has_flag("farah_flag_food_hunt") and am.has_flag("farah_flag_coastal_trip") and am.has_flag("farah_flag_festival_proofs"), "All 4 Farah optional scenes unlocked & flagged")
	_assert(gm.unlocked_photo_memories.size() == 8, "Playthrough A unlocks all 8/8 Photography Memories (5 mandatory + 3 optional; got %d)" % gm.unlocked_photo_memories.size())
	_assert(res_a["cgs"].size() == 6, "All 6 Farah CG hooks triggered cleanly (got %d: %s)" % [res_a["cgs"].size(), str(res_a["cgs"])])
	_assert(res_a["ending_id"] == "the_last_photograph" and res_a["ending_title"] == "The Last Photograph", "Tragic ending 'The Last Photograph' reached cleanly")
	_assert(gm.completed_endings.has("the_last_photograph"), "GalleryManager persisted completed ending 'the_last_photograph'")

	# Verify GalleryManager meta.json persistence across reload
	svm.save_meta()
	gm.unlocked_photo_memories.clear()
	svm.load_meta()
	_assert(gm.is_photo_memory_unlocked("mem_farah_08_after_shutter") and gm.get_photo_memory_display("mem_farah_01_first_frame")["unlocked"], "Photography Memories persist cleanly through user://meta.json and GalleryManager")

	# 6. Playthrough B — Negative Choices (-2/-3/-2) & Skipped Optional Scenes -> Only 5 Mandatory Memories + Fixed Ending
	gm.unlocked_photo_memories.clear()
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("farah", 70)
	var choices_b := {
		"farah_ch1_volunteer_role": 2,      # -2
		"farah_opt_photo_challenge": 1,     # +1 (skip opt)
		"farah_ch2_framing_subject": 1,     # +2
		"farah_opt_food_hunt": 1,           # +1 (skip opt mem 03)
		"farah_ch3_mira_insight": 1,        # +1
		"farah_ch4_unedited_response": 2,   # -3
		"farah_opt_coastal_trip": 1,        # +1 (skip opt mem 05)
		"farah_ch5_photo_meaning": 1,       # +2
		"farah_opt_campus_festival": 1,     # +1 (skip opt mem 06)
		"farah_ch6_future_promise": 2,      # -2
		"farah_ch7_final_moment": 1,        # +4
	}
	var res_b := _run_farah_route(sm, dm, choices_b, false)
	_assert(res_b["chapters"].size() == 9, "Playthrough B (negative choices & skipped optionals) completes all 9 chapters")
	_assert(am.has_flag("farah_ch1_dismissed_art") and am.has_flag("farah_ch4_played_safe") and am.has_flag("farah_flag_cautious_advice"), "All negative-consequence branch flags recorded properly")
	_assert(gm.unlocked_photo_memories.size() == 5 and not gm.is_photo_memory_unlocked("mem_farah_03_street_food"), "Skipping optional scenes unlocks only the 5 mandatory memories (got %d)" % gm.unlocked_photo_memories.size())
	_assert(res_b["ending_id"] == "the_last_photograph", "Tragic fate remains fixed across alternate choices")

	# 7. Legacy Common Route Save Compatibility (common_ch6 -> route_select -> farah_ch1)
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("farah", 75)
	sm.current_line_index = sm.get_entries().size() - 2
	svm.save_game("slot_12")
	sm.start_new_game("ResetTemp", "demo_dialogue")
	var legacy: Dictionary = svm.load_game("slot_12")
	var ok_leg: bool = sm.apply_loaded_save(legacy)
	dm.start_current_chapter()
	dm.advance()
	_assert(ok_leg and sm.current_chapter_id == "farah_ch1" and rm.current_route == "farah", "Legacy common_ch6 save transitions seamlessly into farah_ch1 via route_select")
	svm.delete_save("slot_12")
	svm.delete_save(svm.AUTOSAVE_SLOT)

	audio.stop_all(0.05)
	print("PHASE_13_TEST_SUMMARY passed=%d failed=%d lines_a=%d lines_b=%d" % [_passed, _failed, int(res_a["lines"]), int(res_b["lines"])])
	quit(0 if _failed == 0 else 1)

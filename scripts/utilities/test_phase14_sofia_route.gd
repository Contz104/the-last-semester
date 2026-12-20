extends SceneTree

## Automated Phase 14 Test Suite: Sofia Route ("The Person Nobody Truly Knew" / Ending: "The Empty Page")
## + Journal Memory System + Gallery/Save/Route Unlock Integration.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase14_sofia_route.gd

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

func _run_sofia_route(sm: Node, dm: Node, choice_map: Dictionary, test_mid_save: bool = false) -> Dictionary:
	var state := {
		"lines": 0,
		"choices": 0,
		"chapters": [],
		"cgs": [],
		"journals": [],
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
	var cb_jmem := func(jid, _jdata):
		if not state["journals"].has(str(jid)):
			state["journals"].append(str(jid))
	var cb_end := func(eid, edata):
		state["ending_id"] = str(eid)
		state["ending_title"] = str(edata.get("title", ""))
		state["finished"] = true
	var cb_fin := func(_ch): state["finished"] = true

	dm.line_displayed.connect(cb_line)
	dm.choices_presented.connect(cb_choice)
	dm.cg_changed.connect(cb_cg)
	gm.journal_memory_unlocked.connect(cb_jmem)
	dm.ending_reached.connect(cb_end)
	dm.chapter_finished.connect(cb_fin)

	var svm := root.get_node("SaveManager")
	var am := root.get_node("AffectionManager")
	var rm := root.get_node("RouteManager")
	var audio := root.get_node("AudioManager")

	dm.select_heroine_route("sofia")

	var guard := 0
	while not bool(state["finished"]) and guard < 1200:
		if test_mid_save and not bool(state["did_save"]) and sm.current_chapter_id == "sofia_ch6" and sm.current_line_index >= 7:
			state["did_save"] = true
			var exp_ch: String = sm.current_chapter_id
			var exp_idx: int = sm.current_line_index
			var exp_aff: int = am.get_affection("sofia")
			var ok_save: bool = svm.save_game("slot_11")
			sm.start_new_game("TempReset", "demo_dialogue")
			gm.unlocked_journal_memories.clear()
			var loaded: Dictionary = svm.load_game("slot_11")
			var ok_load: bool = sm.apply_loaded_save(loaded)
			state["save_ok"] = (
				ok_save and ok_load
				and sm.current_chapter_id == exp_ch
				and sm.current_line_index == exp_idx
				and rm.current_route == "sofia"
				and am.get_affection("sofia") == exp_aff
				and am.has_flag("sofia_flag_library_margins")
				and am.has_flag("sofia_flag_sister_memory")
				and gm.is_journal_memory_unlocked("jmem_sofia_01_quiet_building")
				and gm.is_journal_memory_unlocked("jmem_sofia_06_first_journal")
				and gm.is_journal_memory_unlocked("jmem_sofia_07_empty_room")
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
	gm.journal_memory_unlocked.disconnect(cb_jmem)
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
		"sofia_ch1", "sofia_ch2", "sofia_ch3", "sofia_ch4",
		"sofia_ch5", "sofia_ch6", "sofia_ch7", "sofia_ch8",
		"sofia_epilogue",
	]

	# 1. Verify Route Unlock Enforcement (< 60 strictly blocked)
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("sofia", 55)
	_assert(not rm.can_enter_route("sofia"), "Sofia route locked when affection 55 (< 60)")
	_assert(not dm.select_heroine_route("sofia"), "DialogueManager blocks direct select_heroine_route('sofia') when locked")
	_assert(not sm.load_chapter("sofia_ch1", 0), "StoryManager blocks direct load_chapter('sofia_ch1') when locked")

	# 2. Verify Journal Memory Catalog loads & locked hints are completely spoiler-free
	gm.unlocked_journal_memories.clear()
	var locked_list: Array[Dictionary] = gm.get_all_journal_memories_for_gallery("sofia")
	_assert(locked_list.size() == 8, "Journal Memory catalog defines all 8 Sofia memories (5 mandatory + 3 optional)")
	var spoilers_found := false
	for item in locked_list:
		var desc_l := str(item.get("description", "")).to_lower()
		if (
			str(item.get("title", "")) != "??? (Locked Journal Entry)"
			or desc_l.contains("disappear")
			or desc_l.contains("ran away")
			or desc_l.contains("tragedy")
			or desc_l.contains("empty page")
			or desc_l.contains("intercept")
			or desc_l.contains("london")
		):
			spoilers_found = true
	_assert(not spoilers_found, "All locked journal memory descriptions are completely spoiler-free")

	# 3. Load & asset audit across all 9 Sofia Route files (with Sofia unlocked >= 60)
	am.set_affection("sofia", 64)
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

	_assert(missing_bgs.is_empty(), "Zero missing backgrounds across all 9 Sofia Route files (missing: %s)" % str(missing_bgs))
	_assert(missing_chars.is_empty(), "Zero missing character sprites across all 9 Sofia Route files (missing: %s)" % str(missing_chars))
	for cg_file in [
		"cg_sofia_01_old_building.jpg",
		"cg_sofia_02_library.jpg",
		"cg_sofia_03_cafe.jpg",
		"cg_sofia_04_journal.jpg",
		"cg_sofia_05_emotional.jpg",
		"cg_sofia_06_empty_page.jpg",
	]:
		_assert(DialogueEngine.load_background_texture("res://assets/cg/" + cg_file) != null, "Imported Sofia CG %s loads cleanly" % cg_file)
	_assert(audio.play_bgm("sofia", 0.05), "AudioManager plays 'sofia' BGM cleanly")
	audio.stop_all(0.05)

	# 4. Verify all four heroine routes are now present and intact
	_assert(
		FileAccess.file_exists("res://data/dialogue/aisyah_ch1.json")
		and FileAccess.file_exists("res://data/dialogue/nadia_ch1.json")
		and FileAccess.file_exists("res://data/dialogue/farah_ch1.json")
		and FileAccess.file_exists("res://data/dialogue/sofia_ch1.json"),
		"All 4 heroine routes (Aisyah, Nadia, Farah, Sofia) present and intact"
	)

	# 5. Playthrough A — All 3 Optional Scenes, Mid-Ch6 Save/Load (with Journal Persistence), All 8 Journals & 6 CG Hooks
	gm.unlocked_journal_memories.clear()
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("sofia", 66)
	am.set_flag("opt_sofia_book_recommend", true)
	am.set_flag("ch6_evening_sofia", true)
	var choices_a := {
		"sofia_ch1_book_return": 0,      # +3
		"sofia_opt_library_talk": 0,     # +3 optional jmem 03 + cg 03
		"sofia_ch2_journal_respect": 0,  # +3
		"sofia_opt_psych_thesis": 0,     # +3 optional jmem 04
		"sofia_ch3_mirror_question": 0,  # +3
		"sofia_ch4_confession": 0,       # +4
		"sofia_ch5_family_response": 0,  # +3
		"sofia_opt_evening_walk": 0,     # +3 optional jmem 06
		"sofia_ch6_freedom_talk": 0,     # +4
		"sofia_ch7_final_promise": 0,    # +4
	}
	var res_a := _run_sofia_route(sm, dm, choices_a, true)
	_assert(am.has_flag("ch6_evening_sofia") and am.get_affection("sofia") >= 66, "Entering Sofia route preserves Common Route flags & affection")
	_assert(res_a["chapters"].size() == 9, "Playthrough A traverses all 8 chapters + Epilogue (visited %d)" % res_a["chapters"].size())
	_assert(int(res_a["choices"]) == 10, "Playthrough A answers all 10 route choices (got %d)" % int(res_a["choices"]))
	_assert(bool(res_a["did_save"]) and bool(res_a["save_ok"]), "Mid-Chapter 6 Save/Load restores exact chapter, line, route, affection, flags, BGM, ambient & journal memories")
	_assert(am.has_flag("sofia_flag_library_margins") and am.has_flag("sofia_flag_psych_ambition") and am.has_flag("sofia_flag_sister_memory"), "All 3 Sofia optional scenes unlocked & flagged")
	_assert(gm.unlocked_journal_memories.size() == 8, "Playthrough A unlocks all 8/8 Journal Memories (5 mandatory + 3 optional; got %d)" % gm.unlocked_journal_memories.size())
	_assert(res_a["cgs"].size() == 6, "All 6 Sofia CG hooks triggered cleanly (got %d: %s)" % [res_a["cgs"].size(), str(res_a["cgs"])])
	_assert(res_a["ending_id"] == "the_empty_page" and res_a["ending_title"] == "The Empty Page", "Tragic ending 'The Empty Page' reached cleanly")
	_assert(gm.completed_endings.has("the_empty_page"), "GalleryManager persisted completed ending 'the_empty_page'")

	# Verify GalleryManager meta.json persistence across reload
	svm.save_meta()
	gm.unlocked_journal_memories.clear()
	svm.load_meta()
	_assert(gm.is_journal_memory_unlocked("jmem_sofia_08_final_entry") and gm.get_journal_memory_display("jmem_sofia_01_quiet_building")["unlocked"], "Journal Memories persist cleanly through user://meta.json and GalleryManager")

	# 6. Playthrough B — Negative Choices (-2/-3/-2/-2) & Skipped Optional Scenes -> Only 5 Mandatory Journals + Fixed Ending
	gm.unlocked_journal_memories.clear()
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("sofia", 68)
	var choices_b := {
		"sofia_ch1_book_return": 2,      # -2
		"sofia_opt_library_talk": 1,     # +1 (skip opt jmem 03)
		"sofia_ch2_journal_respect": 1,  # -3
		"sofia_opt_psych_thesis": 1,     # +1 (skip opt jmem 04)
		"sofia_ch3_mirror_question": 1,  # +1
		"sofia_ch4_confession": 2,       # -2
		"sofia_ch5_family_response": 1,  # -2
		"sofia_opt_evening_walk": 1,     # +1 (skip opt jmem 06)
		"sofia_ch6_freedom_talk": 1,     # +1
		"sofia_ch7_final_promise": 1,    # +2
	}
	var res_b := _run_sofia_route(sm, dm, choices_b, false)
	_assert(res_b["chapters"].size() == 9, "Playthrough B (negative choices & skipped optionals) completes all 9 chapters")
	_assert(am.has_flag("sofia_ch1_probed_fast") and am.has_flag("sofia_ch2_peeked_journal") and am.has_flag("sofia_ch4_hesitated") and am.has_flag("sofia_ch5_pushed_rebel"), "All 4 negative-consequence branch flags recorded properly")
	_assert(gm.unlocked_journal_memories.size() == 5 and not gm.is_journal_memory_unlocked("jmem_sofia_03_annotated_margins") and not gm.is_journal_memory_unlocked("jmem_sofia_04_psych_alcove") and not gm.is_journal_memory_unlocked("jmem_sofia_06_first_journal"), "Skipping optional scenes unlocks only the 5 mandatory journal memories (got %d)" % gm.unlocked_journal_memories.size())
	_assert(res_b["ending_id"] == "the_empty_page", "Tragic fate remains fixed across alternate choices")

	# 7. Legacy Common Route Save Compatibility (common_ch6 -> route_select -> sofia_ch1)
	sm.start_new_game("Aiman Hakimi", "common_ch6")
	am.set_affection("sofia", 72)
	sm.current_line_index = sm.get_entries().size() - 2
	svm.save_game("slot_12")
	sm.start_new_game("ResetTemp", "demo_dialogue")
	var legacy: Dictionary = svm.load_game("slot_12")
	var ok_leg: bool = sm.apply_loaded_save(legacy)
	dm.start_current_chapter()
	dm.advance()
	_assert(ok_leg and sm.current_chapter_id == "sofia_ch1" and rm.current_route == "sofia", "Legacy common_ch6 save transitions seamlessly into sofia_ch1 via route_select")
	svm.delete_save("slot_12")
	svm.delete_save(svm.AUTOSAVE_SLOT)

	audio.stop_all(0.05)
	print("PHASE_14_TEST_SUMMARY passed=%d failed=%d lines_a=%d lines_b=%d" % [_passed, _failed, int(res_a["lines"]), int(res_b["lines"])])
	quit(0 if _failed == 0 else 1)

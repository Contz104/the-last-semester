extends SceneTree

## Automated Phase 9 Test Suite: Full Prologue Playthrough, Asset Audit, Choices,
## Affection & Flag Checks, Title Cards, and Mid-Prologue Save/Load.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase9_prologue.gd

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

func _run_all_tests() -> void:
	var sm := root.get_node("StoryManager")
	var dm := root.get_node("DialogueManager")
	var am := root.get_node("AffectionManager")
	var rm := root.get_node("RouteManager")
	var svm := root.get_node("SaveManager")

	# 1. Static asset verification across prologue_01, prologue_02, prologue_03
	var missing_bgs: Array[String] = []
	var missing_chars: Array[String] = []
	for ch_id in ["prologue_01", "prologue_02", "prologue_03"]:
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

	_assert(missing_bgs.is_empty(), "All Prologue backgrounds resolve to real imported textures (missing: %s)" % str(missing_bgs))
	_assert(missing_chars.is_empty(), "All Prologue character sprites resolve to real imported PNGs (missing: %s)" % str(missing_chars))

	# 2. Full Playthrough (Warm Path: option 0 on all 6 choices) + Mid-Prologue Save/Load check
	var state := {
		"lines": 0,
		"choices_hit": 0,
		"title_cards": [],
		"finished": false,
		"saved_midway": false,
		"route_selected": false,
	}

	dm.line_displayed.connect(func(_sid, _sname, _col, _txt):
		state["lines"] += 1
	)
	dm.choices_presented.connect(func(_prompt, _choices):
		state["choices_hit"] += 1
	)
	dm.title_card_requested.connect(func(_ov, title, _sub, _dur):
		state["title_cards"].append(str(title))
	)
	dm.route_selection_requested.connect(func(_elig):
		state["route_selected"] = true
	)
	dm.chapter_finished.connect(func(_ch):
		state["finished"] = true
	)

	sm.start_new_game("Aiman Hakimi", "prologue_01")
	dm.start_current_chapter()

	var guard := 0
	while not bool(state["finished"]) and sm.current_chapter_id.begins_with("prologue") and guard < 400:
		if dm.is_waiting_for_choice:
			dm.select_choice(0)
			# Test mid-prologue save/load right after Choice 3 (Aisyah in library)
			if int(state["choices_hit"]) == 3 and not bool(state["saved_midway"]):
				state["saved_midway"] = true
				_assert(svm.save_game("slot_12"), "Mid-prologue save to slot_12 succeeds")
				var saved_ch: String = sm.current_chapter_id
				var saved_idx: int = sm.current_line_index
				sm.start_new_game("TempReset", "demo_dialogue")
				var loaded: Dictionary = svm.load_game("slot_12")
				_assert(sm.apply_loaded_save(loaded), "Mid-prologue load restores cleanly")
				_assert(sm.current_chapter_id == saved_ch and sm.current_line_index == saved_idx, "Mid-prologue chapter & line index restored accurately")
				_assert(sm.player_name == "Aiman Hakimi" and am.get_affection("aisyah") == 6, "Mid-prologue player name & Aisyah affection restored")
				svm.delete_save("slot_12")
		else:
			if sm.current_chapter_id == "prologue_03" and sm.current_line_index >= sm.get_entries().size() - 1:
				state["finished"] = true
				break
			dm.advance()
		guard += 1

	_assert(bool(state["finished"]), "Full Prologue (prologue_01 -> 02 -> 03) completes cleanly")
	_assert(int(state["choices_hit"]) == 6, "All 6 Prologue player choices presented and answered (got %d)" % int(state["choices_hit"]))
	_assert(state["title_cards"].size() == 2 and state["title_cards"][0] == "THE LAST SEMESTER" and state["title_cards"][1] == "Chapter 0 — The Beginning", "Both opening and closing title cards fired accurately: %s" % str(state["title_cards"]))
	_assert(am.get_affection("aisyah") == 6 and am.get_affection("nadia") == 6 and am.get_affection("farah") == 6 and am.get_affection("sofia") == 6, "Warm choices grant balanced +6 affection to each heroine")
	_assert(am.has_flag("prologue_shared_table_aisyah") and am.has_flag("prologue_accepted_nadia_rivalry") and am.has_flag("prologue_played_along_farah") and am.has_flag("prologue_opened_up_sofia"), "Prologue story flags saved properly")
	_assert(not bool(state["route_selected"]) and rm.current_route == "prologue", "No unintended route selection occurred during Prologue")

	# Clean up autosave written during automated test
	svm.delete_save(svm.AUTOSAVE_SLOT)

	print("PHASE_9_TEST_SUMMARY passed=%d failed=%d lines=%d" % [_passed, _failed, int(state["lines"])])
	quit(0 if _failed == 0 else 1)

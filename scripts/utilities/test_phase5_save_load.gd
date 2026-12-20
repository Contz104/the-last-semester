extends SceneTree

## Automated Phase 5 Test Suite: Save Slots, Quick Save/Load, Autosave,
## Full Gameplay Restoration, Version Migration, and Corrupted Save Handling.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase5_save_load.gd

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
	var svm := root.get_node("SaveManager")
	var sm := root.get_node("StoryManager")
	var dm := root.get_node("DialogueManager")
	var am := root.get_node("AffectionManager")
	var rm := root.get_node("RouteManager")
	var gm := root.get_node("GalleryManager")

	var test_slots: Array[String] = ["slot_1", "slot_2", "slot_10", "slot_12", svm.AUTOSAVE_SLOT, svm.QUICKSAVE_SLOT]
	for s in test_slots:
		svm.delete_save(s)

	# 1. Empty slots
	_assert(svm.get_slot_summary("slot_1").is_empty(), "Empty slot_1 returns empty summary")
	_assert(not svm.has_quick_save(), "has_quick_save() is false when no quick save exists")
	_assert(svm.quick_load().is_empty(), "quick_load() safely returns empty dict when absent")

	# 2. Save full gameplay state across multiple slots
	sm.start_new_game("Zulhakim", "demo_choices")
	dm.start_current_chapter()
	dm.advance() # choice
	dm.select_choice(0) # Aisyah +6, flag helped_aisyah_library, choice recorded
	am.set_affection("nadia", 12)
	am.set_affection("farah", 8)
	am.set_affection("sofia", 19)
	rm.set_route("common")
	gm.unlock_cg("cg_library_first_meet")
	gm.mark_ending_completed("the_last_promise")
	svm.playtime_seconds = 3725.0 # 01:02:05

	_assert(svm.save_game("slot_1"), "Save to slot_1 succeeds")
	_assert(svm.save_game("slot_10"), "Save to slot_10 succeeds")
	_assert(svm.save_game("slot_12"), "Save to slot_12 succeeds")

	var sum1: Dictionary = svm.get_slot_summary("slot_1")
	_assert(not sum1.is_empty() and not bool(sum1.get("corrupted", false)), "slot_1 summary is valid")
	_assert(str(sum1.get("playtime_display", "")) == "01:02:05", "slot_1 summary formats playtime 01:02:05")
	_assert(str(sum1.get("route", "")) == "Common", "slot_1 summary reports route Common")
	_assert(str(sum1.get("location", "")).contains("Library"), "slot_1 summary reports current location")
	_assert(str(sum1.get("lead_character_id", "")) == "aisyah", "slot_1 summary records lead character portrait ID")

	# 3. Reset runtime state and load slot_1 to verify complete restoration
	sm.start_new_game("OtherName", "demo_dialogue")
	_assert(am.get_affection("aisyah") == 0 and sm.player_name == "OtherName", "State reset before load verification")

	var loaded: Dictionary = svm.load_game("slot_1")
	_assert(not loaded.is_empty() and sm.apply_loaded_save(loaded), "load_game + apply_loaded_save succeeds for slot_1")
	_assert(sm.player_name == "Zulhakim", "Restored custom player name")
	_assert(sm.current_chapter_id == "demo_choices" and sm.current_line_index == 2, "Restored chapter and dialogue position")
	_assert(am.get_affection("aisyah") == 6 and am.get_affection("nadia") == 12 and am.get_affection("farah") == 8 and am.get_affection("sofia") == 19, "Restored all four heroine affection values")
	_assert(am.has_flag("helped_aisyah_library"), "Restored story flag")
	_assert(str(am.get_recorded_choice("campus_afternoon_plan")) == "study_aisyah", "Restored previous player choice")
	_assert(rm.current_route == "common", "Restored current route")
	_assert(int(svm.playtime_seconds) == 3725, "Restored playtime")

	# 4. Overwrite & Delete
	sm.player_name = "UpdatedPlayer"
	_assert(svm.save_game("slot_1"), "Overwriting slot_1 succeeds")
	_assert(str(svm.get_slot_summary("slot_1").get("player_name", "")) == "UpdatedPlayer", "Overwrite updated slot_1 player_name")
	_assert(svm.delete_save("slot_10"), "Deleting slot_10 succeeds")
	_assert(svm.get_slot_summary("slot_10").is_empty(), "Deleted slot_10 is now empty")

	# 5. Quick Save & Quick Load
	_assert(svm.quick_save(), "quick_save() succeeds")
	_assert(svm.has_quick_save(), "has_quick_save() is true after quick_save()")
	sm.player_name = "TempName"
	var ql: Dictionary = svm.quick_load()
	_assert(not ql.is_empty() and sm.apply_loaded_save(ql) and sm.player_name == "UpdatedPlayer", "quick_load() restores state cleanly")

	# 6. Autosave
	_assert(svm.trigger_autosave("milestone_test"), "trigger_autosave() succeeds")
	_assert(svm.slot_exists(svm.AUTOSAVE_SLOT), "Autosave file exists")

	# 7. Corrupted JSON handling (must NOT crash and must NOT silently erase file)
	var err_tracker := {"count": 0}
	svm.save_error.connect(func(_sid, _msg): err_tracker["count"] += 1)
	var bad_path: String = svm.get_slot_path("slot_2")
	var bf := FileAccess.open(bad_path, FileAccess.WRITE)
	bf.store_string("{ this is broken json !!!")
	bf.close()

	var bad_load: Dictionary = svm.load_game("slot_2")
	_assert(bad_load.is_empty(), "Corrupted JSON save safely returns empty dict without crashing")
	_assert(err_tracker["count"] >= 1, "Corrupted JSON emits save_error signal")
	_assert(svm.slot_exists("slot_2"), "Corrupted save file is NOT silently deleted")
	var bad_sum: Dictionary = svm.get_slot_summary("slot_2")
	_assert(bool(bad_sum.get("corrupted", false)), "get_slot_summary flags corrupted slot_2")
	_assert(svm.get_most_recent_slot_id() != "slot_2", "Continue/most-recent skips corrupted slot_2")

	# 8. Save v1 -> v2 migration
	var v1_path: String = svm.get_slot_path("slot_12")
	var v1_file := FileAccess.open(v1_path, FileAccess.WRITE)
	v1_file.store_string(JSON.stringify({
		"save_version": 1,
		"timestamp": "2026-01-01 12:00:00",
		"unix_time": 1000,
		"story": {"chapter_id": "demo_dialogue", "line_index": 3, "player_name": "LegacyAiman"},
		"route": {"current_route": "prologue"},
		"affection": {"affection": {"aisyah": 3, "nadia": 0, "farah": 0, "sofia": 0}, "flags": {}}
	}))
	v1_file.close()
	var migrated: Dictionary = svm.load_game("slot_12")
	_assert(int(migrated.get("save_version", 0)) == svm.SAVE_VERSION and migrated.has("playtime_seconds"), "v1 save migrates cleanly to v2")

	# Clean up test files
	for s in test_slots:
		svm.delete_save(s)

	print("PHASE_5_TEST_SUMMARY passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

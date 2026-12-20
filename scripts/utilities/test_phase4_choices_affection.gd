extends SceneTree

## Automated Phase 4 Test Suite: Choice, Affection, Milestones, Conditions, Route Selection & Phase 3 Regression.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase4_choices_affection.gd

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
	var am := root.get_node("AffectionManager")
	var rm := root.get_node("RouteManager")
	var sm := root.get_node("StoryManager")
	var dm := root.get_node("DialogueManager")

	# 1. Initialization
	am.reset()
	_assert(am.get_affection("aisyah") == 0 and am.get_affection("nadia") == 0 and am.get_affection("farah") == 0 and am.get_affection("sofia") == 0, "Affection initializes to 0 for all four heroines")
	_assert(am.get_milestone_name("aisyah") == "Stranger", "Initial milestone is Stranger")

	# 2. Affection increase & signals
	var sig_state := {"aff_events": 0, "milestone_events": []}
	am.affection_changed.connect(func(_h, _o, _n): sig_state["aff_events"] += 1)
	am.milestone_changed.connect(func(h, o, n): sig_state["milestone_events"].append("%s:%s->%s" % [h, o, n]))

	am.add_affection("aisyah", 12)
	_assert(am.get_affection("aisyah") == 12 and sig_state["aff_events"] == 1, "Affection increases and emits affection_changed")
	_assert(am.get_milestone_name("aisyah") == "Acquaintance", "Milestone updates to Acquaintance at 12")

	# 3. Affection decrease
	am.add_affection("aisyah", -4)
	_assert(am.get_affection("aisyah") == 8 and am.get_milestone_name("aisyah") == "Stranger", "Affection decreases and reverts milestone cleanly")

	# 4. Boundaries & invalid heroine
	am.add_affection("aisyah", -999)
	_assert(am.get_affection("aisyah") == 0, "Lower affection boundary clamped at 0")
	am.add_affection("aisyah", 999)
	_assert(am.get_affection("aisyah") == 100, "Upper affection boundary clamped at 100")
	am.add_affection("unknown_npc", 10)
	_assert(am.get_affection("unknown_npc") == 0, "Unknown heroine ID safely ignored")

	# 5. All 5 relationship milestones (0-19 Stranger/Acquaintance, 20-39 Friend, 40-59 Close Friend, 60+ Romantic Interest)
	am.reset()
	am.set_affection("nadia", 0)
	_assert(am.get_milestone_name("nadia") == "Stranger", "Threshold 0 = Stranger")
	am.set_affection("nadia", 10)
	_assert(am.get_milestone_name("nadia") == "Acquaintance", "Threshold 10 = Acquaintance")
	am.set_affection("nadia", 20)
	_assert(am.get_milestone_name("nadia") == "Friend", "Threshold 20 = Friend")
	am.set_affection("nadia", 40)
	_assert(am.get_milestone_name("nadia") == "Close Friend", "Threshold 40 = Close Friend")
	am.set_affection("nadia", 60)
	_assert(am.get_milestone_name("nadia") == "Romantic Interest", "Threshold 60 = Romantic Interest")

	# 6. Story flag & condition evaluation
	am.reset()
	am.set_flag("helped_aisyah", true)
	am.set_affection("aisyah", 25)
	am.record_choice("weekend_plan", "library")
	_assert(am.evaluate_condition({"require_flag": "helped_aisyah", "min_milestone": {"aisyah": "Friend"}, "choice_equals": {"weekend_plan": "library"}}), "Composite condition evaluates true when satisfied")
	_assert(not am.evaluate_condition({"forbid_flag": "helped_aisyah"}), "forbid_flag rejects when flag is true")
	_assert(not am.evaluate_condition({"min_affection": {"aisyah": 30}}), "min_affection rejects when below threshold")

	# 7 & 8. Choice selection, invalid choice handling, branching, conditional dialogue & reconvergence
	var branch_lines: Array[String] = []
	var branch_state := {"finished": false}
	dm.line_displayed.connect(func(_sid, _sname, _col, txt): branch_lines.append(str(txt)))
	dm.chapter_finished.connect(func(_ch): branch_state["finished"] = true)

	sm.start_new_game("Aiman Hakimi", "demo_choices")
	dm.start_current_chapter()
	dm.advance() # Moves from opening line to 4-option choice
	_assert(dm.is_waiting_for_choice, "Choice entry pauses dialogue progression")
	_assert(not dm.select_choice(-1), "Negative choice index safely rejected")
	_assert(not dm.select_choice(99), "Out-of-bounds choice index safely rejected")
	_assert(dm.is_waiting_for_choice, "Invalid choice leaves choice state intact")

	_assert(dm.select_choice(1), "Valid choice selection (index 1: Nadia branch) succeeds")
	_assert(am.get_affection("nadia") == 6, "Choice applies positive affection (+6 Nadia)")
	_assert(am.get_affection("farah") == 0, "Choice negative affection (-1 Farah) clamps cleanly at 0")
	_assert(am.has_flag("competed_with_nadia"), "Choice sets story flag")
	_assert(str(am.get_recorded_choice("campus_afternoon_plan")) == "code_nadia", "Choice records choice_id and option id")

	var guard := 0
	while not bool(branch_state["finished"]) and guard < 30:
		dm.advance()
		guard += 1
	_assert(bool(branch_state["finished"]), "Branch reconverges and completes chapter cleanly")
	var saw_nadia_cond := false
	var saw_aisyah_cond := false
	for l in branch_lines:
		if l.contains("coding sprint with Nadia"):
			saw_nadia_cond = true
		if l.contains("Aisyah's famous library cookies"):
			saw_aisyah_cond = true
	_assert(saw_nadia_cond and not saw_aisyah_cond, "Conditional dialogue displays only matching branch reactions")

	# 9. Route selection — single eligible heroine (threshold 60)
	am.reset()
	am.set_affection("aisyah", 40)
	am.set_affection("nadia", 75)
	am.set_affection("farah", 30)
	am.set_affection("sofia", 45)
	var r1: Dictionary = rm.evaluate_route_selection()
	_assert(r1["status"] == "selected" and r1["selected"] == "nadia", "Route selection selects sole eligible heroine (Nadia)")

	# 10. Route selection — tie handling (eligible heroines only)
	am.reset()
	am.set_affection("aisyah", 70)
	am.set_affection("sofia", 70)
	am.set_affection("nadia", 45)
	var r2: Dictionary = rm.evaluate_route_selection()
	_assert(r2["status"] == "tie" and r2["eligible"].size() == 2 and r2["eligible"].has("aisyah") and r2["eligible"].has("sofia"), "Route selection detects tie between eligible Aisyah and Sofia")

	# 11. Route selection — no eligible heroine enters Neutral Conclusion
	am.reset()
	am.set_affection("aisyah", 40)
	am.set_affection("nadia", 55)
	var r3: Dictionary = rm.evaluate_route_selection()
	_assert(r3["status"] == "none_eligible" and r3["eligible"].is_empty() and r3["neutral_chapter"] == "common_neutral_ending", "Route selection routes to Neutral Conclusion when none meet threshold 60")

	# 12. Save preparation payload
	var aff_payload: Dictionary = am.serialize()
	var route_payload: Dictionary = rm.serialize()
	_assert(aff_payload.has("affection") and aff_payload.has("flags") and aff_payload.has("recorded_choices") and aff_payload.has("milestones"), "AffectionManager.serialize exposes affection, flags, choices, milestones")
	_assert(route_payload.has("current_route"), "RouteManager.serialize exposes current_route")

	# 13. Phase 3 regression check (demo_dialogue.json)
	branch_state["finished"] = false
	sm.start_new_game("Aiman Hakimi", "demo_dialogue")
	dm.start_current_chapter()
	var p3_guard := 0
	while not bool(branch_state["finished"]) and p3_guard < 40:
		dm.advance()
		p3_guard += 1
	_assert(bool(branch_state["finished"]) and dm.history.size() == 12, "Phase 3 demo_dialogue.json regression passes (12 lines)")

	print("PHASE_4_TEST_SUMMARY passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

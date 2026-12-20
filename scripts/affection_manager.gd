extends Node

## Tracks hidden heroine affection values, configurable relationship milestones,
## story flags, recorded choices, and generic condition evaluation (Phase 4).

signal affection_changed(heroine_id: String, old_value: int, new_value: int)
signal milestone_changed(heroine_id: String, old_stage: String, new_stage: String)
signal flag_changed(flag_name: String, value: Variant)
signal choice_recorded(choice_id: String, option_id: Variant)

const HEROINES: Array[String] = ["aisyah", "nadia", "farah", "sofia"]
const MIN_AFFECTION: int = 0
const MAX_AFFECTION: int = 100

## Single source of truth for relationship stages (kept separate from RouteManager route-unlock thresholds).
## Bands: 0-19 Stranger/Acquaintance, 20-39 Friend, 40-59 Close Friend, 60+ Romantic Interest.
const RELATIONSHIP_MILESTONES: Array[Dictionary] = [
	{"id": "stranger", "name": "Stranger", "min_affection": 0},
	{"id": "acquaintance", "name": "Acquaintance", "min_affection": 10},
	{"id": "friend", "name": "Friend", "min_affection": 20},
	{"id": "close_friend", "name": "Close Friend", "min_affection": 40},
	{"id": "romantic_interest", "name": "Romantic Interest", "min_affection": 60},
]

var _affection: Dictionary = {}
var _flags: Dictionary = {}
var _recorded_choices: Dictionary = {} # choice_id -> option_id or index

func _ready() -> void:
	reset()

func reset() -> void:
	_affection.clear()
	for heroine in HEROINES:
		_affection[heroine] = 0
	_flags.clear()
	_recorded_choices.clear()

func is_valid_heroine(heroine_id: String) -> bool:
	return HEROINES.has(heroine_id.to_lower())

func add_affection(heroine_id: String, amount: int) -> int:
	var id := heroine_id.to_lower()
	if not is_valid_heroine(id):
		push_warning("AffectionManager: Ignoring unknown heroine_id '%s'" % heroine_id)
		return 0
	var old_val := int(_affection.get(id, 0))
	var old_stage := get_milestone_name(id)
	var new_val := clampi(old_val + amount, MIN_AFFECTION, MAX_AFFECTION)
	_affection[id] = new_val
	if new_val != old_val:
		affection_changed.emit(id, old_val, new_val)
		var new_stage := get_milestone_name(id)
		if new_stage != old_stage:
			milestone_changed.emit(id, old_stage, new_stage)
	return new_val

func set_affection(heroine_id: String, value: int) -> int:
	var id := heroine_id.to_lower()
	if not is_valid_heroine(id):
		push_warning("AffectionManager: Ignoring unknown heroine_id '%s'" % heroine_id)
		return 0
	var current := int(_affection.get(id, 0))
	return add_affection(id, clampi(value, MIN_AFFECTION, MAX_AFFECTION) - current)

func get_affection(heroine_id: String) -> int:
	return int(_affection.get(heroine_id.to_lower(), 0))

func get_all_affection() -> Dictionary:
	return _affection.duplicate(true)

func get_milestone_for_value(value: int) -> Dictionary:
	var clamped := clampi(value, MIN_AFFECTION, MAX_AFFECTION)
	var best: Dictionary = RELATIONSHIP_MILESTONES[0]
	for stage in RELATIONSHIP_MILESTONES:
		if clamped >= int(stage["min_affection"]):
			best = stage
	return best

func get_milestone(heroine_id: String) -> Dictionary:
	return get_milestone_for_value(get_affection(heroine_id))

func get_milestone_name(heroine_id: String) -> String:
	return str(get_milestone(heroine_id).get("name", "Stranger"))

func get_milestone_index(heroine_id: String) -> int:
	var current_id := str(get_milestone(heroine_id).get("id", "stranger"))
	for i in range(RELATIONSHIP_MILESTONES.size()):
		if str(RELATIONSHIP_MILESTONES[i]["id"]) == current_id:
			return i
	return 0

func get_all_milestones() -> Dictionary:
	var result := {}
	for heroine in HEROINES:
		result[heroine] = get_milestone_name(heroine)
	return result

func has_reached_milestone(heroine_id: String, stage_id_or_name: String) -> bool:
	var target := stage_id_or_name.to_lower().replace(" ", "_")
	var target_idx := -1
	for i in range(RELATIONSHIP_MILESTONES.size()):
		var st: Dictionary = RELATIONSHIP_MILESTONES[i]
		if str(st["id"]) == target or str(st["name"]).to_lower() == stage_id_or_name.to_lower():
			target_idx = i
			break
	if target_idx == -1:
		return false
	return get_milestone_index(heroine_id) >= target_idx

func set_flag(flag_name: String, value: Variant = true) -> void:
	_flags[flag_name] = value
	flag_changed.emit(flag_name, value)

func get_flag(flag_name: String, default_value: Variant = false) -> Variant:
	return _flags.get(flag_name, default_value)

func has_flag(flag_name: String) -> bool:
	return bool(_flags.get(flag_name, false))

func record_choice(choice_id: String, option_id: Variant) -> void:
	if choice_id == "":
		return
	_recorded_choices[choice_id] = option_id
	choice_recorded.emit(choice_id, option_id)

func get_recorded_choice(choice_id: String, default_value: Variant = null) -> Variant:
	return _recorded_choices.get(choice_id, default_value)

func get_all_recorded_choices() -> Dictionary:
	return _recorded_choices.duplicate(true)

## Generic condition evaluator decoupled from any specific heroine.
## Supports: require_flag, forbid_flag, flags, min_affection, max_affection,
## min_milestone, choice_equals, route_eligible.
func evaluate_condition(cond: Dictionary) -> bool:
	if cond.is_empty():
		return true

	if cond.has("require_flag") and not has_flag(str(cond["require_flag"])):
		return false
	if cond.has("forbid_flag") and has_flag(str(cond["forbid_flag"])):
		return false

	if cond.has("flags") and cond["flags"] is Dictionary:
		for fname in cond["flags"].keys():
			if get_flag(str(fname), false) != cond["flags"][fname]:
				return false

	if cond.has("min_affection") and cond["min_affection"] is Dictionary:
		for hid in cond["min_affection"].keys():
			if get_affection(str(hid)) < int(cond["min_affection"][hid]):
				return false

	if cond.has("max_affection") and cond["max_affection"] is Dictionary:
		for hid in cond["max_affection"].keys():
			if get_affection(str(hid)) > int(cond["max_affection"][hid]):
				return false

	if cond.has("min_milestone") and cond["min_milestone"] is Dictionary:
		for hid in cond["min_milestone"].keys():
			if not has_reached_milestone(str(hid), str(cond["min_milestone"][hid])):
				return false

	if cond.has("choice_equals") and cond["choice_equals"] is Dictionary:
		for cid in cond["choice_equals"].keys():
			if str(get_recorded_choice(str(cid), "")) != str(cond["choice_equals"][cid]):
				return false

	if cond.has("route_eligible") and RouteManager:
		var req_heroine := str(cond["route_eligible"]).to_lower()
		var eval_res := RouteManager.evaluate_route_selection()
		var eligible: Array = eval_res.get("eligible", [])
		if not eligible.has(req_heroine):
			return false

	return true

func serialize() -> Dictionary:
	return {
		"affection": _affection.duplicate(true),
		"flags": _flags.duplicate(true),
		"recorded_choices": _recorded_choices.duplicate(true),
		"milestones": get_all_milestones(),
	}

func deserialize(data: Dictionary) -> void:
	reset()
	var saved_aff: Dictionary = data.get("affection", {})
	for heroine in HEROINES:
		_affection[heroine] = clampi(int(saved_aff.get(heroine, 0)), MIN_AFFECTION, MAX_AFFECTION)
	var saved_flags: Dictionary = data.get("flags", {})
	_flags = saved_flags.duplicate(true)
	var saved_choices: Dictionary = data.get("recorded_choices", {})
	_recorded_choices = saved_choices.duplicate(true)

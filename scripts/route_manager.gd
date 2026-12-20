extends Node

## Manages active route, independently configurable per-heroine route unlock thresholds,
## strict locked-route access prevention, multi-eligible/tie player selection,
## and neutral conclusion fallback (when no heroine meets eligibility).

signal route_changed(new_route: String)
signal route_thresholds_changed(thresholds: Dictionary)
signal locked_route_blocked(heroine_id: String, current_affection: int, required_threshold: int)

const ROUTE_PROLOGUE := "prologue"
const ROUTE_COMMON := "common"
const ROUTE_NEUTRAL := "neutral"
const NEUTRAL_CONCLUSION_CHAPTER := "common_neutral_ending"

const DEFAULT_ROUTE_THRESHOLD: int = 60
## Backwards-compatible alias for default route eligibility threshold.
const MIN_ROUTE_AFFECTION_THRESHOLD: int = DEFAULT_ROUTE_THRESHOLD

const HEROINE_ROUTES := {
	"aisyah": {
		"name": "Aisyah",
		"title": "The Childhood Dream",
		"programme": "Medicine",
		"theme": "The Meaning of Time",
		"start_chapter": "aisyah_ch1",
		"chapter_prefix": "aisyah_",
		"ending_id": "the_last_promise",
		"ending_title": "The Last Promise",
	},
	"nadia": {
		"name": "Nadia",
		"title": "The Impossible Rival",
		"programme": "Computer Science",
		"theme": "The Things We Cannot Control",
		"start_chapter": "nadia_ch1",
		"chapter_prefix": "nadia_",
		"ending_id": "the_unfinished_code",
		"ending_title": "The Unfinished Code",
	},
	"farah": {
		"name": "Farah",
		"title": "The Sunshine",
		"programme": "Mass Communication",
		"theme": "Memories That Stay",
		"start_chapter": "farah_ch1",
		"chapter_prefix": "farah_",
		"ending_id": "the_last_photograph",
		"ending_title": "The Last Photograph",
	},
	"sofia": {
		"name": "Sofia",
		"title": "The Girl Behind the Smile",
		"programme": "Psychology",
		"theme": "The Person Nobody Truly Knew",
		"start_chapter": "sofia_ch1",
		"chapter_prefix": "sofia_",
		"ending_id": "the_empty_page",
		"ending_title": "The Empty Page",
	},
}

var current_route: String = ROUTE_PROLOGUE
var _route_thresholds: Dictionary = {}

func _ready() -> void:
	reset_route_thresholds()

func reset() -> void:
	set_route(ROUTE_PROLOGUE)

func reset_route_thresholds() -> void:
	_route_thresholds.clear()
	for heroine_id in HEROINE_ROUTES.keys():
		_route_thresholds[heroine_id] = DEFAULT_ROUTE_THRESHOLD
	route_thresholds_changed.emit(_route_thresholds.duplicate(true))

func get_route_threshold(heroine_id: String) -> int:
	var id := heroine_id.to_lower()
	return int(_route_thresholds.get(id, DEFAULT_ROUTE_THRESHOLD))

func set_route_threshold(heroine_id: String, threshold: int) -> void:
	var id := heroine_id.to_lower()
	if not HEROINE_ROUTES.has(id):
		push_warning("RouteManager: Ignoring threshold for unknown heroine '%s'" % heroine_id)
		return
	_route_thresholds[id] = clampi(threshold, AffectionManager.MIN_AFFECTION, AffectionManager.MAX_AFFECTION)
	route_thresholds_changed.emit(_route_thresholds.duplicate(true))

func get_all_route_thresholds() -> Dictionary:
	return _route_thresholds.duplicate(true)

func set_route(route_id: String) -> void:
	current_route = route_id
	route_changed.emit(current_route)

func get_route_info(route_id: String) -> Dictionary:
	return HEROINE_ROUTES.get(route_id.to_lower(), {})

## Returns the heroine ID that owns a given chapter (e.g. "aisyah_ch1" -> "aisyah"), or "" for shared chapters.
func get_heroine_for_chapter(chapter_id: String) -> String:
	var lower := chapter_id.to_lower()
	for heroine_id in HEROINE_ROUTES.keys():
		var prefix := str(HEROINE_ROUTES[heroine_id].get("chapter_prefix", "%s_" % heroine_id))
		if lower.begins_with(prefix):
			return str(heroine_id)
	return ""

## Checks route eligibility strictly against this heroine's configured route threshold
## (separate from AffectionManager relationship milestone stages).
func is_heroine_eligible(heroine_id: String, threshold_override: int = -1) -> bool:
	var id := heroine_id.to_lower()
	if not HEROINE_ROUTES.has(id):
		return false
	var required := threshold_override if threshold_override >= 0 else get_route_threshold(id)
	return AffectionManager.get_affection(id) >= required

## Returns all heroines who currently meet or exceed their route unlock threshold.
func get_eligible_heroines(threshold_override: int = -1) -> Array[String]:
	var eligible: Array[String] = []
	for heroine_id in AffectionManager.HEROINES:
		if is_heroine_eligible(heroine_id, threshold_override):
			eligible.append(heroine_id)
	return eligible

## Strictly verifies whether the player is permitted to enter a heroine's route.
## Locked heroines (affection < threshold) are NEVER permitted.
func can_enter_route(heroine_id: String, threshold_override: int = -1) -> bool:
	var id := heroine_id.to_lower()
	if not HEROINE_ROUTES.has(id):
		return false
	return is_heroine_eligible(id, threshold_override)

func notify_locked_route_blocked(heroine_id: String) -> void:
	var id := heroine_id.to_lower()
	locked_route_blocked.emit(id, AffectionManager.get_affection(id), get_route_threshold(id))

## Evaluates heroine affection against each heroine's configured route threshold:
## - status: "selected" | "multiple_eligible" | "tie" | "none_eligible"
##   - 0 eligible: "none_eligible" -> Neutral Conclusion (no heroine route unlocked)
##   - 1 eligible: "selected" -> selected = eligible[0]
##   - 2+ eligible (equal highest scores): "tie" -> player MUST choose from eligible heroines
##   - 2+ eligible (unequal scores): "multiple_eligible" -> player chooses from ONLY eligible heroines
## Never auto-selects by internal array order and never exposes locked heroines.
func evaluate_route_selection(threshold_override: int = -1) -> Dictionary:
	var eligible: Array[String] = []
	var locked: Array[String] = []
	var highest: int = -1
	var tied: Array[String] = []

	for heroine_id in AffectionManager.HEROINES:
		var score := AffectionManager.get_affection(heroine_id)
		var required := threshold_override if threshold_override >= 0 else get_route_threshold(heroine_id)
		if score >= required:
			eligible.append(heroine_id)
			if score > highest:
				highest = score
				tied = [heroine_id]
			elif score == highest:
				tied.append(heroine_id)
		else:
			locked.append(heroine_id)

	if eligible.is_empty():
		return {
			"status": "none_eligible",
			"selected": "",
			"eligible": eligible,
			"locked": locked,
			"tied": [],
			"fallback_options": [],
			"neutral_chapter": NEUTRAL_CONCLUSION_CHAPTER,
			"highest_score": 0,
		}

	if eligible.size() == 1:
		return {
			"status": "selected",
			"selected": eligible[0],
			"eligible": eligible,
			"locked": locked,
			"tied": tied,
			"fallback_options": [],
			"neutral_chapter": "",
			"highest_score": highest,
		}

	var multi_status := "tie" if tied.size() > 1 else "multiple_eligible"
	return {
		"status": multi_status,
		"selected": "",
		"eligible": eligible,
		"locked": locked,
		"tied": tied,
		"fallback_options": [],
		"neutral_chapter": "",
		"highest_score": highest,
	}

## Convenience wrapper returning ONLY currently eligible heroines (empty if none qualify).
func evaluate_eligible_heroines(threshold_override: int = -1) -> Array[String]:
	return get_eligible_heroines(threshold_override)

func serialize() -> Dictionary:
	return {
		"current_route": current_route,
		"route_thresholds": _route_thresholds.duplicate(true),
		"eligible_heroines": get_eligible_heroines(),
	}

func deserialize(data: Dictionary) -> void:
	reset_route_thresholds()
	if data.has("route_thresholds") and data["route_thresholds"] is Dictionary:
		var saved_t: Dictionary = data["route_thresholds"]
		for heroine_id in HEROINE_ROUTES.keys():
			if saved_t.has(heroine_id):
				_route_thresholds[heroine_id] = clampi(int(saved_t[heroine_id]), AffectionManager.MIN_AFFECTION, AffectionManager.MAX_AFFECTION)
	current_route = str(data.get("current_route", ROUTE_PROLOGUE))
	route_changed.emit(current_route)

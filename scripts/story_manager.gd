extends Node

## Manages story data loading, protagonist customization, active chapter state, and save/load restoration.

const DEFAULT_PLAYER_NAME := "Aiman Hakimi"
const CHARACTERS_DATA_PATH := "res://data/characters/characters.json"
const DIALOGUE_DIR := "res://data/dialogue"
const ENDINGS_DATA_PATH := "res://data/endings/endings.json"

var player_name: String = DEFAULT_PLAYER_NAME
var _aiman_regex: RegEx = null
var characters: Dictionary = {}
var endings: Dictionary = {}

var current_chapter_id: String = ""
var current_chapter_title: String = ""
var current_chapter_data: Dictionary = {}
var current_line_index: int = 0
var last_preview_text: String = ""

# Visual/audio snapshot so loading a save restores the exact stage
var current_background: String = ""
var current_cg: String = ""
var active_stage_characters: Dictionary = {} # slot ("left","center","right") -> {id, expression}

func _ready() -> void:
	load_static_data()

func load_static_data() -> void:
	characters = _load_json_dict(CHARACTERS_DATA_PATH)
	endings = _load_json_dict(ENDINGS_DATA_PATH)

func get_character(char_id: String) -> Dictionary:
	return characters.get(char_id, {})

func get_character_display_name(char_id: String) -> String:
	if char_id == "" or char_id == "narrator":
		return ""
	if char_id == "aiman" or char_id == "player":
		return get_effective_player_name()
	var info: Dictionary = characters.get(char_id, {})
	return str(info.get("name", char_id.capitalize()))

func get_effective_player_name() -> String:
	var active := player_name.strip_edges()
	if active != "" and active != DEFAULT_PLAYER_NAME:
		return active
	if GalleryManager:
		var saved_name := str(GalleryManager.last_player_name).strip_edges()
		if saved_name != "" and saved_name != DEFAULT_PLAYER_NAME and current_chapter_id == "":
			return saved_name
	return active if active != "" else DEFAULT_PLAYER_NAME

## Substitutes {player_name} and—whenever the player chose a custom name—also replaces
## any remaining standalone 'Aiman Hakimi' / 'Aiman' references so custom names always show cleanly.
func apply_player_name_to_text(raw: String) -> String:
	if raw == "":
		return ""
	var pname := get_effective_player_name()
	var out := raw.replace("{player_name}", pname)
	if pname != DEFAULT_PLAYER_NAME:
		out = out.replace(DEFAULT_PLAYER_NAME, pname)
		if _aiman_regex == null:
			_aiman_regex = RegEx.new()
			_aiman_regex.compile("\\bAiman\\b")
		out = _aiman_regex.sub(out, pname, true)
	return out

func get_character_color(char_id: String) -> Color:
	var info: Dictionary = characters.get(char_id, {})
	var hex := str(info.get("color", "#F5E9D3"))
	return Color.from_string(hex, Color(0.96, 0.91, 0.83))

func start_new_game(custom_name: String = DEFAULT_PLAYER_NAME, start_chapter: String = "prologue_01") -> void:
	var trimmed := custom_name.strip_edges()
	player_name = trimmed if trimmed != "" else DEFAULT_PLAYER_NAME
	if GalleryManager:
		GalleryManager.set_last_player_name(player_name)
	AffectionManager.reset()
	RouteManager.reset()
	if SaveManager:
		SaveManager.reset_session_playtime()
	current_background = ""
	current_cg = ""
	active_stage_characters.clear()
	last_preview_text = ""
	if DialogueManager:
		DialogueManager.clear_history()
	load_chapter(start_chapter, 0)

func load_chapter(chapter_id: String, start_index: int = 0, bypass_route_lock: bool = false) -> bool:
	if RouteManager and not bypass_route_lock:
		var owner_heroine := RouteManager.get_heroine_for_chapter(chapter_id)
		if owner_heroine != "" and RouteManager.current_route != owner_heroine and not RouteManager.can_enter_route(owner_heroine):
			push_warning("StoryManager: Blocked direct access to locked route chapter '%s' (heroine '%s' affection=%d < threshold=%d)" % [
				chapter_id, owner_heroine, AffectionManager.get_affection(owner_heroine), RouteManager.get_route_threshold(owner_heroine)
			])
			RouteManager.notify_locked_route_blocked(owner_heroine)
			return false
	var path := "%s/%s.json" % [DIALOGUE_DIR, chapter_id]
	var data := _load_json_dict(path)
	if data.is_empty():
		push_error("StoryManager: Missing or invalid chapter JSON: %s" % path)
		return false
	current_chapter_id = chapter_id
	current_chapter_data = data
	current_chapter_title = str(data.get("title", chapter_id))
	current_line_index = clampi(start_index, 0, max(0, get_entries().size() - 1))
	if data.has("route"):
		RouteManager.set_route(str(data["route"]))
	if GalleryManager:
		GalleryManager.check_chapter_story_memories(chapter_id)
	return true

func get_entries() -> Array:
	var entries: Variant = current_chapter_data.get("entries", [])
	if entries is Array:
		return entries
	return []

func apply_loaded_save(save_data: Dictionary) -> bool:
	if save_data.is_empty():
		return false
	AffectionManager.deserialize(save_data.get("affection", {}))
	RouteManager.deserialize(save_data.get("route", {}))
	var story: Dictionary = save_data.get("story", {})
	player_name = str(story.get("player_name", DEFAULT_PLAYER_NAME))
	if GalleryManager:
		GalleryManager.set_last_player_name(player_name)
	current_background = str(story.get("current_background", ""))
	current_cg = str(story.get("current_cg", ""))
	active_stage_characters = story.get("active_stage_characters", {}).duplicate(true)
	last_preview_text = str(story.get("last_preview_text", ""))

	var bgm := str(story.get("current_bgm", ""))
	var amb := str(story.get("current_ambient", ""))
	if AudioManager:
		if bgm != "":
			AudioManager.play_bgm(bgm, 0.5)
		else:
			AudioManager.stop_bgm(0.3)
		if amb != "":
			AudioManager.play_ambient(amb, 0.5)
		else:
			AudioManager.stop_ambient(0.3)

	if save_data.has("gallery") and save_data["gallery"] is Dictionary and GalleryManager:
		GalleryManager.merge_from_save_snapshot(save_data["gallery"])

	var ch_id := str(story.get("chapter_id", "prologue_01"))
	var idx := int(story.get("line_index", 0))
	# Allow loading legitimate existing saves that are already inside a heroine's active route
	var owner_heroine := RouteManager.get_heroine_for_chapter(ch_id) if RouteManager else ""
	var allow_saved_route := (owner_heroine != "" and RouteManager.current_route == owner_heroine)
	return load_chapter(ch_id, idx, allow_saved_route)

func serialize() -> Dictionary:
	var lead_id := ""
	var lead_expr := "neutral"
	for slot in ["center", "right", "left"]:
		if active_stage_characters.has(slot) and active_stage_characters[slot] is Dictionary:
			lead_id = str(active_stage_characters[slot].get("id", ""))
			lead_expr = str(active_stage_characters[slot].get("expression", "neutral"))
			break
	var location_display := current_background.replace("_", " ").capitalize() if current_background != "" else "Universiti Seri Angkasa"
	return {
		"player_name": player_name,
		"chapter_id": current_chapter_id,
		"chapter_title": current_chapter_title,
		"scene_path": SceneManager.current_scene_path if SceneManager else "res://scenes/dialogue/dialogue_scene.tscn",
		"line_index": current_line_index,
		"last_preview_text": last_preview_text,
		"current_background": current_background,
		"current_location_display": location_display,
		"current_cg": current_cg,
		"active_stage_characters": active_stage_characters.duplicate(true),
		"lead_character_id": lead_id,
		"lead_character_expression": lead_expr,
		"current_bgm": AudioManager.get_current_bgm() if AudioManager else "",
		"current_ambient": AudioManager.get_current_ambient() if AudioManager else "",
	}

func _load_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed
	return {}

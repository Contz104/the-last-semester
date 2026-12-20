extends Node

## Phase 5 Save & Load Manager.
## Handles 12 manual save slots, Quick Save, Autosave, playtime tracking,
## versioned JSON persistence in user://, safe corruption recovery, and settings/meta.

signal settings_changed(settings: Dictionary)
signal save_completed(slot_id: String)
signal load_completed(slot_id: String)
signal save_error(slot_id: String, reason: String)

const SAVE_VERSION := 2
const MAX_SLOTS := 12
const SAVES_DIR := "user://saves"
const SETTINGS_PATH := "user://settings.json"
const META_PATH := "user://meta.json"
const AUTOSAVE_SLOT := "autosave"
const QUICKSAVE_SLOT := "quicksave"

var playtime_seconds: float = 0.0
var has_unsaved_progress: bool = false

var settings: Dictionary = {
	"ui_language": "en",
	"dialogue_language": "en",
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 0.85,
	"ambient_volume": 0.75,
	"master_muted": false,
	"text_speed": 45.0,
	"instant_text": false,
	"auto_delay": 2.2,
	"skip_unread": false,
	"text_size_scale": 1.0,
	"fullscreen": false,
}

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVES_DIR)
	load_settings()
	load_meta()

func _process(delta: float) -> void:
	if GameManager and GameManager.current_state == GameManager.GameState.PLAYING:
		playtime_seconds += delta

func reset_session_playtime() -> void:
	playtime_seconds = 0.0
	has_unsaved_progress = false

func mark_unsaved_progress() -> void:
	has_unsaved_progress = true

static func format_playtime(total_seconds: float) -> String:
	var secs := maxi(0, int(total_seconds))
	@warning_ignore("integer_division")
	var hours := secs / 3600
	@warning_ignore("integer_division")
	var minutes := (secs % 3600) / 60
	var rem := secs % 60
	return "%02d:%02d:%02d" % [hours, minutes, rem]

func load_settings() -> void:
	var loaded := _read_json_raw(SETTINGS_PATH)
	if loaded.get("ok", false) and loaded["data"] is Dictionary:
		var d: Dictionary = loaded["data"]
		for k in settings.keys():
			if d.has(k):
				settings[k] = d[k]
	apply_settings()

func save_settings() -> void:
	_write_json(SETTINGS_PATH, settings)
	apply_settings()
	settings_changed.emit(settings.duplicate(true))

func apply_settings() -> void:
	if LocalizationManager:
		LocalizationManager.apply_from_settings(settings)
	if AudioManager:
		AudioManager.set_master_volume(float(settings.get("master_volume", 1.0)))
		AudioManager.set_bgm_volume(float(settings.get("music_volume", 0.8)))
		AudioManager.set_sfx_volume(float(settings.get("sfx_volume", 0.85)))
		AudioManager.set_ambient_volume(float(settings.get("ambient_volume", 0.75)))
		AudioManager.set_muted(bool(settings.get("master_muted", false)))
	if PlatformManager:
		PlatformManager.set_fullscreen(bool(settings.get("fullscreen", false)))

func load_meta() -> void:
	var loaded := _read_json_raw(META_PATH)
	if loaded.get("ok", false) and loaded["data"] is Dictionary and GalleryManager:
		GalleryManager.deserialize(loaded["data"])

func save_meta() -> void:
	if GalleryManager:
		_write_json(META_PATH, GalleryManager.serialize())

func get_slot_path(slot_id: String) -> String:
	return "%s/%s.json" % [SAVES_DIR, slot_id]

func slot_exists(slot_id: String) -> bool:
	return FileAccess.file_exists(get_slot_path(slot_id))

func save_game(slot_id: String) -> bool:
	if not StoryManager:
		save_error.emit(slot_id, "StoryManager is unavailable.")
		return false

	DirAccess.make_dir_recursive_absolute(SAVES_DIR)
	var payload := {
		"save_version": SAVE_VERSION,
		"timestamp": Time.get_datetime_string_from_system(false, true),
		"unix_time": Time.get_unix_time_from_system(),
		"playtime_seconds": playtime_seconds,
		"story": StoryManager.serialize(),
		"route": RouteManager.serialize(),
		"affection": AffectionManager.serialize(),
		"gallery": {
			"unlocked_cgs": GalleryManager.unlocked_cgs.duplicate() if GalleryManager else [],
			"completed_endings": GalleryManager.completed_endings.duplicate() if GalleryManager else [],
			"unlocked_photo_memories": GalleryManager.unlocked_photo_memories.duplicate() if GalleryManager else [],
			"unlocked_journal_memories": GalleryManager.unlocked_journal_memories.duplicate() if GalleryManager else [],
			"unlocked_story_memories": GalleryManager.unlocked_story_memories.duplicate() if GalleryManager else [],
			"unlocked_music": GalleryManager.unlocked_music.duplicate() if GalleryManager else [],
			"unlocked_characters": GalleryManager.unlocked_characters.duplicate() if GalleryManager else [],
		},
		"settings_snapshot": settings.duplicate(true),
	}

	var ok := _write_json(get_slot_path(slot_id), payload)
	save_meta()
	if ok:
		has_unsaved_progress = false
		save_completed.emit(slot_id)
	else:
		save_error.emit(slot_id, "Failed to write save file for %s." % slot_id)
	return ok

func quick_save() -> bool:
	return save_game(QUICKSAVE_SLOT)

func has_quick_save() -> bool:
	if not slot_exists(QUICKSAVE_SLOT):
		return false
	var summary := get_slot_summary(QUICKSAVE_SLOT)
	return not summary.is_empty() and not bool(summary.get("corrupted", false))

func quick_load() -> Dictionary:
	if not slot_exists(QUICKSAVE_SLOT):
		save_error.emit(QUICKSAVE_SLOT, "No Quick Save found.")
		return {}
	return load_game(QUICKSAVE_SLOT)

func trigger_autosave(_reason: String = "") -> bool:
	if StoryManager.current_chapter_id == "":
		return false
	return save_game(AUTOSAVE_SLOT)

func load_game(slot_id: String) -> Dictionary:
	var path := get_slot_path(slot_id)
	if not FileAccess.file_exists(path):
		save_error.emit(slot_id, "Save file not found: %s" % slot_id)
		return {}

	var res := _read_json_raw(path)
	if not bool(res.get("ok", false)):
		var err_msg := str(res.get("error", "Corrupted or unreadable save file."))
		push_warning("SaveManager: %s (%s)" % [err_msg, slot_id])
		save_error.emit(slot_id, err_msg)
		return {}

	var data: Dictionary = res["data"]
	var validation_err := _validate_save_data(data)
	if validation_err != "":
		push_warning("SaveManager: Invalid save '%s': %s" % [slot_id, validation_err])
		save_error.emit(slot_id, validation_err)
		return {}

	var migrated := _migrate_save(data)
	playtime_seconds = float(migrated.get("playtime_seconds", 0.0))
	has_unsaved_progress = false
	load_completed.emit(slot_id)
	return migrated

func delete_save(slot_id: String) -> bool:
	var path := get_slot_path(slot_id)
	if FileAccess.file_exists(path):
		var err := DirAccess.remove_absolute(path)
		return err == OK
	return false

func get_slot_summary(slot_id: String) -> Dictionary:
	var path := get_slot_path(slot_id)
	if not FileAccess.file_exists(path):
		return {}

	var res := _read_json_raw(path)
	if not bool(res.get("ok", false)):
		return {
			"slot_id": slot_id,
			"corrupted": true,
			"error": str(res.get("error", "Corrupted save file.")),
		}

	var data: Dictionary = res["data"]
	var validation_err := _validate_save_data(data)
	if validation_err != "":
		return {
			"slot_id": slot_id,
			"corrupted": true,
			"error": validation_err,
		}

	var migrated := _migrate_save(data)
	var story: Dictionary = migrated.get("story", {})
	var route: Dictionary = migrated.get("route", {})
	var bg_id := str(story.get("current_background", ""))
	var location := str(story.get("current_location_display", ""))
	if location == "":
		location = bg_id.replace("_", " ").capitalize() if bg_id != "" else "Universiti Seri Angkasa"

	return {
		"slot_id": slot_id,
		"corrupted": false,
		"save_version": int(migrated.get("save_version", SAVE_VERSION)),
		"timestamp": str(migrated.get("timestamp", "")),
		"unix_time": float(migrated.get("unix_time", 0.0)),
		"playtime_seconds": float(migrated.get("playtime_seconds", 0.0)),
		"playtime_display": format_playtime(float(migrated.get("playtime_seconds", 0.0))),
		"chapter_id": str(story.get("chapter_id", "")),
		"chapter_title": LocalizationManager.get_localized_chapter_title(str(story.get("chapter_id", "")), str(story.get("chapter_title", "Unknown Chapter"))) if LocalizationManager else str(story.get("chapter_title", "Unknown Chapter")),
		"route": LocalizationManager.tr_ui("route.%s" % str(route.get("current_route", "prologue")).to_lower(), str(route.get("current_route", "prologue")).capitalize()) if LocalizationManager else str(route.get("current_route", "prologue")).capitalize(),
		"location": location,
		"player_name": str(story.get("player_name", "Aiman Hakimi")),
		"preview_text": str(story.get("last_preview_text", "")),
		"lead_character_id": str(story.get("lead_character_id", "")),
		"lead_character_expression": str(story.get("lead_character_expression", "neutral")),
	}

func has_any_save() -> bool:
	return get_most_recent_slot_id() != ""

func get_most_recent_slot_id() -> String:
	var best_slot := ""
	var best_time := -1.0
	var candidates: Array[String] = [AUTOSAVE_SLOT, QUICKSAVE_SLOT]
	for i in range(1, MAX_SLOTS + 1):
		candidates.append("slot_%d" % i)
	for slot_id in candidates:
		var summary := get_slot_summary(slot_id)
		if not summary.is_empty() and not bool(summary.get("corrupted", false)):
			var t := float(summary.get("unix_time", 0.0))
			if t > best_time:
				best_time = t
				best_slot = slot_id
	return best_slot

func _validate_save_data(data: Dictionary) -> String:
	if not data.has("save_version"):
		return "Missing save_version field."
	if not data.has("story") or not (data["story"] is Dictionary):
		return "Missing or invalid story section."
	var story: Dictionary = data["story"]
	if str(story.get("chapter_id", "")) == "":
		return "Missing chapter_id in save data."
	return ""

func _migrate_save(data: Dictionary) -> Dictionary:
	var copy := data.duplicate(true)
	var version := int(copy.get("save_version", 1))
	if version < 2:
		if not copy.has("playtime_seconds"):
			copy["playtime_seconds"] = 0.0
		if not copy.has("gallery"):
			copy["gallery"] = {"unlocked_cgs": [], "completed_endings": []}
		copy["save_version"] = SAVE_VERSION
	return copy

func _read_json_raw(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "File does not exist."}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "Unable to open save file."}
	var raw_text := file.get_as_text()
	if raw_text.strip_edges() == "":
		return {"ok": false, "error": "Save file is empty or truncated."}
	var json := JSON.new()
	var parse_err := json.parse(raw_text)
	if parse_err != OK:
		return {"ok": false, "error": "Corrupted JSON (line %d: %s)." % [json.get_error_line(), json.get_error_message()]}
	if not (json.data is Dictionary):
		return {"ok": false, "error": "Save root is not a valid JSON object."}
	return {"ok": true, "data": json.data}

func _write_json(path: String, data: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: Failed to write %s" % path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return true

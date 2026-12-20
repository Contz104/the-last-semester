extends Node

## Phase 15 Persistent Collection & Gallery Manager ("The Memories We Keep").
## Unified single source of truth for unlocked CGs, Character Profiles/Expressions,
## Music Tracks, Photography Memories (Phase 13), Journal Memories (Phase 14),
## General Story Memories (Phase 15), Endings, Routes, Read Lines, and Queued Unlock Toasts.

const UnlockToastLayerScript := preload("res://scripts/ui/unlock_toast_layer.gd")

signal unlock_updated
signal notification_requested(category: String, title: String, subtitle: String)
signal cg_unlocked(cg_id: String, cg_data: Dictionary)
signal character_unlocked(character_id: String)
signal music_unlocked(track_id: String, track_data: Dictionary)
signal photo_memory_unlocked(memory_id: String, memory_data: Dictionary)
signal journal_memory_unlocked(memory_id: String, memory_data: Dictionary)
signal story_memory_unlocked(memory_id: String, memory_data: Dictionary)

const CG_CATALOG_DATA_PATH := "res://data/gallery/cg_catalog.json"
const MUSIC_CATALOG_DATA_PATH := "res://data/gallery/music_catalog.json"
const PHOTO_MEMORIES_DATA_PATH := "res://data/gallery/photo_memories.json"
const JOURNAL_MEMORIES_DATA_PATH := "res://data/gallery/journal_memories.json"
const STORY_MEMORIES_DATA_PATH := "res://data/gallery/story_memories.json"

var unlocked_cgs: Array[String] = []
var unlocked_music: Array[String] = []
var unlocked_characters: Array[String] = []
var unlocked_expressions: Dictionary = {} # character_id -> Array[String]
var completed_endings: Array[String] = []
var unlocked_routes: Array[String] = []
var unlocked_photo_memories: Array[String] = []
var unlocked_journal_memories: Array[String] = []
var unlocked_story_memories: Array[String] = []
var read_lines: Dictionary = {} # "chapter_id:index" -> true
var last_player_name: String = ""

var cg_catalog: Array[Dictionary] = []
var cg_categories: Array[Dictionary] = []
var cg_by_id: Dictionary = {}
var music_catalog: Array[Dictionary] = []
var music_by_id: Dictionary = {}
var photo_memories_catalog: Dictionary = {}
var journal_memories_catalog: Dictionary = {}
var story_memories_catalog: Dictionary = {}

var notifications_enabled: bool = true
var _suppress_notifications: bool = false
var _toast_layer: CanvasLayer = null

func _ready() -> void:
	load_all_catalogs()
	_ensure_default_unlocks(false)
	_toast_layer = UnlockToastLayerScript.new()
	_toast_layer.name = "UnlockToastLayer"
	add_child(_toast_layer)

func set_last_player_name(pname: String) -> void:
	var trimmed := pname.strip_edges()
	if trimmed == "" or trimmed == last_player_name:
		return
	last_player_name = trimmed
	_persist()

func _apply_player_name(text: String) -> String:
	if StoryManager:
		return StoryManager.apply_player_name_to_text(text)
	return text

func _format_age(val: Variant) -> String:
	if val is float or val is int:
		return str(int(val))
	var s := str(val).strip_edges()
	if s.ends_with(".0"):
		return s.substr(0, s.length() - 2)
	return s if s != "" else "?"

func load_all_catalogs() -> void:
	load_cg_catalog()
	load_music_catalog()
	load_photo_memories_catalog()
	load_journal_memories_catalog()
	load_story_memories_catalog()

func get_toast_layer() -> CanvasLayer:
	return _toast_layer

# ==========================================================
# CATALOG LOADERS
# ==========================================================

func load_cg_catalog() -> void:
	cg_catalog.clear()
	cg_categories.clear()
	cg_by_id.clear()
	var parsed := _load_json_dict(CG_CATALOG_DATA_PATH)
	for cat in parsed.get("categories", []):
		if cat is Dictionary:
			cg_categories.append(cat)
	for item in parsed.get("items", []):
		if item is Dictionary and str(item.get("id", "")) != "":
			var cid := str(item["id"])
			cg_catalog.append(item)
			cg_by_id[cid] = item

func load_music_catalog() -> void:
	music_catalog.clear()
	music_by_id.clear()
	var parsed := _load_json_dict(MUSIC_CATALOG_DATA_PATH)
	for trk in parsed.get("tracks", []):
		if trk is Dictionary and str(trk.get("id", "")) != "":
			var tid := str(trk["id"])
			music_catalog.append(trk)
			music_by_id[tid] = trk

func load_photo_memories_catalog() -> void:
	photo_memories_catalog = _load_json_dict(PHOTO_MEMORIES_DATA_PATH)

func load_journal_memories_catalog() -> void:
	journal_memories_catalog = _load_json_dict(JOURNAL_MEMORIES_DATA_PATH)

func load_story_memories_catalog() -> void:
	story_memories_catalog = _load_json_dict(STORY_MEMORIES_DATA_PATH)

func _ensure_default_unlocks(notify: bool = false) -> void:
	var prev_suppress := _suppress_notifications
	if not notify:
		_suppress_notifications = true
	if not unlocked_characters.has("aiman"):
		unlocked_characters.append("aiman")
	if not unlocked_music.has("main_menu"):
		unlocked_music.append("main_menu")
	_suppress_notifications = prev_suppress

# ==========================================================
# CG GALLERY API
# ==========================================================

func unlock_cg(cg_id: String, silent: bool = false) -> bool:
	var id := cg_id.strip_edges()
	if id == "" or id == "none":
		return false
	if unlocked_cgs.has(id):
		return false
	unlocked_cgs.append(id)
	var display := get_cg_display(id)
	cg_unlocked.emit(id, display)
	if not silent:
		var cat_lbl := _format_category_label(str(display.get("category", "")))
		var hdr := LocalizationManager.tr_ui("toast.new_cg", "New CG Unlocked!") if LocalizationManager else "New CG Unlocked!"
		_emit_notification(hdr, str(display.get("title", id)), cat_lbl)
	_persist()
	return true

func is_cg_unlocked(cg_id: String) -> bool:
	return unlocked_cgs.has(cg_id)

func get_cg_display(cg_id: String) -> Dictionary:
	if cg_catalog.is_empty():
		load_cg_catalog()
	var info: Dictionary = cg_by_id.get(cg_id, {})
	var unlocked := is_cg_unlocked(cg_id)
	var asset_path := str(info.get("path", "res://assets/cg/%s.jpg" % cg_id))
	var has_file := ResourceLoader.exists(asset_path)
	if unlocked:
		var en_title := str(info.get("title", cg_id.replace("_", " ").capitalize()))
		var en_desc := str(info.get("description", ""))
		var loc_title := LocalizationManager.tr_catalog("cgs", cg_id, "title", en_title) if LocalizationManager else en_title
		var loc_desc := LocalizationManager.tr_catalog("cgs", cg_id, "description", en_desc) if LocalizationManager else en_desc
		return {
			"id": cg_id,
			"unlocked": true,
			"category": str(info.get("category", "common")),
			"character_id": str(info.get("character_id", "")),
			"chapter": str(info.get("chapter", "")),
			"optional": bool(info.get("optional", false)),
			"ending_special": bool(info.get("ending_special", false)),
			"title": _apply_player_name(loc_title),
			"description": _apply_player_name(loc_desc),
			"path": asset_path,
			"has_asset": has_file,
		}
	var en_hint := str(info.get("locked_hint", "Play through the story to unlock this CG illustration."))
	return {
		"id": cg_id,
		"unlocked": false,
		"category": str(info.get("category", "common")),
		"character_id": str(info.get("character_id", "")),
		"chapter": str(info.get("chapter", "")),
		"optional": bool(info.get("optional", false)),
		"ending_special": bool(info.get("ending_special", false)),
		"title": LocalizationManager.tr_ui("gallery.cg_locked_title", "??? (Locked CG)") if LocalizationManager else "??? (Locked CG)",
		"description": LocalizationManager.tr_catalog("cgs", cg_id, "locked_hint", en_hint) if LocalizationManager else en_hint,
		"path": "",
		"has_asset": has_file,
	}

func get_all_cgs_for_gallery(category_filter: String = "all") -> Array[Dictionary]:
	if cg_catalog.is_empty():
		load_cg_catalog()
	var res: Array[Dictionary] = []
	var seen: Dictionary = {}
	for item in cg_catalog:
		var cid := str(item.get("id", ""))
		if cid == "":
			continue
		seen[cid] = true
		if category_filter != "" and category_filter != "all" and str(item.get("category", "")) != category_filter:
			continue
		res.append(get_cg_display(cid))
	# Include any extra dynamically unlocked CGs if category is "all"
	if category_filter == "" or category_filter == "all":
		for extra_id in unlocked_cgs:
			if not seen.has(extra_id):
				res.append(get_cg_display(extra_id))
	return res

func get_cgs_for_character(character_id: String) -> Array[Dictionary]:
	if cg_catalog.is_empty():
		load_cg_catalog()
	var res: Array[Dictionary] = []
	for item in cg_catalog:
		if str(item.get("character_id", "")) == character_id:
			res.append(get_cg_display(str(item["id"])))
	return res

func get_cg_progress(category_filter: String = "all") -> Dictionary:
	var items := get_all_cgs_for_gallery(category_filter)
	var unlocked_count := 0
	for it in items:
		if bool(it.get("unlocked", false)):
			unlocked_count += 1
	return {"unlocked": unlocked_count, "total": items.size()}

# ==========================================================
# CHARACTER GALLERY API (Reuses StoryManager.characters)
# ==========================================================

func unlock_character(character_id: String, expression: String = "neutral", silent: bool = false) -> bool:
	var id := character_id.strip_edges().to_lower()
	if id == "" or id == "narrator" or id == "player":
		return false
	var newly_unlocked_profile := false
	var changed := false
	if not unlocked_characters.has(id):
		unlocked_characters.append(id)
		newly_unlocked_profile = true
		changed = true
	if expression != "":
		if not unlocked_expressions.has(id):
			unlocked_expressions[id] = []
		var exprs: Array = unlocked_expressions[id]
		if not exprs.has(expression):
			exprs.append(expression)
			changed = true
	if newly_unlocked_profile:
		character_unlocked.emit(id)
		if not silent:
			var cname := id.capitalize()
			if StoryManager and StoryManager.characters.has(id):
				cname = str(StoryManager.characters[id].get("name", cname))
			var hdr := LocalizationManager.tr_ui("toast.new_character", "New Character Profile Unlocked!") if LocalizationManager else "New Character Profile Unlocked!"
			var sub := LocalizationManager.tr_ui("toast.new_character_sub", "Added to Character Gallery") if LocalizationManager else "Added to Character Gallery"
			_emit_notification(hdr, cname, sub)
	if changed:
		_persist()
	return newly_unlocked_profile

func is_character_unlocked(character_id: String) -> bool:
	if StoryManager and StoryManager.characters.has(character_id):
		if bool(StoryManager.characters[character_id].get("default_unlocked", false)):
			return true
	return unlocked_characters.has(character_id)

func get_character_profile_display(character_id: String) -> Dictionary:
	var info: Dictionary = StoryManager.characters.get(character_id, {}) if StoryManager else {}
	if info.is_empty():
		return {}
	var unlocked := is_character_unlocked(character_id)
	var role_cat := str(info.get("category", "supporting"))
	var ending_id := str(info.get("route_ending_id", ""))
	var route_cleared := (ending_id != "" and completed_endings.has(ending_id))
	var loc_role := LocalizationManager.tr_catalog("characters", character_id, "role", str(info.get("role", ""))) if LocalizationManager else str(info.get("role", ""))
	if not unlocked:
		return {
			"id": character_id,
			"unlocked": false,
			"category": role_cat,
			"name": "???",
			"role": loc_role,
			"title": "",
			"age": "?",
			"programme": "???",
			"personality": "???",
			"description": LocalizationManager.tr_ui("gallery.char_locked_desc", "Meet this character during the story to unlock their profile.") if LocalizationManager else "Meet this character during the story to unlock their profile.",
			"route_bio": "",
			"route_cleared": false,
			"color": Color("#8A96B0"),
			"unlocked_expressions": [],
			"cgs": [],
		}
	var exprs: Array = unlocked_expressions.get(character_id, [])
	var raw_title := str(info.get("title", ""))
	var raw_prog := str(info.get("programme", ""))
	var raw_pers := str(info.get("personality", ""))
	var raw_desc := str(info.get("description", ""))
	var raw_rbio := str(info.get("route_bio", ""))
	var display_name := StoryManager.get_effective_player_name() if (character_id == "aiman" and StoryManager) else str(info.get("name", character_id.capitalize()))
	var loc_desc := LocalizationManager.tr_catalog("characters", character_id, "description", raw_desc) if LocalizationManager else raw_desc
	var loc_rbio := (LocalizationManager.tr_catalog("characters", character_id, "route_bio", raw_rbio) if LocalizationManager else raw_rbio) if route_cleared else ""
	return {
		"id": character_id,
		"unlocked": true,
		"category": role_cat,
		"name": display_name,
		"role": loc_role,
		"title": (LocalizationManager.tr_catalog("characters", character_id, "title", raw_title) if LocalizationManager else raw_title) if raw_title != "" else "",
		"age": _format_age(info.get("age", "?")),
		"programme": LocalizationManager.tr_catalog("characters", character_id, "programme", raw_prog) if LocalizationManager else raw_prog,
		"personality": LocalizationManager.tr_catalog("characters", character_id, "personality", raw_pers) if LocalizationManager else raw_pers,
		"description": _apply_player_name(loc_desc),
		"route_bio": _apply_player_name(loc_rbio),
		"route_cleared": route_cleared,
		"color": StoryManager.get_character_color(character_id) if StoryManager else Color("#FAF3E6"),
		"unlocked_expressions": exprs.duplicate(),
		"cgs": get_cgs_for_character(character_id),
	}

func get_all_character_profiles_for_gallery() -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	if not StoryManager:
		return res
	var order := ["aiman", "aisyah", "nadia", "farah", "sofia", "daniel", "hakim", "mira", "dr_nadia_rahman"]
	var seen: Dictionary = {}
	for cid in order:
		if StoryManager.characters.has(cid):
			seen[cid] = true
			res.append(get_character_profile_display(cid))
	for cid in StoryManager.characters.keys():
		if not seen.has(cid):
			res.append(get_character_profile_display(str(cid)))
	return res

func get_character_progress() -> Dictionary:
	var profiles := get_all_character_profiles_for_gallery()
	var unlocked_count := 0
	for p in profiles:
		if bool(p.get("unlocked", false)):
			unlocked_count += 1
	return {"unlocked": unlocked_count, "total": profiles.size()}

# ==========================================================
# MUSIC GALLERY API (Displays ONLY tracks that exist on disk)
# ==========================================================

func unlock_music(track_id: String, silent: bool = false) -> bool:
	var resolved := AudioManager.resolve_bgm_id(track_id) if AudioManager else track_id.strip_edges().to_lower()
	if resolved == "" or resolved == "none" or resolved == "stop":
		return false
	if unlocked_music.has(resolved):
		return false
	unlocked_music.append(resolved)
	var exists_on_disk := AudioManager.has_bgm_asset(resolved) if AudioManager else false
	var display := get_music_track_display(resolved)
	music_unlocked.emit(resolved, display)
	if not silent and exists_on_disk and resolved != "main_menu":
		var hdr := LocalizationManager.tr_ui("toast.new_music", "New Music Track Unlocked!") if LocalizationManager else "New Music Track Unlocked!"
		_emit_notification(hdr, str(display.get("title", resolved)), str(display.get("associated_with", "Music Gallery")))
	_persist()
	return true

func is_music_unlocked(track_id: String) -> bool:
	var resolved := AudioManager.resolve_bgm_id(track_id) if AudioManager else track_id.strip_edges().to_lower()
	var info: Dictionary = music_by_id.get(resolved, {})
	if bool(info.get("default_unlocked", false)):
		return true
	return unlocked_music.has(resolved)

func get_music_track_display(track_id: String) -> Dictionary:
	if music_catalog.is_empty():
		load_music_catalog()
	var info: Dictionary = music_by_id.get(track_id, {})
	var unlocked := is_music_unlocked(track_id)
	var exists := AudioManager.has_bgm_asset(track_id) if AudioManager else false
	var en_cat := str(info.get("category", "Music"))
	var loc_cat := LocalizationManager.tr_catalog("music", track_id, "category", en_cat) if LocalizationManager else en_cat
	if unlocked:
		var en_t := str(info.get("title", track_id.replace("_", " ").capitalize()))
		var en_a := str(info.get("associated_with", ""))
		var en_d := str(info.get("description", ""))
		var loc_d := LocalizationManager.tr_catalog("music", track_id, "description", en_d) if LocalizationManager else en_d
		return {
			"id": track_id,
			"unlocked": true,
			"exists": exists,
			"title": LocalizationManager.tr_catalog("music", track_id, "title", en_t) if LocalizationManager else en_t,
			"category": loc_cat,
			"associated_with": LocalizationManager.tr_catalog("music", track_id, "associated_with", en_a) if LocalizationManager else en_a,
			"description": _apply_player_name(loc_d),
		}
	return {
		"id": track_id,
		"unlocked": false,
		"exists": exists,
		"title": LocalizationManager.tr_ui("gallery.music_locked_title", "??? (Locked Track)") if LocalizationManager else "??? (Locked Track)",
		"category": loc_cat,
		"associated_with": LocalizationManager.tr_ui("gallery.music_locked_hint", "Hear this track during gameplay to unlock.") if LocalizationManager else "Hear this track during gameplay to unlock.",
		"description": "",
	}

## Returns ONLY music tracks whose audio files actually exist in res://assets/music/.
func get_existing_music_catalog() -> Array[Dictionary]:
	if music_catalog.is_empty():
		load_music_catalog()
	var res: Array[Dictionary] = []
	for trk in music_catalog:
		var tid := str(trk.get("id", ""))
		if tid != "" and AudioManager and AudioManager.has_bgm_asset(tid):
			res.append(get_music_track_display(tid))
	return res

func get_music_progress() -> Dictionary:
	var tracks := get_existing_music_catalog()
	var unlocked_count := 0
	for t in tracks:
		if bool(t.get("unlocked", false)):
			unlocked_count += 1
	return {"unlocked": unlocked_count, "total": tracks.size()}

# ==========================================================
# UNIFIED MEMORIES GALLERY (Photography + Journal + Story)
# ==========================================================

func unlock_photo_memory(memory_id: String, silent: bool = false) -> bool:
	var id := memory_id.strip_edges()
	if id == "":
		return false
	if photo_memories_catalog.is_empty():
		load_photo_memories_catalog()
	var newly_unlocked := false
	var changed := false
	if not unlocked_photo_memories.has(id):
		unlocked_photo_memories.append(id)
		newly_unlocked = true
		changed = true
	var info: Dictionary = photo_memories_catalog.get(id, {})
	var linked_cg := str(info.get("cg_id", ""))
	if linked_cg != "" and not unlocked_cgs.has(linked_cg):
		unlocked_cgs.append(linked_cg)
		changed = true
	if changed:
		var disp := get_photo_memory_display(id)
		if newly_unlocked:
			photo_memory_unlocked.emit(id, disp)
			if not silent:
				var hdr := LocalizationManager.tr_ui("toast.new_memory", "New Memory Unlocked!") if LocalizationManager else "New Memory Unlocked!"
				var sub := LocalizationManager.tr_ui("toast.cat_photo", "Farah — Photography Memories") if LocalizationManager else "Farah — Photography Memories"
				_emit_notification(hdr, str(disp.get("title", id)), sub)
		_persist()
	return true

func is_photo_memory_unlocked(memory_id: String) -> bool:
	return unlocked_photo_memories.has(memory_id)

func get_photo_memory_display(memory_id: String) -> Dictionary:
	if photo_memories_catalog.is_empty():
		load_photo_memories_catalog()
	var entry: Dictionary = photo_memories_catalog.get(memory_id, {})
	var unlocked := is_photo_memory_unlocked(memory_id)
	var cg_id := str(entry.get("cg_id", ""))
	var art_path := ("res://assets/cg/%s.jpg" % cg_id) if cg_id != "" else ""
	var cat_lbl := LocalizationManager.tr_ui("gallery.mem_filter_photo", "Farah — Photography") if LocalizationManager else "Farah — Photography"
	if unlocked:
		var en_t := str(entry.get("title", memory_id.replace("_", " ").capitalize()))
		var en_d := str(entry.get("description", ""))
		var loc_d := LocalizationManager.tr_catalog("photo_memories", memory_id, "description", en_d) if LocalizationManager else en_d
		return {
			"id": memory_id,
			"memory_type": "photo",
			"category_label": cat_lbl,
			"unlocked": true,
			"optional": bool(entry.get("optional", false)),
			"route": str(entry.get("route", "farah")),
			"title": LocalizationManager.tr_catalog("photo_memories", memory_id, "title", en_t) if LocalizationManager else en_t,
			"description": _apply_player_name(loc_d),
			"cg_id": cg_id,
			"artwork_path": art_path if (art_path != "" and ResourceLoader.exists(art_path)) else "",
		}
	var en_h := str(entry.get("locked_hint", "Play through the story to unlock this photography memory."))
	return {
		"id": memory_id,
		"memory_type": "photo",
		"category_label": cat_lbl,
		"unlocked": false,
		"optional": bool(entry.get("optional", false)),
		"route": str(entry.get("route", "farah")),
		"title": LocalizationManager.tr_ui("gallery.mem_locked_photo", "??? (Locked Memory)") if LocalizationManager else "??? (Locked Memory)",
		"description": LocalizationManager.tr_catalog("photo_memories", memory_id, "locked_hint", en_h) if LocalizationManager else en_h,
		"cg_id": "",
		"artwork_path": "",
	}

func get_all_photo_memories_for_gallery(route_filter: String = "") -> Array[Dictionary]:
	if photo_memories_catalog.is_empty():
		load_photo_memories_catalog()
	var keys := photo_memories_catalog.keys()
	keys.sort()
	var result: Array[Dictionary] = []
	for k in keys:
		var mid := str(k)
		var entry: Dictionary = photo_memories_catalog[mid]
		if route_filter != "" and str(entry.get("route", "")) != route_filter:
			continue
		result.append(get_photo_memory_display(mid))
	return result

func unlock_journal_memory(memory_id: String, silent: bool = false) -> bool:
	var id := memory_id.strip_edges()
	if id == "":
		return false
	if journal_memories_catalog.is_empty():
		load_journal_memories_catalog()
	var newly_unlocked := false
	var changed := false
	if not unlocked_journal_memories.has(id):
		unlocked_journal_memories.append(id)
		newly_unlocked = true
		changed = true
	var info: Dictionary = journal_memories_catalog.get(id, {})
	var linked_cg := str(info.get("cg_id", ""))
	if linked_cg != "" and not unlocked_cgs.has(linked_cg):
		unlocked_cgs.append(linked_cg)
		changed = true
	if changed:
		var disp := get_journal_memory_display(id)
		if newly_unlocked:
			journal_memory_unlocked.emit(id, disp)
			if not silent:
				var hdr := LocalizationManager.tr_ui("toast.new_memory", "New Memory Unlocked!") if LocalizationManager else "New Memory Unlocked!"
				var sub := LocalizationManager.tr_ui("toast.cat_journal", "Sofia — Journal Memories") if LocalizationManager else "Sofia — Journal Memories"
				_emit_notification(hdr, str(disp.get("title", id)), sub)
		_persist()
	return true

func is_journal_memory_unlocked(memory_id: String) -> bool:
	return unlocked_journal_memories.has(memory_id)

func get_journal_memory_display(memory_id: String) -> Dictionary:
	if journal_memories_catalog.is_empty():
		load_journal_memories_catalog()
	var entry: Dictionary = journal_memories_catalog.get(memory_id, {})
	var unlocked := is_journal_memory_unlocked(memory_id)
	var cg_id := str(entry.get("cg_id", ""))
	var art_path := ("res://assets/cg/%s.jpg" % cg_id) if cg_id != "" else ""
	var cat_lbl := LocalizationManager.tr_ui("gallery.mem_filter_journal", "Sofia — Journal") if LocalizationManager else "Sofia — Journal"
	if unlocked:
		var en_t := str(entry.get("title", memory_id.replace("_", " ").capitalize()))
		var en_d := str(entry.get("description", ""))
		var loc_d := LocalizationManager.tr_catalog("journal_memories", memory_id, "description", en_d) if LocalizationManager else en_d
		return {
			"id": memory_id,
			"memory_type": "journal",
			"category_label": cat_lbl,
			"unlocked": true,
			"optional": bool(entry.get("optional", false)),
			"route": str(entry.get("route", "sofia")),
			"title": LocalizationManager.tr_catalog("journal_memories", memory_id, "title", en_t) if LocalizationManager else en_t,
			"description": _apply_player_name(loc_d),
			"cg_id": cg_id,
			"artwork_path": art_path if (art_path != "" and ResourceLoader.exists(art_path)) else "",
		}
	var en_h := str(entry.get("locked_hint", "Play through the story to unlock this journal memory."))
	return {
		"id": memory_id,
		"memory_type": "journal",
		"category_label": cat_lbl,
		"unlocked": false,
		"optional": bool(entry.get("optional", false)),
		"route": str(entry.get("route", "sofia")),
		"title": LocalizationManager.tr_ui("gallery.mem_locked_journal", "??? (Locked Journal Entry)") if LocalizationManager else "??? (Locked Journal Entry)",
		"description": LocalizationManager.tr_catalog("journal_memories", memory_id, "locked_hint", en_h) if LocalizationManager else en_h,
		"cg_id": "",
		"artwork_path": "",
	}

func get_all_journal_memories_for_gallery(route_filter: String = "") -> Array[Dictionary]:
	if journal_memories_catalog.is_empty():
		load_journal_memories_catalog()
	var keys := journal_memories_catalog.keys()
	keys.sort()
	var result: Array[Dictionary] = []
	for k in keys:
		var mid := str(k)
		var entry: Dictionary = journal_memories_catalog[mid]
		if route_filter != "" and str(entry.get("route", "")) != route_filter:
			continue
		result.append(get_journal_memory_display(mid))
	return result

func unlock_story_memory(memory_id: String, silent: bool = false) -> bool:
	var id := memory_id.strip_edges()
	if id == "":
		return false
	if story_memories_catalog.is_empty():
		load_story_memories_catalog()
	if unlocked_story_memories.has(id):
		return false
	unlocked_story_memories.append(id)
	var disp := get_story_memory_display(id)
	story_memory_unlocked.emit(id, disp)
	if not silent:
		var hdr := LocalizationManager.tr_ui("toast.new_memory", "New Memory Unlocked!") if LocalizationManager else "New Memory Unlocked!"
		var sub := LocalizationManager.tr_ui("toast.cat_story", "Story Memories") if LocalizationManager else "Story Memories"
		_emit_notification(hdr, str(disp.get("title", id)), sub)
	_persist()
	return true

func is_story_memory_unlocked(memory_id: String) -> bool:
	return unlocked_story_memories.has(memory_id)

func check_chapter_story_memories(chapter_id: String) -> void:
	if chapter_id == "":
		return
	if story_memories_catalog.is_empty():
		load_story_memories_catalog()
	for k in story_memories_catalog.keys():
		var entry: Dictionary = story_memories_catalog[k]
		if str(entry.get("chapter", "")) == chapter_id:
			unlock_story_memory(str(k))

func get_story_memory_display(memory_id: String) -> Dictionary:
	if story_memories_catalog.is_empty():
		load_story_memories_catalog()
	var entry: Dictionary = story_memories_catalog.get(memory_id, {})
	var unlocked := is_story_memory_unlocked(memory_id)
	var art_path := str(entry.get("artwork_path", ""))
	var cat_lbl := LocalizationManager.tr_ui("gallery.mem_filter_story", "Story Moments") if LocalizationManager else "Story Moments"
	if unlocked:
		var en_t := str(entry.get("title", memory_id.replace("_", " ").capitalize()))
		var en_d := str(entry.get("description", ""))
		var loc_d := LocalizationManager.tr_catalog("story_memories", memory_id, "description", en_d) if LocalizationManager else en_d
		return {
			"id": memory_id,
			"memory_type": "story",
			"category_label": cat_lbl,
			"unlocked": true,
			"optional": bool(entry.get("optional", false)),
			"route": str(entry.get("route", "common")),
			"title": LocalizationManager.tr_catalog("story_memories", memory_id, "title", en_t) if LocalizationManager else en_t,
			"description": _apply_player_name(loc_d),
			"cg_id": "",
			"artwork_path": art_path if (art_path != "" and ResourceLoader.exists(art_path)) else "",
		}
	var en_h := str(entry.get("locked_hint", "Play through the story to unlock this memory."))
	return {
		"id": memory_id,
		"memory_type": "story",
		"category_label": cat_lbl,
		"unlocked": false,
		"optional": bool(entry.get("optional", false)),
		"route": str(entry.get("route", "common")),
		"title": LocalizationManager.tr_ui("gallery.mem_locked_story", "??? (Locked Story Memory)") if LocalizationManager else "??? (Locked Story Memory)",
		"description": LocalizationManager.tr_catalog("story_memories", memory_id, "locked_hint", en_h) if LocalizationManager else en_h,
		"cg_id": "",
		"artwork_path": "",
	}

func get_all_story_memories_for_gallery() -> Array[Dictionary]:
	if story_memories_catalog.is_empty():
		load_story_memories_catalog()
	var order := [
		"smem_prologue_arrival",
		"smem_prologue_dorm304",
		"smem_common_first_routine",
		"smem_common_group_assignment",
		"smem_common_campus_festival",
		"smem_common_university_evening",
	]
	var seen: Dictionary = {}
	var res: Array[Dictionary] = []
	for mid in order:
		if story_memories_catalog.has(mid):
			seen[mid] = true
			res.append(get_story_memory_display(mid))
	for k in story_memories_catalog.keys():
		var mid := str(k)
		if not seen.has(mid):
			res.append(get_story_memory_display(mid))
	return res

func get_all_memories_unified(type_filter: String = "all") -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	if type_filter == "all" or type_filter == "story":
		res.append_array(get_all_story_memories_for_gallery())
	if type_filter == "all" or type_filter == "photo":
		res.append_array(get_all_photo_memories_for_gallery())
	if type_filter == "all" or type_filter == "journal":
		res.append_array(get_all_journal_memories_for_gallery())
	return res

func get_memories_progress(type_filter: String = "all") -> Dictionary:
	var items := get_all_memories_unified(type_filter)
	var unlocked_count := 0
	for it in items:
		if bool(it.get("unlocked", false)):
			unlocked_count += 1
	return {"unlocked": unlocked_count, "total": items.size()}

func get_overall_progress() -> Dictionary:
	var cg := get_cg_progress()
	var ch := get_character_progress()
	var mu := get_music_progress()
	var me := get_memories_progress()
	var u := int(cg["unlocked"]) + int(ch["unlocked"]) + int(mu["unlocked"]) + int(me["unlocked"])
	var t := int(cg["total"]) + int(ch["total"]) + int(mu["total"]) + int(me["total"])
	return {"unlocked": u, "total": t}

# ==========================================================
# ROUTES, ENDINGS, READ LINES & PERSISTENCE
# ==========================================================

func unlock_route(route_id: String) -> void:
	if route_id != "" and not unlocked_routes.has(route_id):
		unlocked_routes.append(route_id)
		_persist()

func mark_ending_completed(ending_id: String) -> void:
	if ending_id != "" and not completed_endings.has(ending_id):
		completed_endings.append(ending_id)
		_persist()

func mark_line_read(chapter_id: String, line_index: int) -> void:
	var key := "%s:%d" % [chapter_id, line_index]
	if not read_lines.has(key):
		read_lines[key] = true

func is_line_read(chapter_id: String, line_index: int) -> bool:
	return read_lines.has("%s:%d" % [chapter_id, line_index])

## Safely merges a save slot's gallery snapshot into permanent unlocks without erasing newer unlocks or firing duplicate toasts.
func merge_from_save_snapshot(g: Dictionary) -> void:
	if g.is_empty():
		return
	var prev_suppress := _suppress_notifications
	_suppress_notifications = true
	var changed := false
	for cg_id in g.get("unlocked_cgs", []):
		var s := str(cg_id)
		if s != "" and not unlocked_cgs.has(s):
			unlocked_cgs.append(s)
			changed = true
	for end_id in g.get("completed_endings", []):
		var s := str(end_id)
		if s != "" and not completed_endings.has(s):
			completed_endings.append(s)
			changed = true
	for mem_id in g.get("unlocked_photo_memories", []):
		var s := str(mem_id)
		if s != "" and not unlocked_photo_memories.has(s):
			unlocked_photo_memories.append(s)
			changed = true
	for jmem_id in g.get("unlocked_journal_memories", []):
		var s := str(jmem_id)
		if s != "" and not unlocked_journal_memories.has(s):
			unlocked_journal_memories.append(s)
			changed = true
	for smem_id in g.get("unlocked_story_memories", []):
		var s := str(smem_id)
		if s != "" and not unlocked_story_memories.has(s):
			unlocked_story_memories.append(s)
			changed = true
	for tid in g.get("unlocked_music", []):
		var s := str(tid)
		if s != "" and not unlocked_music.has(s):
			unlocked_music.append(s)
			changed = true
	for cid in g.get("unlocked_characters", []):
		var s := str(cid)
		if s != "" and not unlocked_characters.has(s):
			unlocked_characters.append(s)
			changed = true
	_suppress_notifications = prev_suppress
	if changed:
		_persist()

func serialize() -> Dictionary:
	return {
		"unlocked_cgs": unlocked_cgs.duplicate(),
		"unlocked_music": unlocked_music.duplicate(),
		"unlocked_characters": unlocked_characters.duplicate(),
		"unlocked_expressions": unlocked_expressions.duplicate(true),
		"completed_endings": completed_endings.duplicate(),
		"unlocked_routes": unlocked_routes.duplicate(),
		"unlocked_photo_memories": unlocked_photo_memories.duplicate(),
		"unlocked_journal_memories": unlocked_journal_memories.duplicate(),
		"unlocked_story_memories": unlocked_story_memories.duplicate(),
		"read_lines": read_lines.duplicate(),
		"last_player_name": last_player_name,
	}

func deserialize(data: Dictionary) -> void:
	_suppress_notifications = true
	unlocked_cgs = _dedup_string_array(data.get("unlocked_cgs", []))
	unlocked_music = _dedup_string_array(data.get("unlocked_music", []))
	unlocked_characters = _dedup_string_array(data.get("unlocked_characters", []))
	unlocked_expressions = data.get("unlocked_expressions", {}).duplicate(true)
	completed_endings = _dedup_string_array(data.get("completed_endings", []))
	unlocked_routes = _dedup_string_array(data.get("unlocked_routes", []))
	unlocked_photo_memories = _dedup_string_array(data.get("unlocked_photo_memories", []))
	unlocked_journal_memories = _dedup_string_array(data.get("unlocked_journal_memories", []))
	unlocked_story_memories = _dedup_string_array(data.get("unlocked_story_memories", []))
	read_lines = data.get("read_lines", {}).duplicate()
	last_player_name = str(data.get("last_player_name", "")).strip_edges()
	_ensure_default_unlocks(false)
	_suppress_notifications = false
	unlock_updated.emit()

# ==========================================================
# INTERNAL HELPERS
# ==========================================================

func _emit_notification(category: String, title: String, subtitle: String = "") -> void:
	if _suppress_notifications or not notifications_enabled:
		return
	notification_requested.emit(category, title, subtitle)
	if _toast_layer and _toast_layer.has_method("enqueue"):
		_toast_layer.enqueue(category, title, subtitle)

func _dedup_string_array(arr: Variant) -> Array[String]:
	var res: Array[String] = []
	if arr is Array:
		for v in arr:
			var s := str(v).strip_edges()
			if s != "" and not res.has(s):
				res.append(s)
	return res

func _format_category_label(cat: String) -> String:
	if LocalizationManager:
		match cat:
			"aisyah": return LocalizationManager.tr_ui("toast.cat_aisyah", "Aisyah Route")
			"nadia": return LocalizationManager.tr_ui("toast.cat_nadia", "Nadia Route")
			"farah": return LocalizationManager.tr_ui("toast.cat_farah", "Farah Route")
			"sofia": return LocalizationManager.tr_ui("toast.cat_sofia", "Sofia Route")
			"prologue": return LocalizationManager.tr_ui("toast.cat_prologue", "Prologue")
			"common": return LocalizationManager.tr_ui("toast.cat_common", "Common Route")
			_: return "CG Gallery"
	match cat:
		"aisyah": return "Aisyah Route"
		"nadia": return "Nadia Route"
		"farah": return "Farah Route"
		"sofia": return "Sofia Route"
		"prologue": return "Prologue"
		"common": return "Common Route"
		_: return "CG Gallery"

func _load_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		return parsed
	return {}

func _persist() -> void:
	unlock_updated.emit()
	if SaveManager:
		SaveManager.save_meta()

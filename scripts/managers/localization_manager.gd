extends Node

## Phase 16.2 Independent Localization Manager for The Last Semester.
## Manages TWO completely independent global language settings:
##   1. ui_language       ("en" | "ms") -> Menus, Settings, Gallery, Profiles, Buttons, Toasts, Confirmations
##   2. dialogue_language ("en" | "ms") -> Story dialogue, Narration, Choices, Chapter/Route/Ending titles & quotes
## Missing translations always fall back gracefully to English without crashing or duplicating story logic.

signal ui_language_changed(lang: String)
signal dialogue_language_changed(lang: String)

const LANG_EN := "en"
const LANG_MS := "ms"
const SUPPORTED_LANGUAGES := [LANG_EN, LANG_MS]

const UI_PATH_TEMPLATE := "res://data/localization/%s/ui.json"
const CATALOGS_PATH_TEMPLATE := "res://data/localization/%s/catalogs.json"
const DIALOGUE_OVERLAY_TEMPLATE := "res://data/localization/%s/dialogue/%s.json"

var ui_language: String = LANG_EN
var dialogue_language: String = LANG_EN

var _ui_tables: Dictionary = {}        # lang -> Dictionary
var _catalog_tables: Dictionary = {}   # lang -> Dictionary
var _dialogue_cache: Dictionary = {}   # "lang:chapter_id" -> Dictionary

func _ready() -> void:
	_load_ui_table(LANG_EN)
	_load_ui_table(LANG_MS)
	_load_catalog_table(LANG_MS)

func normalize_language(lang: String) -> String:
	var code := lang.strip_edges().to_lower()
	if code == "ms" or code == "bm" or code == "bahasa_melayu" or code == "malay":
		return LANG_MS
	return LANG_EN

func set_ui_language(lang: String) -> void:
	var norm := normalize_language(lang)
	if ui_language == norm:
		return
	ui_language = norm
	_load_ui_table(norm)
	if norm != LANG_EN:
		_load_catalog_table(norm)
	ui_language_changed.emit(ui_language)

func get_ui_language() -> String:
	return ui_language

func set_dialogue_language(lang: String) -> void:
	var norm := normalize_language(lang)
	if dialogue_language == norm:
		return
	dialogue_language = norm
	if norm != LANG_EN:
		_load_catalog_table(norm)
	dialogue_language_changed.emit(dialogue_language)

func get_dialogue_language() -> String:
	return dialogue_language

func apply_from_settings(settings: Dictionary) -> void:
	var target_ui := normalize_language(str(settings.get("ui_language", LANG_EN)))
	var target_dlg := normalize_language(str(settings.get("dialogue_language", LANG_EN)))
	var ui_changed := (ui_language != target_ui)
	var dlg_changed := (dialogue_language != target_dlg)
	ui_language = target_ui
	dialogue_language = target_dlg
	_load_ui_table(ui_language)
	if ui_language != LANG_EN:
		_load_catalog_table(ui_language)
	if dialogue_language != LANG_EN:
		_load_catalog_table(dialogue_language)
	if ui_changed:
		ui_language_changed.emit(ui_language)
	if dlg_changed:
		dialogue_language_changed.emit(dialogue_language)

# ==========================================================
# INTERFACE LOCALIZATION (Uses ui_language ONLY)
# ==========================================================

func tr_ui(key: String, fallback: String = "", args: Dictionary = {}) -> String:
	var text := ""
	var active_tbl: Dictionary = _ui_tables.get(ui_language, {})
	if active_tbl.has(key):
		text = str(active_tbl[key])
	else:
		var en_tbl: Dictionary = _ui_tables.get(LANG_EN, {})
		if en_tbl.has(key):
			text = str(en_tbl[key])
		else:
			text = fallback if fallback != "" else key
	return _format_args(text, args)

func tr_catalog(section: String, item_id: String, field: String, fallback: String = "", use_dialogue_lang: bool = false) -> String:
	var lang := dialogue_language if use_dialogue_lang else ui_language
	if lang == LANG_EN:
		return fallback
	var cat_root: Dictionary = _catalog_tables.get(lang, {})
	if cat_root.is_empty():
		_load_catalog_table(lang)
		cat_root = _catalog_tables.get(lang, {})
	var sec: Variant = cat_root.get(section, null)
	if sec is Dictionary and sec.has(item_id):
		var item: Variant = sec[item_id]
		if item is Dictionary and item.has(field):
			var val := str(item[field])
			if val != "":
				return val
	return fallback

# ==========================================================
# DIALOGUE & STORY LOCALIZATION (Uses dialogue_language ONLY)
# ==========================================================

func get_chapter_overlay(chapter_id: String, lang_override: String = "") -> Dictionary:
	var lang := normalize_language(lang_override) if lang_override != "" else dialogue_language
	if lang == LANG_EN or chapter_id == "":
		return {}
	var cache_key := "%s:%s" % [lang, chapter_id]
	if _dialogue_cache.has(cache_key):
		return _dialogue_cache[cache_key]
	var path := DIALOGUE_OVERLAY_TEMPLATE % [lang, chapter_id]
	var data := _load_json_dict(path)
	_dialogue_cache[cache_key] = data
	return data

func get_localized_chapter_title(chapter_id: String, fallback_title: String) -> String:
	if dialogue_language == LANG_EN:
		return fallback_title
	var ov := get_chapter_overlay(chapter_id)
	var t := str(ov.get("title", ""))
	return t if t != "" else fallback_title

## Merges localized text fields onto a shallow copy of the master entry,
## keeping all gameplay directives (affection, flags, conditions, bg, cg, audio) untouched.
func get_localized_entry(chapter_id: String, entry_index: int, entry: Dictionary) -> Dictionary:
	if dialogue_language == LANG_EN or entry.is_empty():
		return entry
	var ov := get_chapter_overlay(chapter_id)
	if ov.is_empty():
		return entry
	var entries_map: Variant = ov.get("entries", null)
	if not (entries_map is Dictionary):
		return entry
	var idx_key := str(entry_index)
	if not entries_map.has(idx_key):
		return entry
	var loc: Variant = entries_map[idx_key]
	if not (loc is Dictionary):
		return entry

	var merged := entry.duplicate(false)
	for field in ["text", "overline", "title", "subtitle", "prompt", "theme", "quote"]:
		if loc.has(field) and str(loc[field]) != "":
			merged[field] = str(loc[field])

	if entry.has("choices") and entry["choices"] is Array and loc.has("choices") and loc["choices"] is Dictionary:
		var loc_choices: Dictionary = loc["choices"]
		var orig_choices: Array = entry["choices"]
		var new_choices: Array = []
		for i in range(orig_choices.size()):
			var c: Variant = orig_choices[i]
			if c is Dictionary:
				var c_copy := (c as Dictionary).duplicate(false)
				var cid := str(c_copy.get("id", ""))
				if cid != "" and loc_choices.has(cid) and str(loc_choices[cid]) != "":
					c_copy["text"] = str(loc_choices[cid])
				elif loc_choices.has(str(i)) and str(loc_choices[str(i)]) != "":
					c_copy["text"] = str(loc_choices[str(i)])
				new_choices.append(c_copy)
			else:
				new_choices.append(c)
		merged["choices"] = new_choices
	return merged

func clear_dialogue_cache() -> void:
	_dialogue_cache.clear()

# ==========================================================
# INTERNAL HELPERS
# ==========================================================

func _load_ui_table(lang: String) -> void:
	if _ui_tables.has(lang):
		return
	_ui_tables[lang] = _load_json_dict(UI_PATH_TEMPLATE % lang)

func _load_catalog_table(lang: String) -> void:
	if _catalog_tables.has(lang):
		return
	_catalog_tables[lang] = _load_json_dict(CATALOGS_PATH_TEMPLATE % lang)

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

func _format_args(template: String, args: Dictionary) -> String:
	var out := template
	for k in args.keys():
		out = out.replace("{%s}" % str(k), str(args[k]))
	return out

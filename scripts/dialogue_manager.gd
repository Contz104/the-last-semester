extends Node

## Data-driven dialogue runner supporting expressions, backgrounds, CGs, choices, auto, skip, and history.

signal line_displayed(speaker_id: String, speaker_name: String, speaker_color: Color, text: String)
signal choices_presented(prompt: String, choices: Array)
signal choice_selected(choice_id: String, option_index: int, option_data: Dictionary)
signal background_changed(bg_id: String)
signal cg_changed(cg_id: String)
signal stage_characters_changed(stage_characters: Dictionary)
signal stage_animations_requested(animations: Dictionary)
signal scene_transition_requested(transition_type: String)
signal route_selection_requested(eligible_heroines: Array)
signal ending_reached(ending_id: String, ending_data: Dictionary)
signal title_card_requested(overline: String, title: String, subtitle: String, hold_seconds: float)
signal chapter_finished(chapter_id: String)
signal auto_mode_changed(enabled: bool)
signal skip_mode_changed(enabled: bool)

const MAX_HISTORY := 200

var is_waiting_for_choice: bool = false
var is_auto_mode: bool = false
var is_skip_mode: bool = false
var history: Array[Dictionary] = []

var _active_choices: Array = []
var _active_choice_id: String = ""

func _ready() -> void:
	if LocalizationManager:
		LocalizationManager.dialogue_language_changed.connect(_on_dialogue_language_changed)

func _on_dialogue_language_changed(_lang: String) -> void:
	refresh_current_entry_for_language_change()

## Safely re-renders active dialogue text or active choice labels when Dialogue Language
## changes mid-scene without advancing, duplicating history, or re-triggering directives.
func refresh_current_entry_for_language_change() -> void:
	if StoryManager == null or StoryManager.current_chapter_id == "":
		return
	var entries := StoryManager.get_entries()
	if StoryManager.current_line_index < 0 or StoryManager.current_line_index >= entries.size():
		return
	var raw_entry: Dictionary = entries[StoryManager.current_line_index]
	var entry := LocalizationManager.get_localized_entry(StoryManager.current_chapter_id, StoryManager.current_line_index, raw_entry) if LocalizationManager else raw_entry
	var entry_type := str(entry.get("type", "line"))
	if entry_type == "line":
		var speaker_id := str(entry.get("speaker", "narrator"))
		var speaker_name := StoryManager.get_character_display_name(speaker_id)
		var speaker_color := StoryManager.get_character_color(speaker_id)
		var text := format_text(str(entry.get("text", "")))
		StoryManager.last_preview_text = text.substr(0, 72)
		line_displayed.emit(speaker_id, speaker_name, speaker_color, text)
	elif entry_type == "choice" and is_waiting_for_choice:
		var raw_choices: Array = entry.get("choices", [])
		var visible_choices: Array = []
		for c in raw_choices:
			if c is Dictionary:
				if c.has("condition") and c["condition"] is Dictionary:
					if not AffectionManager.evaluate_condition(c["condition"]):
						continue
				visible_choices.append(c)
		if not visible_choices.is_empty():
			_active_choices = visible_choices
			var prompt := format_text(str(entry.get("prompt", "")))
			choices_presented.emit(prompt, _active_choices)

func clear_history() -> void:
	history.clear()

func start_current_chapter() -> void:
	is_waiting_for_choice = false
	_active_choices.clear()
	set_auto_mode(false)
	set_skip_mode(false)
	# Restore stage visuals if loaded from save
	if StoryManager.current_background != "":
		background_changed.emit(StoryManager.current_background)
	cg_changed.emit(StoryManager.current_cg)
	stage_characters_changed.emit(StoryManager.active_stage_characters.duplicate(true))
	_process_current_entry()

func advance() -> void:
	if is_waiting_for_choice:
		return
	var entries := StoryManager.get_entries()
	if StoryManager.current_line_index + 1 < entries.size():
		StoryManager.current_line_index += 1
		if SaveManager:
			SaveManager.mark_unsaved_progress()
		_process_current_entry()
	else:
		var next_chapter := str(StoryManager.current_chapter_data.get("next_chapter", ""))
		if next_chapter != "":
			if StoryManager.load_chapter(next_chapter, 0):
				SaveManager.trigger_autosave("chapter_transition")
				_process_current_entry()
				return
		set_auto_mode(false)
		set_skip_mode(false)
		chapter_finished.emit(StoryManager.current_chapter_id)

func select_choice(index: int) -> bool:
	if not is_waiting_for_choice:
		push_warning("DialogueManager: select_choice called when no choice is active.")
		return false
	if index < 0 or index >= _active_choices.size():
		push_warning("DialogueManager: Invalid choice index %d (valid: 0..%d)" % [index, _active_choices.size() - 1])
		return false

	var choice: Dictionary = _active_choices[index]
	var choice_id := _active_choice_id
	is_waiting_for_choice = false
	_active_choices.clear()
	_active_choice_id = ""

	# Record selected choice for conditional dialogue & SaveManager
	var option_id: Variant = choice.get("id", index)
	if choice_id != "":
		AffectionManager.record_choice(choice_id, option_id)

	# Apply affection deltas (increase or decrease, clamped by AffectionManager)
	if choice.has("affection") and choice["affection"] is Dictionary:
		for heroine_id in choice["affection"].keys():
			AffectionManager.add_affection(str(heroine_id), int(choice["affection"][heroine_id]))

	# Apply flags
	if choice.has("set_flags") and choice["set_flags"] is Dictionary:
		for flag_name in choice["set_flags"].keys():
			AffectionManager.set_flag(str(flag_name), choice["set_flags"][flag_name])

	choice_selected.emit(choice_id, index, choice)

	# Record choice in history
	var choice_label := LocalizationManager.tr_ui("dialogue.choice_history", "Choice") if LocalizationManager else "Choice"
	_append_history("choice", choice_label, Color(0.88, 0.76, 0.52), format_text(str(choice.get("text", ""))))

	# Jump to chapter or label if specified, otherwise continue next line
	if choice.has("jump_chapter") and str(choice["jump_chapter"]) != "":
		if StoryManager.load_chapter(str(choice["jump_chapter"]), 0):
			SaveManager.trigger_autosave("choice_chapter_transition")
			_process_current_entry()
			return true
	if SaveManager:
		SaveManager.mark_unsaved_progress()
	var target_label := str(choice.get("jump_label", choice.get("target", "")))
	if target_label != "":
		if _jump_to_label(target_label):
			return true
	advance()
	return true

func select_heroine_route(heroine_id: String) -> bool:
	var id := heroine_id.to_lower()
	var info := RouteManager.get_route_info(id)
	if info.is_empty():
		return false
	if not RouteManager.can_enter_route(id):
		var cur_aff := AffectionManager.get_affection(id)
		var req_thr := RouteManager.get_route_threshold(id)
		push_warning("DialogueManager: Blocked access to locked heroine route '%s' (%d < %d)" % [id, cur_aff, req_thr])
		RouteManager.notify_locked_route_blocked(id)
		return false
	RouteManager.set_route(id)
	GalleryManager.unlock_route(id)
	SaveManager.trigger_autosave("route_selection")
	var start_chapter := str(info.get("start_chapter", ""))
	var chapter_path := "%s/%s.json" % [StoryManager.DIALOGUE_DIR, start_chapter]
	if start_chapter != "" and FileAccess.file_exists(chapter_path) and StoryManager.load_chapter(start_chapter, 0):
		_process_current_entry()
	else:
		# Phase 12-14 route scripts not created yet: display clean route-transition card
		title_card_requested.emit(
			"COMMON ROUTE COMPLETE — ROUTE SELECTED",
			"%s — %s" % [str(info.get("name", id)).to_upper(), str(info.get("title", ""))],
			"Individual heroine routes begin in Phases 11–14.",
			3.8
		)
	return true

func enter_neutral_conclusion() -> bool:
	RouteManager.set_route(RouteManager.ROUTE_NEUTRAL)
	SaveManager.trigger_autosave("neutral_conclusion")
	if StoryManager.load_chapter(RouteManager.NEUTRAL_CONCLUSION_CHAPTER, 0):
		_process_current_entry()
		return true
	ending_reached.emit("neutral_conclusion", {
		"id": "neutral_conclusion",
		"is_neutral": true,
		"title": "An Ordinary Semester",
		"theme": "Common Route — Neutral Conclusion",
		"quote": "You kept the quiet life you asked for—yet some stories remain waiting for another semester.",
	})
	return false

func toggle_auto_mode() -> void:
	set_auto_mode(not is_auto_mode)

func set_auto_mode(enabled: bool) -> void:
	if is_auto_mode == enabled:
		return
	is_auto_mode = enabled
	if is_auto_mode:
		set_skip_mode(false)
	auto_mode_changed.emit(is_auto_mode)

func set_skip_mode(enabled: bool) -> void:
	if is_skip_mode == enabled:
		return
	is_skip_mode = enabled
	if is_skip_mode:
		set_auto_mode(false)
	skip_mode_changed.emit(is_skip_mode)

func can_skip_current_line() -> bool:
	if bool(SaveManager.settings.get("skip_unread", false)):
		return true
	return GalleryManager.is_line_read(StoryManager.current_chapter_id, StoryManager.current_line_index)

func format_text(raw: String) -> String:
	if StoryManager:
		return StoryManager.apply_player_name_to_text(raw)
	return raw

func _process_current_entry() -> void:
	var entries := StoryManager.get_entries()
	if StoryManager.current_line_index >= entries.size():
		chapter_finished.emit(StoryManager.current_chapter_id)
		return

	var raw_entry: Dictionary = entries[StoryManager.current_line_index]

	# Generic condition evaluation (affection, milestones, choices, flags, route eligibility)
	if raw_entry.has("condition") and raw_entry["condition"] is Dictionary:
		if not AffectionManager.evaluate_condition(raw_entry["condition"]):
			advance()
			return
	if raw_entry.has("require_flag") and not AffectionManager.has_flag(str(raw_entry["require_flag"])):
		advance()
		return
	if raw_entry.has("forbid_flag") and AffectionManager.has_flag(str(raw_entry["forbid_flag"])):
		advance()
		return

	# Resolve localized dialogue text overlay (uses dialogue_language only; falls back to English)
	var entry := LocalizationManager.get_localized_entry(StoryManager.current_chapter_id, StoryManager.current_line_index, raw_entry) if LocalizationManager else raw_entry

	# Apply inline visual/audio directives present on any entry
	_apply_entry_directives(entry)

	var entry_type := str(entry.get("type", "line"))
	match entry_type:
		"line":
			var speaker_id := str(entry.get("speaker", "narrator"))
			if speaker_id != "" and speaker_id != "narrator" and GalleryManager:
				GalleryManager.unlock_character(speaker_id, "")
			var speaker_name := StoryManager.get_character_display_name(speaker_id)
			var speaker_color := StoryManager.get_character_color(speaker_id)
			var text := format_text(str(entry.get("text", "")))
			StoryManager.last_preview_text = text.substr(0, 72)
			GalleryManager.mark_line_read(StoryManager.current_chapter_id, StoryManager.current_line_index)
			_append_history(speaker_id, speaker_name, speaker_color, text)
			line_displayed.emit(speaker_id, speaker_name, speaker_color, text)
		"choice":
			set_auto_mode(false)
			set_skip_mode(false)
			var raw_choices: Array = entry.get("choices", [])
			var visible_choices: Array = []
			for c in raw_choices:
				if c is Dictionary:
					if c.has("condition") and c["condition"] is Dictionary:
						if not AffectionManager.evaluate_condition(c["condition"]):
							continue
					visible_choices.append(c)
			if visible_choices.is_empty():
				advance()
				return
			is_waiting_for_choice = true
			_active_choices = visible_choices
			_active_choice_id = str(entry.get("choice_id", entry.get("id", "")))
			var prompt := format_text(str(entry.get("prompt", "")))
			choices_presented.emit(prompt, _active_choices)
		"jump":
			if entry.has("chapter"):
				if StoryManager.load_chapter(str(entry["chapter"]), 0):
					SaveManager.save_game(SaveManager.AUTOSAVE_SLOT)
					_process_current_entry()
			elif entry.has("target") or entry.has("jump_label") or entry.has("label"):
				var target_label := str(entry.get("target", entry.get("jump_label", entry.get("label", ""))))
				if not _jump_to_label(target_label):
					advance()
			else:
				advance()
		"route_select":
			set_auto_mode(false)
			set_skip_mode(false)
			var threshold_override := int(entry.get("min_threshold", -1))
			var eval_res := RouteManager.evaluate_route_selection(threshold_override)
			match str(eval_res["status"]):
				"selected":
					select_heroine_route(str(eval_res["selected"]))
				"multiple_eligible", "tie":
					route_selection_requested.emit(eval_res["eligible"])
				_:
					enter_neutral_conclusion()
		"title_card":
			set_auto_mode(false)
			set_skip_mode(false)
			var overline := format_text(str(entry.get("overline", "")))
			var card_title := format_text(str(entry.get("title", "")))
			var subtitle := format_text(str(entry.get("subtitle", "")))
			var hold := float(entry.get("duration", 2.8))
			title_card_requested.emit(overline, card_title, subtitle, hold)
		"ending":
			set_auto_mode(false)
			set_skip_mode(false)
			var ending_id := str(entry.get("ending_id", ""))
			var record_ending := bool(entry.get("record_ending", true))
			if record_ending and ending_id != "":
				GalleryManager.mark_ending_completed(ending_id)
			var base_ending: Dictionary = StoryManager.endings.get(ending_id, {
				"id": ending_id,
				"title": str(entry.get("title", "The End")),
				"theme": str(entry.get("theme", str(entry.get("subtitle", "")))),
				"quote": str(entry.get("quote", "Some stories are meant to be remembered, not continued.")),
				"is_neutral": bool(entry.get("is_neutral", not record_ending)),
			})
			var ending_data := base_ending.duplicate(true)
			if LocalizationManager and ending_id != "":
				ending_data["title"] = LocalizationManager.tr_catalog("endings", ending_id, "title", str(ending_data.get("title", "")), true)
				ending_data["theme"] = LocalizationManager.tr_catalog("endings", ending_id, "theme", str(ending_data.get("theme", "")), true)
				ending_data["quote"] = LocalizationManager.tr_catalog("endings", ending_id, "quote", str(ending_data.get("quote", "")), true)
			ending_reached.emit(ending_id, ending_data)
		_:
			advance()

func _apply_entry_directives(entry: Dictionary) -> void:
	if entry.get("autosave", false) and SaveManager:
		SaveManager.trigger_autosave("story_milestone")

	if entry.has("transition") and str(entry["transition"]) != "":
		scene_transition_requested.emit(str(entry["transition"]))

	if entry.has("bg"):
		StoryManager.current_background = str(entry["bg"])
		background_changed.emit(StoryManager.current_background)

	if entry.has("cg"):
		var cg_id := str(entry["cg"])
		StoryManager.current_cg = "" if cg_id == "none" else cg_id
		if StoryManager.current_cg != "":
			GalleryManager.unlock_cg(StoryManager.current_cg)
		cg_changed.emit(StoryManager.current_cg)

	if entry.has("unlock_memory"):
		var mem: Variant = entry["unlock_memory"]
		if mem is Array:
			for m in mem:
				GalleryManager.unlock_photo_memory(str(m))
		elif str(mem) != "":
			GalleryManager.unlock_photo_memory(str(mem))

	if entry.has("unlock_journal"):
		var jmem: Variant = entry["unlock_journal"]
		if jmem is Array:
			for jm in jmem:
				GalleryManager.unlock_journal_memory(str(jm))
		elif str(jmem) != "":
			GalleryManager.unlock_journal_memory(str(jmem))

	if entry.has("unlock_story_memory"):
		var smem: Variant = entry["unlock_story_memory"]
		if smem is Array:
			for sm in smem:
				GalleryManager.unlock_story_memory(str(sm))
		elif str(smem) != "":
			GalleryManager.unlock_story_memory(str(smem))

	if entry.has("bgm"):
		var track := str(entry["bgm"])
		var fade_dur := float(entry.get("bgm_fade", 1.2))
		if track == "" or track == "none" or track == "stop":
			AudioManager.stop_bgm(fade_dur)
		else:
			AudioManager.play_bgm(track, fade_dur)

	if entry.has("sfx"):
		AudioManager.play_sfx(str(entry["sfx"]))

	if entry.has("ambient"):
		var amb := str(entry["ambient"])
		var amb_fade := float(entry.get("ambient_fade", 1.5))
		if amb == "" or amb == "none" or amb == "stop":
			AudioManager.stop_ambient(amb_fade)
		else:
			AudioManager.play_ambient(amb, amb_fade)

	if entry.has("set_flags") and entry["set_flags"] is Dictionary:
		for flag_name in entry["set_flags"].keys():
			AffectionManager.set_flag(str(flag_name), entry["set_flags"][flag_name])

	if entry.has("characters") and entry["characters"] is Dictionary:
		var char_updates: Dictionary = entry["characters"]
		var anim_hints: Dictionary = {}
		if char_updates.get("clear", false):
			for existing_slot in StoryManager.active_stage_characters.keys():
				anim_hints[existing_slot] = {"exit": "fade_out"}
			StoryManager.active_stage_characters.clear()
		for slot in ["left", "center", "right"]:
			if char_updates.has(slot):
				var spec: Variant = char_updates[slot]
				if spec == null or (spec is String and (spec == "" or spec == "none")):
					StoryManager.active_stage_characters.erase(slot)
					anim_hints[slot] = {"exit": "fade_out"}
				elif spec is Dictionary:
					if spec.has("exit"):
						StoryManager.active_stage_characters.erase(slot)
						anim_hints[slot] = {"exit": str(spec.get("exit", "fade_out"))}
						continue
					var cid := str(spec.get("id", ""))
					var expr := str(spec.get("expression", "neutral"))
					if cid == "" or cid == "none":
						StoryManager.active_stage_characters.erase(slot)
						anim_hints[slot] = {"exit": "fade_out"}
					else:
						StoryManager.active_stage_characters[slot] = {"id": cid, "expression": expr}
						if spec.has("anim"):
							anim_hints[slot] = {"enter": str(spec["anim"])}
						GalleryManager.unlock_character(cid, expr)
		if not anim_hints.is_empty():
			stage_animations_requested.emit(anim_hints)
		stage_characters_changed.emit(StoryManager.active_stage_characters.duplicate(true))

func _jump_to_label(label_name: String) -> bool:
	var entries := StoryManager.get_entries()
	for i in range(entries.size()):
		var e: Dictionary = entries[i]
		if str(e.get("type", "")) == "jump":
			continue
		if str(e.get("label", "")) == label_name:
			if i == StoryManager.current_line_index:
				push_warning("DialogueManager: Ignoring self-jump to label: %s" % label_name)
				return false
			StoryManager.current_line_index = i
			_process_current_entry()
			return true
	push_warning("DialogueManager: Label not found: %s" % label_name)
	return false

func _append_history(speaker_id: String, speaker_name: String, color: Color, text: String) -> void:
	history.append({
		"speaker_id": speaker_id,
		"speaker_name": speaker_name,
		"color": color,
		"text": text,
	})
	if history.size() > MAX_HISTORY:
		history.pop_front()

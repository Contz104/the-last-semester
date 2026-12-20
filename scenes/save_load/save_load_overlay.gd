extends Control

## Phase 5 Save & Load Overlay.
## Displays 12 manual slots (+ Autosave & Quick Save in Load mode) with Chapter, Route,
## Location, Playtime, Date/Time, Portrait/Badge, Corrupted-file notice, and Overwrite/Load/Delete confirmations.

const VNTheme := preload("res://scripts/ui/ui_theme.gd")
const PixelUI := preload("res://scripts/ui/pixel_components.gd")
const DialogueEngine := preload("res://scripts/systems/dialogue_engine.gd")

signal closed
signal slot_loaded(slot_id: String)

enum Mode { LOAD, SAVE }
enum ConfirmAction { NONE, OVERWRITE, DELETE, LOAD_UNSAVED }

var mode: Mode = Mode.LOAD
var confirm_unsaved_on_load: bool = false
var _pending_slot: String = ""
var _pending_action: ConfirmAction = ConfirmAction.NONE

@onready var title_label: Label = %TitleLabel
@onready var status_label: Label = %StatusLabel
@onready var slots_grid: GridContainer = %SlotsGrid
@onready var close_btn: Button = %CloseButton
@onready var confirm_dialog: ConfirmationDialog = %ConfirmDialog

func setup(new_mode: Mode, warn_unsaved_on_load: bool = false) -> void:
	mode = new_mode
	confirm_unsaved_on_load = warn_unsaved_on_load

func _ready() -> void:
	theme = VNTheme.create_theme()
	var is_touch := PlatformManager.is_touch_layout() if PlatformManager else false
	if PlatformManager:
		PlatformManager.apply_safe_area_to_margin($Margin, 48 if is_touch else 64, 36 if is_touch else 48, 48 if is_touch else 64, 36 if is_touch else 48)
	PixelUI.apply_window_frame($Margin/Panel)
	PixelUI.apply_pixel_heading(title_label, 34, VNTheme.COLOR_ACCENT)
	if is_touch:
		PixelUI.apply_touch_button_size(close_btn, 200.0, 68.0, 24, 24.0)
		slots_grid.columns = 2
	var slots_scroll := get_node_or_null("Margin/Panel/VBox/Scroll") as ScrollContainer
	if slots_scroll != null:
		PixelUI.configure_touch_scroll(slots_scroll, false, is_touch)
	close_btn.pressed.connect(_on_close_pressed)
	confirm_dialog.confirmed.connect(_on_confirm_accepted)
	SaveManager.save_error.connect(_on_save_error)
	if LocalizationManager:
		LocalizationManager.ui_language_changed.connect(_on_ui_language_changed)
		LocalizationManager.dialogue_language_changed.connect(_on_dialogue_language_changed)
	_apply_localization()
	PixelUI.animate_overlay_in(self, 0.2)

func _on_ui_language_changed(_lang: String) -> void:
	_apply_localization()

func _on_dialogue_language_changed(_lang: String) -> void:
	_populate_slots()

func _apply_localization() -> void:
	if LocalizationManager:
		title_label.text = LocalizationManager.tr_ui("save_load.save_title", "SAVE GAME") if mode == Mode.SAVE else LocalizationManager.tr_ui("save_load.load_title", "LOAD GAME")
		close_btn.text = LocalizationManager.tr_ui("save_load.close", "Close")
	else:
		title_label.text = "SAVE GAME" if mode == Mode.SAVE else "LOAD GAME"
	_populate_slots()

func _populate_slots() -> void:
	for child in slots_grid.get_children():
		child.queue_free()

	var slot_ids: Array[String] = []
	if mode == Mode.LOAD:
		slot_ids.append(SaveManager.AUTOSAVE_SLOT)
		slot_ids.append(SaveManager.QUICKSAVE_SLOT)
	for i in range(1, SaveManager.MAX_SLOTS + 1):
		slot_ids.append("slot_%d" % i)

	for slot_id in slot_ids:
		var summary := SaveManager.get_slot_summary(slot_id)
		var card := _create_slot_card(slot_id, summary)
		slots_grid.add_child(card)
	var is_touch := PlatformManager.is_touch_layout() if PlatformManager else false
	var slots_scroll := get_node_or_null("Margin/Panel/VBox/Scroll") as ScrollContainer
	if slots_scroll != null:
		PixelUI.configure_touch_scroll(slots_scroll, false, is_touch)

func _format_slot_title(slot_id: String) -> String:
	if slot_id == SaveManager.AUTOSAVE_SLOT:
		return LocalizationManager.tr_ui("save_load.autosave", "Autosave") if LocalizationManager else "Autosave"
	if slot_id == SaveManager.QUICKSAVE_SLOT:
		return LocalizationManager.tr_ui("save_load.quicksave", "Quick Save") if LocalizationManager else "Quick Save"
	var num := slot_id.replace("slot_", "")
	return LocalizationManager.tr_ui("save_load.slot_prefix", "Slot {num}", {"num": num}) if LocalizationManager else ("Slot " + num)

func _create_slot_card(slot_id: String, summary: Dictionary) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(440, 224)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	PixelUI.apply_card_frame(panel)

	var outer_vbox := VBoxContainer.new()
	outer_vbox.add_theme_constant_override("separation", 8)
	panel.add_child(outer_vbox)

	# Header: Slot Name + Date/Time
	var header := HBoxContainer.new()
	outer_vbox.add_child(header)

	var slot_label := Label.new()
	slot_label.text = _format_slot_title(slot_id)
	PixelUI.apply_pixel_heading(slot_label, 22, VNTheme.COLOR_ACCENT)
	slot_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(slot_label)

	var is_empty := summary.is_empty()
	var is_corrupted := bool(summary.get("corrupted", false))

	if not is_empty and not is_corrupted:
		var ts := Label.new()
		ts.text = str(summary.get("timestamp", ""))
		ts.add_theme_font_size_override("font_size", 15)
		ts.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)
		header.add_child(ts)

	# Middle body: Portrait/Thumbnail + Metadata
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	outer_vbox.add_child(body)

	if is_empty:
		var empty_lbl := Label.new()
		empty_lbl.text = LocalizationManager.tr_ui("save_load.empty_slot", "Empty Slot") if LocalizationManager else "Empty Slot"
		empty_lbl.add_theme_font_size_override("font_size", 20)
		empty_lbl.add_theme_color_override("font_color", Color("#6B7792"))
		empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(empty_lbl)
	elif is_corrupted:
		var err_lbl := Label.new()
		var err_txt := str(summary.get("error", "Unable to read save data."))
		err_lbl.text = LocalizationManager.tr_ui("save_load.corrupted", "Corrupted Save File\n{error}", {"error": err_txt}) if LocalizationManager else ("Corrupted Save File\n" + err_txt)
		err_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		err_lbl.add_theme_font_size_override("font_size", 17)
		err_lbl.add_theme_color_override("font_color", Color("#F28B82"))
		err_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(err_lbl)
	else:
		# Character portrait thumbnail or stylized badge
		var lead_id := str(summary.get("lead_character_id", ""))
		var lead_expr := str(summary.get("lead_character_expression", "neutral"))
		body.add_child(_create_portrait_badge(lead_id, lead_expr))

		var meta := Label.new()
		meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		meta.add_theme_font_size_override("font_size", 16)
		var meta_args := {
			"chapter": str(summary.get("chapter_title", "Unknown Chapter")),
			"route": str(summary.get("route", "Prologue")),
			"playtime": str(summary.get("playtime_display", "00:00:00")),
			"location": str(summary.get("location", "Universiti Seri Angkasa")),
		}
		meta.text = LocalizationManager.tr_ui("save_load.meta_line", "{chapter}\nRoute: {route}  |  Playtime: {playtime}\nLocation: {location}", meta_args) if LocalizationManager else ("%s\nRoute: %s  |  Playtime: %s\nLocation: %s" % [meta_args["chapter"], meta_args["route"], meta_args["playtime"], meta_args["location"]])
		body.add_child(meta)

	# Action buttons
	var is_touch := PlatformManager.is_touch_layout() if PlatformManager else false
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 14 if is_touch else 10)
	outer_vbox.add_child(actions)

	var primary_btn := Button.new()
	primary_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	primary_btn.text = (LocalizationManager.tr_ui("save_load.save_here", "Save Here") if mode == Mode.SAVE else LocalizationManager.tr_ui("save_load.load", "Load")) if LocalizationManager else ("Save Here" if mode == Mode.SAVE else "Load")
	primary_btn.disabled = (mode == Mode.LOAD and (is_empty or is_corrupted))
	if is_touch:
		PixelUI.apply_touch_button_size(primary_btn, 140.0, 58.0, 23, 20.0)
	primary_btn.pressed.connect(func(): _on_slot_action(slot_id, is_empty))
	actions.add_child(primary_btn)

	if not is_empty:
		var del_btn := Button.new()
		del_btn.text = LocalizationManager.tr_ui("save_load.delete", "Delete") if LocalizationManager else "Delete"
		if is_touch:
			PixelUI.apply_touch_button_size(del_btn, 124.0, 58.0, 23, 20.0)
		del_btn.pressed.connect(func(): _request_confirm(slot_id, ConfirmAction.DELETE))
		actions.add_child(del_btn)

	return panel

func _create_portrait_badge(char_id: String, expr: String) -> Control:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(92, 108)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	PixelUI.apply_card_frame(frame)
	var tex := DialogueEngine.load_character_texture(char_id, expr) if char_id != "" else null
	if tex != null:
		var portrait_rect := TextureRect.new()
		portrait_rect.texture = tex
		portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		portrait_rect.custom_minimum_size = Vector2(64, 80)
		portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		portrait_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
		frame.add_child(portrait_rect)
	else:
		var lbl := Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 15)
		if char_id != "":
			lbl.text = StoryManager.get_character_display_name(char_id).get_slice(" ", 0)
			lbl.add_theme_color_override("font_color", StoryManager.get_character_color(char_id))
		else:
			lbl.text = "USA"
			lbl.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT)
		frame.add_child(lbl)
	return frame

func _on_slot_action(slot_id: String, is_empty: bool) -> void:
	AudioManager.play_sfx("button_click")
	if mode == Mode.SAVE:
		if not is_empty:
			_request_confirm(slot_id, ConfirmAction.OVERWRITE)
			return
		_execute_save(slot_id)
	else:
		if confirm_unsaved_on_load and SaveManager.has_unsaved_progress:
			_request_confirm(slot_id, ConfirmAction.LOAD_UNSAVED)
			return
		_execute_load(slot_id)

func _request_confirm(slot_id: String, action: ConfirmAction) -> void:
	_pending_slot = slot_id
	_pending_action = action
	var label_name := _format_slot_title(slot_id)
	match action:
		ConfirmAction.OVERWRITE:
			confirm_dialog.title = LocalizationManager.tr_ui("save_load.confirm_overwrite_title", "Overwrite Save") if LocalizationManager else "Overwrite Save"
			confirm_dialog.ok_button_text = LocalizationManager.tr_ui("save_load.confirm_overwrite_ok", "Overwrite") if LocalizationManager else "Overwrite"
			confirm_dialog.dialog_text = LocalizationManager.tr_ui("save_load.confirm_overwrite_msg", "Overwrite existing save data in {slot}?", {"slot": label_name}) if LocalizationManager else ("Overwrite existing save data in %s?" % label_name)
		ConfirmAction.DELETE:
			confirm_dialog.title = LocalizationManager.tr_ui("save_load.confirm_delete_title", "Delete Save") if LocalizationManager else "Delete Save"
			confirm_dialog.ok_button_text = LocalizationManager.tr_ui("save_load.confirm_delete_ok", "Delete") if LocalizationManager else "Delete"
			confirm_dialog.dialog_text = LocalizationManager.tr_ui("save_load.confirm_delete_msg", "Delete save data in {slot}? This cannot be undone.", {"slot": label_name}) if LocalizationManager else ("Delete save data in %s? This cannot be undone." % label_name)
		ConfirmAction.LOAD_UNSAVED:
			confirm_dialog.title = LocalizationManager.tr_ui("save_load.confirm_load_title", "Load Save") if LocalizationManager else "Load Save"
			confirm_dialog.ok_button_text = LocalizationManager.tr_ui("save_load.confirm_load_ok", "Load") if LocalizationManager else "Load"
			confirm_dialog.dialog_text = LocalizationManager.tr_ui("save_load.confirm_load_msg", "You have unsaved progress. Load {slot} and discard unsaved changes?", {"slot": label_name}) if LocalizationManager else ("You have unsaved progress. Load %s and discard unsaved changes?" % label_name)
	confirm_dialog.popup_centered()

func _on_confirm_accepted() -> void:
	var slot_id := _pending_slot
	var action := _pending_action
	_pending_slot = ""
	_pending_action = ConfirmAction.NONE
	match action:
		ConfirmAction.OVERWRITE:
			_execute_save(slot_id)
		ConfirmAction.DELETE:
			SaveManager.delete_save(slot_id)
			var sn := _format_slot_title(slot_id)
			status_label.text = LocalizationManager.tr_ui("save_load.status_deleted", "{slot} deleted.", {"slot": sn}) if LocalizationManager else ("%s deleted." % sn)
			_populate_slots()
		ConfirmAction.LOAD_UNSAVED:
			_execute_load(slot_id)

func _execute_save(slot_id: String) -> void:
	if SaveManager.save_game(slot_id):
		var sn := _format_slot_title(slot_id)
		status_label.text = LocalizationManager.tr_ui("save_load.status_saved", "Saved to {slot}.", {"slot": sn}) if LocalizationManager else ("Saved to %s." % sn)
		_populate_slots()

func _execute_load(slot_id: String) -> void:
	var data := SaveManager.load_game(slot_id)
	if not data.is_empty() and StoryManager.apply_loaded_save(data):
		slot_loaded.emit(slot_id)
		closed.emit()
		queue_free()

func _on_save_error(_slot_id: String, reason: String) -> void:
	status_label.text = "Error: %s" % reason

func _on_close_pressed() -> void:
	AudioManager.play_sfx("button_click")
	closed.emit()
	queue_free()

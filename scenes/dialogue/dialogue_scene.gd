extends Control

## Phase 3 Visual Novel Dialogue Engine Scene.
## Handles background crossfades, character stage animations, typewriter text,
## narration styling, auto/skip modes, history, and Windows/Android input parity.

const VNTheme := preload("res://scripts/ui/ui_theme.gd")
const PixelUI := preload("res://scripts/ui/pixel_components.gd")
const DialogueEngine := preload("res://scripts/systems/dialogue_engine.gd")
const SETTINGS_OVERLAY := preload("res://scenes/settings/settings_overlay.tscn")
const SAVE_LOAD_OVERLAY := preload("res://scenes/save_load/save_load_overlay.tscn")

@onready var bg_color: ColorRect = %BgColor
@onready var bg_texture_a: TextureRect = %BgTextureA
@onready var bg_texture_b: TextureRect = %BgTextureB
@onready var bg_placeholder_label: Label = %BgPlaceholderLabel
@onready var cg_texture: TextureRect = %CgTexture
@onready var transition_fade: ColorRect = %TransitionFade

@onready var slot_left: Control = %SlotLeft
@onready var slot_center: Control = %SlotCenter
@onready var slot_right: Control = %SlotRight

@onready var click_catcher: Control = %ClickCatcher
@onready var nameplate_panel: PanelContainer = %NameplatePanel
@onready var nameplate_label: Label = %NameplateLabel
@onready var dialogue_label: RichTextLabel = %DialogueLabel
@onready var continue_indicator: Label = %ContinueIndicator

@onready var history_btn: Button = %HistoryButton
@onready var auto_btn: Button = %AutoButton
@onready var skip_btn: Button = %SkipButton
@onready var save_btn: Button = %SaveButton
@onready var load_btn: Button = %LoadButton
@onready var qsave_btn: Button = %QuickSaveButton
@onready var qload_btn: Button = %QuickLoadButton
@onready var settings_btn: Button = %SettingsButton
@onready var menu_btn: Button = %MenuButton
@onready var toast_panel: PanelContainer = %ToastPanel
@onready var toast_label: Label = %ToastLabel

@onready var choice_overlay: Control = %ChoiceOverlay
@onready var choice_prompt: Label = %ChoicePrompt
@onready var choice_list: VBoxContainer = %ChoiceList

@onready var history_overlay: Control = %HistoryOverlay
@onready var history_scroll: ScrollContainer = %HistoryScroll
@onready var history_list: VBoxContainer = %HistoryList
@onready var history_close_btn: Button = %HistoryCloseButton

@onready var pause_overlay: Control = %PauseOverlay
@onready var resume_btn: Button = %ResumeButton
@onready var pause_save_btn: Button = %PauseSaveButton
@onready var pause_load_btn: Button = %PauseLoadButton
@onready var pause_settings_btn: Button = %PauseSettingsButton
@onready var main_menu_btn: Button = %MainMenuButton

@onready var ending_overlay: Control = %EndingOverlay
@onready var ending_title: Label = %EndingTitle
@onready var ending_theme: Label = %EndingTheme
@onready var ending_quote: Label = %EndingQuote
@onready var ending_return_btn: Button = %EndingReturnButton

@onready var title_card_overlay: Control = %TitleCardOverlay
@onready var title_card_overline: Label = %TitleCardOverline
@onready var title_card_title: Label = %TitleCardTitle
@onready var title_card_subtitle: Label = %TitleCardSubtitle

@onready var overlay_root: Control = %OverlayRoot

var _visible_chars_float: float = 0.0
var _is_revealing: bool = false
var _auto_timer: float = 0.0
var _skip_timer: float = 0.0
var _advance_debounce: float = 0.0
var _indicator_time: float = 0.0
var _choice_selection_locked: bool = false
var _title_card_active: bool = false
var _title_card_tween: Tween = null

var _using_bg_a: bool = true
var _bg_tween: Tween = null
var _pending_char_anims: Dictionary = {}
var _slot_state: Dictionary = {} # slot -> {id, expression, node}
var _toast_tween: Tween = null

func _ready() -> void:
	theme = VNTheme.create_theme()
	if GameManager:
		GameManager.set_state(GameManager.GameState.PLAYING)

	PlatformManager.apply_safe_area_to_margin($DialogueDock, 64, 0, 64, 28)
	_apply_pixel_visual_polish()
	_apply_text_size_setting()

	# Connect DialogueManager signals
	DialogueManager.line_displayed.connect(_on_line_displayed)
	DialogueManager.choices_presented.connect(_on_choices_presented)
	DialogueManager.background_changed.connect(_on_background_changed)
	DialogueManager.cg_changed.connect(_on_cg_changed)
	DialogueManager.stage_animations_requested.connect(_on_stage_animations_requested)
	DialogueManager.stage_characters_changed.connect(_on_stage_characters_changed)
	DialogueManager.scene_transition_requested.connect(_on_scene_transition_requested)
	DialogueManager.route_selection_requested.connect(_on_route_selection_requested)
	DialogueManager.ending_reached.connect(_on_ending_reached)
	DialogueManager.title_card_requested.connect(_on_title_card_requested)
	DialogueManager.chapter_finished.connect(_on_chapter_finished)
	DialogueManager.auto_mode_changed.connect(_on_auto_mode_changed)
	DialogueManager.skip_mode_changed.connect(_on_skip_mode_changed)

	SaveManager.settings_changed.connect(func(_s): _apply_text_size_setting())
	PlatformManager.back_requested.connect(_on_back_requested)
	if LocalizationManager:
		LocalizationManager.ui_language_changed.connect(_on_ui_language_changed)
	_apply_ui_localization()

	# Connect UI controls (prevent footer buttons from stealing Space/Enter focus on PC)
	var is_touch := PlatformManager.is_touch_layout() if PlatformManager else false
	for footer_btn in [history_btn, auto_btn, skip_btn, save_btn, load_btn, qsave_btn, qload_btn, settings_btn, menu_btn]:
		footer_btn.focus_mode = Control.FOCUS_NONE
		footer_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		footer_btn.add_theme_font_size_override("font_size", 21 if is_touch else 18)
	_apply_mobile_sizing(is_touch)
	PixelUI.configure_touch_scroll(history_scroll, false, is_touch)
	click_catcher.gui_input.connect(_on_stage_gui_input)
	history_btn.pressed.connect(_open_history)
	auto_btn.pressed.connect(func():
		AudioManager.play_sfx("button_click")
		DialogueManager.toggle_auto_mode()
	)
	skip_btn.pressed.connect(func():
		AudioManager.play_sfx("button_click")
		DialogueManager.set_skip_mode(not DialogueManager.is_skip_mode)
	)
	save_btn.pressed.connect(func(): _open_save_load(true))
	load_btn.pressed.connect(func(): _open_save_load(false))
	qsave_btn.pressed.connect(_on_quick_save)
	qload_btn.pressed.connect(_on_quick_load)
	settings_btn.pressed.connect(_open_settings)
	menu_btn.pressed.connect(_toggle_pause_menu)
	SaveManager.save_error.connect(func(_sid, reason):
		var msg := LocalizationManager.tr_ui("dialogue.toast_save_err", "Save Error: {reason}", {"reason": reason}) if LocalizationManager else ("Save Error: %s" % reason)
		_show_toast(msg)
	)

	history_close_btn.pressed.connect(func():
		AudioManager.play_sfx("button_click")
		history_overlay.visible = false
	)
	resume_btn.pressed.connect(func():
		AudioManager.play_sfx("button_click")
		_set_pause_visible(false)
	)
	pause_save_btn.pressed.connect(func(): _set_pause_visible(false); _open_save_load(true))
	pause_load_btn.pressed.connect(func(): _set_pause_visible(false); _open_save_load(false))
	pause_settings_btn.pressed.connect(func(): _set_pause_visible(false); _open_settings())
	main_menu_btn.pressed.connect(_return_to_main_menu)
	ending_return_btn.pressed.connect(_return_to_main_menu)

	# Default to Phase 3 demo if scene is launched directly
	if StoryManager.current_chapter_id == "":
		StoryManager.start_new_game(StoryManager.DEFAULT_PLAYER_NAME, "demo_dialogue")
	DialogueManager.start_current_chapter()

func _process(delta: float) -> void:
	if _advance_debounce > 0.0:
		_advance_debounce = maxf(0.0, _advance_debounce - delta)

	if continue_indicator.visible:
		_indicator_time += delta
		continue_indicator.modulate.a = 0.55 + 0.45 * sin(_indicator_time * 4.5)

	if _is_modal_open() or _title_card_active:
		return

	# Hold Ctrl on PC or toggle Skip button on PC/Android
	var ctrl_held := Input.is_action_pressed("skip_dialogue") or Input.is_action_pressed("vn_skip")
	var skipping := DialogueManager.is_skip_mode or ctrl_held
	if skipping and not DialogueManager.is_waiting_for_choice:
		var can_skip := DialogueManager.can_skip_current_line() or DialogueManager.is_skip_mode
		if can_skip:
			_skip_timer += delta
			if _skip_timer >= 0.09:
				_skip_timer = 0.0
				_finish_reveal()
				DialogueManager.advance()
			return
	else:
		_skip_timer = 0.0

	if _is_revealing:
		var speed := float(SaveManager.settings.get("text_speed", 45.0))
		_visible_chars_float += speed * delta
		var total := dialogue_label.get_total_character_count()
		if _visible_chars_float >= float(total):
			_finish_reveal()
		else:
			dialogue_label.visible_characters = int(_visible_chars_float)
	elif DialogueManager.is_auto_mode and not DialogueManager.is_waiting_for_choice:
		_auto_timer += delta
		var delay := float(SaveManager.settings.get("auto_delay", 2.2))
		if _auto_timer >= delay:
			_auto_timer = 0.0
			DialogueManager.advance()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_menu") or event.is_action_pressed("cancel") or event.is_action_pressed("vn_menu"):
		_on_back_requested()
		get_viewport().set_input_as_handled()
		return

	if _is_modal_open():
		return

	if event.is_action_pressed("advance_dialogue") or event.is_action_pressed("confirm") or event.is_action_pressed("vn_advance"):
		if _title_card_active:
			_dismiss_title_card()
		else:
			_handle_advance_input()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("auto_dialogue") or event.is_action_pressed("vn_auto"):
		DialogueManager.toggle_auto_mode()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("vn_history"):
		_open_history()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("quick_save"):
		_on_quick_save()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("quick_load"):
		_on_quick_load()
		get_viewport().set_input_as_handled()

func _on_stage_gui_input(event: InputEvent) -> void:
	if _is_modal_open():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _title_card_active:
			_dismiss_title_card()
		else:
			_handle_advance_input()
	elif event is InputEventScreenTouch and event.pressed:
		if _title_card_active:
			_dismiss_title_card()
		else:
			_handle_advance_input()

func _handle_advance_input() -> void:
	if DialogueManager.is_waiting_for_choice or _advance_debounce > 0.0:
		return
	if DialogueManager.is_skip_mode:
		DialogueManager.set_skip_mode(false)
		_advance_debounce = 0.14
		return
	if _is_revealing:
		_finish_reveal()
		_advance_debounce = 0.12
	else:
		_advance_debounce = 0.10
		DialogueManager.advance()

func _finish_reveal() -> void:
	_is_revealing = false
	dialogue_label.visible_characters = -1
	continue_indicator.visible = true
	_indicator_time = 0.0
	_auto_timer = 0.0

func _on_line_displayed(speaker_id: String, speaker_name: String, speaker_color: Color, text: String) -> void:
	choice_overlay.visible = false
	var is_narration := speaker_name == "" or speaker_id == "narrator"

	if is_narration:
		nameplate_panel.visible = false
		dialogue_label.text = "[color=#C6D4E6][i]%s[/i][/color]" % text
	else:
		nameplate_panel.visible = true
		nameplate_label.text = speaker_name
		nameplate_label.add_theme_color_override("font_color", speaker_color)
		dialogue_label.text = text

	_update_speaker_emphasis(speaker_id)
	_auto_timer = 0.0

	if bool(SaveManager.settings.get("instant_text", false)):
		_finish_reveal()
	else:
		_visible_chars_float = 0.0
		dialogue_label.visible_characters = 0
		_is_revealing = true
		continue_indicator.visible = false

func _on_choices_presented(prompt: String, choices: Array) -> void:
	_finish_reveal()
	_choice_selection_locked = false
	choice_prompt.text = prompt
	choice_prompt.visible = prompt != ""
	for child in choice_list.get_children():
		child.queue_free()

	var is_touch := PlatformManager.is_touch_layout() if PlatformManager else false
	choice_list.add_theme_constant_override("separation", 18 if is_touch else 14)
	var buttons: Array[Button] = []
	for i in range(choices.size()):
		var c: Dictionary = choices[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(840.0 if is_touch else 780.0, 88.0 if is_touch else 72.0)
		btn.text = DialogueManager.format_text(str(c.get("text", "Choice %d" % (i + 1))))
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		PixelUI.apply_choice_button_style(btn, is_touch)
		var choice_idx := i
		btn.pressed.connect(func(): _on_choice_button_pressed(btn, choice_idx))
		choice_list.add_child(btn)
		buttons.append(btn)

	# Keyboard Up/Down focus navigation on PC
	if not PlatformManager.is_android and not buttons.is_empty():
		for i in range(buttons.size()):
			var prev_btn := buttons[(i - 1 + buttons.size()) % buttons.size()]
			var next_btn := buttons[(i + 1) % buttons.size()]
			buttons[i].focus_neighbor_top = buttons[i].get_path_to(prev_btn)
			buttons[i].focus_neighbor_bottom = buttons[i].get_path_to(next_btn)
		buttons[0].grab_focus()

	choice_overlay.visible = true
	PixelUI.animate_overlay_in(choice_overlay, 0.18)

func _on_choice_button_pressed(selected_btn: Button, choice_idx: int) -> void:
	if _choice_selection_locked:
		return
	_choice_selection_locked = true
	AudioManager.play_sfx("button_click")

	# Visual selection feedback + disable sibling buttons to prevent double selection
	for child in choice_list.get_children():
		if child is Button:
			(child as Button).disabled = true
			if child != selected_btn:
				child.modulate.a = 0.45

	selected_btn.modulate = Color(1.0, 0.92, 0.72, 1.0)
	var tw := create_tween()
	tw.tween_interval(0.16)
	tw.tween_callback(func():
		choice_overlay.visible = false
		_choice_selection_locked = false
		DialogueManager.select_choice(choice_idx)
	)

func _on_route_selection_requested(eligible_heroines: Array) -> void:
	_finish_reveal()
	choice_prompt.text = LocalizationManager.tr_ui("dialogue.route_select_prompt", "Whose story will you follow?") if LocalizationManager else "Whose story will you follow?"
	choice_prompt.visible = true
	for child in choice_list.get_children():
		child.queue_free()

	var is_touch := PlatformManager.is_touch_layout() if PlatformManager else false
	choice_list.add_theme_constant_override("separation", 18 if is_touch else 14)
	var buttons: Array[Button] = []
	for heroine_id in eligible_heroines:
		var hid := str(heroine_id).to_lower()
		# Strictly prevent locked routes from ever appearing in the selection UI
		if not RouteManager.can_enter_route(hid):
			continue
		var info := RouteManager.get_route_info(hid)
		var en_rt := str(info.get("title", ""))
		var loc_rt := LocalizationManager.tr_catalog("routes", hid, "title", en_rt, true) if LocalizationManager else en_rt
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(840.0 if is_touch else 780.0, 90.0 if is_touch else 74.0)
		btn.text = "%s — %s" % [str(info.get("name", hid.capitalize())), loc_rt]
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		PixelUI.apply_choice_button_style(btn, is_touch)
		btn.pressed.connect(func():
			AudioManager.play_sfx("button_click")
			choice_overlay.visible = false
			DialogueManager.select_heroine_route(hid)
		)
		choice_list.add_child(btn)
		buttons.append(btn)

	if buttons.is_empty():
		choice_overlay.visible = false
		DialogueManager.enter_neutral_conclusion()
		return

	if not PlatformManager.is_android:
		for i in range(buttons.size()):
			var prev_btn := buttons[(i - 1 + buttons.size()) % buttons.size()]
			var next_btn := buttons[(i + 1) % buttons.size()]
			buttons[i].focus_neighbor_top = buttons[i].get_path_to(prev_btn)
			buttons[i].focus_neighbor_bottom = buttons[i].get_path_to(next_btn)
		buttons[0].grab_focus()

	choice_overlay.visible = true
	PixelUI.animate_overlay_in(choice_overlay, 0.2)

func _apply_pixel_visual_polish() -> void:
	var dlg_panel := get_node_or_null("DialogueDock/VBox/DialoguePanel") as PanelContainer
	PixelUI.apply_dialogue_frame(dlg_panel)
	PixelUI.apply_nameplate_frame(nameplate_panel)
	PixelUI.apply_pixel_heading(nameplate_label, 28, VNTheme.COLOR_CREAM)
	PixelUI.apply_toast_frame(toast_panel)
	PixelUI.apply_pixel_heading(toast_label, 20, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(choice_prompt, 26, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(title_card_overline, 22, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(title_card_title, 54, VNTheme.COLOR_CREAM)
	PixelUI.apply_pixel_heading(ending_title, 56, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(ending_theme, 26, VNTheme.COLOR_ROSE)

	for modal_path in ["HistoryOverlay/Margin/Panel", "PauseOverlay/Center/Panel", "EndingOverlay/Center/Panel"]:
		var mp := get_node_or_null(modal_path) as PanelContainer
		if mp:
			PixelUI.apply_window_frame(mp)
	if bg_texture_a:
		bg_texture_a.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if bg_texture_b:
		bg_texture_b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if cg_texture:
		cg_texture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	PixelUI.apply_pixel_heading(continue_indicator, 24, VNTheme.COLOR_ACCENT)

func _apply_mobile_sizing(is_touch: bool) -> void:
	if not is_touch:
		return
	PlatformManager.apply_safe_area_to_margin($DialogueDock, 44, 0, 44, 24)
	var dlg_panel := get_node_or_null("DialogueDock/VBox/DialoguePanel") as PanelContainer
	if dlg_panel != null:
		dlg_panel.custom_minimum_size.y = 242.0
	var footer_bar := get_node_or_null("DialogueDock/VBox/DialoguePanel/InnerVBox/FooterBar") as HBoxContainer
	if footer_bar != null:
		footer_bar.add_theme_constant_override("separation", 12)
	var footer_specs := [
		[history_btn, 134.0],
		[auto_btn, 128.0],
		[skip_btn, 132.0],
		[save_btn, 114.0],
		[load_btn, 114.0],
		[qsave_btn, 128.0],
		[qload_btn, 128.0],
		[settings_btn, 144.0],
		[menu_btn, 118.0],
	]
	for spec in footer_specs:
		PixelUI.apply_touch_button_size(spec[0], float(spec[1]), 62.0, 21, 16.0)
	PixelUI.apply_touch_button_size(history_close_btn, 190.0, 68.0, 24, 22.0)
	var pause_panel := get_node_or_null("PauseOverlay/Center/Panel") as PanelContainer
	if pause_panel != null:
		pause_panel.custom_minimum_size = Vector2(540.0, 520.0)
	for pbtn in [resume_btn, pause_save_btn, pause_load_btn, pause_settings_btn, main_menu_btn, ending_return_btn]:
		PixelUI.apply_touch_button_size(pbtn, 280.0, 70.0, 24, 24.0)
	var hist_margin := get_node_or_null("HistoryOverlay/Margin") as MarginContainer
	if hist_margin != null:
		PlatformManager.apply_safe_area_to_margin(hist_margin, 56, 42, 56, 42)

func _on_scene_transition_requested(transition_type: String) -> void:
	if transition_type != "fade":
		return
	transition_fade.visible = true
	transition_fade.color.a = 0.0
	var tw := create_tween()
	tw.tween_property(transition_fade, "color:a", 1.0, 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_property(transition_fade, "color:a", 0.0, 0.32).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): transition_fade.visible = false)

func _on_background_changed(bg_id: String) -> void:
	var tex := DialogueEngine.load_background_texture(bg_id)
	if _bg_tween and _bg_tween.is_valid():
		_bg_tween.kill()

	if tex != null:
		var incoming := bg_texture_a if _using_bg_a else bg_texture_b
		var outgoing := bg_texture_b if _using_bg_a else bg_texture_a
		_using_bg_a = not _using_bg_a

		incoming.texture = tex
		incoming.modulate.a = 0.0
		incoming.visible = true
		bg_placeholder_label.visible = false

		_bg_tween = create_tween().set_parallel(true)
		_bg_tween.tween_property(incoming, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
		if outgoing.visible:
			_bg_tween.tween_property(outgoing, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
			_bg_tween.chain().tween_callback(func():
				outgoing.visible = false
				outgoing.texture = null
			)
	else:
		# Smooth placeholder background color crossfade when final art is not yet imported
		var target_color := DialogueEngine.get_placeholder_bg_color(bg_id)
		_bg_tween = create_tween().set_parallel(true)
		_bg_tween.tween_property(bg_color, "color", target_color, 0.45).set_trans(Tween.TRANS_SINE)
		if bg_texture_a.visible:
			_bg_tween.tween_property(bg_texture_a, "modulate:a", 0.0, 0.35)
			_bg_tween.chain().tween_callback(func(): bg_texture_a.visible = false)
		if bg_texture_b.visible:
			_bg_tween.tween_property(bg_texture_b, "modulate:a", 0.0, 0.35)
			_bg_tween.chain().tween_callback(func(): bg_texture_b.visible = false)

		bg_placeholder_label.visible = bg_id != ""
		bg_placeholder_label.text = "[ Location: %s ]" % bg_id.replace("_", " ").capitalize()

func _set_slots_visible(vis: bool) -> void:
	slot_left.visible = vis
	slot_center.visible = vis
	slot_right.visible = vis

func _on_cg_changed(cg_id: String) -> void:
	if cg_id == "":
		_set_slots_visible(true)
		if cg_texture.visible:
			var tw := create_tween()
			tw.tween_property(cg_texture, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE)
			tw.tween_callback(func():
				cg_texture.visible = false
				cg_texture.texture = null
			)
		else:
			cg_texture.visible = false
			cg_texture.texture = null
		return
	var tex: Texture2D = null
	for ext in [".png", ".webp", ".jpg"]:
		tex = DialogueEngine.load_background_texture("res://assets/cg/%s%s" % [cg_id, ext])
		if tex != null:
			break
	if tex != null:
		cg_texture.texture = tex
		cg_texture.modulate.a = 0.0
		cg_texture.visible = true
		_set_slots_visible(false)
		var tw := create_tween()
		tw.tween_property(cg_texture, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	else:
		# Safe fallback when CG illustration file is not yet imported: keep scene background & sprites visible
		cg_texture.texture = null
		cg_texture.visible = false
		_set_slots_visible(true)

func _on_stage_animations_requested(animations: Dictionary) -> void:
	_pending_char_anims = animations.duplicate(true)

func _on_stage_characters_changed(stage_chars: Dictionary) -> void:
	_update_character_slot("left", slot_left, stage_chars.get("left", null))
	_update_character_slot("center", slot_center, stage_chars.get("center", null))
	_update_character_slot("right", slot_right, stage_chars.get("right", null))
	_pending_char_anims.clear()

func _update_character_slot(slot_key: String, slot_node: Control, spec: Variant) -> void:
	var prev: Dictionary = _slot_state.get(slot_key, {})
	var prev_node: Control = prev.get("node", null)
	var anim_info: Dictionary = _pending_char_anims.get(slot_key, {})

	if spec == null or not (spec is Dictionary):
		if prev_node != null and is_instance_valid(prev_node):
			var exit_anim := str(anim_info.get("exit", "fade_out"))
			DialogueEngine.animate_character_exit(prev_node, exit_anim, slot_key)
		_slot_state.erase(slot_key)
		return

	var cid := str(spec.get("id", ""))
	var expr := str(spec.get("expression", "neutral"))

	# Same character already on stage: smooth expression update
	if prev_node != null and is_instance_valid(prev_node) and str(prev.get("id", "")) == cid:
		if str(prev.get("expression", "")) != expr:
			_apply_character_visual(prev_node, cid, expr)
			DialogueEngine.animate_expression_transition(prev_node)
			prev["expression"] = expr
		return

	# Different character or fresh entrance
	if prev_node != null and is_instance_valid(prev_node):
		DialogueEngine.animate_character_exit(prev_node, "fade_out", slot_key, 0.16)

	var char_node := _create_character_node(cid, expr)
	slot_node.add_child(char_node)
	var enter_anim := str(anim_info.get("enter", "fade_in"))
	DialogueEngine.animate_character_enter(char_node, enter_anim, slot_key)
	_slot_state[slot_key] = {"id": cid, "expression": expr, "node": char_node}

func _create_character_node(cid: String, expr: String) -> Control:
	var tex := DialogueEngine.load_character_texture(cid, expr)
	if tex != null:
		var sprite_rect := TextureRect.new()
		sprite_rect.name = "Sprite"
		sprite_rect.texture = tex
		sprite_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		sprite_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite_rect.anchor_left = 0.5
		sprite_rect.anchor_right = 0.5
		sprite_rect.anchor_top = 1.0
		sprite_rect.anchor_bottom = 1.0
		sprite_rect.offset_left = -270.0
		sprite_rect.offset_right = 270.0
		sprite_rect.offset_top = -920.0
		sprite_rect.offset_bottom = 0.0
		sprite_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return sprite_rect

	# Clean stylized placeholder portrait card when final transparent PNG sprites are not yet imported
	var card := PanelContainer.new()
	card.name = "PlaceholderCard"
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 1.0
	card.anchor_bottom = 1.0
	card.offset_left = -170.0
	card.offset_right = 170.0
	card.offset_top = -540.0
	card.offset_bottom = -40.0
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	var name_lbl := Label.new()
	name_lbl.name = "NameLabel"
	name_lbl.text = StoryManager.get_character_display_name(cid)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 32)
	name_lbl.add_theme_color_override("font_color", StoryManager.get_character_color(cid))
	vbox.add_child(name_lbl)

	var expr_lbl := Label.new()
	expr_lbl.name = "ExprLabel"
	expr_lbl.text = "(%s)" % expr
	expr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	expr_lbl.add_theme_font_size_override("font_size", 22)
	expr_lbl.add_theme_color_override("font_color", DialogueEngine.EXPRESSION_COLORS.get(expr, VNTheme.COLOR_CREAM_MUTED))
	vbox.add_child(expr_lbl)

	return card

func _apply_character_visual(node: Control, cid: String, expr: String) -> void:
	if node is TextureRect:
		var tex := DialogueEngine.load_character_texture(cid, expr)
		if tex != null:
			(node as TextureRect).texture = tex
		return
	var expr_lbl := node.get_node_or_null("VBox/ExprLabel") as Label
	if expr_lbl != null:
		expr_lbl.text = "(%s)" % expr
		expr_lbl.add_theme_color_override("font_color", DialogueEngine.EXPRESSION_COLORS.get(expr, VNTheme.COLOR_CREAM_MUTED))

func _update_speaker_emphasis(speaker_id: String) -> void:
	var is_narrator := speaker_id == "" or speaker_id == "narrator"
	for slot_key in _slot_state.keys():
		var info: Dictionary = _slot_state[slot_key]
		var node: Control = info.get("node", null)
		if node != null and is_instance_valid(node):
			var speaking := is_narrator or str(info.get("id", "")) == speaker_id
			DialogueEngine.set_speaker_emphasis(node, speaking)

func _on_title_card_requested(overline: String, title: String, subtitle: String, hold_seconds: float) -> void:
	_title_card_active = true
	title_card_overline.text = overline
	title_card_overline.visible = overline != ""
	title_card_title.text = title
	title_card_subtitle.text = subtitle
	title_card_subtitle.visible = subtitle != ""
	title_card_overlay.visible = true
	title_card_overlay.modulate.a = 0.0

	if _title_card_tween and _title_card_tween.is_valid():
		_title_card_tween.kill()
	_title_card_tween = create_tween()
	_title_card_tween.tween_property(title_card_overlay, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	if hold_seconds > 0.0:
		_title_card_tween.tween_interval(hold_seconds)
		_title_card_tween.tween_callback(_dismiss_title_card)

func _dismiss_title_card() -> void:
	if not _title_card_active:
		return
	_title_card_active = false
	if _title_card_tween and _title_card_tween.is_valid():
		_title_card_tween.kill()
	_title_card_tween = create_tween()
	_title_card_tween.tween_property(title_card_overlay, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	_title_card_tween.tween_callback(func():
		title_card_overlay.visible = false
		DialogueManager.advance()
	)

func _on_ending_reached(_ending_id: String, ending_data: Dictionary) -> void:
	if GameManager:
		GameManager.set_state(GameManager.GameState.ENDING)
	ending_title.text = str(ending_data.get("title", "The End"))
	ending_theme.text = str(ending_data.get("theme", ""))
	ending_quote.text = str(ending_data.get("quote", "Some stories are meant to be remembered, not continued."))
	ending_overlay.modulate.a = 0.0
	ending_overlay.visible = true
	var tw := create_tween()
	tw.tween_property(ending_overlay, "modulate:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE)

func _on_chapter_finished(_chapter_id: String) -> void:
	_return_to_main_menu()

func _on_auto_mode_changed(enabled: bool) -> void:
	if LocalizationManager:
		auto_btn.text = LocalizationManager.tr_ui("dialogue.auto_on", "Auto: ON") if enabled else LocalizationManager.tr_ui("dialogue.auto", "Auto")
	else:
		auto_btn.text = "Auto: ON" if enabled else "Auto"

func _on_skip_mode_changed(enabled: bool) -> void:
	if LocalizationManager:
		skip_btn.text = LocalizationManager.tr_ui("dialogue.skip_on", "Skip: ON") if enabled else LocalizationManager.tr_ui("dialogue.skip", "Skip")
	else:
		skip_btn.text = "Skip: ON" if enabled else "Skip"

func _on_ui_language_changed(_lang: String) -> void:
	_apply_ui_localization()

func _apply_ui_localization() -> void:
	if not LocalizationManager:
		return
	history_btn.text = LocalizationManager.tr_ui("dialogue.history", "History")
	_on_auto_mode_changed(DialogueManager.is_auto_mode)
	_on_skip_mode_changed(DialogueManager.is_skip_mode)
	save_btn.text = LocalizationManager.tr_ui("dialogue.save", "Save")
	load_btn.text = LocalizationManager.tr_ui("dialogue.load", "Load")
	qsave_btn.text = LocalizationManager.tr_ui("dialogue.qsave", "Q.Save")
	qload_btn.text = LocalizationManager.tr_ui("dialogue.qload", "Q.Load")
	settings_btn.text = LocalizationManager.tr_ui("dialogue.settings", "Settings")
	menu_btn.text = LocalizationManager.tr_ui("dialogue.menu", "Menu")
	history_close_btn.text = LocalizationManager.tr_ui("dialogue.close", "Close")
	resume_btn.text = LocalizationManager.tr_ui("dialogue.resume", "Resume")
	pause_save_btn.text = LocalizationManager.tr_ui("dialogue.save_game", "Save Game")
	pause_load_btn.text = LocalizationManager.tr_ui("dialogue.load_game", "Load Game")
	pause_settings_btn.text = LocalizationManager.tr_ui("dialogue.settings", "Settings")
	main_menu_btn.text = LocalizationManager.tr_ui("dialogue.return_menu", "Return to Main Menu")
	ending_return_btn.text = LocalizationManager.tr_ui("dialogue.return_menu", "Return to Main Menu")
	var hist_t := get_node_or_null("HistoryOverlay/Margin/Panel/VBox/Header/Title") as Label
	if hist_t:
		hist_t.text = LocalizationManager.tr_ui("dialogue.history_title", "Dialogue History")
	var pause_t := get_node_or_null("PauseOverlay/Center/Panel/VBox/Title") as Label
	if pause_t:
		pause_t.text = LocalizationManager.tr_ui("dialogue.pause_title", "Game Paused")

func _open_history() -> void:
	AudioManager.play_sfx("button_click")
	for child in history_list.get_children():
		child.queue_free()
	for entry in DialogueManager.history:
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 4)
		var speaker := str(entry.get("speaker_name", ""))
		var is_narration := speaker == "" or str(entry.get("speaker_id", "")) == "narrator"
		var sp_lbl := Label.new()
		if is_narration:
			sp_lbl.text = LocalizationManager.tr_ui("dialogue.narration", "Narration") if LocalizationManager else "Narration"
			sp_lbl.add_theme_font_size_override("font_size", 18)
			sp_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)
		else:
			sp_lbl.text = speaker
			sp_lbl.add_theme_font_size_override("font_size", 22)
			sp_lbl.add_theme_color_override("font_color", entry.get("color", VNTheme.COLOR_ACCENT))
		box.add_child(sp_lbl)

		var txt_lbl := RichTextLabel.new()
		txt_lbl.bbcode_enabled = true
		txt_lbl.fit_content = true
		txt_lbl.scroll_active = false
		txt_lbl.add_theme_font_size_override("normal_font_size", 21)
		var raw_text := str(entry.get("text", ""))
		txt_lbl.text = "[color=#CFC6B6][i]%s[/i][/color]" % raw_text if is_narration else raw_text
		box.add_child(txt_lbl)

		history_list.add_child(box)
		history_list.add_child(HSeparator.new())
	var is_touch := PlatformManager.is_touch_layout() if PlatformManager else false
	PixelUI.configure_touch_scroll(history_scroll, false, is_touch)
	history_overlay.visible = true
	await get_tree().process_frame
	history_scroll.scroll_vertical = int(history_scroll.get_v_scroll_bar().max_value)

func _open_save_load(is_save: bool) -> void:
	AudioManager.play_sfx("button_click")
	var overlay := SAVE_LOAD_OVERLAY.instantiate()
	overlay.setup(overlay.Mode.SAVE if is_save else overlay.Mode.LOAD, not is_save)
	if not is_save:
		overlay.slot_loaded.connect(func(_slot_id: String):
			DialogueManager.start_current_chapter()
			_show_toast(LocalizationManager.tr_ui("dialogue.toast_load_ok", "Save Loaded!") if LocalizationManager else "Save Loaded!")
		)
	overlay_root.add_child(overlay)

func _on_quick_save() -> void:
	AudioManager.play_sfx("button_click")
	if SaveManager.quick_save():
		_show_toast(LocalizationManager.tr_ui("dialogue.toast_qsave_ok", "Quick Saved!") if LocalizationManager else "Quick Saved!")

func _on_quick_load() -> void:
	AudioManager.play_sfx("button_click")
	if not SaveManager.has_quick_save():
		_show_toast(LocalizationManager.tr_ui("dialogue.toast_qload_none", "No Quick Save found.") if LocalizationManager else "No Quick Save found.")
		return
	var data := SaveManager.quick_load()
	if not data.is_empty() and StoryManager.apply_loaded_save(data):
		DialogueManager.start_current_chapter()
		_show_toast(LocalizationManager.tr_ui("dialogue.toast_qload_ok", "Quick Save Loaded!") if LocalizationManager else "Quick Save Loaded!")

func _show_toast(message: String) -> void:
	toast_label.text = message
	toast_panel.visible = true
	toast_panel.modulate.a = 0.0
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(toast_panel, "modulate:a", 1.0, 0.16)
	_toast_tween.tween_interval(1.8)
	_toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.35)
	_toast_tween.tween_callback(func(): toast_panel.visible = false)

func _open_settings() -> void:
	AudioManager.play_sfx("button_click")
	var overlay := SETTINGS_OVERLAY.instantiate()
	overlay_root.add_child(overlay)

func _toggle_pause_menu() -> void:
	AudioManager.play_sfx("button_click")
	_set_pause_visible(not pause_overlay.visible)

func _set_pause_visible(visible_state: bool) -> void:
	pause_overlay.visible = visible_state
	if GameManager:
		GameManager.set_paused(visible_state)

func _return_to_main_menu() -> void:
	AudioManager.play_sfx("button_click")
	SaveManager.save_game(SaveManager.AUTOSAVE_SLOT)
	SceneManager.go_to_main_menu()

func _on_back_requested() -> void:
	if overlay_root.get_child_count() > 0:
		overlay_root.get_child(overlay_root.get_child_count() - 1).queue_free()
		return
	if history_overlay.visible:
		history_overlay.visible = false
		return
	if ending_overlay.visible:
		_return_to_main_menu()
		return
	_toggle_pause_menu()

func _is_modal_open() -> bool:
	return pause_overlay.visible or history_overlay.visible or ending_overlay.visible or overlay_root.get_child_count() > 0

func _apply_text_size_setting() -> void:
	var scale_factor := float(SaveManager.settings.get("text_size_scale", 1.0))
	var font_sz := int(round(28.0 * scale_factor))
	dialogue_label.add_theme_font_size_override("normal_font_size", font_sz)
	dialogue_label.add_theme_font_size_override("italics_font_size", font_sz)

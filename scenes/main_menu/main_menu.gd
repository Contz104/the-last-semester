extends Control

## Main Menu for The Last Semester (Phase 2 — Master GDD v1.1).

const VNTheme := preload("res://scripts/ui/ui_theme.gd")
const PixelUI := preload("res://scripts/ui/pixel_components.gd")
const SETTINGS_OVERLAY := preload("res://scenes/settings/settings_overlay.tscn")
const SAVE_LOAD_OVERLAY := preload("res://scenes/save_load/save_load_overlay.tscn")
const GALLERY_OVERLAY := preload("res://scenes/gallery/gallery_overlay.tscn")
const CREDITS_OVERLAY := preload("res://scenes/credits/credits_overlay.tscn")
const MENU_BG_CANDIDATES := [
	"res://assets/backgrounds/main_menu_sunset.png",
	"res://assets/backgrounds/main_menu_sunset.webp",
	"res://assets/backgrounds/main_menu_sunset.jpg",
]

@onready var bg_texture: TextureRect = %MenuBgTexture
@onready var bg_fade_cover: ColorRect = %BgFadeCover
@onready var title_block: VBoxContainer = %TitleBlock
@onready var studio_tag: Label = %StudioTag
@onready var logo_texture: TextureRect = %LogoTexture
@onready var setting_note: Label = %SettingNote
@onready var menu_dock_panel: PanelContainer = %MenuDockPanel
@onready var buttons_column: VBoxContainer = %ButtonsColumn
@onready var status_hint: Label = %StatusHint
@onready var ambient_fx_layer: Control = %AmbientFXLayer

@onready var new_game_btn: Button = %NewGameButton
@onready var continue_btn: Button = %ContinueButton
@onready var load_game_btn: Button = %LoadGameButton
@onready var gallery_btn: Button = %GalleryButton
@onready var characters_btn: Button = %CharactersButton
@onready var settings_btn: Button = %SettingsButton
@onready var credits_btn: Button = %CreditsButton
@onready var exit_btn: Button = %ExitButton
@onready var overlay_root: Control = %OverlayRoot

@onready var new_game_modal: Control = %NewGameModal
@onready var name_input: LineEdit = %NameInput
@onready var overwrite_warning: Label = %OverwriteWarning
@onready var start_confirm_btn: Button = %StartConfirmButton
@onready var start_cancel_btn: Button = %StartCancelButton

var _bg_drift_time: float = 0.0
var _menu_buttons: Array[Button] = []
var _petals: Array[Dictionary] = []

func _ready() -> void:
	theme = VNTheme.create_theme()
	if GameManager:
		GameManager.set_state(GameManager.GameState.MAIN_MENU)

	PlatformManager.apply_safe_area_to_margin($Margin, 96, 72, 96, 60)
	_load_menu_background()
	_apply_pixel_visual_polish()
	_spawn_subtle_pixel_petals()

	# Start main menu BGM with smooth fade-in (does not restart if already playing)
	AudioManager.play_bgm("main_menu", 1.4)

	_menu_buttons = [
		new_game_btn,
		continue_btn,
		load_game_btn,
		gallery_btn,
		characters_btn,
		settings_btn,
		credits_btn,
		exit_btn,
	]

	new_game_btn.pressed.connect(_on_new_game_pressed)
	continue_btn.pressed.connect(_on_continue_pressed)
	load_game_btn.pressed.connect(_on_load_game_pressed)
	gallery_btn.pressed.connect(_on_gallery_pressed)
	characters_btn.pressed.connect(_on_characters_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	credits_btn.pressed.connect(_on_credits_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)

	_apply_mobile_sizing()

	start_confirm_btn.pressed.connect(_on_start_confirmed)
	start_cancel_btn.pressed.connect(_on_start_cancelled)

	PlatformManager.back_requested.connect(_on_back_requested)
	if LocalizationManager:
		LocalizationManager.ui_language_changed.connect(_on_ui_language_changed)
	_apply_localization()
	_refresh_continue_state()
	_configure_keyboard_focus()
	_play_entrance_animations()

func _process(delta: float) -> void:
	# Subtle, peaceful Ken Burns drift on the campus sunset background
	if bg_texture.visible and bg_texture.texture != null:
		_bg_drift_time += delta
		var pan_x := sin(_bg_drift_time * 0.14) * 14.0
		var pan_y := cos(_bg_drift_time * 0.11) * 7.0
		var breath := 1.05 + sin(_bg_drift_time * 0.1) * 0.012
		bg_texture.pivot_offset = bg_texture.size * 0.5
		bg_texture.scale = Vector2(breath, breath)
		bg_texture.position = Vector2(pan_x, pan_y)
	# Gentle drifting pixel petals (very lightweight, non-distracting)
	var vp_size := get_viewport_rect().size
	for p in _petals:
		var node: TextureRect = p["node"]
		node.position.x -= float(p["vx"]) * delta
		node.position.y += float(p["vy"]) * delta
		node.position.x += sin(_bg_drift_time * 1.4 + float(p["phase"])) * 10.0 * delta
		if node.position.y > vp_size.y + 30.0 or node.position.x < -30.0:
			node.position.y = -24.0
			node.position.x = fmod(float(p["seed_x"]) + _bg_drift_time * 23.0, maxf(300.0, vp_size.x))

func _apply_pixel_visual_polish() -> void:
	PixelUI.apply_pixel_heading(studio_tag, 22, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(setting_note, 20, VNTheme.COLOR_SOFT_BLUE)
	PixelUI.apply_window_frame(menu_dock_panel)
	var modal_title := new_game_modal.get_node_or_null("Center/Panel/VBox/Title") as Label
	if modal_title:
		PixelUI.apply_pixel_heading(modal_title, 34, VNTheme.COLOR_ACCENT)

func _spawn_subtle_pixel_petals() -> void:
	if not ambient_fx_layer or not ResourceLoader.exists(PixelUI.TEX_ICON_PETAL):
		return
	var petal_tex := load(PixelUI.TEX_ICON_PETAL) as Texture2D
	var star_tex := load(PixelUI.TEX_ICON_STAR) as Texture2D if ResourceLoader.exists(PixelUI.TEX_ICON_STAR) else petal_tex
	var configs := [
		{"x": 280.0, "y": 140.0, "vx": 16.0, "vy": 22.0, "phase": 0.0, "tex": petal_tex, "sz": 24.0},
		{"x": 760.0, "y": 320.0, "vx": 12.0, "vy": 18.0, "phase": 1.6, "tex": petal_tex, "sz": 20.0},
		{"x": 1220.0, "y": 90.0, "vx": 14.0, "vy": 20.0, "phase": 3.1, "tex": petal_tex, "sz": 22.0},
		{"x": 540.0, "y": 640.0, "vx": 8.0, "vy": 12.0, "phase": 4.2, "tex": star_tex, "sz": 18.0},
	]
	for cfg in configs:
		var petal_rect := TextureRect.new()
		petal_rect.texture = cfg["tex"]
		petal_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		petal_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		petal_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		petal_rect.custom_minimum_size = Vector2(float(cfg["sz"]), float(cfg["sz"]))
		petal_rect.size = petal_rect.custom_minimum_size
		petal_rect.position = Vector2(float(cfg["x"]), float(cfg["y"]))
		petal_rect.modulate.a = 0.72
		petal_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ambient_fx_layer.add_child(petal_rect)
		_petals.append({"node": petal_rect, "vx": cfg["vx"], "vy": cfg["vy"], "phase": cfg["phase"], "seed_x": cfg["x"]})

func _apply_mobile_sizing() -> void:
	if not PlatformManager or not PlatformManager.is_touch_layout():
		return
	PlatformManager.apply_safe_area_to_margin($Margin, 64, 40, 64, 40)
	menu_dock_panel.custom_minimum_size.x = 500.0
	buttons_column.add_theme_constant_override("separation", 13)
	for btn in _menu_buttons:
		PixelUI.apply_touch_button_size(btn, 0.0, 74.0, 25, 26.0)
	name_input.custom_minimum_size.y = 68.0
	PixelUI.apply_touch_button_size(start_cancel_btn, 210.0, 68.0, 24, 24.0)
	PixelUI.apply_touch_button_size(start_confirm_btn, 250.0, 68.0, 24, 24.0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel") or event.is_action_pressed("open_menu"):
		if new_game_modal.visible or overlay_root.get_child_count() > 0:
			_on_back_requested()
			get_viewport().set_input_as_handled()

func _load_menu_background() -> void:
	for path in MENU_BG_CANDIDATES:
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex != null:
				bg_texture.texture = tex
				bg_texture.visible = true
				return
	bg_texture.visible = false

func _play_entrance_animations() -> void:
	# 1. Background fade-in from deep navy
	bg_fade_cover.visible = true
	bg_fade_cover.color.a = 1.0
	var bg_tween := create_tween()
	bg_tween.tween_property(bg_fade_cover, "color:a", 0.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	bg_tween.tween_callback(func(): bg_fade_cover.visible = false)

	# 2. Title & tagline gentle fade-in
	title_block.modulate.a = 0.0
	var title_tween := create_tween()
	title_tween.tween_interval(0.15)
	title_tween.tween_property(title_block, "modulate:a", 1.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# 3. Staggered menu button entrance
	for i in range(_menu_buttons.size()):
		var btn := _menu_buttons[i]
		btn.modulate.a = 0.0
		var btn_tween := create_tween()
		btn_tween.tween_interval(0.24 + float(i) * 0.055)
		btn_tween.tween_property(btn, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _on_ui_language_changed(_lang: String) -> void:
	_apply_localization()

func _apply_localization() -> void:
	if not LocalizationManager:
		return
	studio_tag.text = LocalizationManager.tr_ui("menu.studio_tag", "A STARLESS STUDIO PRODUCTION")
	var sub_lbl := title_block.get_node_or_null("SubtitleLabel") as Label
	if sub_lbl:
		sub_lbl.text = LocalizationManager.tr_ui("menu.tagline", "Some stories are meant to be remembered, not continued.")
	setting_note.text = LocalizationManager.tr_ui("menu.setting_note", "Universiti Seri Angkasa  ·  Melaka")
	new_game_btn.text = LocalizationManager.tr_ui("menu.new_game", "NEW GAME")
	continue_btn.text = LocalizationManager.tr_ui("menu.continue", "CONTINUE")
	load_game_btn.text = LocalizationManager.tr_ui("menu.load_game", "LOAD GAME")
	gallery_btn.text = LocalizationManager.tr_ui("menu.gallery", "GALLERY")
	characters_btn.text = LocalizationManager.tr_ui("menu.characters", "CHARACTERS")
	settings_btn.text = LocalizationManager.tr_ui("menu.settings", "SETTINGS")
	credits_btn.text = LocalizationManager.tr_ui("menu.credits", "CREDITS")
	exit_btn.text = LocalizationManager.tr_ui("menu.exit", "EXIT GAME")
	var mt := new_game_modal.get_node_or_null("Center/Panel/VBox/Title") as Label
	if mt:
		mt.text = LocalizationManager.tr_ui("menu.new_game_title", "Start New Semester")
	var mp := new_game_modal.get_node_or_null("Center/Panel/VBox/Prompt") as Label
	if mp:
		mp.text = LocalizationManager.tr_ui("menu.new_game_prompt", "Protagonist Name (default: Aiman Hakimi):")
	overwrite_warning.text = LocalizationManager.tr_ui("menu.new_game_warning", "Note: Starting a new game updates Autosave. Your manual save slots remain untouched.")
	start_cancel_btn.text = LocalizationManager.tr_ui("menu.cancel", "Cancel")
	start_confirm_btn.text = LocalizationManager.tr_ui("menu.begin_story", "Begin Story")
	_refresh_continue_state()

func _refresh_continue_state() -> void:
	var has_saves := SaveManager.has_any_save()
	continue_btn.disabled = not has_saves
	if has_saves:
		continue_btn.tooltip_text = LocalizationManager.tr_ui("menu.continue_tooltip_yes", "Resume your most recent semester progress.") if LocalizationManager else "Resume your most recent semester progress."
		status_hint.text = ""
	else:
		continue_btn.tooltip_text = LocalizationManager.tr_ui("menu.continue_tooltip_no", "No saved game found yet. Start a New Game to begin.") if LocalizationManager else "No saved game found yet. Start a New Game to begin."
		status_hint.text = ""
	# Keep Load Game accessible so players can inspect save slots anytime
	load_game_btn.disabled = false

func _configure_keyboard_focus() -> void:
	if PlatformManager.is_android:
		return
	var focusable: Array[Button] = []
	for btn in _menu_buttons:
		if not btn.disabled:
			focusable.append(btn)
	for i in range(focusable.size()):
		var prev_btn := focusable[(i - 1 + focusable.size()) % focusable.size()]
		var next_btn := focusable[(i + 1) % focusable.size()]
		focusable[i].focus_neighbor_top = focusable[i].get_path_to(prev_btn)
		focusable[i].focus_neighbor_bottom = focusable[i].get_path_to(next_btn)
	if not focusable.is_empty():
		focusable[0].grab_focus()

func _on_new_game_pressed() -> void:
	AudioManager.play_sfx("button_click")
	name_input.text = StoryManager.DEFAULT_PLAYER_NAME
	overwrite_warning.visible = SaveManager.has_any_save()
	new_game_modal.visible = true
	name_input.grab_focus()

func _on_start_confirmed() -> void:
	AudioManager.play_sfx("button_click")
	new_game_modal.visible = false
	StoryManager.start_new_game(name_input.text, "prologue_01")
	SaveManager.save_game(SaveManager.AUTOSAVE_SLOT)
	SceneManager.go_to_dialogue()

func _on_start_cancelled() -> void:
	AudioManager.play_sfx("button_click")
	new_game_modal.visible = false
	_configure_keyboard_focus()

func _on_continue_pressed() -> void:
	AudioManager.play_sfx("button_click")
	var latest := SaveManager.get_most_recent_slot_id()
	if latest == "":
		status_hint.text = LocalizationManager.tr_ui("menu.no_valid_save", "No valid save file found.") if LocalizationManager else "No valid save file found."
		return
	var data := SaveManager.load_game(latest)
	if StoryManager.apply_loaded_save(data):
		SceneManager.go_to_dialogue()

func _on_load_game_pressed() -> void:
	AudioManager.play_sfx("button_click")
	var overlay := SAVE_LOAD_OVERLAY.instantiate()
	overlay.setup(overlay.Mode.LOAD)
	overlay.slot_loaded.connect(func(_slot_id: String): SceneManager.go_to_dialogue())
	overlay.closed.connect(func():
		_refresh_continue_state()
		_configure_keyboard_focus()
	)
	overlay_root.add_child(overlay)

func _on_gallery_pressed() -> void:
	AudioManager.play_sfx("button_click")
	var overlay := GALLERY_OVERLAY.instantiate()
	overlay.setup(overlay.Tab.CG)
	overlay.closed.connect(_configure_keyboard_focus)
	overlay_root.add_child(overlay)

func _on_characters_pressed() -> void:
	AudioManager.play_sfx("button_click")
	var overlay := GALLERY_OVERLAY.instantiate()
	overlay.setup(overlay.Tab.CHARACTERS)
	overlay.closed.connect(_configure_keyboard_focus)
	overlay_root.add_child(overlay)

func _on_settings_pressed() -> void:
	AudioManager.play_sfx("button_click")
	var overlay := SETTINGS_OVERLAY.instantiate()
	overlay.closed.connect(_configure_keyboard_focus)
	overlay_root.add_child(overlay)

func _on_credits_pressed() -> void:
	AudioManager.play_sfx("button_click")
	var overlay := CREDITS_OVERLAY.instantiate()
	overlay.closed.connect(_configure_keyboard_focus)
	overlay_root.add_child(overlay)

func _on_exit_pressed() -> void:
	AudioManager.play_sfx("button_click")
	get_tree().quit()

func _on_back_requested() -> void:
	if new_game_modal.visible:
		new_game_modal.visible = false
		_configure_keyboard_focus()
		return
	if overlay_root.get_child_count() > 0:
		var top_overlay := overlay_root.get_child(overlay_root.get_child_count() - 1)
		if top_overlay.has_method("handle_back") and top_overlay.handle_back():
			return
		top_overlay.queue_free()
		_configure_keyboard_focus()
		return
	get_tree().quit()

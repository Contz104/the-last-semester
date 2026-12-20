extends Node

## Global SceneManager for The Last Semester (Phase 16 Pixel-Art Branded Transitions).
## Centralizes scene transitions with smooth fade-out / fade-in overlay, compact pixel logo,
## and subtle pixel star loading indicator.

signal scene_changing(target_path: String)
signal scene_changed(target_path: String)

const SCENE_MAIN_MENU := "res://scenes/main_menu/main_menu.tscn"
const SCENE_DIALOGUE := "res://scenes/dialogue/dialogue_scene.tscn"
const FADE_COLOR := Color("#101827") # Official Deep Navy
const LOGO_COMPACT_PATH := "res://assets/ui/logos/logo_compact.png"
const ICON_STAR_PATH := "res://assets/ui/icons/icon_star.png"

var current_scene_path: String = SCENE_MAIN_MENU
var _is_transitioning: bool = false
var _fade_layer: CanvasLayer = null
var _fade_root: Control = null
var _fade_rect: ColorRect = null
var _loading_box: VBoxContainer = null
var _star_icon: TextureRect = null
var _loading_label: Label = null

func _ready() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)

	_fade_root = Control.new()
	_fade_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_root.modulate.a = 0.0
	_fade_root.visible = false
	_fade_layer.add_child(_fade_root)

	_fade_rect = ColorRect.new()
	_fade_rect.color = FADE_COLOR
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_root.add_child(_fade_rect)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_root.add_child(center)

	_loading_box = VBoxContainer.new()
	_loading_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_loading_box.add_theme_constant_override("separation", 14)
	_loading_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_loading_box)

	if ResourceLoader.exists(LOGO_COMPACT_PATH):
		var logo := TextureRect.new()
		logo.texture = load(LOGO_COMPACT_PATH) as Texture2D
		logo.custom_minimum_size = Vector2(360, 108)
		logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_loading_box.add_child(logo)

	var status_row := HBoxContainer.new()
	status_row.alignment = BoxContainer.ALIGNMENT_CENTER
	status_row.add_theme_constant_override("separation", 10)
	status_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_box.add_child(status_row)

	if ResourceLoader.exists(ICON_STAR_PATH):
		_star_icon = TextureRect.new()
		_star_icon.texture = load(ICON_STAR_PATH) as Texture2D
		_star_icon.custom_minimum_size = Vector2(24, 24)
		_star_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_star_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_star_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_star_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		status_row.add_child(_star_icon)

	_loading_label = Label.new()
	_loading_label.text = LocalizationManager.tr_ui("menu.loading", "LOADING...") if LocalizationManager else "LOADING..."
	_loading_label.add_theme_font_size_override("font_size", 18)
	_loading_label.add_theme_color_override("font_color", Color("#D6B66D"))
	_loading_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_row.add_child(_loading_label)
	if LocalizationManager:
		LocalizationManager.ui_language_changed.connect(func(_l):
			if _loading_label:
				_loading_label.text = LocalizationManager.tr_ui("menu.loading", "LOADING...")
		)

func change_scene(target_path: String, fade_duration: float = 0.35) -> Error:
	if _is_transitioning:
		return ERR_BUSY
	if not ResourceLoader.exists(target_path):
		push_error("SceneManager: Target scene does not exist: %s" % target_path)
		return ERR_FILE_NOT_FOUND

	_is_transitioning = true
	scene_changing.emit(target_path)
	_fade_root.visible = true
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	if fade_duration > 0.0:
		var out_tween := create_tween()
		out_tween.tween_property(_fade_root, "modulate:a", 1.0, fade_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await out_tween.finished

	var err := get_tree().change_scene_to_file(target_path)
	if err == OK:
		current_scene_path = target_path
		scene_changed.emit(target_path)
	else:
		push_error("SceneManager: Failed to change scene to %s (error %d)" % [target_path, err])

	if fade_duration > 0.0:
		var in_tween := create_tween()
		in_tween.tween_property(_fade_root, "modulate:a", 0.0, fade_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await in_tween.finished

	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_root.visible = false
	_is_transitioning = false
	return err

func go_to_main_menu(fade_duration: float = 0.35) -> Error:
	if GameManager:
		GameManager.set_state(GameManager.GameState.MAIN_MENU)
	return await change_scene(SCENE_MAIN_MENU, fade_duration)

func go_to_dialogue(fade_duration: float = 0.4) -> Error:
	if GameManager:
		GameManager.set_state(GameManager.GameState.PLAYING)
	return await change_scene(SCENE_DIALOGUE, fade_duration)

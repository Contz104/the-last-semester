extends Control

## Settings overlay (Independent Interface & Dialogue Language, Audio Volumes, Text, Display).

const VNTheme := preload("res://scripts/ui/ui_theme.gd")
const PixelUI := preload("res://scripts/ui/pixel_components.gd")

signal closed

const PC_RESOLUTIONS := [
	Vector2i(1920, 1080),
	Vector2i(1600, 900),
	Vector2i(1280, 720),
]

const LANG_CODES := ["en", "ms"]

@onready var title_label: Label = %Title
@onready var language_header: Label = %LanguageHeader
@onready var ui_lang_label: Label = %UiLangLabel
@onready var ui_lang_option: OptionButton = %UiLangOption
@onready var dlg_lang_label: Label = %DlgLangLabel
@onready var dlg_lang_option: OptionButton = %DlgLangOption

@onready var master_label: Label = %MasterLabel
@onready var master_slider: HSlider = %MasterSlider
@onready var master_value: Label = %MasterValue
@onready var music_label: Label = %MusicLabel
@onready var music_slider: HSlider = %MusicSlider
@onready var music_value: Label = %MusicValue
@onready var sfx_label: Label = %SfxLabel
@onready var sfx_slider: HSlider = %SfxSlider
@onready var sfx_value: Label = %SfxValue
@onready var ambient_label: Label = %AmbientLabel
@onready var ambient_slider: HSlider = %AmbientSlider
@onready var ambient_value: Label = %AmbientValue
@onready var mute_label: Label = %MuteLabel
@onready var mute_check: CheckButton = %MuteAllCheck

@onready var text_speed_label: Label = %TextSpeedLabel
@onready var text_speed_slider: HSlider = %TextSpeedSlider
@onready var text_speed_value: Label = %TextSpeedValue
@onready var auto_delay_label: Label = %AutoDelayLabel
@onready var auto_delay_slider: HSlider = %AutoDelaySlider
@onready var auto_delay_value: Label = %AutoDelayValue
@onready var text_size_label: Label = %TextSizeLabel
@onready var text_size_slider: HSlider = %TextSizeSlider
@onready var text_size_value: Label = %TextSizeValue
@onready var instant_label: Label = %InstantLabel
@onready var instant_check: CheckButton = %InstantTextCheck
@onready var skip_label: Label = %SkipLabel
@onready var skip_unread_check: CheckButton = %SkipUnreadCheck
@onready var fullscreen_row: HBoxContainer = %FullscreenRow
@onready var fullscreen_label: Label = %FullscreenLabel
@onready var fullscreen_check: CheckButton = %FullscreenCheck
@onready var resolution_row: HBoxContainer = %ResolutionRow
@onready var resolution_label: Label = %ResolutionLabel
@onready var resolution_option: OptionButton = %ResolutionOption
@onready var close_btn: Button = %CloseButton

func _ready() -> void:
	theme = VNTheme.create_theme()
	PixelUI.apply_window_frame($CenterContainer/Panel)
	PixelUI.apply_pixel_heading(title_label, 36, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(language_header, 22, VNTheme.COLOR_ACCENT)

	_populate_language_options()
	_populate_resolutions()
	_style_dropdown_popups()
	_sync_from_settings()
	_apply_localization()

	ui_lang_option.item_selected.connect(_on_ui_lang_selected)
	dlg_lang_option.item_selected.connect(_on_dlg_lang_selected)
	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	ambient_slider.value_changed.connect(_on_ambient_changed)
	mute_check.toggled.connect(_on_mute_toggled)
	text_speed_slider.value_changed.connect(_on_text_speed_changed)
	auto_delay_slider.value_changed.connect(_on_auto_delay_changed)
	text_size_slider.value_changed.connect(_on_text_size_changed)
	instant_check.toggled.connect(_on_instant_toggled)
	skip_unread_check.toggled.connect(_on_skip_unread_toggled)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	if resolution_option:
		resolution_option.item_selected.connect(_on_resolution_selected)
	close_btn.pressed.connect(_on_close_pressed)

	if LocalizationManager:
		LocalizationManager.ui_language_changed.connect(_on_ui_language_changed)

	if PlatformManager.is_android:
		fullscreen_row.visible = false
		if resolution_row:
			resolution_row.visible = false
	_apply_mobile_and_scroll_polish()
	PixelUI.animate_overlay_in(self, 0.2)

func _apply_mobile_and_scroll_polish() -> void:
	var is_touch := PlatformManager.is_touch_layout() if PlatformManager else false
	var settings_scroll := get_node_or_null("CenterContainer/Panel/VBox/SettingsScroll") as ScrollContainer
	if settings_scroll != null:
		PixelUI.configure_touch_scroll(settings_scroll, false, is_touch)
	if not is_touch:
		return
	var panel := get_node_or_null("CenterContainer/Panel") as PanelContainer
	if panel != null:
		panel.custom_minimum_size = Vector2(1060, 940)
	var items_vbox := get_node_or_null("CenterContainer/Panel/VBox/SettingsScroll/ItemsVBox") as VBoxContainer
	if items_vbox != null:
		items_vbox.add_theme_constant_override("separation", 18)
	PixelUI.apply_touch_button_size(ui_lang_option, 320.0, 64.0, 22, 20.0)
	PixelUI.apply_touch_button_size(dlg_lang_option, 320.0, 64.0, 22, 20.0)
	if resolution_option != null:
		PixelUI.apply_touch_button_size(resolution_option, 320.0, 64.0, 22, 20.0)
	PixelUI.apply_touch_button_size(close_btn, 220.0, 68.0, 24, 24.0)
	for slider in [master_slider, music_slider, sfx_slider, ambient_slider, text_speed_slider, auto_delay_slider, text_size_slider]:
		if slider != null:
			slider.custom_minimum_size.y = 48.0
	for chk in [mute_check, instant_check, skip_unread_check, fullscreen_check]:
		if chk != null:
			chk.custom_minimum_size = Vector2(88.0, 56.0)

func _on_ui_language_changed(_lang: String) -> void:
	_apply_localization()

func _populate_language_options() -> void:
	for opt in [ui_lang_option, dlg_lang_option]:
		opt.clear()
		opt.add_item("English")
		opt.add_item("Bahasa Melayu")

func _style_dropdown_popups() -> void:
	var options: Array[OptionButton] = [ui_lang_option, dlg_lang_option]
	if resolution_option != null:
		options.append(resolution_option)
	for opt: OptionButton in options:
		if opt == null:
			continue
		opt.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var pop: PopupMenu = opt.get_popup()
		if pop != null:
			pop.theme = theme
			pop.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
			pop.transparent_bg = true

func _populate_resolutions() -> void:
	if not resolution_option:
		return
	resolution_option.clear()
	var cur := DisplayServer.window_get_size()
	var sel_idx := 2
	for i in range(PC_RESOLUTIONS.size()):
		var r: Vector2i = PC_RESOLUTIONS[i]
		resolution_option.add_item("%d × %d" % [r.x, r.y])
		if r == cur:
			sel_idx = i
	resolution_option.selected = sel_idx

func _sync_from_settings() -> void:
	var s := SaveManager.settings
	var ui_code := str(s.get("ui_language", "en"))
	var dlg_code := str(s.get("dialogue_language", "en"))
	ui_lang_option.selected = 1 if ui_code == "ms" else 0
	dlg_lang_option.selected = 1 if dlg_code == "ms" else 0

	master_slider.set_value_no_signal(float(s.get("master_volume", 1.0)) * 100.0)
	music_slider.set_value_no_signal(float(s.get("music_volume", 0.8)) * 100.0)
	sfx_slider.set_value_no_signal(float(s.get("sfx_volume", 0.85)) * 100.0)
	ambient_slider.set_value_no_signal(float(s.get("ambient_volume", 0.75)) * 100.0)
	mute_check.set_pressed_no_signal(bool(s.get("master_muted", false)))
	text_speed_slider.set_value_no_signal(float(s.get("text_speed", 45.0)))
	auto_delay_slider.set_value_no_signal(float(s.get("auto_delay", 2.2)))
	text_size_slider.set_value_no_signal(float(s.get("text_size_scale", 1.0)) * 100.0)
	instant_check.set_pressed_no_signal(bool(s.get("instant_text", false)))
	skip_unread_check.set_pressed_no_signal(bool(s.get("skip_unread", false)))
	fullscreen_check.set_pressed_no_signal(bool(s.get("fullscreen", false)))
	_update_labels()

func _apply_localization() -> void:
	if not LocalizationManager:
		return
	title_label.text = LocalizationManager.tr_ui("settings.title", "Settings")
	language_header.text = LocalizationManager.tr_ui("settings.section_language", "Language")
	ui_lang_label.text = LocalizationManager.tr_ui("settings.interface_language", "Interface Language")
	dlg_lang_label.text = LocalizationManager.tr_ui("settings.dialogue_language", "Dialogue Language")
	master_label.text = LocalizationManager.tr_ui("settings.master_volume", "Master Volume")
	music_label.text = LocalizationManager.tr_ui("settings.bgm_volume", "BGM Volume")
	sfx_label.text = LocalizationManager.tr_ui("settings.sfx_volume", "SFX Volume")
	ambient_label.text = LocalizationManager.tr_ui("settings.ambient_volume", "Ambient Volume")
	mute_label.text = LocalizationManager.tr_ui("settings.mute_all", "Mute All Audio")
	text_speed_label.text = LocalizationManager.tr_ui("settings.text_speed", "Text Speed")
	auto_delay_label.text = LocalizationManager.tr_ui("settings.auto_delay", "Auto Dialogue Delay")
	text_size_label.text = LocalizationManager.tr_ui("settings.text_size", "Dialogue Text Size")
	instant_label.text = LocalizationManager.tr_ui("settings.instant_text", "Instant Text Display")
	skip_label.text = LocalizationManager.tr_ui("settings.skip_unread", "Allow Skipping Unread Dialogue")
	fullscreen_label.text = LocalizationManager.tr_ui("settings.fullscreen", "Fullscreen Mode (PC)")
	resolution_label.text = LocalizationManager.tr_ui("settings.resolution", "Window Resolution (PC)")
	close_btn.text = LocalizationManager.tr_ui("settings.close", "Close")

func _on_ui_lang_selected(idx: int) -> void:
	if idx < 0 or idx >= LANG_CODES.size():
		return
	AudioManager.play_sfx("button_click")
	SaveManager.settings["ui_language"] = LANG_CODES[idx]
	SaveManager.save_settings()

func _on_dlg_lang_selected(idx: int) -> void:
	if idx < 0 or idx >= LANG_CODES.size():
		return
	AudioManager.play_sfx("button_click")
	SaveManager.settings["dialogue_language"] = LANG_CODES[idx]
	SaveManager.save_settings()

func _update_labels() -> void:
	master_value.text = "%d%%" % int(round(master_slider.value))
	music_value.text = "%d%%" % int(round(music_slider.value))
	sfx_value.text = "%d%%" % int(round(sfx_slider.value))
	ambient_value.text = "%d%%" % int(round(ambient_slider.value))
	text_speed_value.text = "%d cps" % int(round(text_speed_slider.value))
	auto_delay_value.text = "%.1fs" % auto_delay_slider.value
	text_size_value.text = "%d%%" % int(round(text_size_slider.value))

func _on_resolution_selected(idx: int) -> void:
	if idx < 0 or idx >= PC_RESOLUTIONS.size() or PlatformManager.is_android:
		return
	var r: Vector2i = PC_RESOLUTIONS[idx]
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(r)
	SaveManager.settings["fullscreen"] = false
	fullscreen_check.set_pressed_no_signal(false)
	SaveManager.save_settings()

func _on_master_changed(val: float) -> void:
	SaveManager.settings["master_volume"] = val / 100.0
	_update_labels()
	SaveManager.save_settings()

func _on_music_changed(val: float) -> void:
	SaveManager.settings["music_volume"] = val / 100.0
	_update_labels()
	SaveManager.save_settings()

func _on_sfx_changed(val: float) -> void:
	SaveManager.settings["sfx_volume"] = val / 100.0
	_update_labels()
	SaveManager.save_settings()

func _on_ambient_changed(val: float) -> void:
	SaveManager.settings["ambient_volume"] = val / 100.0
	_update_labels()
	SaveManager.save_settings()

func _on_mute_toggled(pressed: bool) -> void:
	SaveManager.settings["master_muted"] = pressed
	SaveManager.save_settings()

func _on_text_speed_changed(val: float) -> void:
	SaveManager.settings["text_speed"] = val
	_update_labels()
	SaveManager.save_settings()

func _on_auto_delay_changed(val: float) -> void:
	SaveManager.settings["auto_delay"] = val
	_update_labels()
	SaveManager.save_settings()

func _on_text_size_changed(val: float) -> void:
	SaveManager.settings["text_size_scale"] = val / 100.0
	_update_labels()
	SaveManager.save_settings()

func _on_instant_toggled(pressed: bool) -> void:
	SaveManager.settings["instant_text"] = pressed
	SaveManager.save_settings()

func _on_skip_unread_toggled(pressed: bool) -> void:
	SaveManager.settings["skip_unread"] = pressed
	SaveManager.save_settings()

func _on_fullscreen_toggled(pressed: bool) -> void:
	SaveManager.settings["fullscreen"] = pressed
	SaveManager.save_settings()

func _on_close_pressed() -> void:
	AudioManager.play_sfx("button_click")
	closed.emit()
	queue_free()

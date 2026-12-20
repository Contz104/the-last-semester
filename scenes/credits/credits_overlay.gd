extends Control

## Phase 16.3 Credits Overlay ("The Last Semester" / Contz — Starless Studio).
## Pixel-art styled, bilingual (English & Bahasa Melayu via LocalizationManager),
## supporting smooth scrolling via mouse wheel, keyboard, touchscreen swipe, and scrollbar drag.

const VNTheme := preload("res://scripts/ui/ui_theme.gd")
const PixelUI := preload("res://scripts/ui/pixel_components.gd")

signal closed

const KEYBOARD_SCROLL_STEP := 90.0

@onready var margin_box: MarginContainer = %Margin
@onready var main_panel: PanelContainer = %MainPanel
@onready var title_label: Label = %TitleLabel
@onready var back_btn: Button = %BackButton
@onready var credits_scroll: ScrollContainer = %CreditsScroll
@onready var content_vbox: VBoxContainer = %ContentVBox

@onready var tagline_label: Label = %TaglineLabel
@onready var created_by_card: PanelContainer = %CreatedByCard
@onready var created_by_header: Label = %CreatedByHeader
@onready var creator_name_label: Label = %CreatorNameLabel
@onready var studio_name_label: Label = %StudioNameLabel

@onready var personal_note_card: PanelContainer = %PersonalNoteCard
@onready var personal_note_header: Label = %PersonalNoteHeader
@onready var personal_note_body: Label = %PersonalNoteBody

@onready var dev_card: PanelContainer = %DevCard
@onready var dev_header: Label = %DevHeader
@onready var dev_body: Label = %DevBody

@onready var ai_tools_card: PanelContainer = %AiToolsCard
@onready var ai_header: Label = %AiHeader
@onready var ai_body: Label = %AiBody

@onready var thanks_card: PanelContainer = %ThanksCard
@onready var thanks_header: Label = %ThanksHeader
@onready var thanks_body: Label = %ThanksBody

@onready var final_card: PanelContainer = %FinalCard
@onready var final_header: Label = %FinalHeader
@onready var final_body: Label = %FinalBody

func _ready() -> void:
	theme = VNTheme.create_theme()
	var is_touch := PlatformManager.is_touch_layout() if PlatformManager else false
	var side_margin := 48 if is_touch else 140
	var vert_margin := 32 if is_touch else 48
	if PlatformManager:
		PlatformManager.apply_safe_area_to_margin(margin_box, side_margin, vert_margin, side_margin, vert_margin)

	_apply_pixel_visual_polish(is_touch)
	_apply_localization()

	back_btn.pressed.connect(_on_back_pressed)
	if LocalizationManager:
		LocalizationManager.ui_language_changed.connect(_on_ui_language_changed)

	# Ensure smooth touch-swipe scrolling across the entire credits area
	PixelUI.configure_touch_scroll(credits_scroll, false, is_touch)
	PixelUI.animate_overlay_in(self, 0.22)

	if not is_touch:
		back_btn.grab_focus()

func _apply_pixel_visual_polish(is_touch: bool) -> void:
	PixelUI.apply_window_frame(main_panel)
	PixelUI.apply_pixel_heading(title_label, 36, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(created_by_header, 22, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(creator_name_label, 34, VNTheme.COLOR_CREAM)
	PixelUI.apply_pixel_heading(studio_name_label, 22, VNTheme.COLOR_SOFT_BLUE)
	PixelUI.apply_pixel_heading(personal_note_header, 24, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(dev_header, 24, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(ai_header, 24, VNTheme.COLOR_SOFT_BLUE)
	PixelUI.apply_pixel_heading(thanks_header, 24, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(final_header, 24, VNTheme.COLOR_ROSE)

	for card in [created_by_card, personal_note_card, dev_card, ai_tools_card, thanks_card, final_card]:
		PixelUI.apply_card_frame(card)

	if is_touch:
		PixelUI.apply_touch_button_size(back_btn, 240.0, 68.0, 24, 24.0)
		for lbl in [personal_note_body, dev_body, ai_body, thanks_body, final_body]:
			lbl.add_theme_font_size_override("font_size", 24)
	else:
		back_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _on_ui_language_changed(_lang: String) -> void:
	_apply_localization()

func _tr_u(key: String, fallback: String) -> String:
	return LocalizationManager.tr_ui(key, fallback) if LocalizationManager else fallback

func _apply_localization() -> void:
	title_label.text = _tr_u("credits.screen_title", "CREDITS")
	back_btn.text = _tr_u("credits.back", "Back to Menu")
	tagline_label.text = "\"%s\"" % _tr_u("menu.tagline", "Some stories are meant to be remembered, not continued.")

	created_by_header.text = _tr_u("credits.created_by_header", "CREATED BY")
	creator_name_label.text = _tr_u("credits.creator_name", "Contz")
	studio_name_label.text = _tr_u("credits.studio_name", "Starless Studio")

	personal_note_header.text = _tr_u("credits.personal_note_header", "A PERSONAL NOTE FROM THE CREATOR")
	personal_note_body.text = _tr_u(
		"credits.personal_note_body",
		"\"I've always wanted to create my own visual novel.\n\nThe truth is, I'm not an artist. If I tried drawing everything myself, most of my characters would probably look like stick figures.\n\nBut I still wanted to bring this idea to life.\n\nI used AI-assisted tools to help create the artwork and visual elements because I don't have the drawing skills to produce them myself.\n\nI wanted to create a visual novel that reflects my own ideas and style, with characters and stories that players can connect with.\n\nThis project is my attempt to turn that dream into something real.\n\nThank you for giving this little project a chance.\""
	)

	dev_header.text = _tr_u("credits.dev_header", "DEVELOPMENT")
	dev_body.text = _tr_u(
		"credits.dev_lines",
		"Game Design & Creative Direction — Contz\nStory Concept & Writing Direction — Contz\nCharacter Concepts — Contz\nProgramming & Game Development — Contz\nUI / UX Direction — Contz\nProject — Starless Studio"
	)

	ai_header.text = _tr_u("credits.ai_header", "AI-ASSISTED ARTWORK & TOOLS")
	ai_body.text = _tr_u(
		"credits.ai_body",
		"Visual assets—including character illustrations, campus backgrounds, and event CG artwork—were created and refined with the help of AI-assisted image generation tools alongside manual editing and post-processing, guided by the creator's original concept, character designs, and art direction.\n\nEngine: Godot Engine 4 (MIT License)\nTypography: Pixelify Sans & Noto Sans (SIL Open Font License 1.1)"
	)

	thanks_header.text = _tr_u("credits.thanks_header", "SPECIAL THANKS")
	thanks_body.text = _tr_u(
		"credits.thanks_body",
		"• Everyone who supports independent game development.\n• Players who take the time to experience this story.\n• Anyone who believes that a creative idea deserves a chance, even when its creator is still learning."
	)

	final_header.text = _tr_u("credits.final_header", "FINAL MESSAGE")
	final_body.text = _tr_u(
		"credits.final_body",
		"\"To everyone who spends their time with these characters,\n\nThank you for being part of their story.\n\nSome stories end, but the memories remain.\""
	)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel") or event.is_action_pressed("open_menu"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_down"):
		_scroll_by(KEYBOARD_SCROLL_STEP)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up"):
		_scroll_by(-KEYBOARD_SCROLL_STEP)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_page_down"):
		_scroll_by(KEYBOARD_SCROLL_STEP * 3.5)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_page_up"):
		_scroll_by(-KEYBOARD_SCROLL_STEP * 3.5)
		get_viewport().set_input_as_handled()

func _scroll_by(delta_y: float) -> void:
	if credits_scroll == null:
		return
	var vbar := credits_scroll.get_v_scroll_bar()
	var max_v := int(vbar.max_value) if vbar != null else 0
	credits_scroll.scroll_vertical = clampi(credits_scroll.scroll_vertical + int(delta_y), 0, max_v)

func handle_back() -> bool:
	_on_back_pressed()
	return true

func _on_back_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("button_click")
	closed.emit()
	queue_free()

extends RefCounted

## Phase 16 / 16.3 Reusable Pixel Art UI Component Library.
## Ensures consistent crisp nearest-neighbor pixel filtering, 9-slice framing,
## ornamental dividers, choice styling, touch-friendly ScrollContainer input routing,
## responsive Android touch target sizing, and subtle panel animations across all screens.

const VNTheme := preload("res://scripts/ui/ui_theme.gd")
const TouchScrollController := preload("res://scripts/ui/touch_scroll_controller.gd")

const TEX_DIVIDER := "res://assets/ui/panels/panel_divider.png"
const TEX_LOGO_MAIN := "res://assets/ui/logos/logo_main.png"
const TEX_LOGO_COMPACT := "res://assets/ui/logos/logo_compact.png"
const TEX_ICON_LOCK := "res://assets/ui/icons/icon_lock.png"
const TEX_ICON_STAR := "res://assets/ui/icons/icon_star.png"
const TEX_ICON_PETAL := "res://assets/ui/icons/icon_petal.png"
const TEX_ICON_ARROW := "res://assets/ui/icons/icon_continue_arrow.png"
const TEX_ICON_SELECTOR := "res://assets/ui/icons/icon_selector.png"

const TOUCH_SCROLL_DEADZONE := 16

static func apply_dialogue_frame(panel: PanelContainer) -> void:
	if panel == null:
		return
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", VNTheme.make_9slice("res://assets/ui/panels/panel_dialogue.png", 21.0, 28.0, 20.0))

static func apply_nameplate_frame(panel: PanelContainer) -> void:
	if panel == null:
		return
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", VNTheme.make_9slice("res://assets/ui/panels/panel_nameplate.png", 15.0, 24.0, 10.0))

static func apply_card_frame(panel: PanelContainer) -> void:
	if panel == null:
		return
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", VNTheme.make_9slice("res://assets/ui/panels/panel_card.png", 15.0, 16.0, 14.0))

static func apply_window_frame(panel: PanelContainer) -> void:
	if panel == null:
		return
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", VNTheme.make_9slice("res://assets/ui/panels/panel_window.png", 18.0, 24.0, 20.0))

static func apply_toast_frame(panel: PanelContainer) -> void:
	if panel == null:
		return
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", VNTheme.make_9slice("res://assets/ui/panels/panel_toast.png", 15.0, 18.0, 12.0))

static func apply_choice_button_style(btn: Button, is_touch: bool = false) -> void:
	if btn == null:
		return
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var pad_h := 30.0 if is_touch else 26.0
	var pad_v := 18.0 if is_touch else 14.0
	btn.add_theme_stylebox_override("normal", VNTheme.make_9slice("res://assets/ui/buttons/btn_normal.png", 15.0, pad_h, pad_v))
	var rose_hover := VNTheme.make_9slice("res://assets/ui/buttons/btn_choice_hover.png", 15.0, pad_h, pad_v)
	btn.add_theme_stylebox_override("hover", rose_hover)
	btn.add_theme_stylebox_override("focus", rose_hover)
	btn.add_theme_stylebox_override("pressed", VNTheme.make_9slice("res://assets/ui/buttons/btn_pressed.png", 15.0, pad_h, pad_v))
	# Keep readable Noto Sans for multi-word dialogue choices so mobile/PC reading stays effortless
	btn.add_theme_font_override("font", VNTheme.get_body_font())
	btn.add_theme_font_size_override("font_size", 26 if is_touch else 23)
	btn.add_theme_color_override("font_color", VNTheme.COLOR_CREAM)
	btn.add_theme_color_override("font_hover_color", Color("#FFF8EA"))
	if ResourceLoader.exists(TEX_ICON_SELECTOR):
		btn.icon = load(TEX_ICON_SELECTOR) as Texture2D

## Applies comfortable Android/touch button dimensions without altering Windows desktop sizing.
static func apply_touch_button_size(btn: Control, min_width: float, min_height: float, font_size: int = -1, pad_h: float = -1.0) -> void:
	if btn == null:
		return
	var cur := btn.custom_minimum_size
	btn.custom_minimum_size = Vector2(maxf(cur.x, min_width), maxf(cur.y, min_height))
	if font_size > 0:
		btn.add_theme_font_size_override("font_size", font_size)
	if pad_h > 0.0 and btn is Button:
		var b := btn as Button
		for st in ["normal", "hover", "focus", "pressed", "disabled"]:
			var sb := b.get_theme_stylebox(st)
			if sb is StyleBoxTexture:
				var copy := (sb as StyleBoxTexture).duplicate() as StyleBoxTexture
				copy.content_margin_left = pad_h
				copy.content_margin_right = pad_h
				b.add_theme_stylebox_override(st, copy)

## Fixes Android finger-swipe scrolling across ScrollContainers by disabling unwanted horizontal scroll,
## setting a responsive touch drag deadzone, and ensuring nested Panels/Labels/Buttons pass drag events
## up to the parent ScrollContainer instead of swallowing them with MOUSE_FILTER_STOP.
static func configure_touch_scroll(scroll: ScrollContainer, allow_horizontal: bool = false, is_touch: bool = false) -> void:
	if scroll == null:
		return
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if allow_horizontal else ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.scroll_deadzone = TOUCH_SCROLL_DEADZONE
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	var vbar := scroll.get_v_scroll_bar()
	if vbar != null:
		vbar.custom_minimum_size.x = 22.0 if is_touch else 14.0
		vbar.mouse_filter = Control.MOUSE_FILTER_STOP
	for child in scroll.get_children():
		if child is Control and child != vbar and child != scroll.get_h_scroll_bar():
			propagate_scroll_pass_filters(child as Control)
	var existing := scroll.get_node_or_null("_TouchScrollController")
	if existing == null:
		var ctrl := TouchScrollController.new()
		ctrl.name = "_TouchScrollController"
		ctrl.attach(scroll)
		scroll.add_child(ctrl)

## Recursively configures mouse_filter on descendants inside a ScrollContainer so swiping over
## cards, labels, images, rich text, or buttons reaches the ScrollContainer while keeping buttons
## clickable and sliders draggable.
static func propagate_scroll_pass_filters(node: Control) -> void:
	if node == null:
		return
	# Preserve interactive sliders & nested scrollbars so horizontal dragging still works smoothly
	if node is Slider or node is ScrollBar or node is LineEdit or node is TextEdit:
		return
	# Interactive controls use PASS so ScrollContainer receives screen drags while clicks still fire
	if node is BaseButton:
		node.mouse_filter = Control.MOUSE_FILTER_PASS
	# Non-interactive visual/text leaves ignore pointer capture completely so swipes never stall
	elif node is Label or node is TextureRect or node is ColorRect or node is HSeparator or node is VSeparator or node is ProgressBar:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	elif node is RichTextLabel:
		var rtl := node as RichTextLabel
		rtl.scroll_active = false
		rtl.selection_enabled = false
		rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		# Containers (PanelContainer, VBox, HBox, Grid, Margin, Center, generic Control)
		node.mouse_filter = Control.MOUSE_FILTER_PASS

	for child in node.get_children():
		if child is Control:
			propagate_scroll_pass_filters(child as Control)

static func apply_pixel_heading(label: Label, font_size: int = 34, color: Color = VNTheme.COLOR_CREAM) -> void:
	if label == null:
		return
	label.add_theme_font_override("font", VNTheme.get_pixel_font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)

static func create_pixel_divider(min_height: float = 21.0) -> TextureRect:
	var div_rect := TextureRect.new()
	div_rect.custom_minimum_size = Vector2(0, min_height)
	div_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	div_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	div_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	div_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(TEX_DIVIDER):
		div_rect.texture = load(TEX_DIVIDER) as Texture2D
	return div_rect

static func create_pixel_icon(tex_path: String, size_px: Vector2 = Vector2(32, 32)) -> TextureRect:
	var icon_rect := TextureRect.new()
	icon_rect.custom_minimum_size = size_px
	icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(tex_path):
		icon_rect.texture = load(tex_path) as Texture2D
	return icon_rect

static func animate_overlay_in(control: Control, duration: float = 0.22) -> void:
	if control == null or not control.is_inside_tree():
		return
	control.modulate.a = 0.0
	var tw := control.create_tween()
	tw.tween_property(control, "modulate:a", 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

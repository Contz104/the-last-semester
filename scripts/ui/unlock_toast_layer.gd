extends CanvasLayer

## Reusable, non-intrusive queued unlock notification toast system (Phase 15).
## Queues multiple unlock notifications sequentially so they never overlap or block dialogue input.

const VNTheme := preload("res://scripts/ui/ui_theme.gd")
const PixelUI := preload("res://scripts/ui/pixel_components.gd")

signal notification_displayed(item: Dictionary)

var _queue: Array[Dictionary] = []
var _shown_history: Array[Dictionary] = []
var _is_showing: bool = false
var _tween: Tween = null

var _card: PanelContainer = null
var _category_label: Label = null
var _title_label: Label = null
var _subtitle_label: Label = null

func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	margin.anchor_left = 1.0
	margin.anchor_right = 1.0
	margin.anchor_top = 0.0
	margin.anchor_bottom = 0.0
	margin.offset_left = -520.0
	margin.offset_right = -28.0
	margin.offset_top = 24.0
	margin.offset_bottom = 148.0
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(margin)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(468, 98)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.visible = false
	_card.modulate.a = 0.0
	PixelUI.apply_toast_frame(_card)
	margin.add_child(_card)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(hbox)

	var star_icon := PixelUI.create_pixel_icon(PixelUI.TEX_ICON_STAR, Vector2(30, 30))
	star_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(star_icon)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 3)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(vbox)

	_category_label = Label.new()
	PixelUI.apply_pixel_heading(_category_label, 16, VNTheme.COLOR_ACCENT)
	_category_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_category_label)

	_title_label = Label.new()
	PixelUI.apply_pixel_heading(_title_label, 21, VNTheme.COLOR_CREAM)
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.add_theme_font_override("font", VNTheme.get_body_font())
	_subtitle_label.add_theme_font_size_override("font_size", 15)
	_subtitle_label.add_theme_color_override("font_color", VNTheme.COLOR_SOFT_BLUE)
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_subtitle_label)

func enqueue(category: String, title: String, subtitle: String = "") -> void:
	var item := {
		"category": category,
		"title": title,
		"subtitle": subtitle,
	}
	# Prevent duplicate identical queued notifications back-to-back
	for existing in _queue:
		if existing["category"] == category and existing["title"] == title:
			return
	_queue.append(item)
	if not _is_showing:
		_show_next()

func get_pending_count() -> int:
	return _queue.size()

func get_shown_history() -> Array[Dictionary]:
	return _shown_history.duplicate(true)

func clear_queue() -> void:
	_queue.clear()
	_is_showing = false
	if _tween and _tween.is_valid():
		_tween.kill()
	if _card:
		_card.visible = false

func _show_next() -> void:
	if _queue.is_empty():
		_is_showing = false
		if _card:
			_card.visible = false
		return

	_is_showing = true
	var item: Dictionary = _queue.pop_front()
	_shown_history.append(item)
	notification_displayed.emit(item)

	if _card == null or not is_inside_tree():
		_show_next()
		return

	_category_label.text = str(item.get("category", "Unlocked!"))
	_title_label.text = str(item.get("title", ""))
	var sub := str(item.get("subtitle", ""))
	_subtitle_label.text = sub
	_subtitle_label.visible = (sub != "")

	_card.visible = true
	_card.modulate.a = 0.0
	_card.position.x = 36.0

	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_card, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_card, "position:x", 0.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.chain().tween_interval(3.4)
	_tween.chain().set_parallel(true)
	_tween.tween_property(_card, "modulate:a", 0.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_property(_card, "position:x", 24.0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.chain().tween_callback(_show_next)

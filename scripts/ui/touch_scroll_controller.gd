extends Node

## Phase 16.3 Reusable Touch Scroll Controller for ScrollContainers.
## Fixes Android finger-swipe scrolling over nested cards, panels, labels, rich text, and buttons
## while preserving Windows mouse wheel, scrollbar dragging, slider dragging, and button taps.

const DRAG_DEADZONE := 16.0
const MOMENTUM_DECEL := 2600.0
const MIN_MOMENTUM_SPEED := 35.0

var _scroll: ScrollContainer = null
var _tracking: bool = false
var _dragging: bool = false
var _touch_index: int = -1
var _start_pos: Vector2 = Vector2.ZERO
var _last_pos: Vector2 = Vector2.ZERO
var _scroll_pos_f: float = 0.0
var _velocity_y: float = 0.0
var _last_drag_time_usec: int = 0
var _suppress_next_mouse_up: bool = false
var _drag_end_msec: int = 0

func attach(scroll: ScrollContainer) -> void:
	_scroll = scroll

func _process(delta: float) -> void:
	if _scroll == null or not is_instance_valid(_scroll) or not _scroll.is_visible_in_tree():
		_velocity_y = 0.0
		return
	if _tracking or absf(_velocity_y) < MIN_MOMENTUM_SPEED:
		if not _tracking:
			_velocity_y = 0.0
		return
	var max_v := _get_max_vertical_scroll()
	if max_v <= 0.0:
		_velocity_y = 0.0
		return
	_scroll_pos_f = clampf(_scroll_pos_f + _velocity_y * delta, 0.0, max_v)
	_scroll.scroll_vertical = int(round(_scroll_pos_f))
	if _scroll_pos_f <= 0.0 or _scroll_pos_f >= max_v:
		_velocity_y = 0.0
		return
	var decel := MOMENTUM_DECEL * delta
	if absf(_velocity_y) <= decel:
		_velocity_y = 0.0
	else:
		_velocity_y -= signf(_velocity_y) * decel

func _input(event: InputEvent) -> void:
	if _scroll == null or not is_instance_valid(_scroll) or not _scroll.is_visible_in_tree():
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_suppress_next_mouse_up = false
			elif _dragging or (_suppress_next_mouse_up and (Time.get_ticks_msec() - _drag_end_msec) <= 80):
				_suppress_next_mouse_up = false
				_cancel_pressed_buttons(_scroll)
				get_viewport().set_input_as_handled()
				return

	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed:
			if _tracking:
				return
			if not _can_start_drag_at(te.position):
				return
			_tracking = true
			_dragging = false
			_suppress_next_mouse_up = false
			_touch_index = te.index
			_start_pos = te.position
			_last_pos = te.position
			_scroll_pos_f = float(_scroll.scroll_vertical)
			_velocity_y = 0.0
			_last_drag_time_usec = Time.get_ticks_usec()
		elif _tracking and te.index == _touch_index:
			var was_dragging := _dragging
			_tracking = false
			_dragging = false
			_touch_index = -1
			if was_dragging:
				_suppress_next_mouse_up = true
				_drag_end_msec = Time.get_ticks_msec()
				_cancel_pressed_buttons(_scroll)
				get_viewport().set_input_as_handled()

	elif event is InputEventScreenDrag:
		var de := event as InputEventScreenDrag
		if not _tracking or de.index != _touch_index:
			return
		var total_delta := de.position - _start_pos
		if not _dragging:
			# Let horizontal drags (e.g. sliders or galleries) pass through untouched
			if absf(total_delta.x) > DRAG_DEADZONE and absf(total_delta.x) > absf(total_delta.y):
				_tracking = false
				_touch_index = -1
				return
			if absf(total_delta.y) < DRAG_DEADZONE:
				return
			_dragging = true
			_scroll_pos_f = float(_scroll.scroll_vertical)
			_last_pos = de.position
			_last_drag_time_usec = Time.get_ticks_usec()
			_cancel_pressed_buttons(_scroll)
			get_viewport().set_input_as_handled()
			return

		var dy := de.position.y - _last_pos.y
		_last_pos = de.position
		var now_usec := Time.get_ticks_usec()
		var dt := maxf(0.004, float(now_usec - _last_drag_time_usec) / 1000000.0)
		_last_drag_time_usec = now_usec

		var max_v := _get_max_vertical_scroll()
		if max_v > 0.0:
			_scroll_pos_f = clampf(_scroll_pos_f - dy, 0.0, max_v)
			_scroll.scroll_vertical = int(round(_scroll_pos_f))
			_velocity_y = clampf(-dy / dt, -2800.0, 2800.0)
		get_viewport().set_input_as_handled()

func _get_max_vertical_scroll() -> float:
	if _scroll == null:
		return 0.0
	var vbar := _scroll.get_v_scroll_bar()
	if vbar == null:
		return 0.0
	return maxf(0.0, vbar.max_value - vbar.page)

func _can_start_drag_at(global_pos: Vector2) -> bool:
	if not _scroll.get_global_rect().has_point(global_pos):
		return false
	# Keep scrollbar dragging native
	var vbar := _scroll.get_v_scroll_bar()
	if vbar != null and vbar.visible and vbar.get_global_rect().has_point(global_pos):
		return false
	# Keep sliders draggable horizontally without hijacking
	if _is_point_on_slider(_scroll, global_pos):
		return false
	# Do not steal swipes when a modal overlay or dialog is rendered on top of this ScrollContainer
	if _is_occluded_by_higher_control(global_pos):
		return false
	return true

func _is_point_on_slider(node: Node, global_pos: Vector2) -> bool:
	for child in node.get_children():
		if child is Slider and (child as Control).is_visible_in_tree():
			if (child as Control).get_global_rect().grow(8.0).has_point(global_pos):
				return true
		if child.get_child_count() > 0:
			if _is_point_on_slider(child, global_pos):
				return true
	return false

func _is_occluded_by_higher_control(global_pos: Vector2) -> bool:
	var cur: Node = _scroll
	while cur != null and cur.get_parent() != null:
		var parent := cur.get_parent()
		var idx := cur.get_index()
		for i in range(idx + 1, parent.get_child_count()):
			var sib := parent.get_child(i)
			if sib is Window and (sib as Window).visible:
				return true
			if sib is Control and (sib as Control).visible:
				if _subtree_blocks_point(sib as Control, global_pos):
					return true
		cur = parent
	return false

func _subtree_blocks_point(ctrl: Control, global_pos: Vector2) -> bool:
	if not ctrl.visible:
		return false
	if ctrl.mouse_filter == Control.MOUSE_FILTER_STOP and ctrl.get_global_rect().has_point(global_pos):
		return true
	for child in ctrl.get_children():
		if child is Control and _subtree_blocks_point(child as Control, global_pos):
			return true
	return false

func _cancel_pressed_buttons(node: Node) -> void:
	for child in node.get_children():
		if child is BaseButton:
			var b := child as BaseButton
			if b.has_focus():
				b.release_focus()
			if not b.disabled and not b.toggle_mode:
				b.disabled = true
				b.disabled = false
		if child.get_child_count() > 0:
			_cancel_pressed_buttons(child)

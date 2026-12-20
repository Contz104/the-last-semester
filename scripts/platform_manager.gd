extends Node

## Manages platform-specific behavior for Windows PC and Android.
## Phase 16.3: Adds DPI-scaled safe-area margins and responsive mobile touch-layout helpers.

signal back_requested

var is_android: bool = false
var is_desktop: bool = true
var mobile_preview_override: bool = false

func _ready() -> void:
	var os_name := OS.get_name()
	is_android = os_name == "Android" or os_name == "iOS"
	is_desktop = not is_android

## Returns true on Android/mobile devices (or during automated mobile layout verification).
func is_touch_layout() -> bool:
	return is_android or mobile_preview_override

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back_requested.emit()

func set_fullscreen(enabled: bool) -> void:
	if is_android:
		return
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func is_fullscreen() -> bool:
	if is_android:
		return true
	var mode := DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

## Returns safe-area insets converted accurately from physical screen pixels to viewport logical units.
func get_safe_area_margins() -> Dictionary:
	var safe_rect := DisplayServer.get_display_safe_area()
	var screen_size := Vector2i(DisplayServer.screen_get_size())
	if screen_size.x <= 0 or screen_size.y <= 0 or safe_rect.size.x <= 0 or safe_rect.size.y <= 0:
		return {"left": 0, "top": 0, "right": 0, "bottom": 0}
	var scale_x := 1.0
	var scale_y := 1.0
	var root_vp := get_viewport()
	if root_vp != null:
		var vp_size := root_vp.get_visible_rect().size
		if vp_size.x > 0.0 and vp_size.y > 0.0:
			scale_x = vp_size.x / float(screen_size.x)
			scale_y = vp_size.y / float(screen_size.y)
	return {
		"left": clampi(int(round(float(max(0, safe_rect.position.x)) * scale_x)), 0, 220),
		"top": clampi(int(round(float(max(0, safe_rect.position.y)) * scale_y)), 0, 140),
		"right": clampi(int(round(float(max(0, screen_size.x - (safe_rect.position.x + safe_rect.size.x))) * scale_x)), 0, 220),
		"bottom": clampi(int(round(float(max(0, screen_size.y - (safe_rect.position.y + safe_rect.size.y))) * scale_y)), 0, 140),
	}

func apply_safe_area_to_margin(margin_node: MarginContainer, base_left: int, base_top: int, base_right: int, base_bottom: int) -> void:
	if margin_node == null:
		return
	var safe := get_safe_area_margins()
	margin_node.add_theme_constant_override("margin_left", base_left + int(safe["left"]))
	margin_node.add_theme_constant_override("margin_top", base_top + int(safe["top"]))
	margin_node.add_theme_constant_override("margin_right", base_right + int(safe["right"]))
	margin_node.add_theme_constant_override("margin_bottom", base_bottom + int(safe["bottom"]))

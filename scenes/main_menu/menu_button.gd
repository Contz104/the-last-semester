extends Button

## Phase 16 Pixel-Art Visual Novel menu button with crisp nearest filtering,
## gold pixel selection indicator, PC hover/focus and PC+Android press feedback.

const SELECTOR_ICON_PATH := "res://assets/ui/icons/icon_selector.png"

@export var hover_scale: Vector2 = Vector2(1.025, 1.025)
@export var press_scale: Vector2 = Vector2(0.975, 0.975)
@export var anim_duration: float = 0.12

var _scale_tween: Tween = null
var _is_hovered: bool = false
var _selector_tex: Texture2D = null

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(SELECTOR_ICON_PATH):
		_selector_tex = load(SELECTOR_ICON_PATH) as Texture2D
	mouse_entered.connect(_on_hover_enter)
	mouse_exited.connect(_on_hover_exit)
	focus_entered.connect(_on_focus_enter)
	focus_exited.connect(_on_focus_exit)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	resized.connect(_update_pivot)
	call_deferred("_update_pivot")

func _update_pivot() -> void:
	pivot_offset = size * 0.5

func _set_selected_visual(active: bool) -> void:
	if _selector_tex != null:
		icon = _selector_tex if (active and not disabled) else null

func _on_hover_enter() -> void:
	if disabled:
		return
	_is_hovered = true
	_set_selected_visual(true)
	AudioManager.play_sfx("button_hover", -4.0)
	_animate_scale(hover_scale)

func _on_hover_exit() -> void:
	_is_hovered = false
	if not has_focus():
		_set_selected_visual(false)
		_animate_scale(Vector2.ONE)

func _on_focus_enter() -> void:
	if disabled:
		return
	_set_selected_visual(true)
	if not _is_hovered and not PlatformManager.is_android:
		AudioManager.play_sfx("button_hover", -4.0)
	_animate_scale(hover_scale)

func _on_focus_exit() -> void:
	if not _is_hovered:
		_set_selected_visual(false)
		_animate_scale(Vector2.ONE)

func _on_button_down() -> void:
	if disabled:
		return
	_animate_scale(press_scale, 0.08)

func _on_button_up() -> void:
	if disabled:
		return
	var target := hover_scale if (_is_hovered or has_focus()) else Vector2.ONE
	_animate_scale(target, 0.1)

func _animate_scale(target: Vector2, duration: float = -1.0) -> void:
	_update_pivot()
	if _scale_tween and _scale_tween.is_valid():
		_scale_tween.kill()
	var dur := anim_duration if duration < 0.0 else duration
	_scale_tween = create_tween()
	_scale_tween.tween_property(self, "scale", target, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

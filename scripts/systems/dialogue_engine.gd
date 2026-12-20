extends RefCounted

## Reusable Phase 3 Dialogue Engine helpers:
## - Expression normalization (supports all 9 GDD expressions including smile/smiling)
## - Character entrance/exit/expression/highlight animations
## - Background crossfade transitions
## - Safe texture loading with zero-crash fallbacks

const EXPRESSION_ALIASES := {
	"smile": ["smiling", "happy"],
	"smiling": ["happy"],
	"happy": ["smiling"],
	"big_smile": ["happy", "smiling"],
	"gentle_smile": ["smiling", "happy"],
	"laughing": ["happy", "smiling"],
	"excited": ["happy", "smiling"],
	"playful": ["smiling", "happy"],
	"shy": ["embarrassed", "worried"],
	"embarrassed": ["shy", "surprised"],
	"worried": ["sad", "serious"],
	"tired": ["sad", "worried"],
	"confused": ["surprised", "worried"],
	"surprised": ["worried"],
	"annoyed": ["angry", "serious"],
	"confident": ["smiling", "happy"],
	"thoughtful": ["serious"],
	"amused": ["smiling", "happy"],
	"serious": ["annoyed"],
}

const EXPRESSION_COLORS := {
	"neutral": Color("#D9D2C5"),
	"happy": Color("#F7D488"),
	"smile": Color("#F5C98B"),
	"smiling": Color("#F5C98B"),
	"big_smile": Color("#F7D488"),
	"gentle_smile": Color("#F5C98B"),
	"laughing": Color("#FAD98C"),
	"excited": Color("#FAD98C"),
	"playful": Color("#F5C98B"),
	"confident": Color("#D8C3F8"),
	"amused": Color("#B8E3D8"),
	"angry": Color("#E88484"),
	"annoyed": Color("#E89B84"),
	"sad": Color("#9BB8DF"),
	"worried": Color("#A9BFE0"),
	"tired": Color("#A2AEC2"),
	"surprised": Color("#F5E29C"),
	"confused": Color("#E8D69C"),
	"embarrassed": Color("#F3A9BC"),
	"shy": Color("#F3A9BC"),
	"crying": Color("#8AAEE0"),
	"serious": Color("#B8C2D8"),
	"thoughtful": Color("#B8C8D8"),
}

static func load_character_texture(char_id: String, expression: String) -> Texture2D:
	if char_id == "":
		return null
	var expr_candidates: Array[String] = [expression]
	if EXPRESSION_ALIASES.has(expression):
		var aliases: Variant = EXPRESSION_ALIASES[expression]
		if aliases is Array:
			for a in aliases:
				var s := str(a)
				if not expr_candidates.has(s):
					expr_candidates.append(s)
		else:
			var s := str(aliases)
			if not expr_candidates.has(s):
				expr_candidates.append(s)
	if not expr_candidates.has("neutral"):
		expr_candidates.append("neutral")

	for expr in expr_candidates:
		for ext in [".png", ".webp", ".jpg"]:
			var path := "res://assets/characters/%s/%s%s" % [char_id, expr, ext]
			if ResourceLoader.exists(path):
				var tex := load(path) as Texture2D
				if tex != null:
					return tex
	return null

const BACKGROUND_SEARCH_DIRS := [
	"res://assets/backgrounds",
	"res://assets/backgrounds/campus",
	"res://assets/backgrounds/faculties",
	"res://assets/backgrounds/interior",
	"res://assets/backgrounds/external",
	"res://assets/backgrounds/weather",
	"res://assets/backgrounds/time_variations",
]

const BACKGROUND_ALIASES := {
	"university_courtyard_afternoon": "main_academic_building_afternoon",
	"computer_lab_afternoon": "faculty_computing",
	"dorm_corridor_afternoon": "dormitory_exterior_afternoon",
}

static func load_background_texture(bg_id: String) -> Texture2D:
	if bg_id == "":
		return null
	if bg_id.begins_with("res://"):
		if ResourceLoader.exists(bg_id):
			return load(bg_id) as Texture2D
		return null
	var candidates: Array[String] = [bg_id]
	if BACKGROUND_ALIASES.has(bg_id):
		candidates.append(str(BACKGROUND_ALIASES[bg_id]))
	for suffix in ["_morning", "_afternoon", "_evening", "_night", "_rain"]:
		if bg_id.ends_with(suffix):
			var base_id := bg_id.substr(0, bg_id.length() - suffix.length())
			if base_id != "" and not candidates.has(base_id):
				candidates.append(base_id)
	for cand in candidates:
		for dir_path in BACKGROUND_SEARCH_DIRS:
			for ext in [".webp", ".png", ".jpg"]:
				var path := "%s/%s%s" % [dir_path, cand, ext]
				if ResourceLoader.exists(path):
					var tex := load(path) as Texture2D
					if tex != null:
						return tex
	return null

static func get_placeholder_bg_color(bg_id: String) -> Color:
	var lower := bg_id.to_lower()
	if lower.contains("sunset") or lower.contains("evening"):
		return Color("#2B1F30")
	if lower.contains("night"):
		return Color("#0B1121")
	if lower.contains("rain"):
		return Color("#162436")
	if lower.contains("dorm") or lower.contains("room"):
		return Color("#1B263B")
	if lower.contains("afternoon"):
		return Color("#1A2B44")
	return Color("#132238")

static func animate_character_enter(node: Control, anim_type: String = "fade_in", slot: String = "center", duration: float = 0.28) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node.has_meta("alpha_tween"):
		var old_tw: Variant = node.get_meta("alpha_tween")
		if old_tw is Tween and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()
	var tween := node.create_tween().set_parallel(true)
	node.set_meta("alpha_tween", tween)
	node.modulate = Color(1.0, 1.0, 1.0, 0.0)
	match anim_type:
		"slide_in":
			# Slide horizontally from the side edge (left -> from left, right -> from right); center fades cleanly
			var offset_x := 88.0 if slot == "right" else (-88.0 if slot == "left" else 0.0)
			if offset_x != 0.0:
				var base_left := node.offset_left
				var base_right := node.offset_right
				node.offset_left = base_left + offset_x
				node.offset_right = base_right + offset_x
				tween.tween_property(node, "offset_left", base_left, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				tween.tween_property(node, "offset_right", base_right, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tween.tween_property(node, "modulate:a", 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_:
			tween.tween_property(node, "modulate:a", 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

static func animate_character_exit(node: Control, anim_type: String = "fade_out", slot: String = "center", duration: float = 0.24) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node.has_meta("alpha_tween"):
		var old_tw: Variant = node.get_meta("alpha_tween")
		if old_tw is Tween and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()
	var tween := node.create_tween().set_parallel(true)
	node.set_meta("alpha_tween", tween)
	match anim_type:
		"slide_out":
			# Slide horizontally outward by slot side (never upward); center fades cleanly
			var offset_x := 88.0 if slot == "right" else (-88.0 if slot == "left" else 0.0)
			if offset_x != 0.0:
				tween.tween_property(node, "offset_left", node.offset_left + offset_x, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
				tween.tween_property(node, "offset_right", node.offset_right + offset_x, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			tween.tween_property(node, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_:
			tween.tween_property(node, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(node.queue_free)

static func animate_expression_transition(node: Control) -> void:
	if node == null or not is_instance_valid(node):
		return
	node.pivot_offset = Vector2(node.size.x * 0.5, node.size.y)
	var tween := node.create_tween()
	tween.tween_property(node, "scale", Vector2(1.02, 1.02), 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", Vector2.ONE, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

static func set_speaker_emphasis(node: Control, is_speaking: bool) -> void:
	if node == null or not is_instance_valid(node):
		return
	# Use self_modulate (RGB only, alpha always 1.0) so it NEVER fights enter/exit modulate:a tweens!
	if node.has_meta("emphasis_tween"):
		var old_tw: Variant = node.get_meta("emphasis_tween")
		if old_tw is Tween and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()
	var target_tint := Color(1.0, 1.0, 1.0, 1.0) if is_speaking else Color(0.76, 0.78, 0.84, 1.0)
	var tween := node.create_tween()
	node.set_meta("emphasis_tween", tween)
	tween.tween_property(node, "self_modulate", target_tint, 0.16).set_trans(Tween.TRANS_SINE)

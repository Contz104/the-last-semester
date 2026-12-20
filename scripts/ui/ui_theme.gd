extends RefCounted

## Phase 16 — Official Pixel Art Visual Identity Theme ("The Last Semester" / Starless Studio).
## Centralized design system: exact Phase 16 palette, crisp 9-slice pixel-art StyleBoxTextures,
## SIL OFL typography (Pixelify Sans for UI headers/buttons + Noto Sans for dialogue readability).

# Official Phase 16 Colour Palette
const COLOR_NAVY_DEEP := Color("#101827")      # Deep Navy — Panels & overlays
const COLOR_NAVY_PANEL := Color("#172238")     # Dark Navy — Main backgrounds
const COLOR_NAVY_CARD := Color("#1F2D49")      # Lifted Navy — Cards & controls
const COLOR_NAVY_HOVER := Color("#2B3F64")     # Highlighted Navy — Hover state
const COLOR_CREAM := Color("#F3E9D2")          # Warm Cream — Dialogue & text
const COLOR_CREAM_MUTED := Color("#C9C0B0")    # Warm soft cream — Subtitles
const COLOR_ACCENT := Color("#D6B66D")         # Muted Gold — Highlights & accents
const COLOR_SOFT_BLUE := Color("#829CB8")      # Soft Blue — Campus & secondary accents
const COLOR_ROSE := Color("#C88F98")           # Muted Rose — Romance & emotional accents
const COLOR_SOFT_GREY := Color("#B5B5B5")      # Soft Grey — Metadata & secondary text
const COLOR_BORDER := Color("#829CB8")

const BODY_FONT_PATHS := [
	"res://assets/ui/fonts/NotoSans.ttf",
	"res://assets/fonts/body_regular.ttf",
	"res://assets/fonts/body_regular.otf",
]

const PIXEL_FONT_PATHS := [
	"res://assets/ui/fonts/PixelifySans.ttf",
	"res://assets/fonts/default_title_font.tres",
]

static var _cached_body_font: Font = null
static var _cached_pixel_font: Font = null
static var _cached_theme: Theme = null

static func get_body_font() -> Font:
	if _cached_body_font != null:
		return _cached_body_font
	for path in BODY_FONT_PATHS:
		if ResourceLoader.exists(path):
			var loaded := load(path) as Font
			if loaded != null:
				_cached_body_font = loaded
				return _cached_body_font
	var sys_font := SystemFont.new()
	sys_font.font_names = PackedStringArray(["Segoe UI", "Roboto", "Noto Sans", "Arial", "Sans-Serif"])
	sys_font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	sys_font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
	_cached_body_font = sys_font
	return _cached_body_font

static func get_pixel_font() -> Font:
	if _cached_pixel_font != null:
		return _cached_pixel_font
	for path in PIXEL_FONT_PATHS:
		if ResourceLoader.exists(path):
			var loaded := load(path) as Font
			if loaded != null:
				_cached_pixel_font = loaded
				return _cached_pixel_font
	_cached_pixel_font = get_body_font()
	return _cached_pixel_font

static func make_9slice(tex_path: String, margin: float = 18.0, pad_h: float = 18.0, pad_v: float = 14.0) -> StyleBox:
	if ResourceLoader.exists(tex_path):
		var tex := load(tex_path) as Texture2D
		if tex != null:
			var sb := StyleBoxTexture.new()
			sb.texture = tex
			sb.texture_margin_left = margin
			sb.texture_margin_right = margin
			sb.texture_margin_top = margin
			sb.texture_margin_bottom = margin
			sb.content_margin_left = pad_h
			sb.content_margin_right = pad_h
			sb.content_margin_top = pad_v
			sb.content_margin_bottom = pad_v
			sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
			sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
			return sb
	var fb := StyleBoxFlat.new()
	fb.bg_color = COLOR_NAVY_DEEP
	fb.border_color = COLOR_SOFT_BLUE
	fb.set_border_width_all(3)
	fb.content_margin_left = pad_h
	fb.content_margin_right = pad_h
	fb.content_margin_top = pad_v
	fb.content_margin_bottom = pad_v
	return fb

static func create_theme() -> Theme:
	if _cached_theme != null:
		return _cached_theme

	var theme := Theme.new()
	var body_font := get_body_font()
	var pixel_font := get_pixel_font()

	theme.default_font = body_font
	theme.default_font_size = 22

	# Panels (Window frame with crisp pixel corners & gold filigree)
	var panel_sb := make_9slice("res://assets/ui/panels/panel_window.png", 18.0, 22.0, 18.0)
	theme.set_stylebox("panel", "PanelContainer", panel_sb)

	# Pixel Buttons (Pixelify Sans display lettering + 9-slice pixel bevel states)
	var btn_normal := make_9slice("res://assets/ui/buttons/btn_normal.png", 15.0, 22.0, 12.0)
	var btn_hover := make_9slice("res://assets/ui/buttons/btn_hover.png", 15.0, 22.0, 12.0)
	var btn_pressed := make_9slice("res://assets/ui/buttons/btn_pressed.png", 15.0, 22.0, 12.0)
	var btn_disabled := make_9slice("res://assets/ui/buttons/btn_disabled.png", 15.0, 22.0, 12.0)

	theme.set_stylebox("normal", "Button", btn_normal)
	theme.set_stylebox("hover", "Button", btn_hover)
	theme.set_stylebox("focus", "Button", btn_hover)
	theme.set_stylebox("pressed", "Button", btn_pressed)
	theme.set_stylebox("disabled", "Button", btn_disabled)

	theme.set_font("font", "Button", pixel_font)
	theme.set_font_size("font_size", "Button", 22)
	theme.set_color("font_color", "Button", COLOR_CREAM)
	theme.set_color("font_hover_color", "Button", Color("#FFF8E8"))
	theme.set_color("font_focus_color", "Button", Color("#FFF8E8"))
	theme.set_color("font_pressed_color", "Button", COLOR_ACCENT)
	theme.set_color("font_disabled_color", "Button", Color("#64728C"))

	# CheckButton (Pixel Toggles)
	var check_empty := StyleBoxEmpty.new()
	theme.set_stylebox("normal", "CheckButton", check_empty)
	theme.set_stylebox("hover", "CheckButton", check_empty)
	theme.set_stylebox("pressed", "CheckButton", check_empty)
	theme.set_stylebox("focus", "CheckButton", check_empty)
	if ResourceLoader.exists("res://assets/ui/pixel/toggle_on.png"):
		theme.set_icon("checked", "CheckButton", load("res://assets/ui/pixel/toggle_on.png"))
		theme.set_icon("checked_disabled", "CheckButton", load("res://assets/ui/pixel/toggle_on.png"))
	if ResourceLoader.exists("res://assets/ui/pixel/toggle_off.png"):
		theme.set_icon("unchecked", "CheckButton", load("res://assets/ui/pixel/toggle_off.png"))
		theme.set_icon("unchecked_disabled", "CheckButton", load("res://assets/ui/pixel/toggle_off.png"))

	# HSlider (Pixel Track, Gold Fill, Diamond Grabber)
	theme.set_stylebox("slider", "HSlider", make_9slice("res://assets/ui/pixel/slider_track.png", 6.0, 6.0, 6.0))
	theme.set_stylebox("grabber_area", "HSlider", make_9slice("res://assets/ui/pixel/slider_fill.png", 6.0, 6.0, 6.0))
	theme.set_stylebox("grabber_area_highlight", "HSlider", make_9slice("res://assets/ui/pixel/slider_fill.png", 6.0, 6.0, 6.0))
	if ResourceLoader.exists("res://assets/ui/pixel/slider_grabber.png"):
		theme.set_icon("grabber", "HSlider", load("res://assets/ui/pixel/slider_grabber.png"))
		theme.set_icon("grabber_disabled", "HSlider", load("res://assets/ui/pixel/slider_grabber.png"))
	if ResourceLoader.exists("res://assets/ui/pixel/slider_grabber_hover.png"):
		theme.set_icon("grabber_highlight", "HSlider", load("res://assets/ui/pixel/slider_grabber_hover.png"))

	# ProgressBar (Pixel Progress Bar)
	theme.set_stylebox("background", "ProgressBar", make_9slice("res://assets/ui/pixel/progress_bg.png", 9.0, 4.0, 4.0))
	theme.set_stylebox("fill", "ProgressBar", make_9slice("res://assets/ui/pixel/progress_fill.png", 6.0, 2.0, 2.0))

	# VScrollBar (Crisp Pixel Scrollbar)
	theme.set_stylebox("scroll", "VScrollBar", make_9slice("res://assets/ui/pixel/scroll_track.png", 6.0, 4.0, 4.0))
	theme.set_stylebox("grabber", "VScrollBar", make_9slice("res://assets/ui/pixel/scroll_grabber.png", 6.0, 4.0, 4.0))
	theme.set_stylebox("grabber_highlight", "VScrollBar", make_9slice("res://assets/ui/pixel/scroll_grabber_hover.png", 6.0, 4.0, 4.0))
	theme.set_stylebox("grabber_pressed", "VScrollBar", make_9slice("res://assets/ui/pixel/scroll_grabber_hover.png", 6.0, 4.0, 4.0))

	# LineEdit (Pixel Input Frame)
	theme.set_stylebox("normal", "LineEdit", make_9slice("res://assets/ui/pixel/input_normal.png", 12.0, 16.0, 10.0))
	theme.set_stylebox("focus", "LineEdit", make_9slice("res://assets/ui/pixel/input_focus.png", 12.0, 16.0, 10.0))
	theme.set_color("font_color", "LineEdit", COLOR_CREAM)
	theme.set_color("caret_color", "LineEdit", COLOR_ACCENT)
	theme.set_color("selection_color", "LineEdit", Color(COLOR_ACCENT.r, COLOR_ACCENT.g, COLOR_ACCENT.b, 0.35))

	# HSeparator (Crisp Gold-Blue Pixel Divider Line)
	var sep_sb := StyleBoxFlat.new()
	sep_sb.bg_color = Color(COLOR_ACCENT.r, COLOR_ACCENT.g, COLOR_ACCENT.b, 0.55)
	sep_sb.content_margin_top = 2
	sep_sb.content_margin_bottom = 2
	theme.set_stylebox("separator", "HSeparator", sep_sb)

	# Labels & RichTextLabel (Readable Noto Sans body + warm cream)
	theme.set_color("font_color", "Label", COLOR_CREAM)
	theme.set_color("default_color", "RichTextLabel", COLOR_CREAM)

	# ConfirmationDialog / Window
	theme.set_stylebox("panel", "AcceptDialog", panel_sb)
	theme.set_color("title_color", "Window", COLOR_ACCENT)
	theme.set_font("title_font", "Window", pixel_font)

	# OptionButton (Pixel Frame + Crisp Pixel Gold Arrow)
	var opt_normal := make_9slice("res://assets/ui/buttons/btn_normal.png", 15.0, 18.0, 10.0)
	var opt_hover := make_9slice("res://assets/ui/buttons/btn_hover.png", 15.0, 18.0, 10.0)
	var opt_pressed := make_9slice("res://assets/ui/buttons/btn_pressed.png", 15.0, 18.0, 10.0)
	var opt_disabled := make_9slice("res://assets/ui/buttons/btn_disabled.png", 15.0, 18.0, 10.0)
	theme.set_stylebox("normal", "OptionButton", opt_normal)
	theme.set_stylebox("hover", "OptionButton", opt_hover)
	theme.set_stylebox("focus", "OptionButton", opt_hover)
	theme.set_stylebox("pressed", "OptionButton", opt_pressed)
	theme.set_stylebox("disabled", "OptionButton", opt_disabled)
	theme.set_font("font", "OptionButton", body_font)
	theme.set_font_size("font_size", "OptionButton", 20)
	theme.set_color("font_color", "OptionButton", COLOR_CREAM)
	theme.set_color("font_hover_color", "OptionButton", Color("#FFF8E8"))
	theme.set_color("font_focus_color", "OptionButton", Color("#FFF8E8"))
	theme.set_color("font_pressed_color", "OptionButton", COLOR_ACCENT)
	theme.set_constant("arrow_margin", "OptionButton", 14)
	theme.set_icon("arrow", "OptionButton", _make_pixel_arrow_icon())

	# PopupMenu (Cohesive Pixel-Art Dark Navy + Muted Gold Dropdown List)
	var popup_panel := make_9slice("res://assets/ui/panels/panel_window.png", 18.0, 10.0, 10.0)
	var popup_hover := StyleBoxFlat.new()
	popup_hover.bg_color = Color("#243656")
	popup_hover.border_color = COLOR_ACCENT
	popup_hover.set_border_width_all(2)
	popup_hover.set_corner_radius_all(0)
	popup_hover.content_margin_left = 10
	popup_hover.content_margin_right = 12
	popup_hover.content_margin_top = 6
	popup_hover.content_margin_bottom = 6

	theme.set_stylebox("panel", "PopupMenu", popup_panel)
	theme.set_stylebox("hover", "PopupMenu", popup_hover)
	theme.set_stylebox("separator", "PopupMenu", sep_sb)
	theme.set_font("font", "PopupMenu", body_font)
	theme.set_font_size("font_size", "PopupMenu", 20)
	theme.set_color("font_color", "PopupMenu", COLOR_CREAM)
	theme.set_color("font_hover_color", "PopupMenu", Color("#FFF8E8"))
	theme.set_color("font_disabled_color", "PopupMenu", Color("#64728C"))
	theme.set_color("font_accelerator_color", "PopupMenu", COLOR_ACCENT)
	theme.set_constant("v_separation", "PopupMenu", 10)
	theme.set_constant("h_separation", "PopupMenu", 10)
	theme.set_constant("item_start_padding", "PopupMenu", 8)
	theme.set_constant("item_end_padding", "PopupMenu", 12)
	theme.set_icon("radio_checked", "PopupMenu", _make_pixel_radio_icon(true))
	theme.set_icon("radio_unchecked", "PopupMenu", _make_pixel_radio_icon(false))
	theme.set_icon("checked", "PopupMenu", _make_pixel_radio_icon(true))
	theme.set_icon("unchecked", "PopupMenu", _make_pixel_radio_icon(false))

	_cached_theme = theme
	return _cached_theme

static func _make_pixel_arrow_icon() -> Texture2D:
	# 14x10 crisp pixel-art gold downward triangle (2x2 pixel blocks)
	var img := Image.create(14, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var gold := COLOR_ACCENT
	var hi := Color("#F5DF9D")
	var rows := [
		[0, 14],
		[0, 14],
		[2, 12],
		[2, 12],
		[4, 10],
		[4, 10],
		[6, 8],
		[6, 8],
	]
	for y in range(rows.size()):
		var x0: int = rows[y][0]
		var x1: int = rows[y][1]
		for x in range(x0, x1):
			img.set_pixel(x, y + 1, hi if y < 2 else gold)
	return ImageTexture.create_from_image(img)

static func _make_pixel_radio_icon(checked: bool) -> Texture2D:
	# 16x16 crisp pixel-art diamond radio indicator (Muted Gold when checked, Soft Navy-Blue when unchecked)
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var border_col := COLOR_ACCENT if checked else COLOR_SOFT_BLUE
	var fill_col := Color("#F5DF9D") if checked else COLOR_NAVY_DEEP
	var core_col := COLOR_ACCENT if checked else COLOR_NAVY_DEEP
	# 8x8 pixel grid scaled 2x2 -> 16x16 crisp pixel diamond
	for gy in range(8):
		for gx in range(8):
			var dist := absf(float(gx) - 3.5) + absf(float(gy) - 3.5)
			var col := Color(0, 0, 0, 0)
			if dist <= 3.6 and dist >= 2.4:
				col = border_col
			elif dist < 2.4:
				if checked:
					col = fill_col if dist <= 1.2 else core_col
				else:
					col = fill_col
			if col.a > 0.0:
				for py in range(2):
					for px in range(2):
						img.set_pixel(gx * 2 + px, gy * 2 + py, col)
	return ImageTexture.create_from_image(img)

extends Control

## Phase 15 Complete Gallery System ("The Memories We Keep").
## Four unified categories: CG Gallery, Character Gallery, Music Gallery, Memories Gallery.
## Supports Windows PC (mouse & keyboard) and Android (touchscreen, safe-area, responsive layout).

const VNTheme := preload("res://scripts/ui/ui_theme.gd")
const PixelUI := preload("res://scripts/ui/pixel_components.gd")
const DialogueEngine := preload("res://scripts/systems/dialogue_engine.gd")

signal closed

enum Tab { CG = 0, CHARACTERS = 1, MUSIC = 2, MEMORIES = 3 }

var initial_tab: Tab = Tab.CG
var current_tab: Tab = Tab.CG

var _cg_filter: String = "all"
var _memories_filter: String = "all"
var _selected_char_id: String = "aiman"
var _music_tracks: Array[Dictionary] = []
var _selected_track_id: String = ""
var _previous_bgm_id: String = ""
var _gallery_played_music: bool = false

# Full-screen artwork viewer state
var _viewer_items: Array[Dictionary] = []
var _viewer_index: int = 0
var _viewer_tween: Tween = null
var _thumb_cache: Dictionary = {} # path -> downscaled Texture2D for low Android VRAM

@onready var margin_box: MarginContainer = %Margin
@onready var overall_progress_label: Label = %OverallProgressLabel
@onready var close_btn: Button = %CloseButton

@onready var cg_tab_btn: Button = %CgTabBtn
@onready var char_tab_btn: Button = %CharTabBtn
@onready var music_tab_btn: Button = %MusicTabBtn
@onready var memories_tab_btn: Button = %MemoriesTabBtn

@onready var cg_page: VBoxContainer = %CgPage
@onready var cg_filter_bar: HBoxContainer = %CgFilterBar
@onready var cg_count_label: Label = %CgCountLabel
@onready var cg_grid: GridContainer = %CgGrid

@onready var char_page: HBoxContainer = %CharacterPage
@onready var char_list: VBoxContainer = %CharacterList
@onready var char_detail_root: PanelContainer = %CharDetailRoot

@onready var music_page: VBoxContainer = %MusicPage
@onready var now_playing_title: Label = %NowPlayingTitle
@onready var now_playing_sub: Label = %NowPlayingSub
@onready var music_progress_bar: ProgressBar = %MusicProgressBar
@onready var music_time_label: Label = %MusicTimeLabel
@onready var music_prev_btn: Button = %MusicPrevBtn
@onready var music_play_pause_btn: Button = %MusicPlayPauseBtn
@onready var music_stop_btn: Button = %MusicStopBtn
@onready var music_next_btn: Button = %MusicNextBtn
@onready var music_volume_slider: HSlider = %MusicVolumeSlider
@onready var music_volume_value: Label = %MusicVolumeValue
@onready var music_list: VBoxContainer = %MusicList

@onready var memories_page: VBoxContainer = %MemoriesPage
@onready var memories_filter_bar: HBoxContainer = %MemoriesFilterBar
@onready var memories_count_label: Label = %MemoriesCountLabel
@onready var memories_grid: GridContainer = %MemoriesGrid

@onready var viewer_overlay: Control = %ViewerOverlay
@onready var viewer_title_label: Label = %ViewerTitleLabel
@onready var viewer_counter_label: Label = %ViewerCounterLabel
@onready var viewer_close_btn: Button = %ViewerCloseBtn
@onready var viewer_image: TextureRect = %ViewerImage
@onready var viewer_fallback_label: Label = %ViewerFallbackLabel
@onready var viewer_desc_label: Label = %ViewerDescLabel
@onready var viewer_prev_btn: Button = %ViewerPrevBtn
@onready var viewer_next_btn: Button = %ViewerNextBtn

func setup(tab: Tab) -> void:
	initial_tab = tab

func _ready() -> void:
	theme = VNTheme.create_theme()
	var is_touch := PlatformManager.is_touch_layout() if PlatformManager else false
	if PlatformManager:
		PlatformManager.apply_safe_area_to_margin(margin_box, 40 if is_touch else 56, 28 if is_touch else 36, 40 if is_touch else 56, 28 if is_touch else 36)
	PixelUI.apply_window_frame(%MainPanel)
	PixelUI.apply_card_frame(%NowPlayingPanel)
	PixelUI.apply_card_frame(char_detail_root)
	PixelUI.apply_pixel_heading(%Title, 34, VNTheme.COLOR_CREAM)
	PixelUI.apply_pixel_heading(overall_progress_label, 20, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(now_playing_title, 26, VNTheme.COLOR_ACCENT)
	PixelUI.apply_pixel_heading(viewer_title_label, 28, VNTheme.COLOR_ACCENT)
	var ov_lbl := get_node_or_null("Margin/MainPanel/RootVBox/Header/TitleBox/Overline") as Label
	if ov_lbl:
		PixelUI.apply_pixel_heading(ov_lbl, 16, VNTheme.COLOR_SOFT_BLUE)
	_apply_mobile_sizing(is_touch)
	_configure_all_touch_scrolls()

	_previous_bgm_id = AudioManager.get_current_bgm() if AudioManager else "main_menu"

	close_btn.pressed.connect(_on_close_pressed)
	cg_tab_btn.pressed.connect(func(): switch_tab(Tab.CG))
	char_tab_btn.pressed.connect(func(): switch_tab(Tab.CHARACTERS))
	music_tab_btn.pressed.connect(func(): switch_tab(Tab.MUSIC))
	memories_tab_btn.pressed.connect(func(): switch_tab(Tab.MEMORIES))

	music_prev_btn.pressed.connect(_on_music_prev)
	music_play_pause_btn.pressed.connect(_on_music_play_pause)
	music_stop_btn.pressed.connect(_on_music_stop)
	music_next_btn.pressed.connect(_on_music_next)
	music_volume_slider.value_changed.connect(_on_music_volume_changed)

	viewer_close_btn.pressed.connect(close_viewer)
	viewer_prev_btn.pressed.connect(viewer_prev)
	viewer_next_btn.pressed.connect(viewer_next)

	if AudioManager:
		music_volume_slider.set_value_no_signal(AudioManager.music_volume)
		music_volume_value.text = "%d%%" % int(round(AudioManager.music_volume * 100.0))

	if GalleryManager:
		GalleryManager.unlock_updated.connect(_refresh_all)
	if LocalizationManager:
		LocalizationManager.ui_language_changed.connect(_on_ui_language_changed)

	_apply_localization()
	switch_tab(initial_tab, false)

	# Smooth entrance fade
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _exit_tree() -> void:
	if viewer_image:
		viewer_image.texture = null
	_thumb_cache.clear()
	_restore_menu_bgm_if_needed()

func _process(_delta: float) -> void:
	if music_page and music_page.visible and AudioManager:
		_update_music_progress_ui()

func _unhandled_input(event: InputEvent) -> void:
	if viewer_overlay and viewer_overlay.visible:
		if event.is_action_pressed("cancel") or event.is_action_pressed("open_menu"):
			close_viewer()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("ui_left"):
			viewer_prev()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("ui_right"):
			viewer_next()
			get_viewport().set_input_as_handled()
			return

func handle_back() -> bool:
	if viewer_overlay and viewer_overlay.visible:
		close_viewer()
		return true
	_on_close_pressed()
	return true

func switch_tab(tab: Tab, play_sfx: bool = true) -> void:
	if play_sfx and AudioManager:
		AudioManager.play_sfx("button_click")
	current_tab = tab
	cg_page.visible = (tab == Tab.CG)
	char_page.visible = (tab == Tab.CHARACTERS)
	music_page.visible = (tab == Tab.MUSIC)
	memories_page.visible = (tab == Tab.MEMORIES)

	cg_tab_btn.button_pressed = (tab == Tab.CG)
	char_tab_btn.button_pressed = (tab == Tab.CHARACTERS)
	music_tab_btn.button_pressed = (tab == Tab.MUSIC)
	memories_tab_btn.button_pressed = (tab == Tab.MEMORIES)

	# Release heavy off-screen card grids on hidden tabs to keep Android VRAM low
	if tab != Tab.CG and cg_grid:
		_clear_children(cg_grid)
	if tab != Tab.MEMORIES and memories_grid:
		_clear_children(memories_grid)

	match tab:
		Tab.CG:
			_populate_cgs()
		Tab.CHARACTERS:
			_populate_characters()
		Tab.MUSIC:
			_populate_music()
		Tab.MEMORIES:
			_populate_memories()

func _tr_u(key: String, fb: String, args: Dictionary = {}) -> String:
	return LocalizationManager.tr_ui(key, fb, args) if LocalizationManager else fb

func _is_touch() -> bool:
	return PlatformManager.is_touch_layout() if PlatformManager else false

func _apply_mobile_sizing(is_touch: bool) -> void:
	if not is_touch:
		return
	PixelUI.apply_touch_button_size(close_btn, 240.0, 68.0, 24, 22.0)
	for tab_btn in [cg_tab_btn, char_tab_btn, music_tab_btn, memories_tab_btn]:
		PixelUI.apply_touch_button_size(tab_btn, 0.0, 68.0, 23, 18.0)
	cg_grid.columns = 2
	var char_list_scroll := get_node_or_null("Margin/MainPanel/RootVBox/ContentStack/CharacterPage/CharListScroll") as ScrollContainer
	if char_list_scroll != null:
		char_list_scroll.custom_minimum_size.x = 380.0
	for mbtn in [music_prev_btn, music_play_pause_btn, music_stop_btn, music_next_btn]:
		PixelUI.apply_touch_button_size(mbtn, 148.0, 64.0, 22, 18.0)
	music_volume_slider.custom_minimum_size = Vector2(220.0, 48.0)
	PixelUI.apply_touch_button_size(viewer_close_btn, 180.0, 66.0, 23, 20.0)
	PixelUI.apply_touch_button_size(viewer_prev_btn, 190.0, 68.0, 24, 20.0)
	PixelUI.apply_touch_button_size(viewer_next_btn, 190.0, 68.0, 24, 20.0)

func _configure_all_touch_scrolls() -> void:
	var is_touch := _is_touch()
	for spath in [
		"Margin/MainPanel/RootVBox/ContentStack/CgPage/CgScroll",
		"Margin/MainPanel/RootVBox/ContentStack/CharacterPage/CharListScroll",
		"Margin/MainPanel/RootVBox/ContentStack/CharacterPage/CharDetailScroll",
		"Margin/MainPanel/RootVBox/ContentStack/MusicPage/MusicScroll",
		"Margin/MainPanel/RootVBox/ContentStack/MemoriesPage/MemoriesScroll",
	]:
		var sc := get_node_or_null(spath) as ScrollContainer
		if sc != null:
			PixelUI.configure_touch_scroll(sc, false, is_touch)

func _on_ui_language_changed(_lang: String) -> void:
	_apply_localization()

func _apply_localization() -> void:
	var ov_lbl := get_node_or_null("Margin/MainPanel/RootVBox/Header/TitleBox/Overline") as Label
	if ov_lbl:
		ov_lbl.text = _tr_u("gallery.overline", "THE LAST SEMESTER — EXTRA COLLECTION")
	var t_lbl := get_node_or_null("%Title") as Label
	if t_lbl:
		t_lbl.text = _tr_u("gallery.title", "The Memories We Keep")
	close_btn.text = _tr_u("gallery.back", "Back to Menu")
	music_prev_btn.text = _tr_u("gallery.music_prev", "Previous")
	music_stop_btn.text = _tr_u("gallery.music_stop", "Stop")
	music_next_btn.text = _tr_u("gallery.music_next", "Next")
	var vol_lbl := get_node_or_null("Margin/MainPanel/RootVBox/ContentStack/MusicPage/NowPlayingPanel/NowPlayingVBox/ControlsRow/VolLabel") as Label
	if vol_lbl:
		vol_lbl.text = _tr_u("gallery.music_volume", "Volume:")
	viewer_close_btn.text = _tr_u("gallery.viewer_close", "Close")
	viewer_prev_btn.text = _tr_u("gallery.viewer_prev", "Previous")
	viewer_next_btn.text = _tr_u("gallery.viewer_next", "Next")
	viewer_fallback_label.text = _tr_u("gallery.viewer_fallback", "Artwork image not yet available.")
	_build_cg_filters()
	_build_memories_filters()
	_refresh_all()

func _refresh_all() -> void:
	_update_header_progress()
	match current_tab:
		Tab.CG:
			_populate_cgs()
		Tab.CHARACTERS:
			_populate_characters()
		Tab.MUSIC:
			_populate_music()
		Tab.MEMORIES:
			_populate_memories()

func _update_header_progress() -> void:
	if not GalleryManager:
		return
	var cg_p := GalleryManager.get_cg_progress()
	var ch_p := GalleryManager.get_character_progress()
	var mu_p := GalleryManager.get_music_progress()
	var me_p := GalleryManager.get_memories_progress()
	var ov := GalleryManager.get_overall_progress()

	cg_tab_btn.text = _tr_u("gallery.tab_cg", "CG Gallery ({unlocked}/{total})", cg_p)
	char_tab_btn.text = _tr_u("gallery.tab_characters", "Characters ({unlocked}/{total})", ch_p)
	music_tab_btn.text = _tr_u("gallery.tab_music", "Music Gallery ({unlocked}/{total})", mu_p)
	memories_tab_btn.text = _tr_u("gallery.tab_memories", "Memories ({unlocked}/{total})", me_p)

	var pct := 0
	if int(ov["total"]) > 0:
		pct = int(round((float(ov["unlocked"]) / float(ov["total"])) * 100.0))
	overall_progress_label.text = _tr_u("gallery.collection", "Collection: {unlocked} / {total} ({pct}%)", {
		"unlocked": int(ov["unlocked"]), "total": int(ov["total"]), "pct": pct
	})
	overall_progress_label.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT)

# ==========================================================
# 1. CG GALLERY
# ==========================================================

func _build_cg_filters() -> void:
	_clear_children(cg_filter_bar)
	var cats: Array[Dictionary] = GalleryManager.cg_categories if GalleryManager and not GalleryManager.cg_categories.is_empty() else [
		{"id": "all", "label": "All"},
		{"id": "prologue", "label": "Prologue"},
		{"id": "common", "label": "Common Route"},
		{"id": "aisyah", "label": "Aisyah"},
		{"id": "nadia", "label": "Nadia"},
		{"id": "farah", "label": "Farah"},
		{"id": "sofia", "label": "Sofia"},
	]
	for cat in cats:
		var cid := str(cat.get("id", "all"))
		var en_lbl := str(cat.get("label", cid.capitalize()))
		var btn := Button.new()
		btn.text = LocalizationManager.tr_catalog("cg_categories", cid, "label", en_lbl) if LocalizationManager else en_lbl
		var is_touch := _is_touch()
		btn.custom_minimum_size = Vector2(132.0 if is_touch else 118.0, 56.0 if is_touch else 44.0)
		if is_touch:
			btn.add_theme_font_size_override("font_size", 21)
		btn.toggle_mode = true
		btn.button_pressed = (cid == _cg_filter)
		btn.pressed.connect(func():
			if AudioManager:
				AudioManager.play_sfx("button_click")
			_cg_filter = cid
			_sync_filter_buttons(cg_filter_bar, cid)
			_populate_cgs()
		)
		btn.set_meta("filter_id", cid)
		cg_filter_bar.add_child(btn)

func _populate_cgs() -> void:
	if not cg_grid or not GalleryManager:
		return
	_clear_children(cg_grid)

	var items := GalleryManager.get_all_cgs_for_gallery(_cg_filter)
	var prog := GalleryManager.get_cg_progress(_cg_filter)
	cg_count_label.text = _tr_u("gallery.unlocked_count", "{unlocked} / {total} Unlocked", prog)
	cg_count_label.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)

	if items.is_empty():
		var empty_panel := PanelContainer.new()
		empty_panel.custom_minimum_size = Vector2(640, 140)
		var empty_lbl := Label.new()
		empty_lbl.text = _tr_u("gallery.cg_empty", "No standalone event CG illustrations exist in this category yet.")
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)
		empty_panel.add_child(empty_lbl)
		cg_grid.add_child(empty_panel)
		return

	var unlocked_list: Array[Dictionary] = []
	for it in items:
		if bool(it.get("unlocked", false)):
			unlocked_list.append(it)

	for it in items:
		var unlocked := bool(it.get("unlocked", false))
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(440, 326)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		PixelUI.apply_card_frame(card)
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 8)
		card.add_child(vbox)

		var thumb_frame := PanelContainer.new()
		thumb_frame.custom_minimum_size = Vector2(0, 210)
		var thumb_style := StyleBoxFlat.new()
		thumb_style.bg_color = Color(0.05, 0.08, 0.14, 1.0)
		thumb_style.border_color = VNTheme.COLOR_ACCENT if unlocked else Color("#33415C")
		thumb_style.set_border_width_all(1)
		thumb_style.set_corner_radius_all(6)
		thumb_frame.add_theme_stylebox_override("panel", thumb_style)
		vbox.add_child(thumb_frame)

		if unlocked:
			var tex := _load_thumbnail_texture(str(it.get("path", "")))
			if tex != null:
				var rect := TextureRect.new()
				rect.texture = tex
				rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				rect.set_anchors_preset(Control.PRESET_FULL_RECT)
				thumb_frame.add_child(rect)
			else:
				var miss_lbl := Label.new()
				miss_lbl.text = _tr_u("gallery.cg_pending", "Illustration Pending")
				miss_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				miss_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				miss_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)
				thumb_frame.add_child(miss_lbl)
		else:
			var lock_box := VBoxContainer.new()
			lock_box.alignment = BoxContainer.ALIGNMENT_CENTER
			lock_box.add_theme_constant_override("separation", 8)
			var lock_ico := PixelUI.create_pixel_icon(PixelUI.TEX_ICON_LOCK, Vector2(42, 48))
			lock_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			lock_box.add_child(lock_ico)
			var lock_lbl := Label.new()
			lock_lbl.text = _tr_u("gallery.cg_locked_badge", "LOCKED CG")
			lock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			PixelUI.apply_pixel_heading(lock_lbl, 20, VNTheme.COLOR_SOFT_BLUE)
			lock_box.add_child(lock_lbl)
			thumb_frame.add_child(lock_box)

		var title_lbl := Label.new()
		title_lbl.text = str(it.get("title", "???"))
		title_lbl.add_theme_font_size_override("font_size", 20)
		title_lbl.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT if unlocked else Color("#7B88A3"))
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(title_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = str(it.get("description", ""))
		desc_lbl.add_theme_font_size_override("font_size", 15)
		desc_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(desc_lbl)

		if unlocked:
			var view_btn := Button.new()
			view_btn.text = _tr_u("gallery.view_fullscreen", "View Full Screen")
			view_btn.custom_minimum_size = Vector2(0, 56.0 if _is_touch() else 44.0)
			if _is_touch():
				view_btn.add_theme_font_size_override("font_size", 22)
			var target_id := str(it.get("id", ""))
			view_btn.pressed.connect(func():
				if AudioManager:
					AudioManager.play_sfx("button_click")
				_open_viewer_with_list(unlocked_list, target_id)
			)
			vbox.add_child(view_btn)

		cg_grid.add_child(card)
	var cg_sc := get_node_or_null("Margin/MainPanel/RootVBox/ContentStack/CgPage/CgScroll") as ScrollContainer
	if cg_sc != null:
		PixelUI.configure_touch_scroll(cg_sc, false, _is_touch())

# ==========================================================
# 2. CHARACTER GALLERY
# ==========================================================

func _populate_characters() -> void:
	if not char_list or not GalleryManager:
		return
	_clear_children(char_list)

	var profiles := GalleryManager.get_all_character_profiles_for_gallery()
	if profiles.is_empty():
		return

	var valid_selection := false
	for p in profiles:
		if str(p.get("id", "")) == _selected_char_id:
			valid_selection = true
			break
	if not valid_selection:
		_selected_char_id = str(profiles[0].get("id", "aiman"))

	var main_header := Label.new()
	main_header.text = _tr_u("gallery.main_characters", "MAIN CHARACTERS")
	main_header.add_theme_font_size_override("font_size", 16)
	main_header.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT)
	char_list.add_child(main_header)

	for p in profiles:
		if str(p.get("category", "")) == "main":
			char_list.add_child(_create_character_selector_button(p))

	var sup_header := Label.new()
	sup_header.text = _tr_u("gallery.supporting_cast", "SUPPORTING CAST")
	sup_header.add_theme_font_size_override("font_size", 16)
	sup_header.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT)
	char_list.add_child(sup_header)

	for p in profiles:
		if str(p.get("category", "")) != "main":
			char_list.add_child(_create_character_selector_button(p))

	var char_list_sc := get_node_or_null("Margin/MainPanel/RootVBox/ContentStack/CharacterPage/CharListScroll") as ScrollContainer
	if char_list_sc != null:
		PixelUI.configure_touch_scroll(char_list_sc, false, _is_touch())

	_render_character_detail(_selected_char_id)

func _create_character_selector_button(profile: Dictionary) -> Button:
	var cid := str(profile.get("id", ""))
	var unlocked := bool(profile.get("unlocked", false))
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 64.0 if _is_touch() else 54.0)
	if _is_touch():
		btn.add_theme_font_size_override("font_size", 22)
	btn.toggle_mode = true
	btn.button_pressed = (cid == _selected_char_id)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.text = ("  %s (%s)" % [str(profile.get("name", cid)), str(profile.get("role", ""))]) if unlocked else _tr_u("gallery.char_locked_btn", "  ??? ({role} — Locked)", {"role": str(profile.get("role", ""))})
	btn.pressed.connect(func():
		if AudioManager:
			AudioManager.play_sfx("button_click")
		_selected_char_id = cid
		_populate_characters()
	)
	return btn

func _render_character_detail(char_id: String) -> void:
	_clear_children(char_detail_root)
	var profile := GalleryManager.get_character_profile_display(char_id)
	if profile.is_empty():
		return

	var unlocked := bool(profile.get("unlocked", false))
	var root_hbox := HBoxContainer.new()
	root_hbox.add_theme_constant_override("separation", 24)
	char_detail_root.add_child(root_hbox)

	# Portrait frame
	var portrait_panel := PanelContainer.new()
	portrait_panel.custom_minimum_size = Vector2(340, 480)
	var p_style := StyleBoxFlat.new()
	p_style.bg_color = Color(0.055, 0.085, 0.15, 0.9)
	p_style.border_color = VNTheme.COLOR_ACCENT if unlocked else Color("#33415C")
	p_style.set_border_width_all(1)
	p_style.set_corner_radius_all(10)
	portrait_panel.add_theme_stylebox_override("panel", p_style)
	root_hbox.add_child(portrait_panel)

	if unlocked:
		var tex := DialogueEngine.load_character_texture(char_id, "neutral")
		if tex != null:
			var rect := TextureRect.new()
			rect.texture = tex
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			rect.set_anchors_preset(Control.PRESET_FULL_RECT)
			portrait_panel.add_child(rect)
		else:
			var fb := Label.new()
			fb.text = "%s\n(Portrait Unavailable)" % str(profile.get("name", char_id))
			fb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			fb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			fb.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)
			portrait_panel.add_child(fb)
	else:
		var lock_p := Label.new()
		lock_p.text = _tr_u("gallery.char_locked_portrait", "???\nProfile Locked")
		lock_p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lock_p.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lock_p.add_theme_font_size_override("font_size", 22)
		lock_p.add_theme_color_override("font_color", Color("#6B7792"))
		portrait_panel.add_child(lock_p)

	# Info column
	var info_vbox := VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 10)
	root_hbox.add_child(info_vbox)

	var name_lbl := Label.new()
	var title_suffix := (" — %s" % str(profile["title"])) if str(profile.get("title", "")) != "" else ""
	name_lbl.text = "%s%s" % [str(profile.get("name", "???")), title_suffix]
	name_lbl.add_theme_font_size_override("font_size", 30)
	name_lbl.add_theme_color_override("font_color", profile.get("color", VNTheme.COLOR_CREAM))
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(name_lbl)

	var meta_lbl := Label.new()
	meta_lbl.text = _tr_u("gallery.char_meta", "Role: {role}  |  Age: {age}  |  Course / Role: {programme}", {
		"role": str(profile.get("role", "")),
		"age": str(profile.get("age", "?")),
		"programme": str(profile.get("programme", "")),
	})
	meta_lbl.add_theme_font_size_override("font_size", 18)
	meta_lbl.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT)
	meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(meta_lbl)

	var pers_lbl := Label.new()
	pers_lbl.text = _tr_u("gallery.char_personality", "Personality: {personality}", {"personality": str(profile.get("personality", ""))})
	pers_lbl.add_theme_font_size_override("font_size", 18)
	pers_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM)
	pers_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(pers_lbl)

	var bio_lbl := Label.new()
	bio_lbl.text = str(profile.get("description", ""))
	bio_lbl.add_theme_font_size_override("font_size", 18)
	bio_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)
	bio_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(bio_lbl)

	var route_bio := str(profile.get("route_bio", ""))
	if unlocked and route_bio != "":
		var ep_box := PanelContainer.new()
		var ep_lbl := Label.new()
		ep_lbl.text = _tr_u("gallery.char_route_note", "Route Epilogue Note: {note}", {"note": route_bio})
		ep_lbl.add_theme_font_size_override("font_size", 17)
		ep_lbl.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT)
		ep_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ep_box.add_child(ep_lbl)
		info_vbox.add_child(ep_box)

	var exprs: Array = profile.get("unlocked_expressions", [])
	if unlocked and not exprs.is_empty():
		var expr_lbl := Label.new()
		expr_lbl.text = _tr_u("gallery.char_expressions", "Seen Expressions ({count}): {list}", {"count": exprs.size(), "list": ", ".join(exprs)})
		expr_lbl.add_theme_font_size_override("font_size", 16)
		expr_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)
		expr_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_vbox.add_child(expr_lbl)

	# Linked unlocked CG artwork strip
	var char_cgs: Array = profile.get("cgs", [])
	if unlocked and not char_cgs.is_empty():
		var unlocked_cgs: Array[Dictionary] = []
		for cg in char_cgs:
			if bool(cg.get("unlocked", false)):
				unlocked_cgs.append(cg)
		var cg_hdr := Label.new()
		cg_hdr.text = _tr_u("gallery.char_illustrations", "Character Illustrations ({unlocked} / {total} Unlocked)", {"unlocked": unlocked_cgs.size(), "total": char_cgs.size()})
		cg_hdr.add_theme_font_size_override("font_size", 18)
		cg_hdr.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT)
		info_vbox.add_child(cg_hdr)

		if not unlocked_cgs.is_empty():
			var strip := HFlowContainer.new()
			strip.add_theme_constant_override("h_separation", 10)
			strip.add_theme_constant_override("v_separation", 10)
			info_vbox.add_child(strip)
			for cg in unlocked_cgs:
				var btn := Button.new()
				btn.text = str(cg.get("title", "View CG"))
				btn.custom_minimum_size = Vector2(230.0 if _is_touch() else 210.0, 58.0 if _is_touch() else 48.0)
				if _is_touch():
					btn.add_theme_font_size_override("font_size", 22)
				var cid_target := str(cg.get("id", ""))
				btn.pressed.connect(func():
					if AudioManager:
						AudioManager.play_sfx("button_click")
					_open_viewer_with_list(unlocked_cgs, cid_target)
				)
				strip.add_child(btn)
	var detail_sc := get_node_or_null("Margin/MainPanel/RootVBox/ContentStack/CharacterPage/CharDetailScroll") as ScrollContainer
	if detail_sc != null:
		PixelUI.configure_touch_scroll(detail_sc, false, _is_touch())

# ==========================================================
# 3. MUSIC GALLERY (Only displays tracks existing on disk)
# ==========================================================

func _populate_music() -> void:
	if not music_list or not GalleryManager:
		return
	_clear_children(music_list)

	_music_tracks = GalleryManager.get_existing_music_catalog()
	if _music_tracks.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = _tr_u("gallery.music_empty", "No music tracks available yet.")
		music_list.add_child(empty_lbl)
		return

	if _selected_track_id == "":
		_selected_track_id = str(_music_tracks[0].get("id", "main_menu"))

	for i in range(_music_tracks.size()):
		var trk: Dictionary = _music_tracks[i]
		var tid := str(trk.get("id", ""))
		var unlocked := bool(trk.get("unlocked", false))

		var card := PanelContainer.new()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		card.add_child(row)

		var num_lbl := Label.new()
		num_lbl.text = "%02d" % (i + 1)
		num_lbl.custom_minimum_size = Vector2(44, 0)
		num_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		num_lbl.add_theme_font_size_override("font_size", 20)
		num_lbl.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT if unlocked else Color("#6B7792"))
		row.add_child(num_lbl)

		var txt_vbox := VBoxContainer.new()
		txt_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt_vbox.add_theme_constant_override("separation", 2)
		row.add_child(txt_vbox)

		var t_lbl := Label.new()
		t_lbl.text = str(trk.get("title", "???"))
		t_lbl.add_theme_font_size_override("font_size", 20)
		t_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM if unlocked else Color("#6B7792"))
		txt_vbox.add_child(t_lbl)

		var sub_lbl := Label.new()
		sub_lbl.text = "%s  •  %s" % [str(trk.get("category", "")), str(trk.get("associated_with", ""))]
		sub_lbl.add_theme_font_size_override("font_size", 15)
		sub_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)
		txt_vbox.add_child(sub_lbl)

		var play_btn := Button.new()
		play_btn.custom_minimum_size = Vector2(148.0 if _is_touch() else 130.0, 60.0 if _is_touch() else 48.0)
		if _is_touch():
			play_btn.add_theme_font_size_override("font_size", 22)
		var is_playing_this := (AudioManager and AudioManager.get_current_bgm() == tid and AudioManager.is_bgm_playing() and not AudioManager.is_bgm_paused())
		play_btn.text = _tr_u("gallery.music_playing", "Playing") if is_playing_this else (_tr_u("gallery.music_play", "Play") if unlocked else _tr_u("gallery.music_locked", "Locked"))
		play_btn.disabled = not unlocked
		play_btn.pressed.connect(func(): play_gallery_track(tid))
		row.add_child(play_btn)

		music_list.add_child(card)

	var music_sc := get_node_or_null("Margin/MainPanel/RootVBox/ContentStack/MusicPage/MusicScroll") as ScrollContainer
	if music_sc != null:
		PixelUI.configure_touch_scroll(music_sc, false, _is_touch())

	_update_now_playing_header()

func play_gallery_track(track_id: String) -> bool:
	if not GalleryManager or not GalleryManager.is_music_unlocked(track_id):
		return false
	if not AudioManager or not AudioManager.has_bgm_asset(track_id):
		return false
	_selected_track_id = track_id
	_gallery_played_music = true
	AudioManager.pause_bgm(false)
	var ok := AudioManager.play_bgm(track_id, 0.35)
	_populate_music()
	return ok

func _on_music_play_pause() -> void:
	if not AudioManager:
		return
	if AudioManager.is_bgm_playing():
		var next_pause := not AudioManager.is_bgm_paused()
		AudioManager.pause_bgm(next_pause)
		_update_now_playing_header()
		return
	if _selected_track_id != "" and GalleryManager.is_music_unlocked(_selected_track_id):
		play_gallery_track(_selected_track_id)
		return
	for trk in _music_tracks:
		if bool(trk.get("unlocked", false)):
			play_gallery_track(str(trk["id"]))
			return

func _on_music_stop() -> void:
	if AudioManager:
		_gallery_played_music = true
		AudioManager.stop_bgm(0.25)
		_populate_music()

func _on_music_prev() -> void:
	_step_unlocked_track(-1)

func _on_music_next() -> void:
	_step_unlocked_track(1)

func _step_unlocked_track(delta: int) -> void:
	var unlocked_ids: Array[String] = []
	for trk in _music_tracks:
		if bool(trk.get("unlocked", false)):
			unlocked_ids.append(str(trk["id"]))
	if unlocked_ids.is_empty():
		return
	var idx := unlocked_ids.find(_selected_track_id)
	if idx == -1:
		idx = 0
	else:
		idx = (idx + delta + unlocked_ids.size()) % unlocked_ids.size()
	play_gallery_track(unlocked_ids[idx])

func _on_music_volume_changed(val: float) -> void:
	music_volume_value.text = "%d%%" % int(round(val * 100.0))
	if AudioManager:
		AudioManager.set_bgm_volume(val)
	if SaveManager:
		SaveManager.settings["music_volume"] = val
		SaveManager.save_settings()

func _update_now_playing_header() -> void:
	if not GalleryManager:
		return
	var active_id := AudioManager.get_current_bgm() if AudioManager else ""
	var display_id := active_id if active_id != "" else _selected_track_id
	var info := GalleryManager.get_music_track_display(display_id) if display_id != "" else {}
	if not info.is_empty() and bool(info.get("unlocked", false)):
		now_playing_title.text = str(info.get("title", "Music Player"))
		now_playing_sub.text = "%s — %s" % [str(info.get("associated_with", "")), str(info.get("description", ""))]
	else:
		now_playing_title.text = _tr_u("gallery.music_select", "Select an unlocked track to listen")
		now_playing_sub.text = _tr_u("gallery.music_hint", "Tracks unlock automatically as you hear them in the story.")
	now_playing_title.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT)
	now_playing_sub.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)

	if AudioManager and AudioManager.is_bgm_playing():
		music_play_pause_btn.text = _tr_u("gallery.music_resume", "Resume") if AudioManager.is_bgm_paused() else _tr_u("gallery.music_pause", "Pause")
	else:
		music_play_pause_btn.text = _tr_u("gallery.music_play", "Play")

func _update_music_progress_ui() -> void:
	var length := AudioManager.get_bgm_length()
	var pos := AudioManager.get_bgm_playback_position()
	if length > 0.01:
		music_progress_bar.max_value = length
		music_progress_bar.value = clampf(pos, 0.0, length)
		music_time_label.text = "%s / %s" % [_format_mm_ss(pos), _format_mm_ss(length)]
	else:
		music_progress_bar.value = 0.0
		music_time_label.text = "00:00 / 00:00"

func _format_mm_ss(seconds: float) -> String:
	var s := maxi(0, int(seconds))
	@warning_ignore("integer_division")
	var m := s / 60
	return "%02d:%02d" % [m, s % 60]

# ==========================================================
# 4. UNIFIED MEMORIES GALLERY (Story + Farah Photo + Sofia Journal)
# ==========================================================

func _build_memories_filters() -> void:
	_clear_children(memories_filter_bar)
	var filters := [
		{"id": "all", "label": _tr_u("gallery.mem_filter_all", "All Memories")},
		{"id": "story", "label": _tr_u("gallery.mem_filter_story", "Story Moments")},
		{"id": "photo", "label": _tr_u("gallery.mem_filter_photo", "Farah — Photography")},
		{"id": "journal", "label": _tr_u("gallery.mem_filter_journal", "Sofia — Journal")},
	]
	for fl in filters:
		var fid := str(fl["id"])
		var btn := Button.new()
		btn.text = str(fl["label"])
		var is_touch := _is_touch()
		btn.custom_minimum_size = Vector2(180.0 if is_touch else 165.0, 56.0 if is_touch else 44.0)
		if is_touch:
			btn.add_theme_font_size_override("font_size", 21)
		btn.toggle_mode = true
		btn.button_pressed = (fid == _memories_filter)
		btn.set_meta("filter_id", fid)
		btn.pressed.connect(func():
			if AudioManager:
				AudioManager.play_sfx("button_click")
			_memories_filter = fid
			_sync_filter_buttons(memories_filter_bar, fid)
			_populate_memories()
		)
		memories_filter_bar.add_child(btn)

func _populate_memories() -> void:
	if not memories_grid or not GalleryManager:
		return
	_clear_children(memories_grid)

	var items := GalleryManager.get_all_memories_unified(_memories_filter)
	var prog := GalleryManager.get_memories_progress(_memories_filter)
	memories_count_label.text = _tr_u("gallery.unlocked_count", "{unlocked} / {total} Unlocked", prog)
	memories_count_label.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)

	var viewable_memories: Array[Dictionary] = []
	for m in items:
		if bool(m.get("unlocked", false)) and str(m.get("artwork_path", "")) != "":
			viewable_memories.append({
				"id": str(m["id"]),
				"title": str(m["title"]),
				"description": str(m["description"]),
				"path": str(m["artwork_path"]),
			})

	for m in items:
		var unlocked := bool(m.get("unlocked", false))
		var art_path := str(m.get("artwork_path", ""))
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(620, 218)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		PixelUI.apply_card_frame(card)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 16)
		card.add_child(hbox)

		# Left 16:9 thumbnail box
		var thumb := PanelContainer.new()
		thumb.custom_minimum_size = Vector2(240, 148)
		thumb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var t_style := StyleBoxFlat.new()
		t_style.bg_color = Color(0.05, 0.08, 0.14, 1.0)
		t_style.border_color = VNTheme.COLOR_ACCENT if unlocked else Color("#33415C")
		t_style.set_border_width_all(1)
		t_style.set_corner_radius_all(6)
		thumb.add_theme_stylebox_override("panel", t_style)
		hbox.add_child(thumb)

		if unlocked and art_path != "":
			var tex := _load_thumbnail_texture(art_path)
			if tex != null:
				var rect := TextureRect.new()
				rect.texture = tex
				rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				rect.set_anchors_preset(Control.PRESET_FULL_RECT)
				thumb.add_child(rect)
		else:
			var icon_lbl := Label.new()
			icon_lbl.text = str(m.get("category_label", "Memory")) if unlocked else _tr_u("gallery.mem_locked_badge", "LOCKED")
			icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			icon_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			icon_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			icon_lbl.add_theme_font_size_override("font_size", 16)
			icon_lbl.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT if unlocked else Color("#6B7792"))
			thumb.add_child(icon_lbl)

		# Right details
		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 6)
		hbox.add_child(vbox)

		var badge := Label.new()
		var opt_tag := _tr_u("gallery.mem_optional", "  •  Optional") if bool(m.get("optional", false)) else ""
		badge.text = "%s%s" % [str(m.get("category_label", "Memory")).to_upper(), opt_tag]
		badge.add_theme_font_size_override("font_size", 13)
		badge.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT if unlocked else Color("#6B7792"))
		vbox.add_child(badge)

		var title_lbl := Label.new()
		title_lbl.text = str(m.get("title", "???"))
		title_lbl.add_theme_font_size_override("font_size", 20)
		title_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM if unlocked else Color("#7B88A3"))
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(title_lbl)

		var desc_lbl := Label.new()
		desc_lbl.text = str(m.get("description", ""))
		desc_lbl.add_theme_font_size_override("font_size", 15)
		desc_lbl.add_theme_color_override("font_color", VNTheme.COLOR_CREAM_MUTED)
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(desc_lbl)

		if unlocked and art_path != "":
			var view_btn := Button.new()
			view_btn.text = _tr_u("gallery.view_artwork", "View Artwork")
			view_btn.custom_minimum_size = Vector2(190.0 if _is_touch() else 160.0, 56.0 if _is_touch() else 42.0)
			if _is_touch():
				view_btn.add_theme_font_size_override("font_size", 22)
			view_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			var mid_target := str(m["id"])
			view_btn.pressed.connect(func():
				if AudioManager:
					AudioManager.play_sfx("button_click")
				_open_viewer_with_list(viewable_memories, mid_target)
			)
			vbox.add_child(view_btn)

		memories_grid.add_child(card)
	var mem_sc := get_node_or_null("Margin/MainPanel/RootVBox/ContentStack/MemoriesPage/MemoriesScroll") as ScrollContainer
	if mem_sc != null:
		PixelUI.configure_touch_scroll(mem_sc, false, _is_touch())

# ==========================================================
# FULL-SCREEN ARTWORK VIEWER
# ==========================================================

func _open_viewer_with_list(items: Array[Dictionary], target_id: String) -> void:
	if items.is_empty():
		return
	_viewer_items = items
	_viewer_index = 0
	for i in range(items.size()):
		if str(items[i].get("id", "")) == target_id:
			_viewer_index = i
			break
	_render_viewer_slide()
	viewer_overlay.visible = true
	viewer_overlay.modulate.a = 0.0
	if _viewer_tween and _viewer_tween.is_valid():
		_viewer_tween.kill()
	_viewer_tween = create_tween()
	_viewer_tween.tween_property(viewer_overlay, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _render_viewer_slide() -> void:
	if _viewer_items.is_empty():
		return
	var item: Dictionary = _viewer_items[_viewer_index]
	viewer_title_label.text = str(item.get("title", "Artwork"))
	viewer_title_label.add_theme_color_override("font_color", VNTheme.COLOR_ACCENT)
	viewer_desc_label.text = str(item.get("description", ""))
	viewer_desc_label.add_theme_color_override("font_color", VNTheme.COLOR_CREAM)
	viewer_counter_label.text = "%d / %d" % [_viewer_index + 1, _viewer_items.size()]

	var tex := _load_artwork_texture(str(item.get("path", "")))
	if tex != null:
		viewer_image.texture = tex
		viewer_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		viewer_image.visible = true
		viewer_fallback_label.visible = false
	else:
		viewer_image.texture = null
		viewer_image.visible = false
		viewer_fallback_label.visible = true

	var multi := _viewer_items.size() > 1
	viewer_prev_btn.disabled = not multi
	viewer_next_btn.disabled = not multi

func viewer_prev() -> void:
	if _viewer_items.size() <= 1:
		return
	if AudioManager:
		AudioManager.play_sfx("button_click")
	_viewer_index = (_viewer_index - 1 + _viewer_items.size()) % _viewer_items.size()
	_render_viewer_slide()

func viewer_next() -> void:
	if _viewer_items.size() <= 1:
		return
	if AudioManager:
		AudioManager.play_sfx("button_click")
	_viewer_index = (_viewer_index + 1) % _viewer_items.size()
	_render_viewer_slide()

func close_viewer() -> void:
	if not viewer_overlay or not viewer_overlay.visible:
		return
	if AudioManager:
		AudioManager.play_sfx("button_click")
	viewer_overlay.visible = false
	viewer_image.texture = null
	_viewer_items.clear()

# ==========================================================
# UTILITIES & CLOSE
# ==========================================================

func _clear_children(container: Node) -> void:
	for c in container.get_children():
		container.remove_child(c)
		c.queue_free()

func _sync_filter_buttons(bar: HBoxContainer, active_id: String) -> void:
	for child in bar.get_children():
		if child is Button:
			child.button_pressed = (str(child.get_meta("filter_id", "")) == active_id)

func _load_artwork_texture(path: String) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

## Loads a crisp downscaled 480x270 thumbnail texture for Gallery grid cards so 28 unlocked
## 1920x1080 CGs use ~14.5 MB VRAM instead of ~232 MB on Android devices. Full-screen Viewer
## continues to load the untouched 1920x1080 original via _load_artwork_texture().
func _load_thumbnail_texture(path: String, max_w: int = 480, max_h: int = 270) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path):
		return null
	if _thumb_cache.has(path):
		return _thumb_cache[path] as Texture2D
	var full_tex := load(path) as Texture2D
	if full_tex == null:
		return null
	var img := full_tex.get_image()
	if img != null and (img.get_width() > max_w or img.get_height() > max_h):
		var thumb_img := img.duplicate() as Image
		if thumb_img.is_compressed():
			thumb_img.decompress()
		thumb_img.resize(max_w, max_h, Image.INTERPOLATE_BILINEAR)
		var thumb := ImageTexture.create_from_image(thumb_img)
		_thumb_cache[path] = thumb
		return thumb
	_thumb_cache[path] = full_tex
	return full_tex

func _restore_menu_bgm_if_needed() -> void:
	if not _gallery_played_music or not AudioManager:
		return
	_gallery_played_music = false
	AudioManager.pause_bgm(false)
	var restore_id := _previous_bgm_id if _previous_bgm_id != "" else "main_menu"
	if AudioManager.has_bgm_asset(restore_id):
		AudioManager.play_bgm(restore_id, 0.5)
	else:
		AudioManager.stop_bgm(0.3)

func _on_close_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("button_click")
	close_viewer()
	_restore_menu_bgm_if_needed()
	closed.emit()
	queue_free()

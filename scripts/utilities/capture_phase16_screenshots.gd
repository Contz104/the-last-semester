extends SceneTree

## Captures crisp real rendered PNG screenshots of all 5 redesigned Phase 16 screens
## (Main Menu, Dialogue Interface, Gallery, Save & Load, Settings) on Windows Forward Mobile.

const OUT_DOCS := "d:/projectVN/project-vn/docs/screenshots/phase16"
const OUT_ARTIFACT := "C:/Users/dzulw/.gemini/antigravity/brain/8e7b5e54-0772-4fe5-acfb-fe6ab62c15a5"

func _init() -> void:
	call_deferred("_capture_all")

func _save_shot(filename: String) -> void:
	await process_frame
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	if img != null:
		img.save_png("%s/%s" % [OUT_DOCS, filename])
		img.save_png("%s/%s" % [OUT_ARTIFACT, filename])
		print("SHOT_SAVED %s (%dx%d)" % [filename, img.get_width(), img.get_height()])

func _capture_all() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DOCS)
	var sm := root.get_node("StoryManager")
	var dm := root.get_node("DialogueManager")
	var gm := root.get_node("GalleryManager")
	var svm := root.get_node("SaveManager")
	var audio := root.get_node("AudioManager")

	var meta_backup: Dictionary = gm.serialize()
	gm.notifications_enabled = false

	# Seed a few unlocked CGs/characters/memories temporarily so Gallery & Save screens show rich states
	for cid in ["cg_aisyah_02_baking", "cg_nadia_01_lab", "cg_farah_03_food_hunt", "cg_sofia_01_old_building", "cg_sofia_06_empty_page"]:
		gm.unlock_cg(cid, true)
	for ch in ["aisyah", "nadia", "farah", "sofia", "daniel"]:
		gm.unlock_character(ch, "neutral", true)
	gm.unlock_music("campus_day", true)
	gm.unlock_music("sofia", true)
	gm.unlock_story_memory("smem_prologue_arrival", true)
	gm.unlock_photo_memory("mem_farah_01_first_frame", true)
	gm.unlock_journal_memory("jmem_sofia_01_quiet_building", true)

	# 1. Main Menu
	var mm := (load("res://scenes/main_menu/main_menu.tscn") as PackedScene).instantiate()
	root.add_child(mm)
	await create_timer(1.15).timeout
	await _save_shot("phase16_01_main_menu.png")

	# 2. Settings Overlay over Main Menu
	var set_ov := (load("res://scenes/settings/settings_overlay.tscn") as PackedScene).instantiate()
	mm.overlay_root.add_child(set_ov)
	await create_timer(0.3).timeout
	await _save_shot("phase16_05_settings.png")
	set_ov.queue_free()
	await process_frame

	# 3. Gallery Overlay (CG Gallery tab with unlocked + locked cards)
	var gal_ov := (load("res://scenes/gallery/gallery_overlay.tscn") as PackedScene).instantiate()
	gal_ov.setup(gal_ov.Tab.CG)
	mm.overlay_root.add_child(gal_ov)
	await create_timer(0.3).timeout
	await _save_shot("phase16_03_gallery.png")
	gal_ov._on_close_pressed()
	await process_frame

	# 4. Save & Load Overlay (with a rich sample save slot)
	sm.start_new_game("Aiman Hakimi", "prologue_02")
	sm.current_background = "old_academic_building"
	sm.active_stage_characters = {"right": {"id": "sofia", "expression": "neutral"}}
	svm.save_game("slot_1")
	var sl_ov := (load("res://scenes/save_load/save_load_overlay.tscn") as PackedScene).instantiate()
	sl_ov.setup(sl_ov.Mode.LOAD)
	mm.overlay_root.add_child(sl_ov)
	await create_timer(0.3).timeout
	await _save_shot("phase16_04_save_load.png")
	sl_ov.queue_free()
	mm.queue_free()
	await process_frame

	# 5. Dialogue Interface (showing anime background + character sprite + pixel dialogue box & nameplate)
	sm.start_new_game("Aiman Hakimi", "prologue_01")
	root.get_node("AffectionManager").set_affection("sofia", 65)
	sm.load_chapter("sofia_ch1", 0)
	var dlg := (load("res://scenes/dialogue/dialogue_scene.tscn") as PackedScene).instantiate()
	root.add_child(dlg)
	await process_frame
	# Skip title card to reach live character dialogue with Sofia's nameplate + sprite in Old Academic Building
	dlg._dismiss_title_card()
	await create_timer(0.6).timeout
	dm.advance()
	await process_frame
	dm.advance()
	await process_frame
	dlg._finish_reveal()
	await create_timer(0.35).timeout
	await _save_shot("phase16_02_dialogue.png")
	dlg.queue_free()

	# Clean up temporary slot and restore original meta
	svm.delete_save("slot_1")
	gm.notifications_enabled = true
	gm.deserialize(meta_backup)
	svm.save_meta()
	audio.stop_all(0.05)
	quit(0)

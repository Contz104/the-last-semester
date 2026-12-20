extends SceneTree

## Automated Phase 15 Test Suite: CG & Gallery System ("The Memories We Keep").
## Verifies CG Gallery, Character Gallery, Music Gallery, Unified Memories Gallery,
## Queued Unlock Notifications, Full-Screen Viewer, and Permanent Save/Load Persistence.
## Run with: godot --headless --path . --script res://scripts/utilities/test_phase15_gallery_system.gd

const DialogueEngine := preload("res://scripts/systems/dialogue_engine.gd")
const GALLERY_SCENE_PATH := "res://scenes/gallery/gallery_overlay.tscn"

var _passed: int = 0
var _failed: int = 0

func _init() -> void:
	call_deferred("_run_all_tests")

func _assert(condition: bool, test_name: String) -> void:
	if condition:
		_passed += 1
		print("[PASS] %s" % test_name)
	else:
		_failed += 1
		push_error("[FAIL] %s" % test_name)

func _reset_gallery_clean(gm: Node) -> void:
	gm.deserialize({})
	var toast: CanvasLayer = gm.get_toast_layer()
	if toast and toast.has_method("clear_queue"):
		toast.clear_queue()
		toast._shown_history.clear()

func _run_all_tests() -> void:
	var gm := root.get_node("GalleryManager")
	var sm := root.get_node("StoryManager")
	var svm := root.get_node("SaveManager")
	var audio := root.get_node("AudioManager")

	# Backup existing user://meta.json so tests leave player data clean
	var meta_backup: Dictionary = gm.serialize()

	# ==========================================================
	# 1. CG GALLERY TESTS
	# ==========================================================
	_reset_gallery_clean(gm)
	var all_cgs: Array[Dictionary] = gm.get_all_cgs_for_gallery("all")
	_assert(all_cgs.size() == 28, "CG catalog defines all 28 real CG illustrations (2 Prologue + 3 Common + 6 Aisyah + 5 Nadia + 6 Farah + 6 Sofia)")

	var broken_cg_paths: Array[String] = []
	var cg_spoilers := false
	for cg in all_cgs:
		var cid := str(cg["id"])
		var raw: Dictionary = gm.cg_by_id.get(cid, {})
		var path := str(raw.get("path", ""))
		if not ResourceLoader.exists(path) or load(path) == null:
			broken_cg_paths.append(cid)
		var ldesc := str(cg.get("description", "")).to_lower()
		if str(cg.get("title", "")) != "??? (Locked CG)" or ldesc.contains("died") or ldesc.contains("accident") or ldesc.contains("hospital") or ldesc.contains("disappear"):
			cg_spoilers = true
	_assert(broken_cg_paths.is_empty(), "All 28 CG image files exist and load cleanly (missing: %s)" % str(broken_cg_paths))
	_assert(not cg_spoilers, "All locked CG entries are completely spoiler-free")
	_assert(gm.get_all_cgs_for_gallery("prologue").size() == 2 and gm.get_all_cgs_for_gallery("common").size() == 3, "Prologue (2) & Common Route (3) CG filters populate cleanly")

	# Unlock & duplicate prevention + notification count
	var notif_events: Array[Dictionary] = []
	var cb_notif := func(cat, tit, sub): notif_events.append({"category": cat, "title": tit, "subtitle": sub})
	gm.notification_requested.connect(cb_notif)

	_assert(gm.unlock_cg("cg_aisyah_01_library"), "First CG unlock returns true")
	_assert(not gm.unlock_cg("cg_aisyah_01_library"), "Duplicate CG unlock prevented (returns false)")
	_assert(gm.unlocked_cgs.size() == 1 and gm.get_cg_progress()["unlocked"] == 1, "CG progress counter reflects exact non-duplicate count")
	_assert(notif_events.size() == 1 and notif_events[0]["category"] == "New CG Unlocked!", "CG unlock emits single notification")

	# ==========================================================
	# 2. CHARACTER GALLERY TESTS (Reusing StoryManager.characters)
	# ==========================================================
	var profiles: Array[Dictionary] = gm.get_all_character_profiles_for_gallery()
	_assert(profiles.size() == 9, "Character Gallery includes all 9 cast members (5 Main + 4 Supporting)")
	_assert(gm.is_character_unlocked("aiman"), "Protagonist Aiman Hakimi is unlocked by default")
	_assert(not gm.is_character_unlocked("aisyah"), "Heroine Aisyah profile starts locked before meeting her")
	var locked_aisyah: Dictionary = gm.get_character_profile_display("aisyah")
	_assert(str(locked_aisyah["name"]) == "???" and str(locked_aisyah["route_bio"]) == "", "Locked character profile hides identity & spoilers")

	gm.unlock_character("aisyah", "smiling")
	var met_aisyah: Dictionary = gm.get_character_profile_display("aisyah")
	_assert(met_aisyah["unlocked"] and str(met_aisyah["name"]) == "Aisyah" and str(met_aisyah["route_bio"]) == "", "Meeting Aisyah unlocks spoiler-free bio while keeping post-ending route_bio hidden")
	_assert(not str(met_aisyah["description"]).to_lower().contains("medical condition"), "Base Aisyah bio contains no medical tragedy spoiler")

	gm.mark_ending_completed("the_last_promise")
	var cleared_aisyah: Dictionary = gm.get_character_profile_display("aisyah")
	_assert(str(cleared_aisyah["route_bio"]) != "", "Completing Aisyah's ending unlocks her post-ending reflection bio")

	var missing_portraits: Array[String] = []
	for p in profiles:
		if DialogueEngine.load_character_texture(str(p["id"]), "neutral") == null:
			missing_portraits.append(str(p["id"]))
	_assert(missing_portraits.is_empty(), "All 9 character portraits load cleanly (missing: %s)" % str(missing_portraits))
	_assert(DialogueEngine.load_character_texture("nonexistent_char_xyz", "neutral") == null, "Missing character portrait fails safely without crash")

	# ==========================================================
	# 3. MUSIC GALLERY TESTS (Only existing audio files!)
	# ==========================================================
	var existing_tracks: Array[Dictionary] = gm.get_existing_music_catalog()
	_assert(existing_tracks.size() == 9, "Music Gallery exposes ONLY the 9 existing audio tracks on disk (got %d)" % existing_tracks.size())
	var fake_track_found := false
	for t in existing_tracks:
		if not audio.has_bgm_asset(str(t["id"])):
			fake_track_found = true
	_assert(not fake_track_found, "Every Music Gallery track has a verified audio file on disk (no invented tracks)")
	_assert(gm.is_music_unlocked("main_menu") and not gm.is_music_unlocked("sofia"), "Main Menu track unlocked by default; unheard route tracks start locked")
	_assert(audio.play_bgm("sofia", 0.05), "AudioManager plays existing 'sofia' track")
	_assert(gm.is_music_unlocked("sofia"), "Playing BGM via AudioManager unlocks track in Music Gallery")
	_assert(not audio.play_bgm("nonexistent_track_xyz", 0.05), "Missing audio track handled gracefully without crashing")
	audio.stop_all(0.05)

	# ==========================================================
	# 4. UNIFIED MEMORIES GALLERY TESTS (Story + Farah Photo + Sofia Journal)
	# ==========================================================
	var all_mems: Array[Dictionary] = gm.get_all_memories_unified("all")
	var story_mems: Array[Dictionary] = gm.get_all_story_memories_for_gallery()
	var photo_mems: Array[Dictionary] = gm.get_all_photo_memories_for_gallery()
	var journal_mems: Array[Dictionary] = gm.get_all_journal_memories_for_gallery()
	_assert(story_mems.size() == 6 and photo_mems.size() == 8 and journal_mems.size() == 8 and all_mems.size() == 22, "Unified Memories Gallery holds 6 Story + 8 Farah Photo + 8 Sofia Journal = 22 memories")

	# Verify Story Memory auto-unlock via StoryManager.load_chapter
	sm.start_new_game("Aiman Hakimi", "prologue_01")
	_assert(gm.is_story_memory_unlocked("smem_prologue_arrival"), "Loading prologue_01 auto-unlocks Story Memory 'smem_prologue_arrival'")
	sm.load_chapter("common_ch1", 0)
	_assert(gm.is_story_memory_unlocked("smem_common_first_routine"), "Loading common_ch1 auto-unlocks Story Memory 'smem_common_first_routine'")

	# Verify all 6 story memory artworks exist on disk
	var broken_story_art: Array[String] = []
	for k in gm.story_memories_catalog.keys():
		var ap := str(gm.story_memories_catalog[k].get("artwork_path", ""))
		if ap == "" or not ResourceLoader.exists(ap):
			broken_story_art.append(str(k))
	_assert(broken_story_art.is_empty(), "All 6 General Story Memory artworks exist on disk (missing: %s)" % str(broken_story_art))

	# Unlock Farah Photo & Sofia Journal memories
	gm.unlock_photo_memory("mem_farah_01_first_frame")
	gm.unlock_journal_memory("jmem_sofia_01_quiet_building")
	_assert(gm.is_photo_memory_unlocked("mem_farah_01_first_frame") and gm.is_journal_memory_unlocked("jmem_sofia_01_quiet_building"), "Unified Memories Gallery tracks Farah Photography & Sofia Journal unlocks")
	_assert(gm.is_cg_unlocked("cg_farah_01_first_session") and gm.is_cg_unlocked("cg_sofia_01_old_building"), "Unlocking linked Photography & Journal memories also unlocks their CGs without duplication")

	# ==========================================================
	# 5. QUEUED UNLOCK NOTIFICATION SYSTEM TEST
	# ==========================================================
	var toast_layer: CanvasLayer = gm.get_toast_layer()
	_assert(toast_layer != null and toast_layer.get_shown_history().size() >= 1, "UnlockToastLayer receives and tracks unlock notifications cleanly")
	var before_hist: int = toast_layer.get_shown_history().size()
	var before_pend: int = toast_layer.get_pending_count()
	gm.unlock_cg("cg_nadia_01_lab")
	gm.unlock_character("nadia", "confident")
	gm.unlock_story_memory("smem_common_group_assignment")
	_assert((toast_layer.get_shown_history().size() + toast_layer.get_pending_count()) >= (before_hist + before_pend + 3), "Multiple rapid unlocks queue sequentially instead of dropping or overlapping")

	# ==========================================================
	# 6. LIVE GALLERY OVERLAY UI & FULL-SCREEN VIEWER TEST
	# ==========================================================
	var gallery_scene: PackedScene = load(GALLERY_SCENE_PATH) as PackedScene
	var overlay := gallery_scene.instantiate()
	overlay.setup(overlay.Tab.CG)
	root.add_child(overlay)
	await process_frame

	_assert(overlay.cg_grid.get_child_count() == 28, "Gallery UI renders all 28 CG cards in CG Gallery grid")
	# Open fullscreen viewer on unlocked CGs and navigate Next / Prev
	var unlocked_cgs_disp: Array[Dictionary] = []
	for item in gm.get_all_cgs_for_gallery("all"):
		if bool(item.get("unlocked", false)):
			unlocked_cgs_disp.append(item)
	overlay._open_viewer_with_list(unlocked_cgs_disp, str(unlocked_cgs_disp[0]["id"]))
	_assert(overlay.viewer_overlay.visible and overlay.viewer_image.texture != null, "Full-screen CG viewer opens and loads high-res artwork texture")
	var first_idx: int = overlay._viewer_index
	overlay.viewer_next()
	_assert(overlay._viewer_index != first_idx, "Full-screen viewer Next navigation advances slide")
	overlay.viewer_prev()
	_assert(overlay._viewer_index == first_idx, "Full-screen viewer Previous navigation returns to prior slide")
	overlay.close_viewer()
	_assert(not overlay.viewer_overlay.visible and overlay.viewer_image.texture == null, "Closing viewer clears texture reference cleanly")

	# Switch through Characters, Music, and Memories tabs
	overlay.switch_tab(overlay.Tab.CHARACTERS, false)
	_assert(overlay.char_page.visible and overlay.char_list.get_child_count() >= 11, "Character Gallery tab renders Main + Supporting selector and detail panel")

	overlay.switch_tab(overlay.Tab.MUSIC, false)
	_assert(overlay.music_page.visible and overlay.music_list.get_child_count() == 9, "Music Gallery tab renders exact 9 existing audio tracks")
	_assert(overlay.play_gallery_track("sofia"), "Music Gallery plays unlocked track cleanly")
	_assert(not overlay.play_gallery_track("farah"), "Music Gallery blocks playing locked track")
	overlay._on_music_stop()
	_assert(audio.get_current_bgm() == "", "Music Gallery Stop control stops active BGM cleanly")

	overlay.switch_tab(overlay.Tab.MEMORIES, false)
	_assert(overlay.memories_page.visible and overlay.memories_grid.get_child_count() == 22, "Memories Gallery tab renders all 22 unified memories")

	overlay._on_close_pressed()
	await process_frame
	_assert(audio.get_current_bgm() == "" or audio.get_current_bgm() == "main_menu", "Leaving Music Gallery restores normal audio state cleanly")

	# ==========================================================
	# 7. PERSISTENT COLLECTION & OLD-SAVE NON-ERASURE TEST
	# ==========================================================
	# Save early slot BEFORE unlocking Sofia's Ch.6 CG & Farah's ending memory
	svm.save_game("slot_11")
	# Now unlock NEW collectibles AFTER that save
	gm.unlock_cg("cg_sofia_06_empty_page")
	gm.unlock_journal_memory("jmem_sofia_08_final_entry")
	gm.unlock_character("daniel", "happy")
	svm.save_meta()

	# Simulate full game restart by clearing RAM and reloading meta.json
	gm.deserialize({})
	svm.load_meta()
	_assert(
		gm.is_cg_unlocked("cg_sofia_06_empty_page")
		and gm.is_journal_memory_unlocked("jmem_sofia_08_final_entry")
		and gm.is_character_unlocked("daniel")
		and gm.is_story_memory_unlocked("smem_prologue_arrival")
		and gm.is_music_unlocked("sofia"),
		"All unlocked CGs, Characters, Music & Memories survive simulated game restart via user://meta.json"
	)

	# Load the OLDER save (slot_11) and verify it does NOT erase newer unlocks!
	var older_save: Dictionary = svm.load_game("slot_11")
	_assert(sm.apply_loaded_save(older_save), "Older save loads cleanly")
	_assert(
		gm.is_cg_unlocked("cg_sofia_06_empty_page")
		and gm.is_journal_memory_unlocked("jmem_sofia_08_final_entry")
		and gm.is_character_unlocked("daniel"),
		"Loading an older save NEVER erases previously unlocked permanent collectibles"
	)

	# Cleanup temporary save slot and restore original player meta
	svm.delete_save("slot_11")
	gm.notification_requested.disconnect(cb_notif)
	gm.deserialize(meta_backup)
	svm.save_meta()
	audio.stop_all(0.05)

	print("PHASE_15_TEST_SUMMARY passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

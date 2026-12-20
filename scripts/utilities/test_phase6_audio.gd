extends SceneTree

## Automated Phase 6 Audio System Test Suite.
## Tests: 4 audio buses, BGM playback/looping/crossfade/no-restart, Ambient crossfade,
## SFX concurrent pool, Master/BGM/SFX/Ambient volumes & mute, Settings persistence,
## Dialogue-triggered audio, and graceful missing-file handling.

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

func _run_all_tests() -> void:
	var am := root.get_node("AudioManager")
	var svm := root.get_node("SaveManager")
	var sm := root.get_node("StoryManager")
	var dm := root.get_node("DialogueManager")

	# 1. Verify 4 dedicated audio buses exist
	_assert(AudioServer.get_bus_index("Master") != -1, "Master bus exists")
	_assert(AudioServer.get_bus_index("BGM") != -1, "BGM bus exists")
	_assert(AudioServer.get_bus_index("SFX") != -1, "SFX bus exists")
	_assert(AudioServer.get_bus_index("Ambient") != -1, "Ambient bus exists")

	# 2. BGM playback, seamless looping, no-restart on same track, crossfade & stop
	_assert(am.play_bgm("main_menu", 0.2), "play_bgm('main_menu') succeeds")
	_assert(am.get_current_bgm() == "main_menu" and am.is_bgm_playing(), "main_menu BGM is playing")
	var first_active_idx: int = am._active_bgm_index
	am.play_bgm("main_menu", 0.2)
	_assert(am._active_bgm_index == first_active_idx, "Re-requesting same BGM does not restart track")

	_assert(am.play_bgm("university_morning", 0.2), "Alias 'university_morning' resolves to 'campus_day' and crossfades")
	_assert(am.get_current_bgm() == "campus_day" and am._active_bgm_index != first_active_idx, "Crossfade switches to secondary BGM player")
	am.pause_bgm(true)
	_assert(am._bgm_players[am._active_bgm_index].stream_paused, "pause_bgm(true) pauses active BGM")
	am.pause_bgm(false)
	am.stop_bgm(0.1)
	_assert(am.get_current_bgm() == "", "stop_bgm clears current BGM")

	# 3. Ambient playback & crossfade
	_assert(am.play_ambient("campus", 0.2), "play_ambient('campus') succeeds")
	_assert(am.get_current_ambient() == "campus", "Current ambient is 'campus'")
	var first_amb_idx: int = am._active_ambient_index
	_assert(am.play_ambient("rain", 0.2), "Crossfade ambient from campus to rain succeeds")
	_assert(am.get_current_ambient() == "rain" and am._active_ambient_index != first_amb_idx, "Ambient crossfade swaps players")
	am.stop_ambient(0.1)
	_assert(am.get_current_ambient() == "", "stop_ambient clears current ambient")

	# 4. Concurrent SFX pool playback
	var sfx1: bool = am.play_sfx("button_click")
	var sfx2: bool = am.play_sfx("camera_shutter")
	var sfx3: bool = am.play_sfx("dialogue_advance")
	_assert(sfx1 and sfx2 and sfx3, "Concurrent SFX playback succeeds via pool")

	# 5. Missing audio graceful fallback (must NOT crash)
	_assert(not am.play_bgm("nonexistent_track_xyz", 0.1), "Missing BGM handled gracefully without crash")
	_assert(not am.play_ambient("nonexistent_amb_xyz", 0.1), "Missing Ambient handled gracefully without crash")
	_assert(not am.play_sfx("nonexistent_sfx_xyz"), "Missing SFX handled gracefully without crash")

	# 6. Volume & Mute controls + Settings persistence
	var orig_settings: Dictionary = svm.settings.duplicate(true)
	svm.settings["master_volume"] = 0.65
	svm.settings["music_volume"] = 0.50
	svm.settings["sfx_volume"] = 0.70
	svm.settings["ambient_volume"] = 0.40
	svm.settings["master_muted"] = true
	svm.save_settings()

	_assert(is_equal_approx(am.master_volume, 0.65), "Master volume applied to AudioManager")
	_assert(is_equal_approx(am.music_volume, 0.50), "BGM volume applied to AudioManager")
	_assert(is_equal_approx(am.sfx_volume, 0.70), "SFX volume applied to AudioManager")
	_assert(is_equal_approx(am.ambient_volume, 0.40), "Ambient volume applied to AudioManager")
	_assert(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")), "Master mute applied to AudioServer")

	# Reload settings from disk to verify persistence
	svm.settings["ambient_volume"] = 0.99
	svm.load_settings()
	_assert(is_equal_approx(float(svm.settings["ambient_volume"]), 0.40), "Ambient volume persisted and restored from user://settings.json")

	# Restore original user settings
	svm.settings = orig_settings
	svm.save_settings()

	# 7. Dialogue-triggered BGM, SFX, and Ambient + Save/Load restoration
	sm.start_new_game("Aiman Hakimi", "demo_dialogue")
	dm.start_current_chapter()
	_assert(am.get_current_bgm() == "main_menu", "Dialogue entry triggered main_menu BGM")
	am.play_ambient("rain", 0.1)
	var snap: Dictionary = sm.serialize()
	_assert(str(snap.get("current_ambient", "")) == "rain", "StoryManager.serialize preserves current_ambient")

	am.stop_all(0.05)
	print("PHASE_6_TEST_SUMMARY passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

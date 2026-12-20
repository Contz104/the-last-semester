extends Node

## Phase 6 AudioManager — Dedicated Master, BGM, SFX, and Ambient audio buses.
## Supports seamless looping, smooth fade-in/out, crossfading, pooled SFX,
## volume/mute persistence, and graceful handling of missing/unsupported audio files.

signal bgm_changed(track_id: String)
signal ambient_changed(ambient_id: String)
signal sfx_played(sfx_id: String)
signal volumes_changed

const BUS_MASTER := "Master"
const BUS_BGM := "BGM"
const BUS_SFX := "SFX"
const BUS_AMBIENT := "Ambient"
const SFX_POOL_SIZE := 8

## Official BGM categories (Phase 6) + convenient aliases from GDD/scripts
const BGM_CATALOG := {
	"main_menu": "Main Menu Theme",
	"campus_day": "Campus Day Theme",
	"campus_evening": "Campus Evening Theme",
	"campus_night": "Campus Night Theme",
	"comedy": "Comedy Theme",
	"friendship": "Friendship Theme",
	"romance": "Romance Theme",
	"aisyah": "Aisyah Theme",
	"nadia": "Nadia Theme",
	"farah": "Farah Theme",
	"sofia": "Sofia Theme",
	"emotional_piano": "Emotional Piano Theme",
	"tragedy": "Tragedy Theme",
	"epilogue": "Epilogue Theme",
}

const BGM_ALIASES := {
	"university_morning": "campus_day",
	"university_afternoon": "campus_evening",
	"cafeteria_comedy": "comedy",
	"friendship_theme": "friendship",
	"romantic_theme": "romance",
	"aisyah_theme": "aisyah",
	"nadia_theme": "nadia",
	"farah_theme": "farah",
	"sofia_theme": "sofia",
	"tragic_ending": "tragedy",
	"epilogue_theme": "epilogue",
}

const AMBIENT_CATALOG := [
	"campus",
	"rain",
	"wind",
	"classroom",
	"cafeteria",
	"library",
	"dormitory",
]

var _bgm_players: Array[AudioStreamPlayer] = []
var _active_bgm_index: int = 0
var _current_bgm_id: String = ""
var _bgm_tween: Tween = null

var _ambient_players: Array[AudioStreamPlayer] = []
var _active_ambient_index: int = 0
var _current_ambient_id: String = ""
var _ambient_tween: Tween = null

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0

var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 0.85
var ambient_volume: float = 0.75
var is_muted: bool = false

func _ready() -> void:
	# Dual BGM players for seamless crossfading
	for i in range(2):
		var p := AudioStreamPlayer.new()
		p.name = "BgmPlayer%d" % i
		p.bus = BUS_BGM
		p.volume_db = -80.0
		add_child(p)
		_bgm_players.append(p)

	# Dual Ambient players for smooth location/weather crossfading
	for i in range(2):
		var a := AudioStreamPlayer.new()
		a.name = "AmbientPlayer%d" % i
		a.bus = BUS_AMBIENT
		a.volume_db = -80.0
		add_child(a)
		_ambient_players.append(a)

	# Fixed reusable SFX pool (prevents overlapping cutoffs and node leaks)
	for i in range(SFX_POOL_SIZE):
		var s := AudioStreamPlayer.new()
		s.name = "SfxPlayer%d" % i
		s.bus = BUS_SFX
		add_child(s)
		_sfx_players.append(s)

	_apply_all_volumes()

# ==========================================================
# VOLUME & MUTE CONTROLS
# ==========================================================

func set_master_volume(linear: float) -> void:
	master_volume = clampf(linear, 0.0, 1.0)
	_apply_bus_volume(BUS_MASTER, master_volume, is_muted)
	volumes_changed.emit()

func set_bgm_volume(linear: float) -> void:
	music_volume = clampf(linear, 0.0, 1.0)
	_apply_bus_volume(BUS_BGM, music_volume)
	volumes_changed.emit()

## Backward-compatible alias for set_bgm_volume
func set_music_volume(linear: float) -> void:
	set_bgm_volume(linear)

func set_sfx_volume(linear: float) -> void:
	sfx_volume = clampf(linear, 0.0, 1.0)
	_apply_bus_volume(BUS_SFX, sfx_volume)
	volumes_changed.emit()

func set_ambient_volume(linear: float) -> void:
	ambient_volume = clampf(linear, 0.0, 1.0)
	_apply_bus_volume(BUS_AMBIENT, ambient_volume)
	volumes_changed.emit()

func set_muted(muted: bool) -> void:
	is_muted = muted
	_apply_bus_volume(BUS_MASTER, master_volume, is_muted)
	volumes_changed.emit()

func _apply_all_volumes() -> void:
	_apply_bus_volume(BUS_MASTER, master_volume, is_muted)
	_apply_bus_volume(BUS_BGM, music_volume)
	_apply_bus_volume(BUS_SFX, sfx_volume)
	_apply_bus_volume(BUS_AMBIENT, ambient_volume)

func _apply_bus_volume(bus_name: String, linear: float, force_mute: bool = false) -> void:
	var bus_idx := AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return
	if force_mute or linear <= 0.001:
		AudioServer.set_bus_mute(bus_idx, true)
	else:
		AudioServer.set_bus_mute(bus_idx, false)
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(linear))

# ==========================================================
# BGM PLAYBACK & CROSSFADE
# ==========================================================

func resolve_bgm_id(track_id: String) -> String:
	var key := track_id.strip_edges().to_lower()
	return str(BGM_ALIASES.get(key, key))

func play_bgm(track_id: String, fade_duration: float = 1.2) -> bool:
	var resolved := resolve_bgm_id(track_id)
	if resolved == "" or resolved == "none" or resolved == "stop":
		stop_bgm(fade_duration)
		return true

	# Avoid restarting the same track unnecessarily
	if resolved == _current_bgm_id and _bgm_players[_active_bgm_index].playing:
		return true

	var stream := _load_audio_asset("res://assets/music", resolved)
	if stream == null and resolved != track_id:
		stream = _load_audio_asset("res://assets/music", track_id)

	_current_bgm_id = resolved
	if GalleryManager:
		GalleryManager.unlock_music(resolved)
	bgm_changed.emit(resolved)

	if stream == null:
		# Gracefully fade out previous track without crashing if file isn't imported yet
		_fade_out_players(_bgm_players, fade_duration * 0.5, true)
		return false

	_ensure_looping(stream)

	var next_index := 1 - _active_bgm_index
	var old_player := _bgm_players[_active_bgm_index]
	var new_player := _bgm_players[next_index]
	_active_bgm_index = next_index

	new_player.stream = stream
	new_player.stream_paused = false
	new_player.volume_db = -80.0
	new_player.play()

	if _bgm_tween and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = create_tween().set_parallel(true)
	_bgm_tween.tween_property(new_player, "volume_db", 0.0, maxf(0.05, fade_duration))
	if old_player.playing:
		_bgm_tween.tween_property(old_player, "volume_db", -80.0, maxf(0.05, fade_duration))
		_bgm_tween.chain().tween_callback(func():
			old_player.stop()
			old_player.stream = null
		)
	return true

func stop_bgm(fade_duration: float = 0.8) -> void:
	_current_bgm_id = ""
	bgm_changed.emit("")
	_fade_out_players(_bgm_players, fade_duration, true)

func pause_bgm(paused: bool) -> void:
	for player in _bgm_players:
		if player.playing or player.stream_paused:
			player.stream_paused = paused

func get_current_bgm() -> String:
	return _current_bgm_id

func is_bgm_playing() -> bool:
	return _bgm_players[_active_bgm_index].playing

func is_bgm_paused() -> bool:
	return _bgm_players[_active_bgm_index].stream_paused

func get_bgm_playback_position() -> float:
	var p := _bgm_players[_active_bgm_index]
	if p.stream != null and (p.playing or p.stream_paused):
		return p.get_playback_position()
	return 0.0

func get_bgm_length() -> float:
	var p := _bgm_players[_active_bgm_index]
	if p.stream != null:
		return maxf(0.0, p.stream.get_length())
	return 0.0

func has_bgm_asset(track_id: String) -> bool:
	var resolved := resolve_bgm_id(track_id)
	if resolved == "" or resolved == "none" or resolved == "stop":
		return false
	for ext in [".ogg", ".wav", ".mp3"]:
		if ResourceLoader.exists("res://assets/music/%s%s" % [resolved, ext]):
			return true
	return false

func get_existing_bgm_ids() -> Array[String]:
	var found: Array[String] = []
	for key in BGM_CATALOG.keys():
		var tid := str(key)
		if has_bgm_asset(tid):
			found.append(tid)
	return found

# ==========================================================
# AMBIENT AUDIO PLAYBACK & CROSSFADE
# ==========================================================

func play_ambient(ambient_id: String, fade_duration: float = 1.5) -> bool:
	var key := ambient_id.strip_edges().to_lower()
	if key == "" or key == "none" or key == "stop":
		stop_ambient(fade_duration)
		return true

	if key == _current_ambient_id and _ambient_players[_active_ambient_index].playing:
		return true

	var stream := _load_audio_asset("res://assets/ambient", key)
	if stream == null:
		stream = _load_audio_asset("res://assets/sfx", key)

	_current_ambient_id = key
	ambient_changed.emit(key)

	if stream == null:
		_fade_out_players(_ambient_players, fade_duration * 0.5, false)
		return false

	_ensure_looping(stream)

	var next_index := 1 - _active_ambient_index
	var old_player := _ambient_players[_active_ambient_index]
	var new_player := _ambient_players[next_index]
	_active_ambient_index = next_index

	new_player.stream = stream
	new_player.stream_paused = false
	new_player.volume_db = -80.0
	new_player.play()

	if _ambient_tween and _ambient_tween.is_valid():
		_ambient_tween.kill()
	_ambient_tween = create_tween().set_parallel(true)
	_ambient_tween.tween_property(new_player, "volume_db", 0.0, maxf(0.05, fade_duration))
	if old_player.playing:
		_ambient_tween.tween_property(old_player, "volume_db", -80.0, maxf(0.05, fade_duration))
		_ambient_tween.chain().tween_callback(func():
			old_player.stop()
			old_player.stream = null
		)
	return true

func stop_ambient(fade_duration: float = 1.0) -> void:
	_current_ambient_id = ""
	ambient_changed.emit("")
	_fade_out_players(_ambient_players, fade_duration, false)

func pause_ambient(paused: bool) -> void:
	for player in _ambient_players:
		if player.playing or player.stream_paused:
			player.stream_paused = paused

func get_current_ambient() -> String:
	return _current_ambient_id

# ==========================================================
# SFX POOL PLAYBACK
# ==========================================================

func play_sfx(sfx_id: String, volume_db: float = 0.0, pitch_scale: float = 1.0) -> bool:
	if sfx_id == "":
		return false
	var stream := _load_audio_asset("res://assets/sfx", sfx_id)
	if stream == null:
		return false
	var player := _acquire_sfx_player()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = clampf(pitch_scale, 0.5, 2.0)
	player.play()
	sfx_played.emit(sfx_id)
	return true

func stop_all_sfx() -> void:
	for p in _sfx_players:
		if p.playing:
			p.stop()

func pause_all(paused: bool) -> void:
	pause_bgm(paused)
	pause_ambient(paused)

func stop_all(fade_duration: float = 0.6) -> void:
	stop_bgm(fade_duration)
	stop_ambient(fade_duration)
	stop_all_sfx()

# ==========================================================
# INTERNAL HELPERS
# ==========================================================

func _acquire_sfx_player() -> AudioStreamPlayer:
	# Prefer an idle player so concurrent SFX never cut each other off
	for p in _sfx_players:
		if not p.playing:
			return p
	var player := _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	return player

func _fade_out_players(players: Array[AudioStreamPlayer], fade_duration: float, is_bgm: bool) -> void:
	if is_bgm and _bgm_tween and _bgm_tween.is_valid():
		_bgm_tween.kill()
	elif not is_bgm and _ambient_tween and _ambient_tween.is_valid():
		_ambient_tween.kill()

	var active_list: Array[AudioStreamPlayer] = []
	for p in players:
		if p.playing:
			active_list.append(p)
	if active_list.is_empty():
		return

	var tw := create_tween().set_parallel(true)
	if is_bgm:
		_bgm_tween = tw
	else:
		_ambient_tween = tw
	for p in active_list:
		tw.tween_property(p, "volume_db", -80.0, maxf(0.05, fade_duration))
	tw.chain().tween_callback(func():
		for p in active_list:
			p.stop()
			p.stream = null
	)

func _ensure_looping(stream: AudioStream) -> void:
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		if wav.loop_end <= 0 and wav.mix_rate > 0:
			wav.loop_end = int(round(wav.get_length() * float(wav.mix_rate)))
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true

func _load_audio_asset(base_dir: String, asset_id: String) -> AudioStream:
	if asset_id.begins_with("res://") and ResourceLoader.exists(asset_id):
		return load(asset_id) as AudioStream
	for ext in [".ogg", ".wav", ".mp3"]:
		var path := "%s/%s%s" % [base_dir, asset_id, ext]
		if ResourceLoader.exists(path):
			return load(path) as AudioStream
	return null

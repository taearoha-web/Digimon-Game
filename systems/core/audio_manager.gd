extends Node
## Autoload "AudioManager": music crossfades and pooled sound effects.
##
## Sounds are looked up by id using a folder convention, so replacing a
## placeholder is just dropping a file with the same name:
##   res://audio/sfx/<id>.ogg|.wav     res://audio/music/<id>.ogg|.wav
## Music is one Ogg Vorbis loop per place (tools/generate_zone_music.py); skill sounds
## come from tools/generate_placeholder_audio.py and tools/generate_skill_sfx.py.
## Buses: Master, Music, SFX, UI (created at runtime if the layout lacks them).

const SFX_DIR := "res://audio/sfx"
const MUSIC_DIR := "res://audio/music"
const AMBIENT_DIR := "res://audio/ambient"
const EXTENSIONS := ["ogg", "wav", "mp3"]
const SFX_POOL_SIZE := 10
const UI_POOL_SIZE := 3
const BUSES := ["Music", "SFX", "UI"]
## The browser can suspend its audio context (a call, a notification, the silent switch, a tab
## switch on iOS). While it is suspended nothing mixes, so no playback ever finishes and every
## sound played would stay in memory for good (about 110 KB each: a fight made 11 objects and
## 0.75 MB a second until the phone killed the page). Past this long without a mix, sounds are
## not started at all.
const MIX_STALL_SECONDS := 0.75
## Music that plays once (then restarts from _on_music_finished) instead of looping seamlessly.
const JINGLES: Array[StringName] = [&"victory", &"defeat"]

var current_music_id: StringName = &""

var _music_players: Array[AudioStreamPlayer] = []
var _active_music_index := 0
var _sfx_pool: Array[AudioStreamPlayer] = []
var _ui_pool: Array[AudioStreamPlayer] = []
var _stream_cache: Dictionary = {}
var _missing_warned: Dictionary = {}
var _music_tween: Tween
var _ambient: AudioStreamPlayer
var current_ambient_id: StringName = &""
var sound_play_requests := 0
var _backgrounded := false
var _background_audio_states: Dictionary = {}


func uses_stream_playback() -> bool:
	for player in get_children():
		if player is AudioStreamPlayer and player.playback_type != AudioServer.PLAYBACK_TYPE_STREAM:
			return false
	return true


## True when the audio mixer has not run for a while (web: suspended audio context).
func mixer_stalled() -> bool:
	return OS.has_feature("web") and AudioServer.get_time_since_last_mix() > MIX_STALL_SECONDS


## Suspend sound while the browser is hidden; restore each player's prior state.
func set_backgrounded(hidden: bool) -> void:
	if hidden == _backgrounded:
		return
	_backgrounded = hidden
	if hidden:
		for child in get_children():
			if child is AudioStreamPlayer:
				_background_audio_states[child.get_instance_id()] = child.stream_paused
				child.stream_paused = true
	else:
		for child in get_children():
			if child is AudioStreamPlayer and _background_audio_states.has(child.get_instance_id()):
				child.stream_paused = _background_audio_states[child.get_instance_id()]
		_background_audio_states.clear()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()
	for i in 2:
		var player := _make_player("Music%d" % i, "Music")
		player.finished.connect(_on_music_finished.bind(player))
		_music_players.append(player)
	_ambient = _make_player("Ambient", "SFX")
	for i in SFX_POOL_SIZE:
		_sfx_pool.append(_make_player("Sfx%d" % i, "SFX"))
	for i in UI_POOL_SIZE:
		_ui_pool.append(_make_player("Ui%d" % i, "UI"))


func play_music(music_id: StringName, fade_time := 1.0) -> void:
	if music_id == current_music_id and _music_players[_active_music_index].playing:
		return
	var stream := _get_stream(MUSIC_DIR, music_id)
	current_music_id = music_id
	var old_player := _music_players[_active_music_index]
	_active_music_index = 1 - _active_music_index
	var new_player := _music_players[_active_music_index]
	if _music_tween:
		_music_tween.kill()
		_music_tween = null
	if not old_player.playing and stream == null:
		return
	_music_tween = create_tween().set_parallel(true)
	if old_player.playing:
		_music_tween.tween_property(old_player, "volume_db", -40.0, fade_time)
	if stream != null:
		if stream is AudioStreamOggVorbis:
			# Ogg loops are flagged in the .import too; keep it true in code so a re-import cannot lose it.
			(stream as AudioStreamOggVorbis).loop = music_id not in JINGLES
		new_player.stream = stream
		new_player.volume_db = -40.0
		new_player.play()
		_music_tween.tween_property(new_player, "volume_db", 0.0, fade_time)
	if old_player.playing:
		_music_tween.chain().tween_callback(old_player.stop)


## True when a music track with this id exists (any supported extension).
func has_music(music_id: StringName) -> bool:
	return music_id != &"" and _get_stream(MUSIC_DIR, music_id) != null


func stop_music(fade_time := 1.0) -> void:
	current_music_id = &""
	if _music_tween:
		_music_tween.kill()
		_music_tween = null
	var any_playing := false
	for player in _music_players:
		any_playing = any_playing or player.playing
	if not any_playing:
		return
	_music_tween = create_tween().set_parallel(true)
	for player in _music_players:
		if player.playing:
			_music_tween.tween_property(player, "volume_db", -40.0, fade_time)
	_music_tween.chain().tween_callback(func():
		for p in _music_players:
			p.stop())


## A quiet looping background (wind, fire...). Empty id stops it.
func play_ambient(ambient_id: StringName, volume_db := -12.0) -> void:
	if ambient_id == current_ambient_id:
		return
	current_ambient_id = ambient_id
	if ambient_id == &"":
		_ambient.stop()
		return
	var stream := _get_stream(AMBIENT_DIR, ambient_id)
	if stream == null:
		_ambient.stop()
		return
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	_ambient.stream = stream
	_ambient.volume_db = volume_db
	_ambient.play()


## [param pitch]: the voice's base pitch (the gunslinger's left and right pistols sit a
## little apart), the random variation on top of it.
func play_sfx(sfx_id: StringName, volume_db := 0.0, pitch_variation := 0.06, pitch := 1.0) -> void:
	_play_from_pool(_sfx_pool, SFX_DIR, sfx_id, volume_db, pitch_variation, pitch)


## A sound from somewhere on the field (an AI fighter's skill or potion): softer with
## distance from the camera, not played past HEAR_RADIUS, and one id starts at most once per
## NEAR_REPEAT_MS. A guild war's two whole guilds would otherwise start ten sounds a second
## all over the map; each live voice is mixed on the web's single thread, and the music
## stuttered under them.
const HEAR_RADIUS := 26.0
const HEAR_FADE_DB := 14.0
const NEAR_REPEAT_MS := 90
var _near_last := {}
var near_skipped := 0


func play_sfx_at(position: Vector3, sfx_id: StringName, volume_db := 0.0, pitch := 1.0) -> void:
	if sfx_id == &"":
		return
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	var distance := camera.global_position.distance_to(position) if camera != null else 0.0
	var now := Time.get_ticks_msec()
	if distance > HEAR_RADIUS or now - int(_near_last.get(sfx_id, -100000)) < NEAR_REPEAT_MS:
		near_skipped += 1
		return
	_near_last[sfx_id] = now
	play_sfx(sfx_id, volume_db - HEAR_FADE_DB * distance / HEAR_RADIUS, 0.06, pitch)


## A held sound (the Parasol's beam): the sfx looped on a player of its own until
## [method stop_loop]; null when it cannot play now. The players are kept and reused.
var _loop_pool: Array[AudioStreamPlayer] = []
var _loop_streams := {}


func start_loop(sfx_id: StringName, volume_db := 0.0, pitch := 1.0) -> AudioStreamPlayer:
	if mixer_stalled():
		return null
	var stream := _get_stream(SFX_DIR, sfx_id)
	if stream == null:
		return null
	if not _loop_streams.has(sfx_id):
		var looped := stream.duplicate() as AudioStream
		if looped is AudioStreamWAV:
			var wav := looped as AudioStreamWAV
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_begin = 0
			wav.loop_end = int(wav.get_length() * float(wav.mix_rate))
		elif looped is AudioStreamOggVorbis:
			(looped as AudioStreamOggVorbis).loop = true
		_loop_streams[sfx_id] = looped
	var player: AudioStreamPlayer = null
	for candidate in _loop_pool:
		if not candidate.playing and not candidate.has_meta(&"held"):
			player = candidate
			break
	if player == null:
		player = _make_player("Loop%d" % _loop_pool.size(), "SFX")
		_loop_pool.append(player)
	player.set_meta(&"held", true)
	player.stream = _loop_streams[sfx_id]
	player.pitch_scale = pitch
	player.volume_db = -40.0
	sound_play_requests += 1
	player.play()
	_fade_loop(player, volume_db, 0.12)
	return player


## Lets a held sound go: it fades out and its player is free again.
func stop_loop(player: AudioStreamPlayer, fade := 0.22) -> void:
	if player == null or not is_instance_valid(player) or not player.has_meta(&"held"):
		return
	_fade_loop(player, -40.0, fade).tween_callback(func():
		player.stop()
		player.remove_meta(&"held"))


func _fade_loop(player: AudioStreamPlayer, volume_db: float, seconds: float) -> Tween:
	var old: Variant = player.get_meta(&"fade") if player.has_meta(&"fade") else null
	if old is Tween and (old as Tween).is_valid():
		(old as Tween).kill()
	var fade := create_tween()
	player.set_meta(&"fade", fade)
	fade.tween_property(player, "volume_db", volume_db, seconds)
	return fade


func play_ui(sfx_id: StringName, volume_db := 0.0) -> void:
	_play_from_pool(_ui_pool, SFX_DIR, sfx_id, volume_db, 0.0)


func has_sound(sfx_id: StringName) -> bool:
	return _get_stream(SFX_DIR, sfx_id) != null


func _play_from_pool(pool: Array[AudioStreamPlayer], dir: String, sfx_id: StringName, volume_db: float, pitch_variation: float, pitch := 1.0) -> void:
	if sfx_id == &"":
		return
	if mixer_stalled():
		return
	var stream := _get_stream(dir, sfx_id)
	if stream == null:
		return
	var player: AudioStreamPlayer = null
	for candidate in pool:
		if not candidate.playing:
			player = candidate
			break
	if player == null:
		player = pool[0] # Steal the oldest voice.
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch + randf_range(-pitch_variation, pitch_variation)
	sound_play_requests += 1
	player.play()


func _get_stream(dir: String, sound_id: StringName) -> AudioStream:
	var key := dir + "/" + String(sound_id)
	if _stream_cache.has(key):
		return _stream_cache[key]
	var stream: AudioStream = null
	for ext in EXTENSIONS:
		var path := "%s/%s.%s" % [dir, sound_id, ext]
		if ResourceLoader.exists(path):
			stream = load(path) as AudioStream
			break
	if stream == null and not _missing_warned.has(key):
		_missing_warned[key] = true
		print_verbose("AudioManager: no audio for '%s' (placeholder slot)" % key)
	# Music is half a megabyte a track and played one at a time: the player
	# holds the current one, the rest may go. Sound effects stay cached.
	if dir != MUSIC_DIR:
		_stream_cache[key] = stream
	return stream


func _make_player(player_name: String, bus: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	# Godot 4.3's Web Sample path retains two playback objects per play (#96068).
	# Stream uses the mixer cleanup path. Apply before creating any playback.
	player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	player.name = player_name
	player.bus = bus
	add_child(player)
	return player


func _ensure_buses() -> void:
	for bus_name in BUSES:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus_name)
			AudioServer.set_bus_send(index, "Master")


func _on_music_finished(player: AudioStreamPlayer) -> void:
	# Fallback looping for streams imported without loop points.
	if player == _music_players[_active_music_index] and current_music_id != &"":
		player.play()

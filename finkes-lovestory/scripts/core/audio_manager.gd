extends Node
## Audio-Busse (Master/Music/SFX/Ambience), synthetische Sounds, Musik mit Überblendung.

const CACHE_DIR := "user://audio_cache_v2/"
const MUSIC_NAMES := ["theme", "tender"]
const SFX_NAMES := ["ui_click", "ui_hover", "pickup", "success", "deny", "phone_vibrate", "msg_in", "msg_out",
	"heartbeat", "bark", "step", "door", "car_door", "page", "bird_flutter"]
const AMB_NAMES := ["amb_crickets", "amb_forest", "amb_room", "engine"]

var _streams: Dictionary = {}
var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _music_active: AudioStreamPlayer
var _amb_players: Dictionary = {}
var _sfx_pool: Array = []
var _current_music := ""
var _thread: Thread
var _music_ready := false
var _pending_music := ""
var _buses_ready := false


func _ready() -> void:
	_ensure_buses()
	_music_a = _make_player("Music")
	_music_b = _make_player("Music")
	_music_active = _music_a
	for i in 8:
		_sfx_pool.append(_make_player("SFX"))
	for n in SFX_NAMES + AMB_NAMES:
		_streams[n] = Synth.make(n)
	apply_volumes()
	if DisplayServer.get_name() != "headless":
		_thread = Thread.new()
		_thread.start(_generate_music)
	else:
		_music_ready = true


func _exit_tree() -> void:
	if _thread and _thread.is_started():
		_thread.wait_to_finish()


func _generate_music() -> void:
	DirAccess.make_dir_recursive_absolute(CACHE_DIR)
	var result := {}
	for n in MUSIC_NAMES:
		var path: String = CACHE_DIR + n + ".res"
		var s: AudioStreamWAV = null
		if FileAccess.file_exists(path):
			s = ResourceLoader.load(path) as AudioStreamWAV
		if s == null:
			s = Synth.make_music(n)
			ResourceSaver.save(s, path)
		result[n] = s
	call_deferred("_on_music_generated", result)


func _on_music_generated(result: Dictionary) -> void:
	for k in result:
		_streams[k] = result[k]
	_music_ready = true
	if _pending_music != "":
		var m := _pending_music
		_pending_music = ""
		play_music(m)


func _ensure_buses() -> void:
	if _buses_ready:
		return
	for bus_name in ["Music", "SFX", "Ambience"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")
	_buses_ready = true


func _make_player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func apply_volumes() -> void:
	_ensure_buses()
	_set_bus("Master", float(Settings.get_value("vol_master")))
	_set_bus("Music", float(Settings.get_value("vol_music")))
	_set_bus("SFX", float(Settings.get_value("vol_sfx")))
	_set_bus("Ambience", float(Settings.get_value("vol_ambience")))


func _set_bus(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.0001)))
	AudioServer.set_bus_mute(idx, linear <= 0.001)


func play_sfx(name: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var s: AudioStream = _streams.get(name)
	if s == null:
		return
	for p in _sfx_pool:
		if not p.playing:
			p.stream = s
			p.volume_db = volume_db
			p.pitch_scale = pitch
			p.play()
			return


func play_music(name: String, fade: float = 2.0) -> void:
	if name == _current_music and _music_active.playing:
		return
	if not _music_ready or not _streams.has(name):
		_pending_music = name
		_current_music = name
		return
	_current_music = name
	var old := _music_active
	var nxt := _music_b if _music_active == _music_a else _music_a
	nxt.stream = _streams[name]
	nxt.volume_db = -40.0
	nxt.play()
	_music_active = nxt
	var tw := create_tween().set_parallel(true)
	tw.tween_property(nxt, "volume_db", -6.0, fade)
	if old.playing:
		tw.tween_property(old, "volume_db", -60.0, fade)
		tw.chain().tween_callback(old.stop)


func stop_music(fade: float = 1.5) -> void:
	_current_music = ""
	_pending_music = ""
	for p in [_music_a, _music_b]:
		if p.playing:
			var tw := create_tween()
			tw.tween_property(p, "volume_db", -60.0, fade)
			tw.tween_callback(p.stop)


func duck_music(target_db: float, time: float) -> void:
	if _music_active and _music_active.playing:
		create_tween().tween_property(_music_active, "volume_db", target_db, time)


func set_ambience(names: Array) -> void:
	for n in _amb_players.keys():
		if n not in names:
			var p: AudioStreamPlayer = _amb_players[n]
			_amb_players.erase(n)
			var tw := create_tween()
			tw.tween_property(p, "volume_db", -60.0, 1.5)
			tw.tween_callback(p.queue_free)
	for n in names:
		if _amb_players.has(n) or not _streams.has(n):
			continue
		var p := _make_player("Ambience")
		p.stream = _streams[n]
		p.volume_db = -50.0
		p.play()
		_amb_players[n] = p
		create_tween().tween_property(p, "volume_db", -8.0, 2.0)

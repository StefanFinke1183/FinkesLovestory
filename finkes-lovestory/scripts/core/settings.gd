extends Node
## Einstellungen + Grafikprofile (Niedrig/Mittel/Hoch/Ultra). Wendet Profile auf Viewport,
## RenderingServer und alle WorldEnvironments der Gruppe "game_env" an.

signal changed

const PATH := "user://settings.cfg"
const PROFILES := ["low", "medium", "high", "ultra"]
const PROFILE_NAMES := {"low": "Niedrig", "medium": "Mittel", "high": "Hoch", "ultra": "Ultra"}

const PROFILE_VALUES := {
	"low": {"render_scale": 0.75, "fsr": true, "shadow_size": 2048, "shadow_filter": 1, "ssao": false, "ssil": false,
		"sdfgi": false, "volumetric_fog": false, "glow": true, "msaa": 0, "fxaa": true, "taa": false, "grass_density": 0.35, "foliage_detail": 0},
	"medium": {"render_scale": 1.0, "fsr": false, "shadow_size": 2048, "shadow_filter": 2, "ssao": true, "ssil": false,
		"sdfgi": false, "volumetric_fog": false, "glow": true, "msaa": 0, "fxaa": true, "taa": false, "grass_density": 0.65, "foliage_detail": 1},
	"high": {"render_scale": 1.0, "fsr": false, "shadow_size": 4096, "shadow_filter": 3, "ssao": true, "ssil": true,
		"sdfgi": false, "volumetric_fog": true, "glow": true, "msaa": 2, "fxaa": false, "taa": false, "grass_density": 1.0, "foliage_detail": 2},
	"ultra": {"render_scale": 1.0, "fsr": false, "shadow_size": 8192, "shadow_filter": 4, "ssao": true, "ssil": true,
		"sdfgi": true, "volumetric_fog": true, "glow": true, "msaa": 4, "fxaa": false, "taa": false, "grass_density": 1.0, "foliage_detail": 2},
}

const DEFAULTS := {
	"profile": "high",
	"fullscreen": false,
	"vsync": true,
	"vol_master": 0.9,
	"vol_music": 0.7,
	"vol_sfx": 0.8,
	"vol_ambience": 0.7,
	"text_speed": 1.0,        # Multiplikator Schreibmaschinen-Effekt
	"auto_advance": false,
	"ui_scale": 1.0,
	"show_source_badges": true,
	"first_meeting_dog": "Rocky",
	"max_fps": 0,
}

var values: Dictionary = {}
var overrides: Dictionary = {}   # Grafik-Einzelschalter, die vom Profil abweichen


func _ready() -> void:
	values = DEFAULTS.duplicate()
	# Hundezuordnung aus data/config.json als Vorgabe übernehmen
	var cfg_dog: String = str(Data.config.get("first_meeting_dog", "Rocky"))
	if cfg_dog in ["Rocky", "Racker"]:
		values["first_meeting_dog"] = cfg_dog
	load_settings()
	_setup_input()
	apply_all()


func get_value(key: String) -> Variant:
	return values.get(key, DEFAULTS.get(key))


func set_value(key: String, v: Variant) -> void:
	values[key] = v
	apply_all()
	save_settings()
	changed.emit()


func gfx(key: String) -> Variant:
	if overrides.has(key):
		return overrides[key]
	var prof: Dictionary = PROFILE_VALUES.get(values["profile"], PROFILE_VALUES["high"])
	return prof.get(key)


func set_gfx(key: String, v: Variant) -> void:
	overrides[key] = v
	apply_all()
	save_settings()
	changed.emit()


func set_profile(p: String) -> void:
	if p not in PROFILES:
		return
	values["profile"] = p
	overrides.clear()
	apply_all()
	save_settings()
	changed.emit()


func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return
	for k in DEFAULTS:
		if cf.has_section_key("general", k):
			values[k] = cf.get_value("general", k)
	if cf.has_section("gfx_overrides"):
		for k in cf.get_section_keys("gfx_overrides"):
			overrides[k] = cf.get_value("gfx_overrides", k)
	if values["profile"] not in PROFILES:
		values["profile"] = "high"
	if values["first_meeting_dog"] not in ["Rocky", "Racker"]:
		values["first_meeting_dog"] = "Rocky"  # alte Speicherstände mit "Rock"


func save_settings() -> void:
	var cf := ConfigFile.new()
	for k in values:
		cf.set_value("general", k, values[k])
	for k in overrides:
		cf.set_value("gfx_overrides", k, overrides[k])
	cf.save(PATH)


func apply_all() -> void:
	if not is_inside_tree():
		return
	var headless := DisplayServer.get_name() == "headless"
	# Fenster
	if not headless:
		var want_fs: bool = values["fullscreen"]
		var mode := DisplayServer.window_get_mode()
		if want_fs and mode != DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif not want_fs and mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if values["vsync"] else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = int(values["max_fps"])
	# Viewport / Rendering
	var vp := get_viewport()
	vp.scaling_3d_scale = float(gfx("render_scale"))
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if bool(gfx("fsr")) and float(gfx("render_scale")) < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	var msaa := int(gfx("msaa"))
	vp.msaa_3d = Viewport.MSAA_4X if msaa >= 4 else (Viewport.MSAA_2X if msaa >= 2 else Viewport.MSAA_DISABLED)
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if bool(gfx("fxaa")) else Viewport.SCREEN_SPACE_AA_DISABLED
	vp.use_taa = bool(gfx("taa"))
	vp.positional_shadow_atlas_size = int(gfx("shadow_size")) / 2
	RenderingServer.directional_shadow_atlas_set_size(int(gfx("shadow_size")), true)
	var fq := int(gfx("shadow_filter"))
	RenderingServer.directional_soft_shadow_filter_set_quality(fq)
	RenderingServer.positional_soft_shadow_filter_set_quality(fq)
	# UI-Skalierung
	get_tree().root.content_scale_factor = float(values["ui_scale"])
	# Audio
	Audio.apply_volumes()
	# Szene
	for env_node in get_tree().get_nodes_in_group("game_env"):
		apply_environment(env_node)
	for n in get_tree().get_nodes_in_group("gfx_listener"):
		if n.has_method("on_gfx_changed"):
			n.on_gfx_changed()


func apply_environment(we: WorldEnvironment) -> void:
	var env := we.environment
	if env == null:
		return
	var allow_sdfgi: bool = we.get_meta("allow_sdfgi", true)
	var allow_vfog: bool = we.get_meta("allow_volumetric_fog", true)
	env.ssao_enabled = bool(gfx("ssao"))
	env.ssil_enabled = bool(gfx("ssil"))
	env.sdfgi_enabled = bool(gfx("sdfgi")) and allow_sdfgi
	env.volumetric_fog_enabled = bool(gfx("volumetric_fog")) and allow_vfog
	env.glow_enabled = bool(gfx("glow"))
	# Ersatzlicht, wenn keine globale Beleuchtung aktiv ist
	for fill in we.get_tree().get_nodes_in_group("gi_fill_light"):
		if fill is Light3D:
			fill.visible = not env.sdfgi_enabled


# ---------- Eingabe ----------

func _setup_input() -> void:
	_add_key_action("pause", [KEY_ESCAPE])
	_add_key_action("advance", [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER])
	_add_key_action("hint", [KEY_H])
	_add_key_action("journal", [KEY_J])
	_add_key_action("inventory_toggle", [KEY_I])
	_add_key_action("phone", [KEY_P])
	_add_key_action("show_hotspots", [KEY_TAB])
	_add_key_action("quicksave", [KEY_F5])
	_add_key_action("quickload", [KEY_F9])
	_add_key_action("skip", [KEY_BACKSPACE])
	_add_key_action("cam_left", [KEY_Q, KEY_LEFT])
	_add_key_action("cam_right", [KEY_E, KEY_RIGHT])
	_add_key_action("cam_up", [KEY_UP])
	_add_key_action("cam_down", [KEY_DOWN])
	_add_key_action("cam_reset", [KEY_R])


func _add_key_action(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

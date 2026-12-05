class_name EnvBuilder
extends RefCounted
## Licht- und Atmosphären-Presets (Tageszeiten). Effekte werden durch Settings je Profil geschaltet.

const PRESETS := {
	"afternoon_interior": {"sky_top": "#5d8fc9", "sky_horizon": "#cfe0ee", "ground": "#6b5a48", "sun_color": "#ffe2b8", "sun_energy": 2.2,
		"sun_rot": Vector3(-28, -125, 0), "ambient": 0.45, "exposure": 1.0, "fog_density": 0.0, "vfog_density": 0.012, "vfog_albedo": "#ffe8c8", "glow": 0.35},
	"morning_interior": {"sky_top": "#79a9dc", "sky_horizon": "#e8eef0", "ground": "#6b5a48", "sun_color": "#fff2d9", "sun_energy": 2.0,
		"sun_rot": Vector3(-35, -140, 0), "ambient": 0.5, "exposure": 1.0, "fog_density": 0.0, "vfog_density": 0.008, "vfog_albedo": "#fff4e2", "glow": 0.3},
	"evening_interior": {"sky_top": "#40507e", "sky_horizon": "#f0a46a", "ground": "#4a3b30", "sun_color": "#ffb36b", "sun_energy": 1.8,
		"sun_rot": Vector3(-12, -110, 0), "ambient": 0.35, "exposure": 1.05, "fog_density": 0.0, "vfog_density": 0.015, "vfog_albedo": "#ffcf9a", "glow": 0.5},
	"night_interior": {"sky_top": "#0b1024", "sky_horizon": "#24305a", "ground": "#14110f", "sun_color": "#8fa6ff", "sun_energy": 0.25,
		"sun_rot": Vector3(-40, -60, 0), "ambient": 0.18, "exposure": 1.15, "fog_density": 0.0, "vfog_density": 0.0, "vfog_albedo": "#ffffff", "glow": 0.7},
	"noon_interior": {"sky_top": "#4f8fd6", "sky_horizon": "#dbe8f2", "ground": "#6b5a48", "sun_color": "#fff6e8", "sun_energy": 2.4,
		"sun_rot": Vector3(-55, -150, 0), "ambient": 0.55, "exposure": 0.95, "fog_density": 0.0, "vfog_density": 0.01, "vfog_albedo": "#ffffff", "glow": 0.3},
	"golden_forest": {"sky_top": "#4b6aa0", "sky_horizon": "#ffc78a", "ground": "#3b3a24", "sun_color": "#ffc27a", "sun_energy": 2.6,
		"sun_rot": Vector3(-14, -60, 0), "ambient": 0.4, "exposure": 1.0, "fog_density": 0.006, "fog_color": "#e8b98a", "vfog_density": 0.022, "vfog_albedo": "#ffd9a8", "glow": 0.6},
	"evening_parking": {"sky_top": "#46639a", "sky_horizon": "#ffbf86", "ground": "#3f3a2a", "sun_color": "#ffbd75", "sun_energy": 2.4,
		"sun_rot": Vector3(-16, -70, 0), "ambient": 0.42, "exposure": 1.0, "fog_density": 0.004, "fog_color": "#efc49a", "vfog_density": 0.014, "vfog_albedo": "#ffdcb0", "glow": 0.5},
	"sunset_view": {"sky_top": "#3d4f86", "sky_horizon": "#ff9e66", "ground": "#3a3020", "sun_color": "#ff9f5c", "sun_energy": 2.2,
		"sun_rot": Vector3(-6, -80, 0), "ambient": 0.38, "exposure": 1.05, "fog_density": 0.0035, "fog_color": "#f0a878", "vfog_density": 0.007, "vfog_albedo": "#ffc89a", "glow": 0.8},
	"drive_evening": {"sky_top": "#4a6aa6", "sky_horizon": "#ffcf96", "ground": "#55603a", "sun_color": "#ffc888", "sun_energy": 2.4,
		"sun_rot": Vector3(-18, -100, 0), "ambient": 0.45, "exposure": 1.0, "fog_density": 0.003, "fog_color": "#f2d0a8", "vfog_density": 0.0, "vfog_albedo": "#ffffff", "glow": 0.5},
	"renovation_day": {"sky_top": "#6c9bd2", "sky_horizon": "#e4ecf2", "ground": "#6b5a48", "sun_color": "#fff0d8", "sun_energy": 2.3,
		"sun_rot": Vector3(-38, -35, 0), "ambient": 0.5, "exposure": 1.0, "fog_density": 0.0, "vfog_density": 0.03, "vfog_albedo": "#fff6e8", "glow": 0.35},
	"renovation_evening": {"sky_top": "#41548a", "sky_horizon": "#f3a873", "ground": "#4a3b30", "sun_color": "#ffb878", "sun_energy": 1.9,
		"sun_rot": Vector3(-14, -40, 0), "ambient": 0.38, "exposure": 1.05, "fog_density": 0.0, "vfog_density": 0.028, "vfog_albedo": "#ffd2a0", "glow": 0.5},
}


static func build(parent: Node, preset_name: String, interior: bool) -> Dictionary:
	var p: Dictionary = PRESETS.get(preset_name, PRESETS["afternoon_interior"])
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(str(p["sky_top"]))
	sky_mat.sky_horizon_color = Color(str(p["sky_horizon"]))
	sky_mat.ground_horizon_color = Color(str(p["sky_horizon"])).darkened(0.2)
	sky_mat.ground_bottom_color = Color(str(p["ground"]))
	sky_mat.sun_angle_max = 20.0
	sky_mat.sun_curve = 0.12
	sky_mat.sky_curve = 0.12
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_256

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = float(p["ambient"])
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = float(p["exposure"])
	env.tonemap_white = 6.0
	# Glow (dezent)
	env.glow_enabled = true
	env.glow_intensity = float(p["glow"])
	env.glow_strength = 0.9
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	# SSAO / SSIL
	env.ssao_enabled = true
	env.ssao_radius = 1.2 if interior else 2.0
	env.ssao_intensity = 1.6
	env.ssao_power = 1.4
	env.ssao_light_affect = 0.15
	env.ssil_enabled = true
	env.ssil_radius = 3.0
	env.ssil_intensity = 0.8
	# SDFGI (nur Ultra)
	env.sdfgi_enabled = false
	env.sdfgi_use_occlusion = true
	env.sdfgi_cascades = 4 if not interior else 3
	env.sdfgi_min_cell_size = 0.1 if interior else 0.25
	env.sdfgi_energy = 0.9
	# Nebel
	var fog_d := float(p.get("fog_density", 0.0))
	env.fog_enabled = fog_d > 0.0
	env.fog_density = fog_d
	env.fog_light_color = Color(str(p.get("fog_color", "#dddddd")))
	env.fog_aerial_perspective = 0.4
	env.fog_sky_affect = 0.25
	env.volumetric_fog_enabled = false
	env.volumetric_fog_density = float(p.get("vfog_density", 0.0))
	env.volumetric_fog_albedo = Color(str(p.get("vfog_albedo", "#ffffff")))
	env.volumetric_fog_anisotropy = 0.6
	env.volumetric_fog_length = 40.0 if interior else 80.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_ambient_inject = 0.3
	# Farbkorrektur: leicht wärmer, filmischer Kontrast
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.08

	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	we.add_to_group("game_env")
	we.set_meta("allow_volumetric_fog", float(p.get("vfog_density", 0.0)) > 0.0)
	# SDFGI nur draußen: in geschlossenen Räumen verdecken Wände und Decke das Himmelslicht,
	# und das Füllicht wird bei SDFGI abgeschaltet – Innenräume wurden auf "Ultra" fast schwarz.
	we.set_meta("allow_sdfgi", not interior)
	parent.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	var rot: Vector3 = p["sun_rot"]
	sun.rotation_degrees = rot
	sun.light_color = Color(str(p["sun_color"]))
	sun.light_energy = float(p["sun_energy"])
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5
	sun.light_angular_distance = 1.2
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 30.0 if interior else 70.0
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.0
	sun.light_volumetric_fog_energy = 1.4
	parent.add_child(sun)
	Settings.apply_environment(we)
	return {"env": we, "sun": sun}


## Ersatz-Füllicht für Profile ohne SDFGI (wird von Settings automatisch umgeschaltet)
static func fill_light(parent: Node, pos: Vector3, color: String, energy: float, rng: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = Color(color)
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = false
	l.light_specular = 0.1
	l.add_to_group("gi_fill_light")
	parent.add_child(l)
	return l


static func lamp(parent: Node, pos: Vector3, color: String, energy: float, rng: float, shadows: bool = true) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = Color(color)
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.2
	l.shadow_enabled = shadows
	l.light_volumetric_fog_energy = 0.6
	parent.add_child(l)
	return l

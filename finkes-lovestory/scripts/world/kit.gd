class_name Kit
extends RefCounted
## Baukasten für prozedurale Geometrie & Materialien in einheitlicher Formensprache.

const LAYER_WALK := 1
const LAYER_HOTSPOT := 2
const LAYER_ACTOR := 4
const LAYER_BLOCK := 8

static var _mat_cache: Dictionary = {}
static var _noise_tex: Dictionary = {}


static func col(hex: String) -> Color:
	return Color(hex)


static func mat(color: Variant, rough: float = 0.8, metal: float = 0.0, extra: Dictionary = {}) -> StandardMaterial3D:
	var c: Color = color if color is Color else Color(str(color))
	var key := "%s|%.2f|%.2f|%s" % [c.to_html(), rough, metal, str(extra)]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	if extra.get("noise", false):
		m.albedo_texture = noise_texture(int(extra.get("noise_seed", 1)), float(extra.get("noise_freq", 0.05)), extra.get("noise_dark", 0.82))
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * float(extra.get("noise_scale", 0.5))
	if extra.get("normal_noise", false):
		m.normal_enabled = true
		m.normal_texture = noise_texture(int(extra.get("noise_seed", 1)) + 7, float(extra.get("noise_freq", 0.05)) * 2.0, 0.5, true)
		m.normal_scale = float(extra.get("normal_scale", 0.4))
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * float(extra.get("noise_scale", 0.5))
	if extra.has("emission"):
		m.emission_enabled = true
		m.emission = Color(str(extra["emission"]))
		m.emission_energy_multiplier = float(extra.get("emission_energy", 1.0))
	if extra.get("transparent", false):
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color.a = float(extra.get("alpha", 0.35))
	# Textur am Objekt statt in Weltkoordinaten (bewegte Figuren: kein "Schwimmen")
	if extra.get("local_tri", false):
		m.uv1_world_triplanar = false
	if extra.get("sss", false):
		m.subsurf_scatter_enabled = true
		m.subsurf_scatter_strength = float(extra.get("sss_strength", 0.25))
	if extra.get("rim", false):
		m.rim_enabled = true
		m.rim = float(extra.get("rim_amount", 0.25))
		m.rim_tint = 0.6
	if extra.get("clearcoat", false):
		m.clearcoat_enabled = true
		m.clearcoat = 0.8
		m.clearcoat_roughness = 0.15
	if extra.get("unshaded", false):
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if extra.get("double", false):
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_cache[key] = m
	return m


static func noise_texture(seed_v: int, freq: float, dark: float = 0.82, as_normal: bool = false) -> NoiseTexture2D:
	var key := "%d|%.3f|%.2f|%s" % [seed_v, freq, dark, as_normal]
	if _noise_tex.has(key):
		return _noise_tex[key]
	var n := FastNoiseLite.new()
	n.seed = seed_v
	n.frequency = freq
	n.fractal_octaves = 4
	var t := NoiseTexture2D.new()
	t.width = 256
	t.height = 256
	t.seamless = true
	t.noise = n
	if as_normal:
		t.as_normal_map = true
		t.bump_strength = 3.0
	else:
		var g := Gradient.new()
		g.set_color(0, Color(dark, dark, dark))
		g.set_color(1, Color(1, 1, 1))
		t.color_ramp = g
	_noise_tex[key] = t
	return t


static func mi(parent: Node, mesh: Mesh, pos: Vector3, material: Material = null, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, shadows: bool = true) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = pos
	m.rotation = rot
	m.scale = scl
	if material:
		m.material_override = material
	if not shadows:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m


static func box(parent: Node, size: Vector3, pos: Vector3, material: Material = null, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return mi(parent, b, pos, material, rot)


static func sphere(parent: Node, radius: float, pos: Vector3, material: Material = null, scl: Vector3 = Vector3.ONE, segs: int = 24) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.radial_segments = segs
	s.rings = maxi(8, segs / 2)
	return mi(parent, s, pos, material, Vector3.ZERO, scl)


static func cyl(parent: Node, r_top: float, r_bottom: float, h: float, pos: Vector3, material: Material = null, rot: Vector3 = Vector3.ZERO, segs: int = 20) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bottom
	c.height = h
	c.radial_segments = segs
	c.rings = 1
	return mi(parent, c, pos, material, rot)


static func capsule(parent: Node, radius: float, h: float, pos: Vector3, material: Material = null, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var c := CapsuleMesh.new()
	c.radius = radius
	c.height = maxf(h, radius * 2.0)
	c.radial_segments = 20
	c.rings = 6
	return mi(parent, c, pos, material, rot, scl)


static func torus(parent: Node, inner: float, outer: float, pos: Vector3, material: Material = null, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var t := TorusMesh.new()
	t.inner_radius = inner
	t.outer_radius = outer
	t.rings = 24
	t.ring_segments = 10
	return mi(parent, t, pos, material, rot)


## Statischer Kollisionskörper (Hindernis oder begehbare Fläche, abhängig vom Layer)
static func static_box(parent: Node, size: Vector3, pos: Vector3, layer: int = LAYER_BLOCK, rot: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = layer
	sb.collision_mask = 0
	sb.position = pos
	sb.rotation = rot
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	sb.add_child(cs)
	parent.add_child(sb)
	return sb


static func static_cyl(parent: Node, radius: float, h: float, pos: Vector3, layer: int = LAYER_BLOCK) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = layer
	sb.collision_mask = 0
	sb.position = pos
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = radius
	sh.height = h
	cs.shape = sh
	sb.add_child(cs)
	parent.add_child(sb)
	return sb


## Sichtbare Box + gleich große Kollision (Möbel)
static func solid_box(parent: Node, size: Vector3, pos: Vector3, material: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := box(parent, size, pos, material, rot)
	static_box(parent, size, pos, LAYER_BLOCK, rot)
	return m


static func shader_mat(path: String, params: Dictionary = {}) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = load(path)
	for k in params:
		sm.set_shader_parameter(k, params[k])
	return sm


## Flaches Quad (z.B. Fenster, Bilder)
static func quad(parent: Node, size: Vector2, pos: Vector3, material: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = size
	return mi(parent, q, pos, material, rot)


static func label3d(parent: Node, text: String, pos: Vector3, size: int = 48, color: Color = Color.WHITE, rot: Vector3 = Vector3.ZERO) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.004
	l.modulate = color
	l.outline_size = 0
	l.position = pos
	l.rotation = rot
	l.shaded = true
	l.double_sided = false
	parent.add_child(l)
	return l

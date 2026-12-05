class_name Nature
extends RefCounted
## Wald, Gras, Büsche, Felsen, Gelände – performant über MultiMesh.

static func foliage_mat(a: String = "#2f5420", b: String = "#6f8f2f", back: String = "#9aaa3a", wind: float = 0.05) -> ShaderMaterial:
	return Kit.shader_mat("res://shaders/foliage.gdshader", {
		"color_a": Color(a), "color_b": Color(b), "backlight_color": Color(back),
		"wind_strength": wind, "noise_tex": Kit.noise_texture(17, 0.08)})


static func bark_mat() -> StandardMaterial3D:
	return Kit.mat("#5a4330", 0.95, 0.0, {"noise": true, "noise_seed": 2, "noise_freq": 0.9, "noise_dark": 0.6, "noise_scale": 2.0, "normal_noise": true, "normal_scale": 0.8})


static func _mm(parent: Node, mesh: Mesh, xforms: Array, material: Material, shadows: bool = true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.material_override = material
	if not shadows:
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(inst)
	return inst


## Laubwald (Buchen/Eichen-Anmutung). avoid: Callable(Vector3)->bool liefert true, wenn Position frei bleiben muss.
static func forest(parent: Node, area: Rect2, count: int, seed_v: int, avoid: Callable, scale_range: Vector2 = Vector2(0.8, 1.4)) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var trunks: Array = []
	var crowns: Array = []
	var crowns2: Array = []
	var positions: Array = []
	var tries := 0
	while positions.size() < count and tries < count * 20:
		tries += 1
		var p := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		if avoid.is_valid() and avoid.call(p):
			continue
		var ok := true
		for q in positions:
			if p.distance_to(q) < 1.6:
				ok = false
				break
		if not ok:
			continue
		positions.append(p)
		var s := rng.randf_range(scale_range.x, scale_range.y)
		var h := 6.0 * s
		var lean := Basis(Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized(), rng.randf_range(0.0, 0.06))
		trunks.append(Transform3D(lean * Basis.from_scale(Vector3(s, s, s)), p + Vector3(0, h / 2.0, 0)))
		var top := p + lean * Vector3(0, h, 0)
		for k in 4:
			var off := Vector3(rng.randf_range(-1.2, 1.2), rng.randf_range(-1.2, 0.6), rng.randf_range(-1.2, 1.2)) * s
			var cs := rng.randf_range(1.6, 2.4) * s
			var b := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(cs, cs * rng.randf_range(0.75, 0.95), cs))
			(crowns if k % 2 == 0 else crowns2).append(Transform3D(b, top + off))
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.24
	trunk_mesh.height = 6.0
	trunk_mesh.radial_segments = 10
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.0
	crown_mesh.height = 2.0
	crown_mesh.radial_segments = 14
	crown_mesh.rings = 8
	_mm(parent, trunk_mesh, trunks, bark_mat())
	_mm(parent, crown_mesh, crowns, foliage_mat("#2c4f1e", "#6a8d2c", "#a8b83c", 0.05))
	_mm(parent, crown_mesh, crowns2, foliage_mat("#355a22", "#7f9a35", "#b8c247", 0.06))
	return positions


## Nadelbäume als Abwechslung
static func conifers(parent: Node, area: Rect2, count: int, seed_v: int, avoid: Callable) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var cones: Array = []
	var trunks: Array = []
	var positions: Array = []
	var tries := 0
	while positions.size() < count and tries < count * 20:
		tries += 1
		var p := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		if avoid.is_valid() and avoid.call(p):
			continue
		positions.append(p)
		var s := rng.randf_range(0.8, 1.5)
		trunks.append(Transform3D(Basis.from_scale(Vector3(s * 0.6, s, s * 0.6)), p + Vector3(0, 3.0 * s, 0)))
		for k in 3:
			var cs := (2.0 - k * 0.5) * s
			cones.append(Transform3D(Basis.from_scale(Vector3(cs, cs * 1.2, cs)), p + Vector3(0, (2.6 + k * 1.6) * s, 0)))
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 1.0
	cone.height = 2.0
	cone.radial_segments = 12
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.1
	trunk.bottom_radius = 0.2
	trunk.height = 6.0
	trunk.radial_segments = 8
	_mm(parent, trunk, trunks, bark_mat())
	_mm(parent, cone, cones, foliage_mat("#1f3d22", "#3f6436", "#6a8a3a", 0.03))
	return positions


static func bushes(parent: Node, area: Rect2, count: int, seed_v: int, avoid: Callable, color_a: String = "#2e5221", color_b: String = "#6b8f33") -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var xf: Array = []
	var n := 0
	var tries := 0
	while n < count and tries < count * 15:
		tries += 1
		var p := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		if avoid.is_valid() and avoid.call(p):
			continue
		n += 1
		for k in 3:
			var s := rng.randf_range(0.35, 0.7)
			xf.append(Transform3D(Basis.from_scale(Vector3(s, s * 0.75, s)), p + Vector3(rng.randf_range(-0.4, 0.4), s * 0.45, rng.randf_range(-0.4, 0.4))))
	var m := SphereMesh.new()
	m.radius = 1.0
	m.height = 2.0
	m.radial_segments = 12
	m.rings = 6
	_mm(parent, m, xf, foliage_mat(color_a, color_b, "#a9b845", 0.03))


## Farn-artige Büschel aus gekreuzten Blättern
static func ferns(parent: Node, area: Rect2, count: int, seed_v: int, avoid: Callable) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var xf: Array = []
	var tries := 0
	while xf.size() < count and tries < count * 15:
		tries += 1
		var p := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		if avoid.is_valid() and avoid.call(p):
			continue
		var s := rng.randf_range(0.5, 0.9)
		xf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), p))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 7:
		var a := k * TAU / 7.0
		var dir := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-dir.z, 0, dir.x) * 0.12
		var tip := dir * 0.75 + Vector3(0, 0.35, 0)
		var mid := dir * 0.35 + Vector3(0, 0.45, 0)
		var base := Vector3(0, 0.02, 0)
		for tri in [[base, mid + side, mid - side], [mid + side, tip, mid - side]]:
			for v in tri:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(0, 1.0 - v.y))
				st.add_vertex(v)
	var mesh := st.commit()
	var mat := Kit.shader_mat("res://shaders/grass.gdshader", {"root_color": Color("#1f3a14"), "tip_color": Color("#5f8a2e"), "wind_strength": 0.05})
	_mm(parent, mesh, xf, mat, false)


## Gras-Büschel (MultiMesh). Dichte über Settings-Profil.
static func grass(parent: Node, area: Rect2, count: int, seed_v: int, avoid: Callable, tip: String = "#8aa23a") -> MultiMeshInstance3D:
	var density := float(Settings.gfx("grass_density"))
	var n := int(count * density)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var xf: Array = []
	var tries := 0
	while xf.size() < n and tries < n * 4:
		tries += 1
		var p := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		if avoid.is_valid() and avoid.call(p):
			continue
		var s := rng.randf_range(0.6, 1.2)
		xf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.7, 1.3), s)), p))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var a := k * TAU / 5.0 + 0.3
		var dir := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-dir.z, 0, dir.x) * 0.025
		var base := dir * 0.03
		var tip_v := dir * 0.12 + Vector3(0, 0.32 + 0.06 * sin(k * 2.0), 0)
		for v in [base + side, tip_v, base - side]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0, 1.0 - clampf(v.y / 0.38, 0.0, 1.0)))
			st.add_vertex(v)
	var mesh := st.commit()
	var mat := Kit.shader_mat("res://shaders/grass.gdshader", {"root_color": Color("#2a3f14"), "tip_color": Color(tip), "wind_strength": 0.1})
	return _mm(parent, mesh, xf, mat, false)


static func rocks(parent: Node, area: Rect2, count: int, seed_v: int, avoid: Callable) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var xf: Array = []
	var tries := 0
	while xf.size() < count and tries < count * 15:
		tries += 1
		var p := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		if avoid.is_valid() and avoid.call(p):
			continue
		var s := rng.randf_range(0.15, 0.5)
		xf.append(Transform3D(Basis(Vector3(rng.randf(), rng.randf(), rng.randf()).normalized(), rng.randf() * TAU).scaled(Vector3(s * 1.3, s * 0.7, s)), p + Vector3(0, s * 0.2, 0)))
	var m := SphereMesh.new()
	m.radius = 1.0
	m.height = 2.0
	m.radial_segments = 7
	m.rings = 4
	_mm(parent, m, xf, Kit.mat("#7d7a70", 0.9, 0.0, {"noise": true, "noise_seed": 60, "noise_freq": 0.6, "noise_dark": 0.65, "noise_scale": 1.5, "normal_noise": true}))


## Bodenplatte mit Erd-/Moos-Rauschen
static func ground(parent: Node, size: Vector2, pos: Vector3, color: String = "#4f5a2c", seed_v: int = 70) -> MeshInstance3D:
	var pm := PlaneMesh.new()
	pm.size = size
	pm.subdivide_width = 1
	pm.subdivide_depth = 1
	var m := Kit.mat(color, 0.95, 0.0, {"noise": true, "noise_seed": seed_v, "noise_freq": 0.05, "noise_dark": 0.62, "noise_scale": 0.08, "normal_noise": true, "normal_scale": 0.3})
	var mi := Kit.mi(parent, pm, pos, m)
	return mi


## Weg als Folge flacher Segmente entlang Polylinie (sichtbar, ohne Kollision)
static func path_strip(parent: Node, points: Array, width: float, color: String = "#8a7356") -> void:
	var m := Kit.mat(color, 0.95, 0.0, {"noise": true, "noise_seed": 80, "noise_freq": 0.25, "noise_dark": 0.7, "noise_scale": 0.6, "normal_noise": true, "normal_scale": 0.5})
	for i in points.size() - 1:
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var mid := (a + b) / 2.0
		var d := b - a
		var len := d.length()
		var yaw := atan2(d.x, d.z)
		var seg := Kit.box(parent, Vector3(width, 0.02, len + width * 0.6), mid + Vector3(0, 0.005 + i * 0.0003, 0), m, Vector3(0, yaw, 0))
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# runde Übergänge
		var c := Kit.cyl(parent, width / 2, width / 2, 0.02, b + Vector3(0, 0.006 + i * 0.0003, 0), m)
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func dist_to_polyline(p: Vector3, points: Array) -> float:
	var best := INF
	var p2 := Vector2(p.x, p.z)
	for i in points.size() - 1:
		var a := Vector2(points[i].x, points[i].z)
		var b := Vector2(points[i + 1].x, points[i + 1].z)
		var ab := b - a
		var tt := clampf((p2 - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		best = minf(best, p2.distance_to(a + ab * tt))
	return best


## Hügel im Hintergrund
static func hills(parent: Node, center: Vector3, count: int, radius: float, seed_v: int, color: String = "#5a6e3a") -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var m := Kit.mat(color, 1.0, 0.0, {"noise": true, "noise_seed": 90, "noise_freq": 0.02, "noise_dark": 0.75, "noise_scale": 0.02})
	for i in count:
		var a := rng.randf_range(-0.9, 0.9) + PI
		var d := radius * rng.randf_range(0.8, 1.2)
		var p := center + Vector3(sin(a) * d, -rng.randf_range(8, 14), cos(a) * d)
		var s := rng.randf_range(25, 45)
		var mi := Kit.sphere(parent, 1.0, p, m, Vector3(s * 1.6, s * 0.6, s), 16)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Schwebende Pollen / Staub im Licht
static func motes(parent: Node, pos: Vector3, extents: Vector3, amount: int = 60, color: String = "#fff2c8") -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.position = pos
	p.amount = amount
	p.lifetime = 8.0
	p.preprocess = 8.0
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = extents
	pm.gravity = Vector3(0, 0.01, 0)
	pm.initial_velocity_min = 0.02
	pm.initial_velocity_max = 0.08
	pm.direction = Vector3(1, 0.2, 0.3)
	pm.spread = 180.0
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.3
	pm.scale_min = 0.5
	pm.scale_max = 1.2
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.02, 0.02)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(color)
	m.albedo_color.a = 0.55
	# weicher, runder Punkt statt Quadrat; nah an der Kamera ausblenden
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 32
	gt.height = 32
	m.albedo_texture = gt
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	m.distance_fade_min_distance = 0.6
	m.distance_fade_max_distance = 2.2
	m.emission_enabled = true
	q.material = m
	p.draw_pass_1 = q
	p.visibility_aabb = AABB(-extents * 2, extents * 4)
	parent.add_child(p)
	return p

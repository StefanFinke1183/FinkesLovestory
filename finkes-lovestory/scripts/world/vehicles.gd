class_name Vehicles
extends RefCounted
## Generische Kleinwagen der Epoche (keine Logos): Stefans grüner "Corsa" und Denises roter "C1".
## Karosserie aus Superellipsen-Lofts (abgerundete Kanten), Fahrtrichtung +Z.

## Profilzeilen [z, halbe Breite, y unten, y oben] -> Loft entlang +Z
static func _body_loft(rows: Array, power: float, seg: int = 36) -> ArrayMesh:
	var rings: Array = []
	for r in rows:
		var yc := (float(r[2]) + float(r[3])) * 0.5
		rings.append([float(r[0]), float(r[1]), (float(r[3]) - float(r[2])) * 0.5, -yc])
	return MeshGen.loft(rings, seg, true, true, 0.0, power)


static func _bar(parent: Node3D, a: Vector3, b: Vector3, t: float, m: Material) -> void:
	var d := b - a
	var mi := Kit.box(parent, Vector3(t, t, d.length()), (a + b) * 0.5, m)
	mi.basis = Basis.looking_at(d.normalized(), Vector3.RIGHT)


static func car(parent: Node, pos: Vector3, yaw: float, kind: String) -> Node3D:
	var r := Node3D.new()
	r.name = "Car_" + kind
	r.position = pos
	r.rotation.y = yaw
	parent.add_child(r)
	var c1 := kind != "corsa"
	var paint_col := "#3f6b3a" if not c1 else "#b3261e"
	var paint := Kit.mat(paint_col, 0.28, 0.35, {"clearcoat": true, "rim": true, "rim_amount": 0.12})
	var glass := Kit.mat("#16222c", 0.04, 0.5, {"transparent": true, "alpha": 0.6})
	var trim := Kit.mat("#232323", 0.6)
	var chrome := Kit.mat("#c8ccd0", 0.15, 1.0)
	var seat_m := Kit.mat("#2b2b2e", 0.9)
	var half := 1.725 if c1 else 1.875
	var hw := 0.81 if c1 else 0.8
	var rot := Vector3(PI / 2, 0, 0)
	# Unterbau
	var body: Array
	if c1:
		body = [[-half, 0.7, 0.4, 0.84], [-half + 0.04, 0.79, 0.32, 0.94], [-1.45, hw, 0.3, 0.97], [0.55, hw, 0.3, 0.95],
			[1.15, hw - 0.01, 0.3, 0.86], [1.55, 0.78, 0.33, 0.76], [half - 0.02, 0.7, 0.38, 0.67], [half, 0.5, 0.44, 0.6]]
	else:
		body = [[-half, 0.7, 0.4, 0.8], [-half + 0.035, 0.78, 0.32, 0.88], [-1.6, hw, 0.3, 0.92], [0.7, hw, 0.3, 0.92],
			[1.3, hw, 0.3, 0.84], [1.7, 0.78, 0.32, 0.76], [half - 0.02, 0.72, 0.36, 0.7], [half, 0.55, 0.42, 0.62]]
	Kit.mi(r, _body_loft(body, 0.42 if c1 else 0.34), Vector3.ZERO, paint, rot)
	# Glaskabine (Fenster) und Dach
	var belt := 0.91 if c1 else 0.86
	var top := 1.47 if c1 else 1.42
	var rear := -half + 0.1
	var cab: Array
	if c1:
		cab = [[rear, 0.64, belt, 1.0], [rear + 0.12, 0.64, belt, top - 0.08], [rear + 0.4, 0.66, belt, top], [0.2, 0.66, belt, top], [0.95, 0.68, belt, 0.99]]
	else:
		cab = [[rear, 0.63, belt, 0.95], [rear + 0.17, 0.64, belt, top - 0.06], [-1.2, 0.66, belt, top], [0.05, 0.66, belt, top], [0.72, 0.68, belt, 0.95]]
	Kit.mi(r, _body_loft(cab, 0.3), Vector3.ZERO, glass, rot)
	var roof_a: float = cab[2][0] - 0.12
	var roof_b: float = cab[3][0] + 0.06
	Kit.mi(r, _body_loft([[roof_a, 0.6, top - 0.05, top + 0.0], [roof_a + 0.12, 0.675, top - 0.04, top + 0.03], [roof_b - 0.1, 0.675, top - 0.04, top + 0.03], [roof_b, 0.63, top - 0.05, top + 0.01]], 0.3, 28), Vector3.ZERO, paint, rot)
	# Säulen (A, B, C) in Wagenfarbe
	for sx: int in [-1, 1]:
		var x := sx * 0.655
		var front_base := Vector3(x, belt + 0.06, float(cab[4][0]) - 0.04)
		var front_top := Vector3(x, top - 0.02, float(cab[3][0]))
		_bar(r, front_base, front_top, 0.07, paint)
		_bar(r, Vector3(x, belt, -0.45 if not c1 else -0.25), Vector3(x, top - 0.02, -0.45 if not c1 else -0.25), 0.08, paint)
		_bar(r, Vector3(x, belt + 0.04, float(cab[0][0]) + 0.02), Vector3(x, top - 0.03, float(cab[2][0])), 0.14, paint)
		# Spiegel
		Kit.sphere(r, 0.07, Vector3(sx * (hw + 0.07), belt + 0.08, float(cab[4][0]) - 0.12), paint, Vector3(1.3, 0.8, 0.6), 12)
		# Türfuge und Griff
		Kit.box(r, Vector3(0.006, 0.5, 0.012), Vector3(sx * (hw + 0.002), 0.6, float(cab[4][0]) - 0.02), trim)
		Kit.box(r, Vector3(0.006, 0.5, 0.012), Vector3(sx * (hw + 0.002), 0.6, -0.5 if not c1 else -0.3), trim)
		Kit.box(r, Vector3(0.02, 0.03, 0.14), Vector3(sx * (hw + 0.01), belt - 0.1, (-0.62 if not c1 else -0.45)), chrome)
		# Zierleiste
		Kit.box(r, Vector3(0.01, 0.035, 2.6 if not c1 else 2.4), Vector3(sx * (hw + 0.004), 0.45, -0.1), trim)
	# Räder mit Radkästen
	var tire := Kit.mat("#1a1a1a", 0.85)
	var rim := Kit.mat("#a9adb2", 0.3, 0.8)
	var arch := Kit.mat("#0d0d0d", 0.9)
	var axle := (half - 0.62) if c1 else (half - 0.68)
	for sx: int in [-1, 1]:
		for sz: int in [-1, 1]:
			var wp := Vector3(sx * (hw - 0.09), 0.3, sz * axle)
			Kit.cyl(r, 0.3, 0.3, 0.2, wp, tire, Vector3(0, 0, PI / 2), 28)
			Kit.cyl(r, 0.27, 0.27, 0.205, wp, Kit.mat("#232323", 0.8), Vector3(0, 0, PI / 2), 28)
			Kit.cyl(r, 0.17, 0.17, 0.21, wp, rim, Vector3(0, 0, PI / 2), 20)
			Kit.cyl(r, 0.05, 0.05, 0.215, wp, chrome, Vector3(0, 0, PI / 2), 12)
			Kit.cyl(r, 0.36, 0.36, 0.01, Vector3(sx * (hw + 0.003), 0.3, sz * axle), arch, Vector3(0, 0, PI / 2), 32)
	# Stoßstangen, Lichter, Kennzeichenfeld (ohne Text)
	for sz: int in [-1, 1]:
		Kit.mi(r, _body_loft([[-0.06, hw - 0.04, 0.36, 0.5], [0.06, hw - 0.04, 0.36, 0.5]], 0.25, 24), Vector3(0, 0, sz * (half - 0.02)), trim, rot)
		Kit.box(r, Vector3(0.5, 0.11, 0.01), Vector3(0, 0.43, sz * (half + 0.045)), Kit.mat("#f2f2f2", 0.5))
	var head_y := 0.66 if c1 else 0.64
	for sx: int in [-1, 1]:
		var hl := Kit.sphere(r, 0.1, Vector3(sx * (hw - 0.22), head_y, half - 0.04), Kit.mat("#fff8e6", 0.05, 0.0, {"emission": "#fff1cc", "emission_energy": 0.35}), Vector3(1.4 if not c1 else 1.0, 0.75 if not c1 else 1.0, 0.45))
		hl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Kit.sphere(r, 0.06, Vector3(sx * (hw - 0.16), 0.74, -half + 0.03), Kit.mat("#b01c1c", 0.2, 0.0, {"emission": "#7a0e0e", "emission_energy": 0.6}), Vector3(1.6, 1.4, 0.5))
	Kit.box(r, Vector3(0.55, 0.1, 0.03), Vector3(0, head_y - 0.04, half - 0.005), trim)
	# Antenne
	Kit.cyl(r, 0.004, 0.004, 0.5, Vector3(-0.3, top + 0.25, float(cab[2][0])), chrome, Vector3(-0.3, 0, 0))
	# Innenraum – durch die Scheiben sichtbar
	for sx: int in [-1, 1]:
		Kit.box(r, Vector3(0.5, 0.14, 0.5), Vector3(sx * 0.36, 0.64, -0.2), seat_m)
		Kit.box(r, Vector3(0.48, 0.62, 0.12), Vector3(sx * 0.36, 1.0, -0.5), seat_m, Vector3(-0.15, 0, 0))
		Kit.box(r, Vector3(0.26, 0.14, 0.1), Vector3(sx * 0.36, 1.38, -0.56), seat_m)
	Kit.box(r, Vector3(1.2, 0.14, 0.45), Vector3(0, 0.66, -1.0), seat_m)
	Kit.box(r, Vector3(1.2, 0.5, 0.12), Vector3(0, 0.95, -1.28), seat_m, Vector3(-0.2, 0, 0))
	Kit.box(r, Vector3(1.3, 0.18, 0.35), Vector3(0, belt + 0.03, float(cab[4][0]) - 0.3), trim)
	Kit.torus(r, 0.15, 0.175, Vector3(0.36, belt + 0.18, float(cab[4][0]) - 0.48), trim, Vector3(1.1, 0, 0))
	return r



## Rotes Backsteinhaus (Wegmarke am Parkplatz)
static func brick_house(parent: Node, pos: Vector3, yaw: float) -> Node3D:
	var r := Node3D.new()
	r.name = "BrickHouse"
	r.position = pos
	r.rotation.y = yaw
	parent.add_child(r)
	var brick := Kit.shader_mat("res://shaders/brick.gdshader")
	var w := 8.0
	var d := 7.0
	var h := 5.2
	Kit.box(r, Vector3(w, h, d), Vector3(0, h / 2, 0), brick)
	# Satteldach
	var roof := Kit.mat("#3b2f2c", 0.7, 0.0, {"noise": true, "noise_seed": 33, "noise_freq": 0.8, "noise_dark": 0.75})
	for sx: int in [-1, 1]:
		Kit.box(r, Vector3(w / 2 + 0.6, 0.15, d + 0.8), Vector3(sx * w / 4.4, h + 1.35, 0), roof, Vector3(0, 0, -sx * 0.62))
	# Giebel
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sz: int in [-1, 1]:
		var z := sz * d / 2
		var verts := [Vector3(-w / 2, h, z), Vector3(w / 2, h, z), Vector3(0, h + 2.7, z)]
		if sz < 0:
			verts = [verts[1], verts[0], verts[2]]
		for v in verts:
			st.set_normal(Vector3(0, 0, sz))
			st.add_vertex(v)
	st.generate_normals()
	Kit.mi(r, st.commit(), Vector3.ZERO, brick)
	# Fenster & Tür
	var frame := Kit.mat("#f2eee6", 0.4)
	var glass := Kit.mat("#2c3a44", 0.05, 0.5)
	for x: float in [-2.6, 2.6]:
		for y: float in [1.6, 3.9]:
			Kit.box(r, Vector3(1.1, 1.3, 0.08), Vector3(x, y, d / 2 + 0.02), frame)
			Kit.box(r, Vector3(0.95, 1.15, 0.1), Vector3(x, y, d / 2 + 0.03), glass)
			Kit.box(r, Vector3(1.3, 0.1, 0.25), Vector3(x, y - 0.7, d / 2 + 0.1), Kit.mat("#d8d0c0", 0.6))
	Kit.box(r, Vector3(1.1, 2.2, 0.1), Vector3(0, 1.1, d / 2 + 0.03), Kit.mat("#3d5a45", 0.5))
	Kit.box(r, Vector3(0.6, 0.6, 0.1), Vector3(0, 3.9, d / 2 + 0.03), glass)
	# Schornstein
	Kit.box(r, Vector3(0.6, 1.6, 0.6), Vector3(2.0, h + 2.0, -1.0), brick)
	# Warmes Licht in einem Fenster
	var wl := Kit.box(r, Vector3(0.9, 1.1, 0.02), Vector3(-2.6, 1.6, d / 2 + 0.09), Kit.mat("#ffd79a", 0.4, 0.0, {"emission": "#ffc570", "emission_energy": 1.6}))
	wl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return r


static func fence(parent: Node, a: Vector3, b: Vector3, posts: int) -> void:
	var w := Kit.mat("#6b5038", 0.9, 0.0, {"noise": true, "noise_seed": 12, "noise_freq": 0.6})
	for i in posts + 1:
		var p := a.lerp(b, float(i) / posts)
		Kit.box(parent, Vector3(0.1, 1.0, 0.1), p + Vector3(0, 0.5, 0), w)
	var d := b - a
	var yaw := atan2(d.x, d.z)
	for y: float in [0.45, 0.85]:
		Kit.box(parent, Vector3(0.05, 0.08, d.length()), (a + b) / 2 + Vector3(0, y, 0), w, Vector3(0, yaw, 0))


static func road(parent: Node, points: Array, width: float) -> void:
	var asphalt := Kit.mat("#4a4a4c", 0.85, 0.0, {"noise": true, "noise_seed": 44, "noise_freq": 0.5, "noise_dark": 0.8, "noise_scale": 0.5, "normal_noise": true, "normal_scale": 0.3})
	var line := Kit.mat("#e8e4d8", 0.6)
	for i in points.size() - 1:
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var d := b - a
		var yaw := atan2(d.x, d.z)
		var seg := Kit.box(parent, Vector3(width, 0.04, d.length() + 0.5), (a + b) / 2 + Vector3(0, 0.02, 0), asphalt, Vector3(0, yaw, 0))
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Kit.cyl(parent, width / 2, width / 2, 0.04, b + Vector3(0, 0.02, 0), asphalt).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Mittellinie gestrichelt
		var n := int(d.length() / 3.0)
		for k in n:
			var p := a.lerp(b, (k + 0.5) / maxf(n, 1))
			Kit.box(parent, Vector3(0.12, 0.01, 1.2), p + Vector3(0, 0.045, 0), line, Vector3(0, yaw, 0)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

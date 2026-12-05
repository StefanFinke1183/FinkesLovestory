class_name Props
extends RefCounted
## Stilisierte Requisiten. Jede Funktion liefert einen Node3D (lokaler Ursprung am Boden).

static func _root(parent: Node, pos: Vector3, yaw: float = 0.0, n: String = "Prop") -> Node3D:
	var r := Node3D.new()
	r.name = n
	r.position = pos
	r.rotation.y = yaw
	parent.add_child(r)
	return r


static func wood(c: String = "#9b6b43") -> StandardMaterial3D:
	return Kit.mat(c, 0.62, 0.0, {"noise": true, "noise_seed": 4, "noise_freq": 0.18, "noise_dark": 0.78, "noise_scale": 1.6})


static func fabric(c: String) -> StandardMaterial3D:
	return Kit.mat(c, 0.95, 0.0, {"noise": true, "noise_seed": 8, "noise_freq": 1.5, "noise_dark": 0.88, "noise_scale": 3.0, "normal_noise": true, "normal_scale": 0.25})


static func sofa(parent: Node, pos: Vector3, yaw: float, color: String = "#5e6f86") -> Node3D:
	var r := _root(parent, pos, yaw, "Sofa")
	var f := fabric(color)
	var legs := wood("#4a3222")
	Kit.box(r, Vector3(2.1, 0.22, 0.9), Vector3(0, 0.25, 0), f)
	for i in 3:
		var c := Kit.box(r, Vector3(0.66, 0.16, 0.78), Vector3(-0.68 + i * 0.68, 0.43, 0.04), f)
		c.scale = Vector3(1, 1, 1)
	Kit.box(r, Vector3(2.1, 0.55, 0.22), Vector3(0, 0.6, -0.36), f)
	for i in 3:
		Kit.sphere(r, 0.2, Vector3(-0.68 + i * 0.68, 0.68, -0.22), f, Vector3(1.55, 0.95, 0.45))
	for sx: int in [-1, 1]:
		Kit.box(r, Vector3(0.18, 0.5, 0.9), Vector3(1.06 * sx, 0.4, 0), f)
		Kit.sphere(r, 0.1, Vector3(1.06 * sx, 0.65, 0), f, Vector3(0.95, 0.5, 4.4))
	for x: float in [-0.95, 0.95]:
		for z: float in [-0.35, 0.35]:
			Kit.cyl(r, 0.025, 0.02, 0.14, Vector3(x, 0.07, z), legs)
	# Kissen
	Kit.box(r, Vector3(0.4, 0.38, 0.12), Vector3(-0.75, 0.66, -0.15), fabric("#d9a86c"), Vector3(-0.25, 0.25, 0.1))
	Kit.box(r, Vector3(0.38, 0.36, 0.12), Vector3(0.78, 0.65, -0.15), fabric("#c96f5a"), Vector3(-0.25, -0.2, -0.08))
	return r


static func coffee_table(parent: Node, pos: Vector3, yaw: float = 0.0) -> Node3D:
	var r := _root(parent, pos, yaw, "CoffeeTable")
	var w := wood("#a87b4f")
	Kit.box(r, Vector3(1.1, 0.05, 0.6), Vector3(0, 0.42, 0), w)
	Kit.box(r, Vector3(1.0, 0.03, 0.5), Vector3(0, 0.15, 0), w)
	for x: float in [-0.5, 0.5]:
		for z: float in [-0.25, 0.25]:
			Kit.box(r, Vector3(0.05, 0.42, 0.05), Vector3(x, 0.21, z), w)
	# Deko: Tasse, Buch
	Kit.cyl(r, 0.04, 0.035, 0.09, Vector3(0.35, 0.49, 0.1), Kit.mat("#e8e2d6", 0.3))
	Kit.box(r, Vector3(0.22, 0.03, 0.15), Vector3(-0.3, 0.46, -0.08), Kit.mat("#3d6b5c", 0.7), Vector3(0, 0.3, 0))
	return r


static func phone(parent: Node, pos: Vector3, yaw: float = 0.0) -> Node3D:
	var r := _root(parent, pos, yaw, "Phone")
	Kit.box(r, Vector3(0.075, 0.009, 0.15), Vector3(0, 0.005, 0), Kit.mat("#16181c", 0.25, 0.3))
	Kit.box(r, Vector3(0.066, 0.002, 0.135), Vector3(0, 0.0105, 0), Kit.mat("#bfe6d4", 0.2, 0.0, {"emission": "#bfe6d4", "emission_energy": 1.2}))
	return r


static func tv_sideboard(parent: Node, pos: Vector3, yaw: float = 0.0) -> Node3D:
	var r := _root(parent, pos, yaw, "TV")
	var w := wood("#6e4d33")
	Kit.box(r, Vector3(1.8, 0.5, 0.42), Vector3(0, 0.25, 0), w)
	for i in 3:
		Kit.box(r, Vector3(0.56, 0.4, 0.01), Vector3(-0.6 + i * 0.6, 0.25, 0.212), wood("#7d5a3d"))
	Kit.box(r, Vector3(1.25, 0.72, 0.05), Vector3(0, 0.95, -0.05), Kit.mat("#101114", 0.15, 0.2))
	Kit.box(r, Vector3(0.3, 0.04, 0.2), Vector3(0, 0.52, -0.02), Kit.mat("#1a1a1a", 0.3))
	Kit.box(r, Vector3(0.06, 0.06, 0.05), Vector3(0, 0.56, -0.02), Kit.mat("#1a1a1a", 0.3))
	plant(r, Vector3(0.75, 0.5, 0.0), 0.5)
	return r


static func plant(parent: Node, pos: Vector3, s: float = 1.0) -> Node3D:
	var r := _root(parent, pos, 0.0, "Plant")
	Kit.cyl(r, 0.14 * s, 0.1 * s, 0.25 * s, Vector3(0, 0.125 * s, 0), Kit.mat("#c76b47", 0.8))
	var leaf := Kit.shader_mat("res://shaders/foliage.gdshader", {"color_a": Color("#2c5a2a"), "color_b": Color("#5f8f3a"), "wind_strength": 0.01, "noise_tex": Kit.noise_texture(3, 0.1)})
	var rng := RandomNumberGenerator.new()
	rng.seed = int(pos.x * 100 + pos.z * 37)
	for i in 7:
		var a := i * TAU / 7.0
		Kit.sphere(r, 0.1 * s, Vector3(cos(a) * 0.1 * s, (0.35 + rng.randf() * 0.25) * s, sin(a) * 0.1 * s), leaf, Vector3(1.0, 1.4, 0.7))
	Kit.sphere(r, 0.13 * s, Vector3(0, 0.55 * s, 0), leaf)
	return r


static func rug(parent: Node, pos: Vector3, size: Vector2, color: String, yaw: float = 0.0) -> Node3D:
	var r := _root(parent, pos, yaw, "Rug")
	var m := Kit.box(r, Vector3(size.x, 0.012, size.y), Vector3(0, 0.006, 0), fabric(color))
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Kit.box(r, Vector3(size.x - 0.2, 0.013, size.y - 0.2), Vector3(0, 0.007, 0), fabric(Color(color).lightened(0.2).to_html()))
	return r


static func kitchen(parent: Node, pos: Vector3, yaw: float, length: float) -> Node3D:
	var r := _root(parent, pos, yaw, "Kitchen")
	var front := Kit.mat("#e9e4da", 0.45)
	var top := Kit.mat("#4b4f55", 0.35, 0.0, {"noise": true, "noise_seed": 30, "noise_freq": 2.0, "noise_dark": 0.85})
	Kit.box(r, Vector3(length, 0.86, 0.62), Vector3(0, 0.43, 0), front)
	Kit.box(r, Vector3(length + 0.04, 0.04, 0.66), Vector3(0, 0.88, 0.02), top)
	var n := int(length / 0.6)
	for i in n:
		var x := -length / 2 + 0.3 + i * 0.6
		Kit.box(r, Vector3(0.56, 0.78, 0.01), Vector3(x, 0.43, 0.312), Kit.mat("#f1ede5", 0.4))
		Kit.box(r, Vector3(0.18, 0.02, 0.025), Vector3(x, 0.74, 0.33), Kit.mat("#9a9da2", 0.25, 0.9))
	# Hängeschränke
	Kit.box(r, Vector3(length, 0.7, 0.35), Vector3(0, 1.85, -0.14), front)
	# Spüle + Hahn
	Kit.box(r, Vector3(0.5, 0.05, 0.4), Vector3(length / 2 - 0.6, 0.885, 0.02), Kit.mat("#c4c8cc", 0.2, 0.9))
	Kit.cyl(r, 0.015, 0.015, 0.25, Vector3(length / 2 - 0.6, 1.02, -0.2), Kit.mat("#c4c8cc", 0.15, 1.0))
	Kit.box(r, Vector3(0.02, 0.02, 0.15), Vector3(length / 2 - 0.6, 1.14, -0.13), Kit.mat("#c4c8cc", 0.15, 1.0))
	# Kochfeld & Kleinkram
	Kit.box(r, Vector3(0.55, 0.01, 0.5), Vector3(-length / 2 + 0.6, 0.905, 0.02), Kit.mat("#111111", 0.1, 0.2))
	Kit.cyl(r, 0.09, 0.08, 0.16, Vector3(-length / 2 + 1.25, 0.98, -0.12), Kit.mat("#c84c3c", 0.4))
	Kit.cyl(r, 0.06, 0.06, 0.22, Vector3(0.1, 1.0, -0.18), Kit.mat("#d9c7a3", 0.6))
	return r


static func fridge(parent: Node, pos: Vector3, yaw: float) -> Node3D:
	var r := _root(parent, pos, yaw, "Fridge")
	Kit.box(r, Vector3(0.62, 1.85, 0.64), Vector3(0, 0.925, 0), Kit.mat("#eceae6", 0.3, 0.1))
	Kit.box(r, Vector3(0.6, 0.01, 0.02), Vector3(0, 1.2, 0.325), Kit.mat("#b9b9b9", 0.3))
	Kit.box(r, Vector3(0.03, 0.4, 0.03), Vector3(0.24, 1.45, 0.34), Kit.mat("#9a9da2", 0.25, 0.9))
	Kit.box(r, Vector3(0.03, 0.4, 0.03), Vector3(0.24, 0.85, 0.34), Kit.mat("#9a9da2", 0.25, 0.9))
	# Magnet-Zettel
	Kit.box(r, Vector3(0.12, 0.15, 0.005), Vector3(-0.1, 1.5, 0.325), Kit.mat("#fff4a8", 0.9))
	Kit.box(r, Vector3(0.1, 0.1, 0.005), Vector3(0.05, 1.62, 0.325), Kit.mat("#a8d8ff", 0.9))
	return r


static func water_bottle(parent: Node, pos: Vector3) -> Node3D:
	var r := _root(parent, pos, 0.0, "Bottle")
	Kit.cyl(r, 0.04, 0.04, 0.24, Vector3(0, 0.12, 0), Kit.mat("#4aa3c9", 0.25, 0.3, {"clearcoat": true}))
	Kit.cyl(r, 0.025, 0.035, 0.03, Vector3(0, 0.255, 0), Kit.mat("#2b2f33", 0.4))
	Kit.torus(r, 0.012, 0.02, Vector3(0, 0.285, 0), Kit.mat("#2b2f33", 0.4), Vector3(PI / 2, 0, 0))
	return r


static func coat_rack(parent: Node, pos: Vector3, yaw: float) -> Node3D:
	var r := _root(parent, pos, yaw, "CoatRack")
	var w := wood("#7a5536")
	Kit.box(r, Vector3(1.2, 0.08, 0.04), Vector3(0, 1.75, 0), w)
	Kit.box(r, Vector3(1.2, 0.3, 0.3), Vector3(0, 2.0, 0.1), w)
	for i in 4:
		Kit.cyl(r, 0.015, 0.015, 0.1, Vector3(-0.45 + i * 0.3, 1.72, 0.06), Kit.mat("#b0b3b8", 0.3, 0.9), Vector3(PI / 2.4, 0, 0))
	# Schuhbank
	Kit.box(r, Vector3(1.0, 0.45, 0.35), Vector3(0, 0.225, 0.12), w)
	Kit.sphere(r, 0.06, Vector3(-0.25, 0.48, 0.12), Kit.mat("#6b4428", 0.6), Vector3(1, 0.6, 2.0))
	Kit.sphere(r, 0.06, Vector3(-0.1, 0.48, 0.12), Kit.mat("#6b4428", 0.6), Vector3(1, 0.6, 2.0))
	return r


static func jacket(parent: Node, pos: Vector3) -> Node3D:
	var r := _root(parent, pos, 0.0, "Jacket")
	var m := Kit.mat("#2a2a2e", 0.45, 0.0, {"rim": true})
	Kit.capsule(r, 0.16, 0.6, Vector3(0, -0.3, 0), m, Vector3.ZERO, Vector3(1.1, 1, 0.45))
	Kit.capsule(r, 0.05, 0.5, Vector3(0.17, -0.3, 0.02), m, Vector3(0, 0, 0.12))
	Kit.capsule(r, 0.05, 0.5, Vector3(-0.17, -0.3, 0.02), m, Vector3(0, 0, -0.12))
	return r


static func leash(parent: Node, pos: Vector3, color: String = "#c0392b", long: bool = false) -> Node3D:
	var r := _root(parent, pos, 0.0, "Leash")
	var m := Kit.mat(color, 0.6)
	if long:
		for i in 4:
			Kit.torus(r, 0.11 - i * 0.004, 0.125 - i * 0.004, Vector3(0, -0.13 - i * 0.012, 0.01 * i), m, Vector3(PI / 2, 0, 0))
	else:
		Kit.torus(r, 0.06, 0.075, Vector3(0, -0.07, 0), m, Vector3(PI / 2, 0, 0))
		Kit.box(r, Vector3(0.02, 0.35, 0.01), Vector3(0, -0.3, 0), m)
		Kit.box(r, Vector3(0.03, 0.05, 0.02), Vector3(0, -0.5, 0), Kit.mat("#b0b3b8", 0.3, 0.9))
	return r


static func desk(parent: Node, pos: Vector3, yaw: float) -> Node3D:
	var r := _root(parent, pos, yaw, "Desk")
	var w := wood("#b88a5a")
	Kit.box(r, Vector3(1.3, 0.04, 0.65), Vector3(0, 0.74, 0), w)
	for x: float in [-0.6, 0.6]:
		Kit.box(r, Vector3(0.04, 0.74, 0.6), Vector3(x, 0.37, 0), w)
	# Laptop
	Kit.box(r, Vector3(0.36, 0.02, 0.25), Vector3(-0.15, 0.77, 0.05), Kit.mat("#8e939a", 0.3, 0.7))
	var scr := Kit.box(r, Vector3(0.36, 0.24, 0.012), Vector3(-0.15, 0.89, -0.08), Kit.mat("#8e939a", 0.3, 0.7), Vector3(-0.25, 0, 0))
	scr.name = "Screen"
	Kit.box(r, Vector3(0.33, 0.2, 0.002), Vector3(-0.15, 0.89, -0.072), Kit.mat("#2d4a6b", 0.2, 0.0, {"emission": "#5a8fc0", "emission_energy": 0.6}), Vector3(-0.25, 0, 0))
	# Lampe
	Kit.cyl(r, 0.07, 0.08, 0.02, Vector3(0.5, 0.76, -0.2), Kit.mat("#2b2b2b", 0.4))
	Kit.cyl(r, 0.01, 0.01, 0.35, Vector3(0.5, 0.93, -0.2), Kit.mat("#2b2b2b", 0.4))
	Kit.cyl(r, 0.04, 0.09, 0.12, Vector3(0.45, 1.1, -0.15), Kit.mat("#e6c07b", 0.5), Vector3(0.6, 0, 0.3))
	# Stuhl
	Kit.box(r, Vector3(0.45, 0.05, 0.45), Vector3(0, 0.46, 0.55), wood("#5b3d27"))
	Kit.box(r, Vector3(0.45, 0.45, 0.04), Vector3(0, 0.72, 0.78), wood("#5b3d27"))
	for x: float in [-0.2, 0.2]:
		for z: float in [0.35, 0.75]:
			Kit.box(r, Vector3(0.035, 0.46, 0.035), Vector3(x, 0.23, z), wood("#5b3d27"))
	# Stifte, Notizbuch
	Kit.box(r, Vector3(0.16, 0.015, 0.22), Vector3(0.25, 0.765, 0.1), Kit.mat("#c99a3a", 0.8), Vector3(0, 0.2, 0))
	return r


static func sunglasses_prop(parent: Node, pos: Vector3) -> Node3D:
	var r := _root(parent, pos, 0.3, "Sunglasses")
	var f := Kit.mat("#18181a", 0.3, 0.3)
	var l := Kit.mat("#1d2a2a", 0.05, 0.5)
	for sx: int in [-1, 1]:
		Kit.box(r, Vector3(0.055, 0.004, 0.04), Vector3(0.033 * sx, 0.02, 0), l)
		Kit.box(r, Vector3(0.004, 0.004, 0.12), Vector3(0.06 * sx, 0.012, -0.06), f)
	Kit.box(r, Vector3(0.02, 0.006, 0.006), Vector3(0, 0.022, 0.0), f)
	return r


static func bookshelf(parent: Node, pos: Vector3, yaw: float) -> Node3D:
	var r := _root(parent, pos, yaw, "Shelf")
	var w := wood("#8a6242")
	Kit.box(r, Vector3(1.0, 2.0, 0.32), Vector3(0, 1.0, 0), w)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var colors := ["#7a3b2e", "#2e5a7a", "#c9a24a", "#3d6b4f", "#8a5a8f", "#d0c8b8", "#4a4a4a"]
	for shelf in 4:
		var y := 0.2 + shelf * 0.45
		Kit.box(r, Vector3(0.94, 0.02, 0.3), Vector3(0, y - 0.02, 0.02), wood("#9b7352"))
		var x := -0.42
		while x < 0.38:
			var bw := rng.randf_range(0.03, 0.06)
			var bh := rng.randf_range(0.24, 0.34)
			Kit.box(r, Vector3(bw, bh, 0.22), Vector3(x + bw / 2, y + bh / 2, 0.04), Kit.mat(colors[rng.randi() % colors.size()], 0.8))
			x += bw + 0.005
			if rng.randf() < 0.1:
				x += 0.12
	return r


static func dog_bed(parent: Node, pos: Vector3, color: String = "#8c6d5a") -> Node3D:
	var r := _root(parent, pos, 0.0, "DogBed")
	var f := fabric(color)
	Kit.torus(r, 0.32, 0.5, Vector3(0, 0.08, 0), f)
	Kit.cyl(r, 0.4, 0.4, 0.06, Vector3(0, 0.03, 0), fabric("#d8c7b0"))
	# Spielzeug
	Kit.sphere(r, 0.05, Vector3(0.45, 0.05, 0.3), Kit.mat("#e85d3f", 0.5))
	return r


static func floor_lamp(parent: Node, pos: Vector3) -> Node3D:
	var r := _root(parent, pos, 0.0, "FloorLamp")
	Kit.cyl(r, 0.15, 0.17, 0.03, Vector3(0, 0.015, 0), Kit.mat("#2b2b2b", 0.4))
	Kit.cyl(r, 0.015, 0.015, 1.5, Vector3(0, 0.77, 0), Kit.mat("#2b2b2b", 0.4))
	Kit.cyl(r, 0.16, 0.24, 0.3, Vector3(0, 1.58, 0), Kit.mat("#f3e3c3", 0.8, 0.0, {"emission": "#ffd9a0", "emission_energy": 0.4}))
	return r


static func picture(parent: Node, pos: Vector3, yaw: float, size: Vector2, colors: Array) -> Node3D:
	var r := _root(parent, pos, yaw, "Picture")
	Kit.box(r, Vector3(size.x + 0.06, size.y + 0.06, 0.03), Vector3.ZERO, wood("#3a2a1e"))
	# Einfaches abstraktes Landschaftsbild aus Farbflächen
	var h := size.y / colors.size()
	for i in colors.size():
		Kit.box(r, Vector3(size.x, h, 0.005), Vector3(0, size.y / 2 - h / 2 - i * h, 0.016), Kit.mat(colors[i], 0.9))
	return r


static func paint_bucket(parent: Node, pos: Vector3, color: String) -> Node3D:
	var r := _root(parent, pos, 0.0, "Bucket")
	Kit.cyl(r, 0.15, 0.13, 0.3, Vector3(0, 0.15, 0), Kit.mat("#e9e9e9", 0.4, 0.1))
	Kit.cyl(r, 0.145, 0.145, 0.01, Vector3(0, 0.29, 0), Kit.mat(color, 0.3))
	Kit.torus(r, 0.13, 0.14, Vector3(0, 0.3, 0), Kit.mat("#9a9da2", 0.3, 0.8), Vector3(0.3, 0, 0))
	Kit.box(r, Vector3(0.14, 0.12, 0.005), Vector3(0, 0.16, 0.135), Kit.mat(color, 0.6))
	return r


static func ladder(parent: Node, pos: Vector3, yaw: float) -> Node3D:
	var r := _root(parent, pos, yaw, "Ladder")
	var m := Kit.mat("#b8bcc2", 0.3, 0.8)
	for sx: int in [-1, 1]:
		Kit.box(r, Vector3(0.04, 1.7, 0.06), Vector3(0.22 * sx, 0.82, 0.25), m, Vector3(-0.28, 0, 0))
		Kit.box(r, Vector3(0.04, 1.7, 0.06), Vector3(0.22 * sx, 0.82, -0.25), m, Vector3(0.28, 0, 0))
	for i in 5:
		var y := 0.25 + i * 0.3
		var z := 0.47 - y * 0.29
		Kit.box(r, Vector3(0.44, 0.03, 0.1), Vector3(0, y, z), m)
	Kit.box(r, Vector3(0.48, 0.05, 0.25), Vector3(0, 1.62, 0.0), Kit.mat("#d0503c", 0.5))
	return r


static func roller(parent: Node, pos: Vector3, yaw: float = 0.0) -> Node3D:
	var r := _root(parent, pos, yaw, "Roller")
	Kit.box(r, Vector3(0.32, 0.04, 0.38), Vector3(0, 0.02, 0), Kit.mat("#3b3b3b", 0.5))
	Kit.box(r, Vector3(0.28, 0.02, 0.2), Vector3(0, 0.035, -0.06), Kit.mat("#a8c9b8", 0.3))
	Kit.cyl(r, 0.035, 0.035, 0.22, Vector3(0, 0.08, 0.05), Kit.mat("#a8c9b8", 0.9), Vector3(0, 0, PI / 2))
	Kit.cyl(r, 0.012, 0.012, 0.35, Vector3(0.0, 0.12, 0.25), Kit.mat("#d4462e", 0.5), Vector3(1.2, 0, 0))
	return r


static func moving_box(parent: Node, pos: Vector3, size: Vector3, yaw: float = 0.0) -> Node3D:
	var r := _root(parent, pos, yaw, "Box")
	Kit.box(r, size, Vector3(0, size.y / 2, 0), Kit.mat("#c49a64", 0.9, 0.0, {"noise": true, "noise_seed": 50, "noise_freq": 0.6, "noise_dark": 0.88}))
	Kit.box(r, Vector3(size.x + 0.002, 0.005, 0.06), Vector3(0, size.y + 0.001, 0), Kit.mat("#d8c79a", 0.5))
	return r


static func radio(parent: Node, pos: Vector3, yaw: float = 0.0) -> Node3D:
	var r := _root(parent, pos, yaw, "Radio")
	Kit.box(r, Vector3(0.32, 0.18, 0.12), Vector3(0, 0.09, 0), Kit.mat("#3c6e71", 0.4))
	Kit.cyl(r, 0.05, 0.05, 0.01, Vector3(-0.08, 0.09, 0.061), Kit.mat("#222222", 0.6), Vector3(PI / 2, 0, 0))
	Kit.box(r, Vector3(0.1, 0.04, 0.005), Vector3(0.08, 0.12, 0.061), Kit.mat("#f2c46d", 0.3, 0.0, {"emission": "#f2c46d", "emission_energy": 0.6}))
	Kit.cyl(r, 0.004, 0.004, 0.3, Vector3(0.12, 0.3, -0.03), Kit.mat("#aaaaaa", 0.2, 1.0), Vector3(0, 0, -0.4))
	return r


static func album(parent: Node, pos: Vector3, yaw: float = 0.0) -> Node3D:
	var r := _root(parent, pos, yaw, "Album")
	Kit.box(r, Vector3(0.3, 0.04, 0.24), Vector3(0, 0.02, 0), Kit.mat("#8c3b3b", 0.6))
	Kit.box(r, Vector3(0.28, 0.035, 0.22), Vector3(0.008, 0.021, 0), Kit.mat("#f3ece0", 0.9))
	Kit.box(r, Vector3(0.08, 0.002, 0.06), Vector3(0, 0.041, 0), Kit.mat("#d9b26f", 0.4, 0.6))
	return r


static func window_frame(parent: Node, pos: Vector3, yaw: float, size: Vector2) -> Node3D:
	var r := _root(parent, pos, yaw, "Window")
	var fm := Kit.mat("#f4f1ea", 0.4)
	var t := 0.07
	Kit.box(r, Vector3(size.x, t, 0.12), Vector3(0, size.y / 2, 0), fm)
	Kit.box(r, Vector3(size.x, t, 0.2), Vector3(0, -size.y / 2, 0.04), fm)
	Kit.box(r, Vector3(t, size.y, 0.12), Vector3(-size.x / 2, 0, 0), fm)
	Kit.box(r, Vector3(t, size.y, 0.12), Vector3(size.x / 2, 0, 0), fm)
	Kit.box(r, Vector3(t * 0.7, size.y, 0.08), Vector3(0, 0, 0), fm)
	var glass := ShaderMaterial.new()
	glass.shader = load("res://shaders/water_glass.gdshader")
	var g := Kit.quad(r, size, Vector3(0, 0, -0.01), glass)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Vorhänge
	var cm := fabric("#e8dcc4")
	for sx: int in [-1, 1]:
		for k in 4:
			Kit.capsule(r, 0.05, size.y + 0.25, Vector3(sx * (size.x / 2 + 0.12 + k * 0.06), -0.05, 0.12), cm, Vector3.ZERO, Vector3(1, 1, 0.6))
	return r


static func door(parent: Node, pos: Vector3, yaw: float) -> Node3D:
	var r := _root(parent, pos, yaw, "Door")
	Kit.box(r, Vector3(0.95, 2.1, 0.05), Vector3(0, 1.05, 0), Kit.mat("#f0ece4", 0.45))
	for y: float in [0.55, 1.45]:
		Kit.box(r, Vector3(0.7, 0.6, 0.01), Vector3(0, y, 0.03), Kit.mat("#e6e1d8", 0.5))
	Kit.box(r, Vector3(1.1, 2.2, 0.03), Vector3(0, 1.1, -0.02), Kit.mat("#d9d3c7", 0.5))
	Kit.sphere(r, 0.03, Vector3(0.36, 1.0, 0.06), Kit.mat("#b49a5a", 0.25, 0.9))
	return r


static func key(parent: Node, pos: Vector3) -> Node3D:
	var r := _root(parent, pos, 0.0, "Key")
	Kit.torus(r, 0.012, 0.02, Vector3.ZERO, Kit.mat("#c9c9c9", 0.25, 0.9), Vector3(PI / 2, 0, 0))
	Kit.box(r, Vector3(0.025, 0.004, 0.05), Vector3(0, 0, 0.035), Kit.mat("#202020", 0.4))
	Kit.box(r, Vector3(0.008, 0.003, 0.04), Vector3(0, 0, 0.08), Kit.mat("#c9c9c9", 0.25, 0.9))
	return r


static func bench(parent: Node, pos: Vector3, yaw: float) -> Node3D:
	var r := _root(parent, pos, yaw, "Bench")
	var w := wood("#7d5a3a")
	for i in 3:
		Kit.box(r, Vector3(1.6, 0.04, 0.12), Vector3(0, 0.45, -0.14 + i * 0.14), w)
	for i in 2:
		Kit.box(r, Vector3(1.6, 0.12, 0.04), Vector3(0, 0.65 + i * 0.16, -0.24), w, Vector3(-0.15, 0, 0))
	for x: float in [-0.7, 0.7]:
		Kit.box(r, Vector3(0.08, 0.45, 0.4), Vector3(x, 0.22, -0.02), Kit.mat("#3a3a3a", 0.5, 0.6))
	return r


static func signboard(parent: Node, pos: Vector3, yaw: float, title: String, lines: Array) -> Node3D:
	var r := _root(parent, pos, yaw, "Sign")
	var w := wood("#6b4a2e")
	Kit.box(r, Vector3(0.1, 1.8, 0.1), Vector3(-0.45, 0.9, 0), w)
	Kit.box(r, Vector3(0.1, 1.8, 0.1), Vector3(0.45, 0.9, 0), w)
	Kit.box(r, Vector3(1.1, 0.75, 0.05), Vector3(0, 1.35, 0.03), wood("#9b7352"))
	Kit.box(r, Vector3(1.25, 0.08, 0.2), Vector3(0, 1.8, 0.03), w)
	var l := Kit.label3d(r, title, Vector3(0, 1.62, 0.06), 40, Color("#2a1a0e"))
	l.font_size = 42
	var body := "\n".join(lines)
	var b := Kit.label3d(r, body, Vector3(0, 1.32, 0.06), 30, Color("#2a1a0e"))
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return r

extends ChapterBase
## Kapitel III – Der Waldweg (Einstieg, Weggabelung, Lichtung, Aussichtspunkt) und der Epilog
## (Wald-Erinnerung bei Sonnenuntergang). Die beiden gehen nebeneinander – kein Händchenhalten.
## Fortschritt wird über Wegsperren (aus dem NavMesh ausgeschnitten) gesteuert, die sich je nach
## Rätselstand öffnen; danach wird das NavMesh neu gebacken.

const S := Vector3(0, 0, 0)
const A := Vector3(0.5, 0, 9)
const F := Vector3(2, 0, 16)
const E := Vector3(5, 0, 33)
const C := Vector3(5, 0, 39.5)
const V := Vector3(8, 0, 50)
const STUMP := Vector3(7.0, 0, 41.0)
const BENCH := Vector3(-8.7, 0, 27.4)

var SHORT := [F, Vector3(6, 0, 22), Vector3(6.5, 0, 28), E]
var LONG := [F, Vector3(-3, 0, 21), Vector3(-7, 0, 27), Vector3(-5, 0, 33), Vector3(0, 0, 35.5), E]
var MAIN := [Vector3(0, 0, -4), S, A, F]
var TO_VIEW := [E, C, Vector3(7, 0, 45), V]
## Kamerapositionen – dort keine Bäume, damit nichts das Bild verdeckt
var CAM_SPOTS := [Vector3(-3.5, 0, -5.5), Vector3(-1.5, 0, 10.5), Vector3(9.5, 0, 20.0), Vector3(-2.0, 0, 23.0), Vector3(1.0, 0, 33.5),
	Vector3(6.0, 0, 43.0), Vector3(6.8, 0, 46.2), Vector3(4.8, 0, 39.4), Vector3(2.2, 0, 14.6), Vector3(-6.1, 0, 26.4)]

var props: Dictionary = {}
var denise: Actor
var smoky: Actor
var dog: Actor
var leash_stefan: LeashLine
var leash_denise: LeashLine
var gates_root: Node3D
var _gate_key := ""
var _tangle_dog: Actor


func build_world() -> void:
	var epi := part == "epilog"
	env_info = EnvBuilder.build(self, "sunset_view" if epi else "golden_forest", false)
	gates_root = Node3D.new()
	gates_root.name = "Gates"
	nav.add_child(gates_root)
	_build_forest()
	_build_cameras()
	if epi:
		add_actor("Stefan", "july8", V + Vector3(-0.7, 0, -1.6), 0.0)
		set_player("Stefan")
		denise = add_actor("Denise", "meeting", V + Vector3(0.7, 0, -1.4), 0.0)
		dog = add_actor("Racker", "", V + Vector3(1.8, 0, -2.6), -0.6)
		smoky = add_actor("Smoky", "", V + Vector3(-1.9, 0, -2.4), 0.6)
		dog.rig.pose = "lie"
		smoky.rig.pose = "lie"
	else:
		add_actor("Stefan", "meeting", S + Vector3(-0.6, 0, 0.5), 0.0)
		set_player("Stefan")
		denise = add_actor("Denise", "meeting", S + Vector3(0.6, 0, 0.7), 0.0)
		dog = add_actor(GameState.first_meeting_dog(), "", S + Vector3(1.3, 0, 0.2), 0.0)
		smoky = add_actor("Smoky", "", S + Vector3(-1.3, 0, 0.1), 0.0)
		leash_stefan = LeashLine.attach(self, player, smoky, "#c0392b")
		leash_denise = LeashLine.attach(self, denise, dog, "#2f5f9a")
		_follow_all()
	add_actor_hotspot("denise", denise, Vector3(0.8, 1.8, 0.8), 1.3)
	add_actor_hotspot("smoky", smoky, Vector3(0.9, 0.9, 1.1), 1.1)
	add_actor_hotspot("meetdog", dog, Vector3(0.9, 0.9, 1.1), 1.2)
	_build_hotspots()
	_update_gates(true)
	Audio.set_ambience(["amb_forest"] if not epi else ["amb_forest", "amb_crickets"])


func _follow_all() -> void:
	denise.set_follow(player, Vector3(1.05, 0, 0.1), 1.4)
	smoky.set_follow(player, Vector3(-0.8, 0, 0.6), 1.4)
	dog.set_follow(denise, Vector3(0.8, 0, 0.6), 1.4)


# ---------- Welt ----------

func _walk_segment(a: Vector3, b: Vector3, width: float) -> void:
	var d := b - a
	var yaw := atan2(d.x, d.z)
	Kit.static_box(nav, Vector3(width, 0.1, d.length() + width * 0.5), (a + b) / 2.0 - Vector3(0, 0.05, 0), Kit.LAYER_WALK, Vector3(0, yaw, 0))


func _walk_poly(points: Array, width: float) -> void:
	for i in points.size() - 1:
		_walk_segment(points[i], points[i + 1], width)


func _build_forest() -> void:
	var w := world
	Nature.ground(w, Vector2(160, 110), Vector3(0, -0.02, -0.5), "#46512a", 72)
	# Wege (sichtbar) und begehbare Flächen
	for poly in [MAIN, SHORT, LONG, TO_VIEW]:
		Nature.path_strip(w, poly, 2.2)
		_walk_poly(poly, 2.6)
	# Lichtung und Aussichtsplattform
	walk_floor(Vector3(8.5, 0.1, 7.0), C)
	walk_floor(Vector3(7.0, 0.1, 4.0), V + Vector3(0, 0, -0.4))
	var meadow := Kit.mat("#6f7f35", 0.95, 0.0, {"noise": true, "noise_seed": 401, "noise_freq": 0.3, "noise_dark": 0.7, "noise_scale": 0.3})
	var md := Kit.cyl(w, 5.0, 5.0, 0.02, C + Vector3(0, 0.004, 0), meadow, Vector3.ZERO, 32)
	md.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Aussicht: Geländer, Tal, Hügel
	var rail := Kit.mat("#6b5038", 0.9, 0.0, {"noise": true, "noise_seed": 12, "noise_freq": 0.6})
	for i in 7:
		Kit.box(w, Vector3(0.12, 1.0, 0.12), V + Vector3(-3.0 + i, 0.5, 1.8), rail)
	Kit.box(w, Vector3(6.4, 0.08, 0.1), V + Vector3(0, 0.95, 1.8), rail)
	Kit.box(w, Vector3(6.4, 0.08, 0.1), V + Vector3(0, 0.55, 1.8), rail)
	block(Vector3(6.8, 1, 0.3), V + Vector3(0, 0, 1.9))
	var valley := Kit.mat("#58683a", 1.0, 0.0, {"noise": true, "noise_seed": 402, "noise_freq": 0.02, "noise_dark": 0.7, "noise_scale": 0.03})
	Kit.box(w, Vector3(200, 1, 120), Vector3(0, -14, 120), valley)
	Kit.box(w, Vector3(160, 14, 3), Vector3(0, -7.2, V.z + 3.6), Kit.mat("#5c4d38", 1.0, 0.0, {"noise": true, "noise_seed": 403, "noise_freq": 0.3}))
	Nature.hills(w, V + Vector3(0, 0, 10), 14, 110, 404, "#4e6236")
	# Fluss im Tal (schimmerndes Band)
	var river := Kit.mat("#9cc4d8", 0.05, 0.3, {"emission": "#ffc890", "emission_energy": 0.25})
	Kit.box(w, Vector3(220, 0.05, 5), Vector3(0, -13.4, 95), river, Vector3(0, 0.25, 0))
	_build_valley(w)
	# Gabelungstafel, Bank, Baumstumpf
	props["sign"] = Props.signboard(w, F + Vector3(1.8, 0, -0.4), -PI / 2 + 0.3, "Rundwege", ["← Rundweg am Hang · 2,8 km", "Kurzer Weg zur Lichtung · 1,2 km →"])
	block(Vector3(1.3, 1, 0.4), F + Vector3(1.8, 0, -0.4), Vector3(0, -PI / 2 + 0.3, 0))
	props["bench"] = Props.bench(w, BENCH, PI / 2)
	block(Vector3(0.6, 1, 1.7), BENCH)
	var stump := Node3D.new()
	stump.position = STUMP
	w.add_child(stump)
	Kit.cyl(stump, 0.32, 0.4, 0.45, Vector3(0, 0.22, 0), Nature.bark_mat())
	Kit.cyl(stump, 0.3, 0.3, 0.02, Vector3(0, 0.455, 0), Kit.mat("#c9a77a", 0.9, 0.0, {"noise": true, "noise_seed": 405, "noise_freq": 2.0, "noise_dark": 0.8}))
	props["stump"] = stump
	block_cyl(0.45, STUMP)
	if part == "epilog":
		props["vbench"] = Props.bench(w, V + Vector3(0, 0, 0.6), 0.0)
		block(Vector3(1.7, 1, 0.6), V + Vector3(0, 0, 0.6))
	# Blumen auf der Lichtung
	var rng := RandomNumberGenerator.new()
	rng.seed = 406
	for i in 60:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 4.6
		var p := C + Vector3(cos(a) * r, 0.12, sin(a) * r)
		var col: String = ["#f2e9a0", "#e8b5d8", "#ffffff", "#b9c8ff"][i % 4]
		Kit.sphere(w, 0.035, p, Kit.mat(col, 0.6, 0.0, {"sss": true}), Vector3.ONE, 6).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Wald
	var all_paths := [MAIN, SHORT, LONG, TO_VIEW]
	var avoid := func(p: Vector3) -> bool:
		for c: Vector3 in CAM_SPOTS:
			if Vector2(p.x - c.x, p.z - c.z).length() < 3.2:
				return true
		for poly in all_paths:
			if Nature.dist_to_polyline(p, poly) < 2.4:
				return true
		if p.distance_to(C) < 6.0 or (p.z > 46.5 and absf(p.x - V.x) < 9):
			return true
		return p.z > 52.0
	Nature.forest(w, Rect2(-30, -10, 60, 62), 230, 410, avoid)
	Nature.conifers(w, Rect2(-30, 20, 60, 30), 50, 411, avoid)
	Nature.bushes(w, Rect2(-20, -6, 40, 56), 140, 412, avoid)
	Nature.ferns(w, Rect2(-16, -6, 32, 54), 220, 413, avoid)
	Nature.grass(w, Rect2(-14, -6, 28, 58), 11000, 414, func(p: Vector3) -> bool:
		for poly in all_paths:
			if Nature.dist_to_polyline(p, poly) < 1.2:
				return true
		return p.z > 51.5)
	Nature.rocks(w, Rect2(-16, -6, 32, 54), 22, 415, avoid)
	Nature.motes(w, Vector3(2, 1.6, 20), Vector3(10, 1.4, 22), 260, "#ffe7b0")
	# Lichtstrahlen durch das Blätterdach
	for i in 4:
		var sp := SpotLight3D.new()
		sp.position = Vector3(-4 + i * 4.0, 9, 6 + i * 9)
		sp.rotation_degrees = Vector3(-70, 30, 0)
		sp.spot_angle = 14
		sp.spot_range = 16
		sp.light_energy = 2.0
		sp.light_color = Color("#ffcf8a")
		sp.light_volumetric_fog_energy = 4.0
		sp.shadow_enabled = false
		world.add_child(sp)


## Blick vom Aussichtspunkt: Felder, Waldinseln, ein kleines Dorf am Fluss
func _build_valley(w: Node3D) -> void:
	var valley := Node3D.new()
	valley.name = "Valley"
	valley.position = Vector3(0, -13.5, 0)
	w.add_child(valley)
	var rng := RandomNumberGenerator.new()
	rng.seed = 430
	# Feldflickenteppich
	var field_cols := ["#7d8a3c", "#a39a4a", "#6a7a36", "#b8a85a", "#5f7034", "#8f9346"]
	for i in 46:
		var p := Vector3(rng.randf_range(-90, 110), 0.03 + i * 0.002, rng.randf_range(66, 170))
		var sz := Vector3(rng.randf_range(10, 26), 0.05, rng.randf_range(8, 20))
		var fm := Kit.mat(field_cols[i % field_cols.size()], 1.0, 0.0, {"noise": true, "noise_seed": 440 + i, "noise_freq": 0.08, "noise_dark": 0.85, "noise_scale": 0.08})
		var f := Kit.box(valley, sz, p, fm, Vector3(0, rng.randf_range(-0.3, 0.3), 0))
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Waldinseln und Baumreihen
	var river_avoid := func(p: Vector3) -> bool:
		# Flussband (gedreht um 0.25 rad) und Dorf frei lassen
		var d := (p.z - 95.0) * cos(0.25) - p.x * sin(0.25)
		if absf(d) < 5.0:
			return true
		return Vector2(p.x - 18.0, p.z - 104.0).length() < 14.0
	Nature.forest(valley, Rect2(-110, 82, 230, 95), 380, 431, func(p: Vector3) -> bool:
		if river_avoid.call(p):
			return true
		# nur in Inseln wachsen lassen
		var n := sin(p.x * 0.07) * cos(p.z * 0.09) + sin(p.x * 0.031 + p.z * 0.05)
		return n < 0.55, Vector2(0.9, 1.4))
	# Dorf
	var wall_cols := ["#e9e0cc", "#d9c7a8", "#c98f6a", "#efe7d6"]
	var roof_m := Kit.mat("#8c3b2a", 0.8)
	for i in 14:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 11.0
		var hp := Vector3(18.0 + cos(a) * r, 0, 104.0 + sin(a) * r)
		var yaw := rng.randf_range(-0.4, 0.4) + (PI / 2 if i % 2 == 0 else 0.0)
		var hw := rng.randf_range(2.0, 3.0)
		var hd := rng.randf_range(3.0, 4.5)
		var hh := rng.randf_range(2.6, 3.6)
		var h := Node3D.new()
		h.position = hp
		h.rotation.y = yaw
		valley.add_child(h)
		Kit.box(h, Vector3(hw * 2, hh, hd * 2), Vector3(0, hh / 2, 0), Kit.mat(wall_cols[i % wall_cols.size()], 0.9))
		for sx: int in [-1, 1]:
			Kit.box(h, Vector3(hw * 1.2, 0.25, hd * 2 + 0.5), Vector3(sx * hw * 0.5, hh + hw * 0.42, 0), roof_m, Vector3(0, 0, -sx * 0.7))
	# Kirchturm
	Kit.box(valley, Vector3(2.2, 7, 2.2), Vector3(20, 3.5, 104), Kit.mat("#e6dccb", 0.9))
	Kit.cyl(valley, 0.05, 1.7, 3.5, Vector3(20, 8.75, 104), Kit.mat("#3f5b52", 0.6, 0.3), Vector3.ZERO, 4)


func _build_cameras() -> void:
	var d := director
	d.add_shot("entry", Vector3(-3.5, 2.4, -5.5), Vector3(0.5, 1.0, 6.0), 55, AABB(Vector3(-6, -1, -6), Vector3(12, 5, 13)), 0.4)
	d.add_shot("fork", Vector3(-1.5, 2.6, 10.5), Vector3(2.5, 1.0, 18.0), 58, AABB(Vector3(-4, -1, 7), Vector3(13, 5, 12)), 0.35)
	d.add_shot("short", Vector3(9.5, 2.4, 20.0), Vector3(5.5, 0.9, 28.0), 55, AABB(Vector3(3, -1, 19), Vector3(8, 5, 12)), 0.4)
	d.add_shot("long", Vector3(-2.0, 2.6, 23.0), Vector3(-6.5, 0.9, 29.0), 58, AABB(Vector3(-11, -1, 18.5), Vector3(13, 5, 18)), 0.4)
	d.add_shot("clearing", Vector3(1.0, 2.8, 33.5), Vector3(5.5, 0.6, 40.5), 58, AABB(Vector3(-1, -1, 31), Vector3(13, 5, 12)), 0.3)
	d.add_shot("view", Vector3(6.0, 2.2, 43.0), Vector3(8.5, 0.8, 52.0), 60, AABB(Vector3(2, -1, 43), Vector3(13, 5, 10)), 0.3)
	d.add_shot("panorama", V + Vector3(-1.2, 1.5, -3.8), V + Vector3(2.5, -2.0, 30.0), 62)
	d.add_shot("stump", STUMP + Vector3(-2.2, 1.3, -1.6), STUMP + Vector3(0, 0.3, 0), 45)
	d.add_shot("sign_close", F + Vector3(0.2, 1.6, -1.4), F + Vector3(1.8, 1.3, -0.4), 45)
	d.add_shot("bench_close", BENCH + Vector3(2.6, 1.3, -1.0), BENCH + Vector3(0, 0.8, 0), 45)
	d.add_dynamic_shot("walk_side", func():
		var p := player.global_position
		var fwd := Vector3(sin(player.rotation.y), 0, cos(player.rotation.y))
		var right := Vector3(-fwd.z, 0, fwd.x)
		return {"pos": p + fwd * 3.2 - right * 1.6 + Vector3(0, 1.5, 0), "look": p + right * 0.5 + Vector3(0, 1.1, 0)}, 45)
	d.add_dynamic_shot("two_shot", func():
		var a := player.head_position()
		var b := denise.head_position()
		var mid := (a + b) / 2.0
		var across := (b - a)
		across.y = 0
		var n := Vector3(-across.z, 0, across.x).normalized()
		var fwd := Vector3(sin(player.rotation.y), 0, cos(player.rotation.y))
		if n.dot(fwd) < 0:
			n = -n
		return {"pos": mid + n * 2.4 + Vector3(0, 0.1, 0), "look": mid - Vector3(0, 0.1, 0)}, 40)
	d.add_dynamic_shot("backs", func():
		var mid := (player.global_position + denise.global_position) / 2.0
		return {"pos": mid + Vector3(-0.4, 1.7, -3.2), "look": mid + Vector3(0.6, 0.6, 8.0)}, 50)
	d.start("view" if part == "epilog" else "entry")


func _build_hotspots() -> void:
	var defs := {
		"sign": [F + Vector3(1.8, 1.35, -0.4), Vector3(1.3, 0.9, 0.4), F + Vector3(0.6, 0, -0.6), ["sign"]],
		"bench": [BENCH + Vector3(0, 0.6, 0), Vector3(0.7, 1.0, 1.7), BENCH + Vector3(1.1, 0, 0), ["bench"]],
		"gate_clearing": [E + Vector3(0, 1.0, 2.3), Vector3(3.0, 2.0, 0.6), E + Vector3(0, 0, 1.0), []],
		"stump": [STUMP + Vector3(0, 0.3, 0), Vector3(1.0, 0.7, 1.0), STUMP + Vector3(-1.1, 0, -0.6), ["stump"]],
		"viewpoint": [V + Vector3(0, 0.9, 1.8), Vector3(6.4, 1.6, 0.6), V + Vector3(0, 0, 0.6), []],
		"flowers": [C + Vector3(-2.5, 0.2, 1.5), Vector3(2.0, 0.4, 2.0), C + Vector3(-1.5, 0, 0.5), []],
		"vbench": [V + Vector3(0, 0.6, 0.6), Vector3(1.7, 1.0, 0.7), V + Vector3(0, 0, -0.5), ["vbench"]],
		"sunset": [V + Vector3(0, 2.0, 8.0), Vector3(12.0, 4.0, 1.0), V + Vector3(0, 0, 0.8), []],
	}
	for id in defs:
		if Data.hotspot_def(scene_id, id).is_empty():
			continue
		var d: Array = defs[id]
		var meshes: Array = []
		for k in d[3]:
			if props.has(k):
				meshes.append(props[k])
		add_hotspot(id, d[0], d[1], d[2], meshes)


# ---------- Wegsperren ----------

func _gate_list() -> Array:
	if part == "epilog":
		return []
	var g: Array = []
	var chosen_short := GameState.has_flag("ch3_path_short")
	var chosen_long := GameState.has_flag("ch3_path_long")
	if not chosen_short:
		g.append("short")
	if not chosen_long:
		g.append("long")
	if not GameState.has_flag("ch3_talked"):
		g.append("clearing")
	if not GameState.has_flag("ch3_tangle_solved"):
		g.append("view")
	return g


func _gate_box(id: String) -> void:
	match id:
		"short":
			_block_on(SHORT[0], SHORT[1], 0.35)
		"long":
			_block_on(LONG[0], LONG[1], 0.35)
		"clearing":
			_block_on(E, C, 0.33)
		"view":
			_block_on(C, TO_VIEW[2], 0.55)


func _block_on(a: Vector3, b: Vector3, tt: float) -> void:
	var p := a.lerp(b, tt)
	var d := b - a
	var yaw := atan2(d.x, d.z)
	Kit.static_box(gates_root, Vector3(4.0, 1.0, 0.5), Vector3(p.x, 0.5, p.z), Kit.LAYER_BLOCK, Vector3(0, yaw, 0))


func _update_gates(initial: bool = false) -> void:
	var list := _gate_list()
	var key := ",".join(PackedStringArray(list))
	if key == _gate_key:
		return
	_gate_key = key
	for c in gates_root.get_children():
		gates_root.remove_child(c)
		c.free()
	for id in list:
		_gate_box(id)
	if not initial:
		nav.bake_navigation_mesh(false)


func apply_state() -> void:
	_update_gates()
	if part == "epilog":
		return
	if _tangle_dog == null:
		dog.rig.excitement = 0.7
		smoky.rig.excitement = 0.8


func on_restored() -> void:
	Audio.play_music("tender" if part == "epilog" else "theme")
	if part != "epilog" and GameState.has_flag("ch3_tangle_started") and not GameState.has_flag("ch3_tangle_solved"):
		_setup_tangle()


func intro() -> void:
	var flag := "%s_intro_done" % scene_id
	if GameState.has_flag(flag):
		UI.fade_in(0.8)
		Audio.play_music("tender" if part == "epilog" else "theme")
		return
	if part == "epilog":
		await _epi_intro()
	else:
		director.cut("entry")
		UI.fade_in(1.6)
		Audio.play_music("theme")
		await Story.run_effects(["title:Kapitel III – Der Spaziergang|3. Juli 2015 · abends im Wald"])
		director.cue("walk_side", 1.6)
		player.move_to(A + Vector3(-0.5, 0, -1.0))
		await Story.run_dialogue("ch3_intro")
		director.release()
	GameState.set_flag(flag)
	SaveManager.autosave()


# ---------- Kapitel III: Cinematics ----------

func sign_look() -> void:
	director.cue("sign_close", 1.0)
	await Story.wait(0.6)


func path_chosen() -> void:
	director.release()
	_update_gates()


func bench_sit() -> void:
	director.cue("bench_close", 1.2)
	denise.set_follow(null, Vector3.ZERO)
	var p1 := BENCH + Vector3(0.06, 0, 0.42)
	var p2 := BENCH + Vector3(0.06, 0, -0.42)
	denise.move_to(nav_point(p2 + Vector3(0.8, 0, 0)))
	await player.move_to(nav_point(p1 + Vector3(0.8, 0, 0)))
	player.teleport(p1, PI / 2)
	denise.teleport(p2, PI / 2)
	player.rig.set_pose("sit")
	denise.rig.set_pose("sit")
	smoky.rig.pose = "lie"
	dog.rig.pose = "lie"
	await Story.wait(0.6)


func bench_stand() -> void:
	player.rig.set_pose("stand")
	denise.rig.set_pose("stand")
	await Story.wait(0.4)
	await player.move_to(BENCH + Vector3(1.3, 0, -0.4))
	_follow_all()
	director.release()


func open_clearing() -> void:
	_update_gates()
	director.cue("clearing", 1.6)
	await player.move_to(C + Vector3(-1.5, 0, -1.5))
	director.release()


func _setup_tangle() -> void:
	_tangle_dog = smoky if GameState.has_flag("ch3_tangle_smoky") else dog
	_tangle_dog.set_follow(null, Vector3.ZERO)
	_tangle_dog.teleport(STUMP + Vector3(0.65, 0, 0.35), -PI / 2)
	_tangle_dog.rig.pose = "sit"
	var l := leash_stefan if _tangle_dog == smoky else leash_denise
	l.tangle = 1.0
	l.tangle_anchor = STUMP + Vector3(0, 0.3, 0)


func tangle_start() -> void:
	if GameState.has_item("long_leash"):
		GameState.set_flag("ch3_tangle_smoky")
	director.cue("stump", 1.2)
	_tangle_dog = smoky if GameState.has_flag("ch3_tangle_smoky") else dog
	_tangle_dog.set_follow(null, Vector3.ZERO)
	_tangle_dog.rig.excitement = 1.0
	_tangle_dog.rig.pose = "sniff"
	var path := [STUMP + Vector3(0.7, 0, -0.5), STUMP + Vector3(0.7, 0, 0.6), STUMP + Vector3(-0.6, 0, 0.7), STUMP + Vector3(-0.7, 0, -0.5), STUMP + Vector3(0.65, 0, 0.35)]
	for p in path:
		await _tangle_dog.move_to(nav_point(p), true)
	_setup_tangle()
	GameState.set_flag("ch3_tangle_started")
	await Story.wait(0.4)


func tangle_stop() -> void:
	player.rig.set_emotion("thinking")
	var l := leash_stefan if _tangle_dog == smoky else leash_denise
	l.tangle = 0.8
	_tangle_dog.rig.excitement = 0.4
	await Story.wait(0.6)


func tangle_solve() -> void:
	var holder := player if _tangle_dog == smoky else denise
	holder.face_point(STUMP)
	holder.rig.play_gesture("pet")
	var l := leash_stefan if _tangle_dog == smoky else leash_denise
	var tw := create_tween()
	tw.tween_property(l, "tangle", 0.0, 1.4)
	await Story.wait(1.4)
	l.tangle = 0.0
	_tangle_dog.rig.pose = "stand"
	_tangle_dog.rig.excitement = 0.9
	_tangle_dog.rig.bark()
	_tangle_dog = null
	_follow_all()
	director.release()


func _make_bird() -> Node3D:
	var b := Node3D.new()
	var m := Kit.mat("#2b2622", 0.8)
	Kit.sphere(b, 0.07, Vector3.ZERO, m, Vector3(0.8, 0.7, 1.6), 8)
	var wl := Node3D.new()
	var wr := Node3D.new()
	b.add_child(wl)
	b.add_child(wr)
	Kit.box(wl, Vector3(0.26, 0.01, 0.1), Vector3(0.13, 0, 0), m)
	Kit.box(wr, Vector3(0.26, 0.01, 0.1), Vector3(-0.13, 0, 0), m)
	b.set_meta("wl", wl)
	b.set_meta("wr", wr)
	return b


## Ein Vogel fliegt in EINER Richtung durchs Bild (von links nach rechts, ohne Richtungswechsel).
func bird_flyby() -> void:
	if Story.fast_mode:
		return
	var b := _make_bird()
	world.add_child(b)
	var from := V + Vector3(-14, 3.5, 10)
	var to := V + Vector3(16, 4.5, 14)
	b.position = from
	b.look_at_from_position(from, to, Vector3.UP)
	b.rotate_object_local(Vector3.UP, PI)
	Audio.play_sfx("bird_flutter", -8.0)
	var dur := 6.5
	var tt := 0.0
	while tt < dur and is_instance_valid(b) and is_inside_tree():
		var dt := get_process_delta_time()
		tt += dt
		var k := tt / dur
		b.position = from.lerp(to, k) + Vector3(0, sin(k * PI) * 1.2, 0)
		var flap := sin(tt * 14.0) * 0.6 if fmod(tt, 2.0) < 1.3 else 0.05
		(b.get_meta("wl") as Node3D).rotation.z = flap
		(b.get_meta("wr") as Node3D).rotation.z = -flap
		await get_tree().process_frame
	if is_instance_valid(b):
		b.queue_free()


func viewpoint() -> void:
	denise.set_follow(null, Vector3.ZERO)
	director.cue("backs", 2.0)
	denise.move_to(V + Vector3(0.6, 0, 0.9))
	await player.move_to(V + Vector3(-0.6, 0, 0.9))
	player.face_point(V + Vector3(-0.6, 0, 10))
	denise.face_point(V + Vector3(0.6, 0, 10))
	smoky.set_follow(null, Vector3.ZERO)
	dog.set_follow(null, Vector3.ZERO)
	smoky.move_to(V + Vector3(-1.6, 0, 0.3))
	dog.move_to(V + Vector3(1.6, 0, 0.3))
	await Story.wait(1.2)
	smoky.rig.pose = "sit"
	dog.rig.pose = "sit"
	Audio.play_music("tender")
	bird_flyby()
	director.cue("panorama", 3.0)
	await Story.wait(3.5)
	director.cue("backs", 2.0)
	await Story.run_dialogue("ch3_view")
	director.cue("two_shot", 1.4)
	player.face_point(denise.global_position)
	denise.face_point(player.global_position)
	player.rig.set_emotion("tender")
	denise.rig.set_emotion("shy")
	await Story.run_dialogue("ch3_view_end")
	await Story.run_effects(["snapshot:04_aussicht"])
	GameState.set_flag("ch3_done")
	await Story.run_effects(["fullscreen_text:Auf dem Rückweg wird es langsam dunkel. Keiner von beiden schaut auf die Uhr."])
	SceneFlow.goto("ch04_home")


# ---------- Epilog ----------

func _epi_intro() -> void:
	director.cut("panorama")
	UI.fade_in(2.4)
	Audio.play_music("tender")
	await Story.run_effects(["title:Epilog – Zwei Herzen|8. Juli 2015 · eine Erinnerung an den Wald"])
	director.cue("backs", 3.0)
	await Story.wait(2.0)
	await Story.run_dialogue("epi_intro")
	director.release()


func epi_bench() -> void:
	director.cue("two_shot", 1.4)
	var p1 := V + Vector3(-0.42, 0, 0.6)
	var p2 := V + Vector3(0.42, 0, 0.6)
	denise.move_to(nav_point(p2 + Vector3(0, 0, -0.7)))
	await player.move_to(nav_point(p1 + Vector3(0, 0, -0.7)))
	player.teleport(p1 + Vector3(0, 0, -0.1), 0.0)
	denise.teleport(p2 + Vector3(0, 0, -0.1), 0.0)
	player.rig.set_pose("sit")
	denise.rig.set_pose("sit")
	await Story.wait(0.6)
	director.cue("backs", 2.0)
	bird_flyby()
	await Story.run_dialogue("epi_bench")


func epi_end() -> void:
	director.cue("panorama", 4.0)
	await Story.run_effects(["snapshot:08_epilog"])
	await Story.wait(2.0)
	GameState.set_flag("game_complete")
	SaveManager.autosave()
	await Story.run_effects(["fullscreen_text:Manchmal beginnt eine große Geschichte mit einem Spaziergang. Und manchmal braucht es nur eine Frage."])
	SceneFlow.set_meta("show_credits", true)
	SceneFlow.goto_menu()

extends ChapterBase
## Kapitel II – Waldparkplatz am roten Backsteinhaus (3. Juli 2015, ca. 20 Uhr).
## Stefans grüner Corsa, Denises roter C1, Abendlicht. Begrüßung, Smoky aus dem Auto holen,
## Rätsel II.1 „Hunde beruhigt begrüßen“, dann gemeinsam zum Waldweg.

const CORSA_POS := Vector3(4.0, 0, -3.0)
const C1_POS := Vector3(-4.2, 0, -2.6)
const TRAIL := Vector3(0.0, 0, 7.4)

var props: Dictionary = {}
var denise: Actor
var smoky: Actor
var dog: Actor
var leash_stefan: LeashLine
var leash_denise: LeashLine


func build_world() -> void:
	env_info = EnvBuilder.build(self, "evening_parking", false)
	_build_ground()
	_build_cameras()
	add_actor("Stefan", "meeting", CORSA_POS + Vector3(1.25, 0, 0.4), -PI / 2)
	set_player("Stefan")
	denise = add_actor("Denise", "meeting", C1_POS + Vector3(1.3, 0, 2.4), PI / 2)
	var dog_id := GameState.first_meeting_dog()
	dog = add_actor(dog_id, "", C1_POS + Vector3(0.6, 0, 3.3), PI / 2)
	smoky = add_actor("Smoky", "", CORSA_POS + Vector3(0, 0, -2.3), PI)
	add_actor_hotspot("denise", denise, Vector3(0.8, 1.8, 0.8), 1.3)
	add_actor_hotspot("meetdog", dog, Vector3(0.9, 0.9, 1.1), 1.4)
	add_actor_hotspot("smoky", smoky, Vector3(0.9, 0.9, 1.1), 1.1)
	leash_stefan = LeashLine.attach(self, player, smoky, "#c0392b")
	leash_denise = LeashLine.attach(self, denise, dog, "#2f5f9a")
	_build_hotspots()
	Audio.set_ambience(["amb_crickets", "amb_forest"])


func _build_ground() -> void:
	var w := world
	Nature.ground(w, Vector2(140, 140), Vector3(0, -0.02, 0), "#4b5528", 71)
	# Schotterparkplatz
	var gravel := Kit.mat("#9a8f7b", 0.95, 0.0, {"noise": true, "noise_seed": 301, "noise_freq": 0.9, "noise_dark": 0.7, "noise_scale": 0.9, "normal_noise": true, "normal_scale": 0.6})
	var g := Kit.box(w, Vector3(17, 0.04, 13), Vector3(0, 0.0, 0), gravel)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	walk_floor(Vector3(16.4, 0.1, 12.4), Vector3.ZERO)
	walk_floor(Vector3(2.6, 0.1, 5.0), Vector3(0, 0, 8.0))
	Nature.path_strip(w, [Vector3(0, 0.02, 6.0), Vector3(0, 0.02, 9.5), Vector3(-0.8, 0.02, 16), Vector3(-2.0, 0.02, 24)], 2.2)
	# Straße mit der scharfen Kurve
	Vehicles.road(w, [Vector3(-60, 0, -9.5), Vector3(5, 0, -9.5), Vector3(10, 0, -14), Vector3(11.5, 0, -40)], 6.0)
	# Rotes Backsteinhaus an der Kurve
	props["house"] = Vehicles.brick_house(w, Vector3(-14.5, 0, -1.0), PI / 2)
	Vehicles.fence(w, Vector3(-9.2, 0, -5.5), Vector3(-9.2, 0, 3.5), 9)
	# Autos
	props["corsa"] = Vehicles.car(w, CORSA_POS, 0.08, "corsa")
	props["c1"] = Vehicles.car(w, C1_POS, -0.12, "c1")
	block(Vector3(1.9, 1, 4.0), CORSA_POS, Vector3(0, 0.08, 0))
	block(Vector3(1.9, 1, 3.7), C1_POS, Vector3(0, -0.12, 0))
	# Begrenzungssteine und Schild
	var stone := Kit.mat("#7d7a72", 0.9, 0.0, {"noise": true, "noise_seed": 302, "noise_freq": 1.2, "noise_dark": 0.75})
	for i in 7:
		var x := -7.5 + i * 2.5
		Kit.box(w, Vector3(0.45, 0.35, 0.45), Vector3(x, 0.17, -6.7), stone, Vector3(0, i * 0.4, 0))
	props["sign"] = Props.signboard(w, Vector3(1.9, 0, 6.6), PI, "Waldweg", ["Rundwege ab Parkplatz", "Hunde bitte an die Leine"])
	block(Vector3(1.4, 1, 0.4), Vector3(1.9, 0, 6.6))
	# Wald ringsum (Parkplatz, Weg, Haus und Straße frei lassen)
	var avoid := func(p: Vector3) -> bool:
		if absf(p.x) < 9.5 and absf(p.z) < 7.5:
			return true
		if Vector2(p.x - 7.5, p.z - 8.5).length() < 5.5:
			return true
		if absf(p.x + 14.5) < 6.0 and absf(p.z + 1.0) < 6.0:
			return true
		if p.z < -6.5 and p.z > -13 and p.x < 8:
			return true
		if p.x > 6 and p.x < 15 and p.z < -7:
			return true
		return Nature.dist_to_polyline(p, [Vector3(0, 0, 6), Vector3(0, 0, 9.5), Vector3(-0.8, 0, 16), Vector3(-2, 0, 24)]) < 2.2
	Nature.forest(w, Rect2(-40, -30, 80, 70), 150, 302, avoid)
	Nature.conifers(w, Rect2(-40, 8, 80, 30), 40, 303, avoid)
	Nature.bushes(w, Rect2(-20, -8, 40, 24), 70, 304, avoid)
	Nature.ferns(w, Rect2(-14, 5, 28, 14), 90, 305, avoid)
	Nature.grass(w, Rect2(-16, -9, 32, 22), 9000, 306, func(p: Vector3) -> bool: return absf(p.x) < 8.3 and absf(p.z) < 6.3 or absf(p.x) < 1.2 and p.z > 5)
	Nature.rocks(w, Rect2(-14, -8, 28, 20), 14, 307, avoid)
	Nature.hills(w, Vector3(0, 0, 0), 9, 90, 308)
	Nature.motes(w, Vector3(0, 1.6, 2), Vector3(8, 1.2, 6), 140, "#ffe7b0")


func _build_cameras() -> void:
	var d := director
	d.add_shot("wide", Vector3(7.5, 3.6, 8.5), Vector3(-0.5, 0.6, -1.5), 55, AABB(Vector3(-9, -1, -7), Vector3(18, 5, 11)), 0.35)
	d.add_shot("trailcam", Vector3(-3.5, 2.6, 2.0), Vector3(0.4, 0.8, 8.0), 55, AABB(Vector3(-9, -1, 4), Vector3(18, 5, 8)), 0.3)
	d.add_shot("arrival", Vector3(8.5, 1.4, -0.5), Vector3(4.5, 1.2, -3.0), 42)
	d.add_shot("house", Vector3(-3.0, 1.8, 3.5), Vector3(-14.0, 3.5, -1.5), 50)
	d.add_shot("dogs", Vector3(0.3, 0.7, 3.2), Vector3(-0.4, 0.35, -0.2), 50)
	d.add_dynamic_shot("two_shot", func():
		var a := player.head_position()
		var b := denise.head_position()
		var mid := (a + b) / 2.0
		var across := (b - a)
		across.y = 0
		var n := Vector3(-across.z, 0, across.x).normalized()
		if n.dot(Vector3(0, 0, 1)) < 0:
			n = -n
		return {"pos": mid + n * 2.6 + Vector3(0, 0.15, 0), "look": mid - Vector3(0, 0.08, 0)}, 40)
	d.add_dynamic_shot("stefan_face", func():
		var hp := player.head_position()
		var fwd := Vector3(sin(player.rotation.y), 0, cos(player.rotation.y))
		return {"pos": hp + fwd * 1.0 + Vector3(0, -0.04, 0), "look": hp}, 32)
	d.add_dynamic_shot("denise_face", func():
		var hp := denise.head_position()
		var fwd := Vector3(sin(denise.rotation.y), 0, cos(denise.rotation.y))
		return {"pos": hp + fwd * 1.0 + Vector3(0, -0.04, 0), "look": hp}, 32)
	d.start("wide")


func _build_hotspots() -> void:
	var defs := {
		"corsa": [CORSA_POS + Vector3(0, 0.8, -1.9), Vector3(1.7, 1.1, 0.5), CORSA_POS + Vector3(0.3, 0, -2.6), ["corsa"]],
		"c1": [C1_POS + Vector3(0, 0.8, 0), Vector3(1.7, 1.3, 3.5), C1_POS + Vector3(1.6, 0, 0.6), ["c1"]],
		"house": [Vector3(-14.5, 3.0, -1.0), Vector3(7.0, 6.0, 8.0), Vector3(-7.0, 0, -1.0), ["house"]],
		"trail": [TRAIL + Vector3(0, 1.0, 0.4), Vector3(2.4, 2.0, 1.0), TRAIL, []],
		"sign": [Vector3(1.9, 1.35, 6.6), Vector3(1.2, 0.9, 0.3), Vector3(1.6, 0, 5.6), ["sign"]],
		"road": [Vector3(8.6, 0.3, -11.5), Vector3(4.0, 0.6, 4.0), Vector3(6.5, 0, -5.5), []],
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


func apply_state() -> void:
	var out := GameState.has_flag("ch2_smoky_out")
	smoky.visible = out
	(hotspots["smoky"] as Hotspot).refresh()
	player.rig.set_sunglasses(not GameState.has_flag("ch2_sunglasses_off"))
	if out:
		smoky.set_follow(player, Vector3(-0.75, 0, -0.35), 1.2)
	if GameState.has_flag("ch2_dogs_ok"):
		smoky.rig.excitement = 0.6
		dog.rig.excitement = 0.6
		dog.set_follow(denise, Vector3(0.75, 0, -0.35), 1.2)
		denise.set_follow(player, Vector3(1.1, 0, 0.1), 1.4)
	elif GameState.has_flag("ch2_dogs_distance"):
		dog.rig.pose = "sit"
		smoky.rig.excitement = 0.5
	else:
		dog.rig.excitement = 0.7
		smoky.rig.excitement = 1.0


func on_restored() -> void:
	Audio.play_music("theme")


func intro() -> void:
	var flag := "ch02_parking_intro_done"
	if GameState.has_flag(flag):
		UI.fade_in(0.8)
		Audio.play_music("theme")
		return
	player.rig.set_sunglasses(true)
	director.cut("arrival")
	Audio.play_sfx("car_door")
	UI.fade_in(1.6)
	await Story.run_effects(["title:Kapitel II – Das rote Backsteinhaus|3. Juli 2015 · 19:52 Uhr"])
	await Story.run_dialogue("ch2_intro")
	director.cue("stefan_face", 1.2)
	player.rig.set_phone(true)
	await UI.open_phone("ch2_arrive")
	player.rig.set_phone(false)
	director.cue("wide", 2.0)
	denise.face_point(player.global_position)
	await Story.wait(0.6)
	denise.rig.play_gesture("wave")
	Audio.play_music("theme")
	await Story.run_dialogue("ch2_after_arrival")
	director.release()
	GameState.set_flag(flag)
	SaveManager.autosave()


# ---------- Cinematics ----------

func ch2_greet() -> void:
	denise.face_point(player.global_position)
	player.face_point(denise.global_position)
	director.cue("two_shot", 1.2)
	await Story.wait(0.4)
	if not GameState.has_flag("ch2_sunglasses_off"):
		player.rig.play_gesture("remove_sunglasses", func(): player.rig.set_sunglasses(false))
		await Story.wait(1.1)
		player.rig.set_sunglasses(false)
		GameState.set_flag("ch2_sunglasses_off")
		player.rig.set_emotion("shy")
		await Story.wait(0.3)
	await Story.run_dialogue("ch2_greeting")
	GameState.set_flag("ch2_greeted")
	director.release()


## Optionale, als Inszenierung gekennzeichnete kurze Begrüßungsumarmung.
func greet_hug() -> void:
	var dir := (player.global_position - denise.global_position)
	dir.y = 0
	var target := denise.global_position + dir.normalized() * 0.62
	await player.move_to(target)
	player.face_point(denise.global_position, true)
	denise.face_point(player.global_position, true)
	await Story.wait(0.2)
	player.rig.play_gesture("hug")
	denise.rig.play_gesture("hug")
	player.rig.set_emotion("shy")
	denise.rig.set_emotion("smile")
	await Story.wait(1.8)
	await player.move_to(denise.global_position + dir.normalized() * 1.2)
	player.face_point(denise.global_position)


func greet_wave() -> void:
	player.rig.play_gesture("wave")
	denise.rig.play_gesture("wave")
	await Story.wait(1.0)


func smoky_out() -> void:
	director.cue("arrival", 1.0)
	Audio.play_sfx("car_door")
	await Story.wait(0.5)
	smoky.teleport(CORSA_POS + Vector3(0.2, 0, -2.6), PI)
	smoky.visible = true
	smoky.rig.excitement = 1.0
	smoky.rig.bark()
	Audio.play_sfx("bark", -4.0)
	GameState.set_flag("ch2_smoky_out")
	await Story.wait(0.6)
	smoky.set_follow(player, Vector3(-0.75, 0, -0.35), 1.2)
	(hotspots["smoky"] as Hotspot).refresh()
	director.release()


func dogs_distance() -> void:
	director.cue("dogs", 1.2)
	# Beide bleiben ein paar Meter auseinander, Leinen locker
	var mid := (player.global_position + denise.global_position) / 2.0
	var away := (player.global_position - denise.global_position)
	away.y = 0
	away = away.normalized()
	await player.move_to(nav_point(mid + away * 2.2))
	player.face_point(denise.global_position)
	leash_stefan.slack = 0.5
	leash_denise.slack = 0.5
	smoky.rig.pose = "sit"
	dog.rig.pose = "sit"
	smoky.rig.excitement = 0.6
	dog.rig.excitement = 0.6
	await Story.wait(1.0)
	smoky.rig.head_tilt()
	await Story.wait(0.6)


func dogs_calm() -> void:
	director.cue("two_shot", 1.0)
	smoky.rig.excitement = 0.45
	dog.rig.excitement = 0.45
	smoky.rig.pose = "lie" if GameState.has_flag("ch2_dogs_distance") else "sit"
	await Story.wait(0.6)


## Die "direkte" Variante wird freundlich umgelenkt – keine Bestrafung, kein negatives Hundebild.
func dogs_rush() -> void:
	director.cue("dogs", 0.8)
	smoky.rig.pose = "stand"
	smoky.rig.excitement = 1.0
	dog.rig.excitement = 1.0
	smoky.set_follow(null, Vector3.ZERO)
	var toward := (dog.global_position - smoky.global_position)
	toward.y = 0
	await smoky.move_to(smoky.global_position + toward.normalized() * minf(1.0, toward.length() * 0.3), true)
	leash_stefan.slack = 0.05
	smoky.rig.bark()
	dog.rig.head_tilt()
	await Story.wait(0.8)
	await smoky.move_to(player.global_position + Vector3(-0.7, 0, -0.3))
	leash_stefan.slack = 0.35
	smoky.set_follow(player, Vector3(-0.75, 0, -0.35), 1.2)


func dogs_meet() -> void:
	director.cue("dogs", 1.2)
	smoky.set_follow(null, Vector3.ZERO)
	dog.set_follow(null, Vector3.ZERO)
	smoky.rig.pose = "stand"
	dog.rig.pose = "stand"
	var mid := (smoky.global_position + dog.global_position) / 2.0
	var dir := (dog.global_position - smoky.global_position)
	dir.y = 0
	dir = dir.normalized()
	smoky.move_to(nav_point(mid - dir * 0.45))
	await dog.move_to(nav_point(mid + dir * 0.45))
	smoky.face_point(dog.global_position)
	dog.face_point(smoky.global_position)
	smoky.rig.pose = "sniff"
	dog.rig.pose = "sniff"
	await Story.wait(1.4)
	smoky.rig.pose = "stand"
	dog.rig.pose = "stand"
	smoky.rig.excitement = 0.9
	dog.rig.excitement = 0.9
	await Story.wait(0.8)
	player.rig.set_emotion("laugh")
	denise.rig.set_emotion("laugh")
	smoky.set_follow(player, Vector3(-0.75, 0, -0.35), 1.2)
	dog.set_follow(denise, Vector3(0.75, 0, -0.35), 1.2)
	denise.set_follow(player, Vector3(1.1, 0, 0.1), 1.4)
	director.release()


func ch2_to_forest() -> void:
	director.cue("trailcam", 1.6)
	denise.set_follow(null, Vector3.ZERO)
	denise.move_to(TRAIL + Vector3(0.7, 0, 2.2))
	await player.move_to(TRAIL + Vector3(-0.5, 0, 2.0))
	await Story.run_effects(["snapshot:03_parkplatz"])
	await Story.wait(0.6)
	SceneFlow.goto("ch03_forest")

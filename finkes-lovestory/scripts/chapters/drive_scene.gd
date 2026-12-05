extends ChapterBase
## Übergang Kapitel I → II: Kurze, gestylte Autofahrt-Montage (keine Fahrsimulation).
## Der grüne Corsa fährt automatisch eine Landstraße entlang; der Spieler kann drei Dinge am Weg
## anklicken (innerer Monolog). Am Ende geht es zum Waldparkplatz.

const DURATION := 42.0

var curve := Curve3D.new()
var car: Node3D
var progress := 0.0
var _finished := false
var _started := false
var smoky_rig: DogRig


func build_world() -> void:
	env_info = EnvBuilder.build(self, "drive_evening", false)
	var pts := [Vector3(-120, 0, 0), Vector3(-80, 0, 6), Vector3(-45, 0, -4), Vector3(-10, 0, 8), Vector3(25, 0, 2),
		Vector3(55, 0, -10), Vector3(85, 0, -6), Vector3(110, 0, 8), Vector3(135, 0, 30)]
	for p in pts:
		curve.add_point(p)
	# weiche Tangenten
	for i in pts.size():
		var prev: Vector3 = pts[maxi(i - 1, 0)]
		var nxt: Vector3 = pts[mini(i + 1, pts.size() - 1)]
		var tan := (nxt - prev) * 0.25
		curve.set_point_in(i, -tan)
		curve.set_point_out(i, tan)
	curve.bake_interval = 0.5
	_build_land()
	# Minimale Nav-Fläche (keine Laufwege in dieser Szene)
	walk_floor(Vector3(2, 0.1, 2), Vector3(0, -40, 0))
	car = Vehicles.car(world, Vector3.ZERO, 0.0, "corsa")
	# Stefan am Steuer (Spielfigur sitzt im Auto)
	var stefan := Actor.create("Stefan", "meeting")
	car.add_child(stefan)
	stefan.position = Vector3(0.36, 0.02, -0.3)
	stefan.rig.set_pose("drive")
	stefan.rig.set_sunglasses(true)
	actors["Stefan"] = stefan
	set_player("Stefan")
	player.footsteps = false
	# Smoky auf dem Rücksitz hinter dem Fahrer (Kamera-Seite), Kopf zum offenen Fenster
	smoky_rig = DogRig.new()
	smoky_rig.setup(Data.character("Smoky"))
	car.add_child(smoky_rig)
	smoky_rig.position = Vector3(0.2, 0.73, -1.02)
	smoky_rig.rotation.y = 1.15
	smoky_rig.scale = Vector3.ONE * 0.78
	smoky_rig.pose = "sit"
	smoky_rig.excitement = 1.0
	_place_car(0.0)
	_build_cameras()
	_build_hotspots()
	Audio.set_ambience(["engine"])


func _build_land() -> void:
	var w := world
	Nature.ground(w, Vector2(400, 260), Vector3(0, -0.03, 0), "#5b6a33", 73)
	var road_pts: Array = []
	var n := 80
	var length := curve.get_baked_length()
	for i in n + 1:
		road_pts.append(curve.sample_baked(length * float(i) / n))
	Vehicles.road(w, road_pts, 6.0)
	var near_road := func(p: Vector3, d: float) -> bool:
		return Nature.dist_to_polyline(p, road_pts) < d
	# Felder
	var wheat := Kit.mat("#d9b45a", 0.95, 0.0, {"noise": true, "noise_seed": 501, "noise_freq": 0.2, "noise_dark": 0.8, "noise_scale": 0.15})
	var green := Kit.mat("#7b8f3b", 0.95, 0.0, {"noise": true, "noise_seed": 502, "noise_freq": 0.2, "noise_dark": 0.8, "noise_scale": 0.15})
	Kit.box(w, Vector3(60, 0.6, 40), Vector3(-30, 0.0, 34), wheat)
	Kit.box(w, Vector3(50, 0.3, 30), Vector3(40, 0.0, -38), green)
	Kit.box(w, Vector3(45, 0.6, 35), Vector3(-75, 0.0, -36), wheat)
	# Fluss
	var river := Kit.mat("#8fb8cc", 0.05, 0.4, {"emission": "#ffc890", "emission_energy": 0.35})
	Kit.box(w, Vector3(8, 0.05, 300), Vector3(72, 0.02, 0), river, Vector3(0, 0.35, 0))
	# Brücke über den Fluss
	Kit.box(w, Vector3(14, 0.4, 7.5), Vector3(72, 0.15, -8.2), Kit.mat("#8c8880", 0.8), Vector3(0, -0.12, 0))
	# Kirchturm (generisch) im Dorf
	var tower := Node3D.new()
	tower.position = Vector3(10, 0, 42)
	w.add_child(tower)
	var wall := Kit.mat("#e7ddc9", 0.9, 0.0, {"noise": true, "noise_seed": 503, "noise_freq": 0.5, "noise_dark": 0.9})
	Kit.box(tower, Vector3(4, 16, 4), Vector3(0, 8, 0), wall)
	Kit.cyl(tower, 0.0, 3.2, 7, Vector3(0, 19.5, 0), Kit.mat("#3c4a45", 0.6), Vector3.ZERO, 4)
	Kit.box(tower, Vector3(10, 6, 7), Vector3(0, 3, -7), wall)
	for i in 5:
		Kit.box(w, Vector3(6, 4.5, 6), Vector3(-6 + i * 7.5, 2.25, 52 + (i % 2) * 4), Kit.mat(["#d8c8b0", "#c9b59a", "#e2d5c2"][i % 3], 0.9))
	# Windrad-freie, ruhige Landschaft: Baumgruppen, Hecken, Hügel
	var avoid := func(p: Vector3) -> bool:
		return near_road.call(p, 7.0) or (absf(p.x - 72) < 10) or (p.distance_to(Vector3(10, 0, 46)) < 18)
	Nature.forest(w, Rect2(-130, -90, 270, 180), 260, 510, avoid)
	Nature.bushes(w, Rect2(-130, -40, 270, 80), 160, 511, avoid)
	Nature.hills(w, Vector3(0, 0, 0), 16, 160, 512)
	Nature.grass(w, Rect2(-120, -20, 250, 40), 9000, 513, func(p: Vector3) -> bool: return near_road.call(p, 3.4))


func _build_cameras() -> void:
	var d := director
	d.add_dynamic_shot("chase", func():
		var fwd := car.global_transform.basis.z
		var right := car.global_transform.basis.x
		var p := car.global_position
		return {"pos": p - fwd * 7.5 + right * 2.4 + Vector3(0, 2.6, 0), "look": p + fwd * 6.0 + Vector3(0, 0.9, 0)}, 50)
	d.add_dynamic_shot("side", func():
		var fwd := car.global_transform.basis.z
		var right := car.global_transform.basis.x
		var p := car.global_position
		return {"pos": p + right * 4.2 + fwd * 2.0 + Vector3(0, 1.2, 0), "look": p + Vector3(0, 1.0, 0)}, 42)
	d.add_dynamic_shot("inside", func():
		var fwd := car.global_transform.basis.z
		var right := car.global_transform.basis.x
		var p := car.global_position
		return {"pos": p + fwd * 1.1 + right * 0.1 + Vector3(0, 1.35, 0), "look": p - fwd * 0.6 + right * 0.3 + Vector3(0, 1.15, 0)}, 55)
	d.start("chase")


func _build_hotspots() -> void:
	var defs := {
		"field": [Vector3(-30, 1.0, 30), Vector3(50, 2.5, 30)],
		"river": [Vector3(72, 0.6, 20), Vector3(12, 2.0, 40)],
		"tower": [Vector3(10, 9, 42), Vector3(6, 20, 6)],
	}
	for id in defs:
		if Data.hotspot_def(scene_id, id).is_empty():
			continue
		add_hotspot(id, defs[id][0], defs[id][1], defs[id][0], [])


func _place_car(k: float) -> void:
	var length := curve.get_baked_length()
	var dist := clampf(k, 0.0, 1.0) * (length - 4.0)
	var p := curve.sample_baked(dist)
	var ahead := curve.sample_baked(minf(dist + 3.0, length))
	car.global_position = p
	if ahead.distance_to(p) > 0.01:
		var yaw := atan2(ahead.x - p.x, ahead.z - p.z)
		# Rechtsverkehr: Auto fährt auf der rechten Fahrbahnhälfte
		var right := Vector3(cos(yaw), 0, -sin(yaw)) * -1.4
		car.global_position = p + right
		car.rotation.y = yaw


## Kein Laufen per Bodenklick im Auto
func _pick_ground(_screen_pos: Vector2) -> Variant:
	return null


func _process(delta: float) -> void:
	if not _started or _finished or get_tree().paused:
		return
	if Story.is_busy() and Story.fast_mode:
		return
	progress += delta / DURATION
	_place_car(progress)
	smoky_rig.excitement = 1.0
	# Nase in den Fahrtwind: Blick schräg nach vorn aus dem Seitenfenster
	smoky_rig.look_target = car.to_global(Vector3(2.5, 1.0, 1.2))
	if progress >= 1.0:
		drive_finish()


func intro() -> void:
	director.cut("chase")
	UI.fade_in(1.6)
	Audio.play_music("theme")
	await Story.run_effects(["title:Unterwegs|3. Juli 2015 · kurz vor acht"])
	_started = true
	director.cue("side", 2.0)
	await Story.run_dialogue("drive_intro")
	director.cue("chase", 2.0)
	SaveManager.autosave()


func on_restored() -> void:
	Audio.play_music("theme")
	_started = true


func look_inside() -> void:
	director.cue("inside", 1.2)
	await Story.wait(0.4)


func back_outside() -> void:
	director.cue("chase", 1.6)


func drive_finish() -> void:
	if _finished:
		return
	_finished = true
	GameState.set_flag("drive_done")
	await Story.run_effects(["fullscreen_text:Rotes Backsteinhaus. Scharfe Kurve. Kleiner Parkplatz.|19:52 Uhr"])
	SceneFlow.goto("ch02_parking")

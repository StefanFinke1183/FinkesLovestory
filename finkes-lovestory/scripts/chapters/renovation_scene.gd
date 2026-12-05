extends ChapterBase
## Denises Renovierungsraum – Kapitel IV (Erinnerungsalbum) und Kapitel V (die Antwort).
## Spielfigur: Denise. Begleiter: Racker.

var props: Dictionary = {}
var _vibrating := false


func build_world() -> void:
	var preset := "renovation_evening" if part == "ch4" else "renovation_day"
	env_info = EnvBuilder.build(self, preset, true)
	EnvBuilder.fill_light(self, Vector3(0, 2.2, 0.5), "#ffe6cc", 0.55, 8.0)
	EnvBuilder.lamp(self, Vector3(0.0, 2.45, 0.0), "#fff1dc", 0.5 if part == "ch4" else 0.2, 5.0, false)
	# Lichtkegel durchs Fenster
	var s := SpotLight3D.new()
	s.position = Vector3(-4.4, 2.3, -0.5)
	s.rotation_degrees = Vector3(-30, -90, 0)
	s.spot_angle = 26
	s.spot_range = 9
	s.light_energy = 2.4
	s.light_color = Color("#ffd8a8") if part == "ch4" else Color("#fff0d6")
	s.shadow_enabled = true
	s.light_volumetric_fog_energy = 2.5
	add_child(s)
	_build_room()
	_build_cameras()
	add_actor("Denise", "renovation", Vector3(0.6, 0, -1.6), PI)
	set_player("Denise")
	var racker := add_actor("Racker", "", Vector3(-2.3, 0, 1.8), PI * 0.8)
	add_actor_hotspot("racker", racker, Vector3(1.0, 0.8, 1.1), 1.0)
	_build_hotspots()
	Audio.set_ambience(["amb_room"])


func _build_room() -> void:
	var w := world
	var fresh := Kit.mat("#b7cdbf", 0.9, 0.0, {"noise": true, "noise_seed": 201, "noise_freq": 0.4, "noise_dark": 0.94, "noise_scale": 0.7})
	var old := Kit.mat("#e3d6bd", 0.95, 0.0, {"noise": true, "noise_seed": 202, "noise_freq": 0.2, "noise_dark": 0.86, "noise_scale": 0.4})
	var white := Kit.mat("#f1eee8", 0.9)
	var floor_m := Kit.mat("#a07c58", 0.6, 0.0, {"noise": true, "noise_seed": 203, "noise_freq": 0.14, "noise_dark": 0.75, "noise_scale": 0.35})
	Kit.box(w, Vector3(7.4, 0.1, 6.4), Vector3(0, -0.05, 0), floor_m)
	Kit.box(w, Vector3(7.4, 0.1, 6.4), Vector3(0, 2.65, 0), white)
	walk_floor(Vector3(6.8, 0.1, 5.8), Vector3.ZERO)
	var h := 2.6
	# Nordwand: links frisch gestrichen, rechts alte Tapete (halb fertig)
	Kit.box(w, Vector3(3.6, h, 0.15), Vector3(-1.8, h / 2, -3.0), fresh)
	Kit.box(w, Vector3(3.6, h, 0.15), Vector3(1.8, h / 2, -3.0), old)
	# frisch gestrichener Streifen mitten in der rechten Hälfte (gerade in Arbeit)
	var stripe := Kit.box(w, Vector3(0.6, 2.2, 0.01), Vector3(0.3, 1.2, -2.92), fresh)
	props["stripe"] = stripe
	# Kreppband
	Kit.box(w, Vector3(7.0, 0.04, 0.01), Vector3(0, 2.5, -2.92), Kit.mat("#f1e3a0", 0.8))
	# Westwand mit Fenster
	Kit.box(w, Vector3(0.15, h, 2.0), Vector3(-3.6, h / 2, -2.0), fresh)
	Kit.box(w, Vector3(0.15, h, 2.4), Vector3(-3.6, h / 2, 1.8), fresh)
	Kit.box(w, Vector3(0.15, 0.85, 1.6), Vector3(-3.6, 0.425, -0.2), fresh)
	Kit.box(w, Vector3(0.15, 0.4, 1.6), Vector3(-3.6, 2.4, -0.2), fresh)
	Props.window_frame(w, Vector3(-3.57, 1.52, -0.2), PI / 2, Vector2(1.5, 1.3))
	# Ostwand, Südwand
	Kit.box(w, Vector3(0.15, h, 6.4), Vector3(3.6, h / 2, 0), old)
	Kit.box(w, Vector3(7.4, h, 0.15), Vector3(0, h / 2, 3.1), white)
	Props.door(w, Vector3(2.4, 0, 3.02), PI)
	# Abdeckfolie
	var foil := Kit.mat("#dfe6ea", 0.25, 0.0, {"transparent": true, "alpha": 0.55})
	var f := Kit.box(w, Vector3(6.6, 0.005, 2.4), Vector3(0, 0.004, -1.7), foil)
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Requisiten
	props["ladder"] = Props.ladder(w, Vector3(-1.6, 0, -2.4), 0.0)
	block(Vector3(0.6, 1, 0.8), Vector3(-1.6, 0, -2.4))
	props["bucket1"] = Props.paint_bucket(w, Vector3(1.8, 0, -2.4), "#b7cdbf")
	props["bucket2"] = Props.paint_bucket(w, Vector3(2.2, 0, -2.2), "#f1eee8")
	block(Vector3(0.9, 1, 0.7), Vector3(2.0, 0, -2.3))
	props["roller"] = Props.roller(w, Vector3(1.0, 0, -2.0), 0.4)
	Props.moving_box(w, Vector3(-2.7, 0, -2.3), Vector3(0.6, 0.5, 0.5), 0.1)
	Props.moving_box(w, Vector3(-2.7, 0.5, -2.3), Vector3(0.5, 0.4, 0.45), -0.15)
	props["radio"] = Props.radio(w, Vector3(-2.7, 0.9, -2.3), 0.3)
	block(Vector3(0.7, 1, 0.6), Vector3(-2.7, 0, -2.3))
	props["phonebox"] = Props.moving_box(w, Vector3(2.6, 0, 1.3), Vector3(0.6, 0.6, 0.5), 0.0)
	props["phone"] = Props.phone(w, Vector3(2.6, 0.6, 1.3), 0.6)
	block(Vector3(0.7, 1, 0.6), Vector3(2.6, 0, 1.3))
	props["albumbox"] = Props.moving_box(w, Vector3(-0.8, 0, 2.4), Vector3(0.7, 0.45, 0.5), 0.05)
	props["album"] = Props.album(w, Vector3(-0.8, 0.45, 2.4), 0.2)
	block(Vector3(0.8, 1, 0.6), Vector3(-0.8, 0, 2.4))
	# Racker-Decke
	Props.rug(w, Vector3(-2.3, 0, 1.8), Vector2(1.3, 1.0), "#7a5a8a", 0.3)
	# Pinnwand mit Waldkarte
	var pin := Node3D.new()
	pin.position = Vector3(3.5, 1.45, -0.6)
	pin.rotation.y = -PI / 2
	w.add_child(pin)
	Kit.box(pin, Vector3(1.1, 0.8, 0.03), Vector3.ZERO, Kit.mat("#b48a5a", 0.95, 0.0, {"noise": true, "noise_seed": 210, "noise_freq": 1.5, "noise_dark": 0.8}))
	Kit.box(pin, Vector3(0.42, 0.32, 0.005), Vector3(-0.2, 0.08, 0.02), Kit.mat("#e9dcb8", 0.9))
	Kit.box(pin, Vector3(0.2, 0.12, 0.005), Vector3(-0.25, 0.1, 0.024), Kit.mat("#89a466", 0.9))
	Kit.box(pin, Vector3(0.18, 0.24, 0.005), Vector3(0.3, -0.05, 0.02), Kit.mat("#fff4a8", 0.9))
	Kit.box(pin, Vector3(0.22, 0.16, 0.005), Vector3(0.25, 0.24, 0.02), Kit.mat("#a8d8ff", 0.9))
	props["pinboard"] = pin
	Props.plant(w, Vector3(-3.1, 0, 2.6), 1.2)
	Nature.motes(w, Vector3(-1.5, 1.4, -0.3), Vector3(2.0, 1.0, 1.0), 120)
	# Außenwelt
	var outside := Node3D.new()
	w.add_child(outside)
	Nature.ground(outside, Vector2(40, 40), Vector3(-20, -0.3, 0), "#5d6b36")
	Nature.forest(outside, Rect2(-24, -12, 14, 24), 10, 21, Callable())


func _build_cameras() -> void:
	var d := director
	d.add_shot("room", Vector3(0.4, 2.1, 2.85), Vector3(-0.2, 0.8, -1.4), 66, AABB(Vector3(-4, -1, -3.5), Vector3(8, 4, 7)), 0.3)
	d.add_shot("wall", Vector3(-0.4, 1.6, 0.6), Vector3(0.6, 1.3, -3.0), 55)
	d.add_shot("racker", Vector3(-1.0, 1.1, 0.4), Vector3(-2.3, 0.3, 1.9), 48)
	d.add_shot("pinboard", Vector3(1.6, 1.5, -0.4), Vector3(3.5, 1.45, -0.6), 45)
	d.add_shot("album", Vector3(-0.2, 1.5, 1.2), Vector3(-0.8, 0.5, 2.4), 45)
	d.add_dynamic_shot("denise_face", func():
		var hp := player.head_position()
		var fwd := Vector3(sin(player.rotation.y), 0, cos(player.rotation.y))
		var right := Vector3(-fwd.z, 0, fwd.x)
		return {"pos": hp + fwd * 0.95 + right * 0.18 - Vector3(0, 0.05, 0), "look": hp}, 34)
	d.add_dynamic_shot("denise_phone_over_shoulder", func():
		var hp := player.head_position()
		var fwd := Vector3(sin(player.rotation.y), 0, cos(player.rotation.y))
		var right := Vector3(-fwd.z, 0, fwd.x)
		var phone_pos: Vector3 = player.rig.phone_prop.global_position if player.rig.phone_prop else hp + fwd * 0.3
		return {"pos": hp - fwd * 0.38 - right * 0.22 + Vector3(0, 0.12, 0), "look": phone_pos}, 40)
	d.bounds = AABB(Vector3(-3.4, 0.4, -2.8), Vector3(6.8, 2.1, 5.75))
	d.start("room")


func _build_hotspots() -> void:
	var defs := {
		"phone": [Vector3(2.6, 0.7, 1.3), Vector3(0.5, 0.3, 0.5), Vector3(1.8, 0, 1.3), ["phone"]],
		"pinboard": [Vector3(3.45, 1.45, -0.6), Vector3(0.2, 0.9, 1.2), Vector3(2.6, 0, -0.6), ["pinboard"]],
		"album": [Vector3(-0.8, 0.55, 2.4), Vector3(0.5, 0.3, 0.4), Vector3(-0.8, 0, 1.6), ["album"]],
		"wall": [Vector3(0.6, 1.3, -2.9), Vector3(2.0, 2.0, 0.2), Vector3(0.6, 0, -2.0), ["stripe"]],
		"ladder": [Vector3(-1.6, 0.9, -2.4), Vector3(0.6, 1.8, 0.7), Vector3(-1.1, 0, -1.6), ["ladder"]],
		"buckets": [Vector3(2.0, 0.2, -2.3), Vector3(0.9, 0.4, 0.6), Vector3(1.8, 0, -1.5), ["bucket1", "bucket2"]],
		"radio": [Vector3(-2.7, 1.0, -2.3), Vector3(0.4, 0.3, 0.3), Vector3(-2.2, 0, -1.6), ["radio"]],
		"window": [Vector3(-3.5, 1.5, -0.2), Vector3(0.2, 1.4, 1.6), Vector3(-2.7, 0, -0.2), []],
		"roller": [Vector3(1.0, 0.1, -2.0), Vector3(0.5, 0.3, 0.6), Vector3(1.0, 0, -1.3), ["roller"]],
		"door": [Vector3(2.4, 1.1, 3.0), Vector3(1.0, 2.2, 0.2), Vector3(2.4, 0, 2.2), []],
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
	var racker := actor("Racker")
	if not racker.is_moving():
		racker.rig.pose = "lie"
	racker.rig.panting = false
	props["phone"].visible = not player.rig.holding_phone


func on_restored() -> void:
	Audio.play_music("tender")
	if part == "ch5" and not GameState.has_flag("relationship_confirmed"):
		_start_vibrate()


func intro() -> void:
	var flag := "%s_intro_done" % scene_id
	if GameState.has_flag(flag):
		UI.fade_in(0.8)
		Audio.play_music("tender")
		return
	if part == "ch4":
		director.cut("wall")
		player.rig.painting = true
		UI.fade_in(1.4)
		Audio.play_music("theme")
		await Story.run_effects(["title:Zur gleichen Zeit bei Denise|4.–7. Juli 2015 · ein paar Tage voller Nachrichten"])
		await Story.run_dialogue("ch4_denise_intro")
		player.rig.painting = false
		director.release()
	else:
		player.teleport(Vector3(0.4, 0, -2.1), PI)
		director.cut("wall")
		player.rig.painting = true
		UI.fade_in(1.2)
		Audio.play_music("tender")
		await Story.run_effects(["title:Zur selben Zeit|8. Juli 2015 · 12:54 Uhr"])
		await Story.run_dialogue("ch5_denise_intro")
		player.rig.painting = false
		_start_vibrate()
		director.release()
	GameState.set_flag(flag)
	SaveManager.autosave()


func _start_vibrate() -> void:
	if _vibrating:
		return
	_vibrating = true
	while _vibrating and is_inside_tree() and not Story.fast_mode:
		Audio.play_sfx("phone_vibrate", -6.0)
		var ph: Node3D = props["phone"]
		var tw := create_tween()
		for i in 6:
			tw.tween_property(ph, "rotation:y", 0.6 + (0.06 if i % 2 == 0 else -0.06), 0.06)
		tw.tween_property(ph, "rotation:y", 0.6, 0.06)
		await get_tree().create_timer(3.0).timeout


# ---------- Cinematics ----------

func paint_stroke() -> void:
	player.face_point(Vector3(player.global_position.x, 0, -3.0))
	director.cue("wall", 1.0)
	player.rig.painting = true
	Audio.play_sfx("page", -12.0)
	await Story.wait(2.4)
	player.rig.painting = false
	director.release()


func open_album_scene() -> void:
	director.cue("album", 1.0)
	await UI.open_album()
	director.release()


func ch4_end() -> void:
	await Story.run_effects(["snapshot:05_album"])
	await Story.wait(0.6)
	await Story.run_effects(["title:Ein paar Tage später|8. Juli 2015"])
	SceneFlow.goto("ch05_stefan")


func ch5_denise_phone() -> void:
	_vibrating = false
	player.face_point(props["phone"].global_position)
	await Story.wait(0.4)
	await Story.run_dialogue("ch5_denise_pickup")
	props["phone"].visible = false
	player.rig.set_phone(true)
	player.face_point(player.global_position + Vector3(-1, 0, 0))
	await Story.wait(0.6)
	# Zuerst ihre Reaktion …
	director.cue("denise_face", 0.9)
	player.rig.set_emotion("surprised")
	await Story.wait(1.6)
	player.rig.set_emotion("shy")
	await Story.wait(1.0)
	# … dann die Nahansicht aus ihrer Blickrichtung
	director.cue("denise_phone_over_shoulder", 1.0)
	await Story.wait(1.0)
	await UI.open_phone("ch5_denise")


func ch5_denise_after() -> void:
	director.cue("denise_face", 1.0)
	player.rig.set_emotion("love")
	await Story.run_dialogue("ch5_denise_after")
	await Story.run_effects(["snapshot:07_antwort"])
	player.rig.set_phone(false)
	SceneFlow.goto("ch05_stefan_answer")

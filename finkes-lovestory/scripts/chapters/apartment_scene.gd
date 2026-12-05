extends ChapterBase
## Stefans Sommerwohnung – genutzt für Prolog (2.7.), Kapitel I (3.7.), Kapitel IV (3.7. abends)
## und Kapitel V (8.7., zwei Teile). Inhalte/Texte: data/interactions/<szene>.json + data/dialogues.

const PRESET_BY_PART := {"prolog": "afternoon_interior", "ch1": "morning_interior", "ch4": "night_interior",
	"ch5_ask": "noon_interior", "ch5_answer": "noon_interior"}
const OUTFIT_BY_PART := {"prolog": "home", "ch1": "home", "ch4": "meeting", "ch5_ask": "july8", "ch5_answer": "july8"}

var env_root: Node3D
var props: Dictionary = {}
var lamp_lights: Array = []


func build_world() -> void:
	env_root = Node3D.new()
	env_root.name = "Env"
	add_child(env_root)
	var preset: String = PRESET_BY_PART.get(part, "afternoon_interior")
	if part == "ch1" and GameState.has_flag("ch1_date_set"):
		preset = "evening_interior"
	_build_env(preset)
	_build_room()
	_build_cameras()
	# Figuren
	var outfit: String = OUTFIT_BY_PART.get(part, "home")
	if part == "ch1" and GameState.has_flag("ch1_jacket"):
		outfit = "meeting"
	add_actor("Stefan", outfit, Vector3(1.6, 0, 0.0), PI)
	set_player("Stefan")
	var smoky := add_actor("Smoky", "", Vector3(-2.6, 0, 2.6), PI * 0.75)
	if part in ["ch1"]:
		smoky.set_follow(player, Vector3(-0.9, 0, -0.3), 1.6)
	add_actor_hotspot("smoky", smoky, Vector3(0.9, 0.9, 1.1), 1.0)
	_build_hotspots()
	if part in ["ch5_ask", "ch5_answer"]:
		player.teleport(Vector3(0.2, 0, 0.95), PI)
		player.rig.set_pose("sit")
	match part:
		"ch1":
			Audio.set_ambience(["amb_room"])
		"ch4":
			Audio.set_ambience(["amb_crickets", "amb_room"])
		_:
			Audio.set_ambience(["amb_room"])


func _build_env(preset: String) -> void:
	for c in env_root.get_children():
		c.queue_free()
	env_info = EnvBuilder.build(env_root, preset, true)
	var night := preset == "night_interior"
	var evening := preset == "evening_interior"
	EnvBuilder.fill_light(env_root, Vector3(0, 2.3, 0), "#ffe3c4" if not night else "#ffb070", 0.6 if not night else 0.35, 9.0)
	lamp_lights.clear()
	# Stehlampe + Schreibtischlampe + Deckenleuchte
	var fl := EnvBuilder.lamp(env_root, Vector3(-1.4, 1.55, 1.4), "#ffc27a", 2.2 if night else (0.9 if evening else 0.0), 6.0)
	var dl := EnvBuilder.lamp(env_root, Vector3(3.95, 1.05, -3.45), "#ffd08a", 1.2 if night else 0.0, 3.0)
	lamp_lights.append(fl)
	lamp_lights.append(dl)
	if night:
		# TV-/Handy-Schein und Mondlicht
		EnvBuilder.lamp(env_root, Vector3(0.2, 1.0, -3.2), "#7aa2ff", 0.35, 3.5, false)
	# Sonnenflecken im Raum durch die Fenster: dezente Spots für Lichtkegel im Nebel
	if not night:
		var s := SpotLight3D.new()
		s.position = Vector3(-2.4, 2.4, -4.6)
		s.rotation_degrees = Vector3(-38, 0, 0)
		s.spot_angle = 28
		s.spot_range = 8
		s.light_energy = 1.6 if not evening else 2.2
		s.light_color = Color("#ffe0b0") if not evening else Color("#ffb070")
		s.shadow_enabled = true
		s.light_volumetric_fog_energy = 2.0
		env_root.add_child(s)


func _build_room() -> void:
	var w := world
	var wall := Kit.mat("#efe6d8", 0.92, 0.0, {"noise": true, "noise_seed": 101, "noise_freq": 0.3, "noise_dark": 0.93, "noise_scale": 0.6})
	var accent := Kit.mat("#a7b9a3", 0.92, 0.0, {"noise": true, "noise_seed": 102, "noise_freq": 0.3, "noise_dark": 0.93, "noise_scale": 0.6})
	var floor_m := Kit.mat("#b98a5c", 0.55, 0.0, {"noise": true, "noise_seed": 103, "noise_freq": 0.12, "noise_dark": 0.75, "noise_scale": 0.35, "normal_noise": true, "normal_scale": 0.2})
	var base := Kit.mat("#f4efe6", 0.5)
	# Boden + Decke
	Kit.box(w, Vector3(10, 0.1, 8), Vector3(0, -0.05, 0), floor_m)
	var ceil := Kit.box(w, Vector3(10, 0.1, 8), Vector3(0, 2.75, 0), Kit.mat("#f6f2ea", 0.9))
	ceil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	walk_floor(Vector3(9.7, 0.1, 7.7), Vector3.ZERO)
	# Wände: Nord (mit 2 Fenstern), West, Ost (Tür), Süd
	var h := 2.7
	var t := 0.15
	# Nordwand Segmente um Fenster x∈[-3.2,-1.6] und [2.5,3.9], Brüstung 0.9, Sturz 2.3
	_wall_segment(w, -4.1, -3.2, -4.0, h, accent)
	_wall_segment(w, -1.6, 2.5, -4.0, h, accent)
	_wall_segment(w, 3.9, 5.0, -4.0, h, accent)
	for wx in [[-3.2, -1.6], [2.5, 3.9]]:
		var cx: float = (wx[0] + wx[1]) / 2.0
		var ww: float = wx[1] - wx[0]
		Kit.box(w, Vector3(ww, 0.9, t), Vector3(cx, 0.45, -4.0), accent)
		Kit.box(w, Vector3(ww, h - 2.3, t), Vector3(cx, 2.3 + (h - 2.3) / 2.0, -4.0), accent)
		Props.window_frame(w, Vector3(cx, 1.6, -3.97), 0.0, Vector2(ww - 0.1, 1.35))
	Kit.box(w, Vector3(0.9, h, t), Vector3(-4.55, h / 2, -4.0), accent)
	Kit.box(w, Vector3(t, h, 8), Vector3(-5.0, h / 2, 0), wall)
	Kit.box(w, Vector3(t, h, 8), Vector3(5.0, h / 2, 0), wall)
	Kit.box(w, Vector3(10, h, t), Vector3(0, h / 2, 4.0), wall)
	# Fußleisten
	for z: float in [-3.92, 3.92]:
		Kit.box(w, Vector3(10, 0.08, 0.02), Vector3(0, 0.04, z), base)
	for x: float in [-4.92, 4.92]:
		Kit.box(w, Vector3(0.02, 0.08, 8), Vector3(x, 0.04, 0), base)
	# Außenwelt hinter den Fenstern
	var outside := Node3D.new()
	w.add_child(outside)
	Nature.ground(outside, Vector2(60, 30), Vector3(0, -0.2, -20), "#5d6b36")
	Nature.forest(outside, Rect2(-14, -26, 28, 16), 18, 5, Callable())
	Nature.hills(outside, Vector3(0, 0, -20), 4, 40, 6)
	# Möbel
	props["sofa"] = Props.sofa(w, Vector3(0.2, 0, 1.0), PI)
	block(Vector3(2.3, 1, 1.0), Vector3(0.2, 0, 1.0))
	props["table"] = Props.coffee_table(w, Vector3(0.2, 0, -0.5))
	block(Vector3(1.15, 1, 0.65), Vector3(0.2, 0, -0.5))
	props["rug"] = Props.rug(w, Vector3(0.2, 0, -0.3), Vector2(3.2, 2.4), "#b7744f")
	props["phone"] = Props.phone(w, Vector3(0.45, 0.447, -0.42), 0.4)
	props["tv"] = Props.tv_sideboard(w, Vector3(0.2, 0, -3.7))
	block(Vector3(1.85, 1, 0.5), Vector3(0.2, 0, -3.7))
	props["kitchen"] = Props.kitchen(w, Vector3(-4.62, 0, -1.4), PI / 2, 4.0)
	block(Vector3(0.7, 1, 4.1), Vector3(-4.62, 0, -1.4))
	props["fridge"] = Props.fridge(w, Vector3(-4.6, 0, 1.25), PI / 2)
	block(Vector3(0.7, 1, 0.7), Vector3(-4.6, 0, 1.25))
	props["bottle"] = Props.water_bottle(w, Vector3(-4.45, 0.9, -0.35))
	props["treats"] = Kit.cyl(w, 0.07, 0.07, 0.16, Vector3(-4.42, 0.98, -2.6), Kit.mat("#b5835a", 0.6))
	props["coatrack"] = Props.coat_rack(w, Vector3(4.78, 0, 0.6), -PI / 2)
	block(Vector3(0.45, 1, 1.15), Vector3(4.72, 0, 0.6))
	props["jacket"] = Props.jacket(w, Vector3(4.72, 1.72, 0.15))
	props["leash"] = Props.leash(w, Vector3(4.7, 1.72, 0.75), "#c0392b", false)
	props["longleash"] = Props.leash(w, Vector3(4.7, 1.72, 1.05), "#e67e22", true)
	props["door"] = Props.door(w, Vector3(4.9, 0, 2.6), -PI / 2)
	props["desk"] = Props.desk(w, Vector3(3.6, 0, -3.35), 0.0)
	block(Vector3(1.35, 1, 0.7), Vector3(3.6, 0, -3.35))
	block(Vector3(0.5, 1, 0.5), Vector3(3.6, 0, -2.8))
	props["sunglasses"] = Props.sunglasses_prop(w, Vector3(4.0, 0.76, -3.2))
	props["shelf"] = Props.bookshelf(w, Vector3(-4.78, 0, 3.1), PI / 2)
	block(Vector3(0.4, 1, 1.05), Vector3(-4.75, 0, 3.1))
	props["dogbed"] = Props.dog_bed(w, Vector3(-2.6, 0, 2.6))
	props["lamp"] = Props.floor_lamp(w, Vector3(-1.4, 0, 1.4))
	block(Vector3(0.35, 1, 0.35), Vector3(-1.4, 0, 1.4))
	Props.plant(w, Vector3(-4.4, 0, -3.5), 1.4)
	Props.plant(w, Vector3(4.5, 0, -1.9), 1.2)
	block(Vector3(0.4, 1, 0.4), Vector3(-4.4, 0, -3.5))
	block(Vector3(0.4, 1, 0.4), Vector3(4.5, 0, -1.9))
	props["picture"] = Props.picture(w, Vector3(-1.8, 1.65, 3.92), PI, Vector2(1.0, 0.7), ["#9cc3e0", "#e9c98c", "#6f8f4a", "#4f6b33"])
	Props.picture(w, Vector3(4.92, 1.6, -0.9), -PI / 2, Vector2(0.5, 0.65), ["#f2b35b", "#b5452f", "#3c4a66"])
	# Deckenleuchte
	Kit.cyl(w, 0.25, 0.3, 0.12, Vector3(0.2, 2.64, 0.2), Kit.mat("#f6efe0", 0.5, 0.0, {"emission": "#ffe9c0", "emission_energy": 0.3}))
	Nature.motes(w, Vector3(-1.5, 1.4, -2.2), Vector3(1.6, 1.0, 1.4), 45)


func _wall_segment(w: Node3D, x0: float, x1: float, z: float, h: float, m: Material) -> void:
	Kit.box(w, Vector3(x1 - x0, h, 0.15), Vector3((x0 + x1) / 2.0, h / 2.0, z), m)


func _build_cameras() -> void:
	var d := director
	d.add_shot("living", Vector3(0.2, 2.15, 3.7), Vector3(0.2, 0.6, -1.8), 60, AABB(Vector3(-2.4, -1, -4.2), Vector3(5.2, 4, 8.4)), 0.25)
	d.add_shot("kitchen", Vector3(-0.4, 2.05, 3.1), Vector3(-4.2, 0.8, -1.2), 55, AABB(Vector3(-5.2, -1, -4.2), Vector3(2.8, 4, 8.4)), 0.3)
	d.add_shot("desk", Vector3(0.9, 2.0, 0.9), Vector3(3.9, 0.8, -3.3), 52, AABB(Vector3(2.8, -1, -4.2), Vector3(2.4, 4, 3.4)), 0.3)
	d.add_shot("hall", Vector3(0.3, 2.0, -1.3), Vector3(4.6, 1.0, 1.4), 55, AABB(Vector3(2.8, -1, -0.8), Vector3(2.4, 4, 5.0)), 0.3)
	d.add_shot("phone_close", Vector3(0.05, 1.3, 0.25), Vector3(0.42, 0.45, -0.45), 38)
	d.add_shot("sofa_close", Vector3(0.35, 1.25, -1.0), Vector3(0.2, 0.95, 1.0), 40)
	d.add_shot("sofa_wide", Vector3(-2.2, 1.7, -2.3), Vector3(0.2, 0.75, 0.8), 50)
	d.add_shot("window", Vector3(0.6, 1.5, -0.6), Vector3(-2.4, 1.6, -4.6), 48)
	d.add_shot("dogbed", Vector3(-1.2, 1.3, 0.9), Vector3(-2.6, 0.2, 2.6), 50)
	d.add_shot("intro_dolly", Vector3(-3.2, 2.3, 3.4), Vector3(0.4, 0.4, -0.4), 55)
	d.add_shot("door", Vector3(1.2, 1.8, 0.2), Vector3(4.8, 1.1, 2.6), 50)
	d.add_dynamic_shot("stefan_face", func():
		var hp := player.head_position()
		var fwd := Vector3(sin(player.rotation.y), 0, cos(player.rotation.y))
		return {"pos": hp + fwd * 1.1 + Vector3(0.25, 0.05, 0), "look": hp}, 36)
	d.bounds = AABB(Vector3(-4.75, 0.4, -3.75), Vector3(9.5, 2.2, 7.5))
	d.start("living")


## Hotspot-Geometrie dieser Wohnung; erzeugt wird nur, was die Szenendaten auch definieren.
func _build_hotspots() -> void:
	var defs := {
		"phone": [Vector3(0.45, 0.5, -0.42), Vector3(0.4, 0.3, 0.4), Vector3(1.3, 0, -0.4), ["phone"]],
		"window": [Vector3(-2.4, 1.6, -3.9), Vector3(1.6, 1.4, 0.3), Vector3(-2.4, 0, -3.0), []],
		"tv": [Vector3(0.2, 0.9, -3.7), Vector3(1.8, 1.0, 0.5), Vector3(0.8, 0, -2.8), ["tv"]],
		"shelf": [Vector3(-4.75, 1.0, 3.1), Vector3(0.5, 2.0, 1.0), Vector3(-3.9, 0, 3.0), ["shelf"]],
		"kitchen": [Vector3(-4.5, 1.0, -1.6), Vector3(0.8, 1.4, 1.5), Vector3(-3.7, 0, -1.6), []],
		"fridge": [Vector3(-4.6, 1.0, 1.25), Vector3(0.7, 1.9, 0.7), Vector3(-3.8, 0, 1.25), ["fridge"]],
		"bottle": [Vector3(-4.45, 1.05, -0.35), Vector3(0.35, 0.4, 0.35), Vector3(-3.75, 0, -0.35), ["bottle"]],
		"kitchen_drawer": [Vector3(-4.42, 0.95, -2.6), Vector3(0.4, 0.5, 0.5), Vector3(-3.75, 0, -2.6), ["treats"]],
		"jacket": [Vector3(4.72, 1.45, 0.15), Vector3(0.4, 0.8, 0.5), Vector3(3.9, 0, 0.2), ["jacket"]],
		"hook_leash": [Vector3(4.7, 1.5, 0.75), Vector3(0.3, 0.6, 0.25), Vector3(3.9, 0, 0.8), ["leash"]],
		"hook_longleash": [Vector3(4.7, 1.55, 1.05), Vector3(0.3, 0.4, 0.3), Vector3(3.9, 0, 1.1), ["longleash"]],
		"door": [Vector3(4.85, 1.1, 2.6), Vector3(0.3, 2.2, 1.0), Vector3(4.0, 0, 2.6), ["door"]],
		"desk_sunglasses": [Vector3(4.0, 0.8, -3.2), Vector3(0.3, 0.2, 0.3), Vector3(4.0, 0, -2.45), ["sunglasses"]],
		"laptop": [Vector3(3.45, 0.9, -3.35), Vector3(0.5, 0.35, 0.4), Vector3(3.2, 0, -2.45), []],
		"desk": [Vector3(3.6, 0.6, -3.35), Vector3(1.3, 0.5, 0.6), Vector3(3.6, 0, -2.4), []],
		"dogbed": [Vector3(-2.6, 0.2, 2.6), Vector3(1.0, 0.4, 1.0), Vector3(-1.7, 0, 2.2), ["dogbed"]],
		"sofa": [Vector3(0.2, 0.6, 1.0), Vector3(2.1, 0.9, 0.9), Vector3(1.8, 0, 0.55), ["sofa"]],
		"lamp": [Vector3(-1.4, 1.0, 1.4), Vector3(0.5, 1.8, 0.5), Vector3(-1.1, 0, 0.6), ["lamp"]],
		"picture": [Vector3(-1.8, 1.65, 3.9), Vector3(1.1, 0.8, 0.2), Vector3(-1.8, 0, 3.0), ["picture"]],
		"plant": [Vector3(-4.4, 0.5, -3.5), Vector3(0.6, 1.0, 0.6), Vector3(-3.7, 0, -3.0), []],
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


# ---------- Zustand ----------

func apply_state() -> void:
	var smoky := actor("Smoky")
	match part:
		"prolog", "ch5_answer":
			smoky.rig.pose = "lie"
			smoky.rig.panting = false
		"ch4":
			if GameState.has_flag("ch4_intro_done"):
				smoky.rig.pose = "lie"
				smoky.rig.panting = false
		"ch5_ask":
			smoky.rig.pose = "lie" if not GameState.has_flag("ch5_smoky_lap") else "sit"
		"ch1":
			smoky.rig.excitement = 0.9
	props["phone"].visible = not (part == "ch5_answer")


func on_restored() -> void:
	Audio.play_music("theme" if part != "ch5_answer" else "tender")


# ---------- Intros ----------

func intro() -> void:
	var flag := "%s_intro_done" % scene_id
	if GameState.has_flag(flag):
		UI.fade_in(0.8)
		Audio.play_music("theme")
		return
	match part:
		"prolog":
			director.cut("intro_dolly")
			UI.fade_in(2.0)
			Audio.play_music("theme")
			await Story.run_effects(["title:Prolog – Eine Nachricht|2. Juli 2015 · Stefans Wohnung"])
			director.cue("phone_close", 3.0)
			await Story.wait(3.2)
			await Story.run_dialogue("prolog_intro")
			director.release()
		"ch1":
			director.cut("living")
			UI.fade_in(1.2)
			Audio.play_music("theme")
			await Story.run_effects(["title:Kapitel I – Ein heißer Sommertag|3. Juli 2015 · vormittags"])
			actor("Smoky").rig.bark()
			await Story.run_dialogue("ch1_intro")
		"ch4":
			player.teleport(Vector3(4.2, 0, 2.6), -PI / 2)
			actor("Smoky").teleport(Vector3(4.0, 0, 3.2), -PI / 2)
			director.cut("door")
			Audio.play_sfx("door")
			UI.fade_in(1.2)
			await Story.run_effects(["title:Kapitel IV – „War wirklich schön“|3. Juli 2015 · 22:20 Uhr"])
			Audio.play_music("tender")
			var smoky := actor("Smoky")
			smoky.move_to(Vector3(-2.6, 0, 2.5))
			await player.move_to(Vector3(1.4, 0, 0.3))
			director.release()
			await Story.run_dialogue("ch4_home_intro")
			smoky.teleport(Vector3(-2.6, 0, 2.6), PI * 0.75)
			smoky.rig.pose = "lie"
			smoky.rig.panting = false
		"ch5_ask":
			director.cut("sofa_wide")
			UI.fade_in(1.4)
			Audio.play_music("tender")
			await Story.run_effects(["title:Kapitel V – Eine Freundin? Oder meine Freundin?|8. Juli 2015 · kurz vor eins"])
			director.cue("sofa_close", 2.5)
			await Story.run_dialogue("ch5_monologue")
			director.release()
		"ch5_answer":
			await _ch5_answer_sequence()
			GameState.set_flag(flag)
			return
	GameState.set_flag(flag)
	SaveManager.autosave()


# ---------- Cinematics (per "call:" aus den Daten) ----------

func prolog_end() -> void:
	director.cue("window", 2.0)
	await Story.wait(2.5)
	await Story.run_effects(["snapshot:01_prolog_fenster", "title:3. Juli 2015|Ein heißer Sommertag beginnt"])
	SceneFlow.goto("ch01_home")


func ch1_evening() -> void:
	await UI.fade_out(1.0)
	_build_env("evening_interior")
	Settings.apply_all()
	player.teleport(Vector3(1.2, 0, -0.2), PI)
	await UI.fade_in(1.0)
	await Story.run_effects(["title:Am Abend|3. Juli 2015 · 19:10 Uhr"])
	await Story.run_dialogue("ch1_evening")
	SaveManager.autosave()


func wear_jacket() -> void:
	var old := player.rig
	var r := CharacterRig.new()
	r.setup(Data.character("Stefan"), "meeting")
	player.add_child(r)
	player.rig = r
	old.queue_free()
	GameState.set_flag("ch1_jacket")


func ch1_leave() -> void:
	player.rig.set_sunglasses(true)
	actor("Smoky").set_follow(null, Vector3.ZERO)
	actor("Smoky").move_to(Vector3(4.1, 0, 3.0))
	director.cue("door", 1.2)
	await player.move_to(Vector3(4.1, 0, 2.6))
	Audio.play_sfx("door")
	await Story.run_effects(["snapshot:02_aufbruch"])
	SceneFlow.goto("ch01_drive")


func ch4_to_denise() -> void:
	for l in lamp_lights:
		create_tween().tween_property(l, "light_energy", 0.0, 1.5)
	await Story.wait(1.6)
	await Story.run_effects(["title:Die nächsten Tage|4. bis 7. Juli 2015"])
	SceneFlow.goto("ch04_denise")


func sit_down() -> void:
	await player.move_to(Vector3(0.2, 0, 0.05))
	player.teleport(Vector3(0.2, 0, 0.95), PI)
	player.rig.set_pose("sit")


func ch5_send_question() -> void:
	if player.rig.pose != "sit":
		await sit_down()
	player.rig.set_phone(true)
	director.cue("phone_close", 1.0)
	await UI.open_phone("ch5_stefan_ask")


func ch5_to_denise() -> void:
	player.rig.set_phone(false)
	director.cue("sofa_close", 1.0)
	await Story.wait(1.0)
	await Story.run_effects(["snapshot:06_frage_gesendet"])
	SceneFlow.goto("ch05_denise")


func smoky_lap() -> void:
	var smoky := actor("Smoky")
	smoky.rig.pose = "stand"
	await smoky.move_to(Vector3(0.6, 0, 0.2))
	smoky.face_point(player.global_position)
	smoky.rig.pose = "sit"
	smoky.set_look(player.head_position())
	GameState.set_flag("ch5_smoky_lap")


func _ch5_answer_sequence() -> void:
	player.rig.set_pose("sit")
	player.rig.set_phone(true)
	player.rig.set_emotion("nervous")
	director.cut("sofa_close")
	UI.fade_in(0.8)
	Audio.play_music("tender")
	await Story.wait(1.2)
	Audio.play_sfx("phone_vibrate")
	await Story.wait(0.4)
	player.rig.play_gesture("startle")
	# Musik setzt aus, Herzschlag
	Audio.duck_music(-40.0, 0.8)
	for i in 3:
		Audio.play_sfx("heartbeat", -2.0)
		await Story.wait(0.9)
	director.cue("phone_close", 0.8)
	await UI.open_phone("ch5_stefan_answer")
	await ch5_relief()


func ch5_relief() -> void:
	director.cue("sofa_close", 1.2)
	player.rig.set_phone(false)
	player.rig.set_pose("sit_lean")
	player.rig.set_emotion("relieved")
	player.rig.play_gesture("sigh")
	Audio.duck_music(-6.0, 2.5)
	await Story.run_dialogue("ch5_relief")
	await Story.run_effects(["snapshot:08_herzklopfen"])
	SceneFlow.goto("epilogue")

extends Node
## Entwickler-Werkzeug: erzeugt Bildschirmfotos von Szenen und einer Figuren-Aufstellung,
## um Optik und Figuren zu beurteilen. Nicht Teil des Spiels.
## Aufruf (mit Fenster, nicht headless):
##   Godot --path . res://tests/shots.tscn -- <ausgabeordner> [lineup] [szene_id ...]

var out_dir := ""


func run(args: Array) -> void:
	out_dir = str(args[0]) if args.size() > 0 else "user://shots"
	DirAccess.make_dir_recursive_absolute(out_dir)
	var targets: Array = args.slice(1)
	if targets.is_empty():
		targets = ["lineup", "prologue", "ch02_parking", "ch03_forest", "ch04_denise"]
	for t in targets:
		if t == "lineup":
			await _lineup()
		else:
			await _scene(str(t))
	print("SHOTS DONE")
	get_tree().quit()


func _save(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var p := out_dir.path_join(name + ".png")
	img.save_png(p)
	print("saved ", p)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _scene(id: String) -> void:
	GameState.reset()
	var entry: Dictionary = Data.scene_entry(id)
	for c in Data.chapters:
		if c.get("id", "") == entry.get("chapter", ""):
			var pre: Dictionary = c.get("preset", {})
			for f in pre.get("flags", []):
				GameState.set_flag(f)
			for it in pre.get("items", []):
				GameState.add_item(it)
	GameState.set_flag("%s_intro_done" % id)
	SceneFlow.goto(id)
	var tries := 0
	while tries < 600:
		await get_tree().process_frame
		tries += 1
		var cs := get_tree().current_scene
		if cs is ChapterBase and (cs as ChapterBase).ready_for_play:
			break
	await _wait(2.5)
	await _save(id + "_a")
	var cs2 := get_tree().current_scene
	if cs2 is ChapterBase:
		var cb := cs2 as ChapterBase
		cb.director.user_yaw = 0.9
		await _wait(1.5)
		await _save(id + "_b")
		cb.director.reset_user_view()
		if cb.player:
			cb.director.add_dynamic_shot("_shot_face", func():
				var hp := cb.player.head_position()
				var fwd := Vector3(sin(cb.player.rotation.y), 0, cos(cb.player.rotation.y))
				return {"pos": hp + fwd * 1.0 + Vector3(0.15, 0.0, 0), "look": hp}, 30)
			cb.director.cut("_shot_face")
			await _wait(0.6)
			await _save(id + "_face")
		if id == "ch01_drive":
			for shot in ["side", "inside"]:
				cb.director.cut(shot)
				await _wait(0.6)
				await _save(id + "_" + shot)


func _lineup() -> void:
	var root := Node3D.new()
	get_tree().root.add_child(root)
	EnvBuilder.build(root, "golden_forest", false)
	Nature.ground(root, Vector2(40, 40), Vector3.ZERO, "#4f5a2c")
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.current = true
	var ids := [["Stefan", "meeting", -0.6], ["Denise", "meeting", 0.6], ["Smoky", "", -1.9], ["Racker", "", 1.9], ["Rocky", "", 3.4]]
	var acts := {}
	for e in ids:
		var a := Actor.create(e[0], e[1])
		root.add_child(a)
		a.global_position = Vector3(e[2], 0, 0)
		acts[e[0]] = a
	await _wait(1.0)
	cam.fov = 40
	cam.look_at_from_position(Vector3(0.6, 1.3, 6.0), Vector3(0.6, 0.8, 0), Vector3.UP)
	await _wait(0.5)
	await _save("lineup_full")
	for n in ["Stefan", "Denise"]:
		var a: Actor = acts[n]
		var hp := a.head_position()
		cam.fov = 28
		cam.look_at_from_position(hp + Vector3(0.1, 0.02, 1.1), hp, Vector3.UP)
		(a.rig as CharacterRig).set_emotion("smile")
		await _wait(0.8)
		await _save("face_" + n)
		cam.look_at_from_position(hp + Vector3(1.0, -0.1, 0.8), hp - Vector3(0, 0.05, 0), Vector3.UP)
		await _wait(0.3)
		await _save("face34_" + n)
	cam.fov = 40
	cam.look_at_from_position(Vector3(-1.9, 0.9, 2.4), Vector3(-1.9, 0.35, 0), Vector3.UP)
	await _save("dog_Smoky")
	cam.look_at_from_position(Vector3(2.4, 0.9, 2.4), Vector3(2.4, 0.35, 0), Vector3.UP)
	await _save("dog_Racker_Rocky")
	(acts["Stefan"] as Actor).rig.set("speed", 1.4)
	(acts["Denise"] as Actor).rig.set("speed", 1.4)
	# Hundeposen: Smoky sitzt, Racker liegt, Rocky trabt
	(acts["Smoky"] as Actor).rig.set("pose", "sit")
	(acts["Racker"] as Actor).rig.set("pose", "lie")
	(acts["Rocky"] as Actor).rig.set("speed", 1.6)
	for n in ["Smoky", "Racker", "Rocky"]:
		(acts[n] as Actor).rotation.y = PI / 2
	await _wait(0.6)
	for n in ["Stefan", "Denise"]:
		(acts[n] as Actor).visible = false
	cam.look_at_from_position(Vector3(0.6, 1.2, 5.2), Vector3(0.6, 0.3, 0), Vector3.UP)
	await _save("dog_poses")
	for n in ["Smoky", "Racker", "Rocky"]:
		var dp: Vector3 = (acts[n] as Actor).global_position
		cam.look_at_from_position(dp + Vector3(0.0, 0.45, 2.1), dp + Vector3(0, 0.3, 0), Vector3.UP)
		await _wait(0.1)
		await _save("dog_pose_" + n)
	for n in ["Stefan", "Denise"]:
		(acts[n] as Actor).visible = true
	cam.look_at_from_position(Vector3(2.5, 1.2, 2.5), Vector3(-0.6, 0.9, 1.5), Vector3.UP)
	await _save("walk_Stefan")
	root.queue_free()
	await _wait(0.2)

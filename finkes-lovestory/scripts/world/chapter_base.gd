class_name ChapterBase
extends Node3D
## Basis aller spielbaren Szenen: NavMesh, Click-to-Move, Hotspots, Kamera, Figuren-Regie.
## Kapitel-Skripte überschreiben build_world(), apply_state(), intro() und eigene Cinematic-Methoden,
## die aus den Daten über den Effekt "call:<methode>" aufgerufen werden.

@export var default_scene_id := ""

var scene_id := ""
var part := ""
var player_id := "Stefan"
var player: Actor
var actors: Dictionary = {}
var hotspots: Dictionary = {}
var director: CameraDirector
var nav: NavigationRegion3D
var world: Node3D
var env_info: Dictionary = {}
var input_locked := false
var ready_for_play := false
var _hover_hs: Hotspot = null
var _last_click_time := 0.0
var _show_markers := false


func _ready() -> void:
	scene_id = SceneFlow.current_scene_id if SceneFlow.current_scene_id != "" else default_scene_id
	SceneFlow.current_scene_id = scene_id
	GameState.scene_id = scene_id
	part = str(Data.scene_entry(scene_id).get("part", ""))
	Story.controller = self
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	nav = NavigationRegion3D.new()
	nav.name = "Nav"
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = Kit.LAYER_WALK | Kit.LAYER_BLOCK
	nm.cell_size = 0.1
	nm.cell_height = 0.05
	nm.agent_radius = 0.32
	nm.agent_height = 1.6
	nm.agent_max_climb = 0.2
	nm.agent_max_slope = 30.0
	nm.region_min_size = 1.0
	nav.navigation_mesh = nm
	add_child(nav)
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map, 0.1)
	NavigationServer3D.map_set_cell_height(get_world_3d().navigation_map, 0.05)
	director = CameraDirector.new()
	director.name = "Camera"
	director.current = true
	add_child(director)
	build_world()
	nav.bake_navigation_mesh(false)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if player:
		director.player = player
	_bind_hotspot_defs()
	refresh_hotspots()
	apply_state()
	Settings.apply_all()
	UI.enter_game(self)
	if SceneFlow.restoring:
		SceneFlow.restoring = false
		if player and GameState.player_position is Vector3:
			player.teleport(NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, GameState.player_position))
		await on_restored()
		UI.fade_in(0.8)
	else:
		# Intro gilt als Story-Sequenz (auch in Pausen zwischen Dialogen), damit die Kamera
		# ihre Einstellungen behält und erst danach frei wird
		Story.push_busy()
		await intro()
		Story.pop_busy()
	ready_for_play = true


# ---------- Virtuelle Methoden ----------

func build_world() -> void:
	pass


## Stellt den Szenenzustand idempotent aus den Flags her (wichtig für Laden).
func apply_state() -> void:
	pass


func intro() -> void:
	UI.fade_in(1.0)


func on_restored() -> void:
	pass


# ---------- Aufbau-Helfer ----------

func add_actor(id: String, outfit: String, pos: Vector3, yaw: float = 0.0) -> Actor:
	var a := Actor.create(id, outfit)
	add_child(a)
	a.global_position = pos
	a.set_yaw(yaw)
	actors[id] = a
	return a


func set_player(id: String) -> void:
	player_id = id
	player = actors[id]
	player.footsteps = true
	if director:
		director.player = player


func add_hotspot(id: String, center: Vector3, size: Vector3, interact: Vector3, props: Array = []) -> Hotspot:
	var h := Hotspot.create(id, center, size, interact, props)
	world.add_child(h)
	hotspots[id] = h
	return h


## Hotspot, der an einer Figur hängt (Gespräch, Hund streicheln ...)
func add_actor_hotspot(id: String, actor: Actor, size: Vector3 = Vector3(0.8, 1.8, 0.8), distance: float = 1.2) -> Hotspot:
	var h := Hotspot.create(id, Vector3(0, size.y / 2.0, 0), size, Vector3.ZERO, [actor.rig])
	actor.add_child(h)
	h.set_meta("actor", actor)
	h.set_meta("distance", distance)
	hotspots[id] = h
	return h


func _bind_hotspot_defs() -> void:
	for id in hotspots:
		var h: Hotspot = hotspots[id]
		var def: Dictionary = Data.hotspot_def(scene_id, id)
		h.label = str(def.get("label", id)).replace("{dog}", GameState.first_meeting_dog())
		if def.has("visible_if"):
			h.visible_if = def["visible_if"]
		h.hide_props = bool(def.get("hide_props", false))
		h.walk = bool(def.get("walk", true))


func refresh_hotspots() -> void:
	for id in hotspots:
		(hotspots[id] as Hotspot).refresh()


func actor(id: String) -> Actor:
	return actors.get(id)


func player_position() -> Variant:
	return player.global_position if player else null


func nav_point(p: Vector3) -> Vector3:
	return NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, p)


## Begehbare Bodenfläche (für NavMesh-Bake)
func walk_floor(size: Vector3, pos: Vector3) -> void:
	Kit.static_box(nav, Vector3(size.x, 0.1, size.z), Vector3(pos.x, pos.y - 0.05, pos.z), Kit.LAYER_WALK)


## Hindernis (wird aus dem NavMesh ausgeschnitten)
func block(size: Vector3, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> void:
	Kit.static_box(nav, Vector3(size.x, maxf(size.y, 1.0), size.z), Vector3(pos.x, maxf(size.y, 1.0) / 2.0, pos.z), Kit.LAYER_BLOCK, rot)


func block_cyl(radius: float, pos: Vector3) -> void:
	Kit.static_cyl(nav, radius, 1.5, Vector3(pos.x, 0.75, pos.z))


# ---------- Eingabe ----------

func can_interact() -> bool:
	return ready_for_play and not input_locked and player != null and not Story.is_busy() \
		and not UI.is_modal_open() and not SceneFlow.is_changing() and not get_tree().paused


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("show_hotspots"):
		_show_markers = true
		for h in hotspots.values():
			h.show_marker(true)
	elif event.is_action_released("show_hotspots"):
		_show_markers = false
		for h in hotspots.values():
			h.show_marker(false)
	if not can_interact():
		if event is InputEventMouseMotion:
			_set_hover(null)
		return
	if event is InputEventMouseMotion:
		_set_hover(_pick_hotspot(event.position))
	elif event is InputEventMouseButton and event.pressed:
		var now := Time.get_ticks_msec() / 1000.0
		var dbl: bool = event.double_click or (now - _last_click_time) < 0.3
		_last_click_time = now
		if event.button_index == MOUSE_BUTTON_LEFT:
			var hs := _pick_hotspot(event.position)
			if hs:
				activate(hs, "use", dbl)
			else:
				var p: Variant = _pick_ground(event.position)
				if p != null:
					UI.click_feedback(event.position)
					player.move_to(p, dbl)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if GameState.selected_item != "":
				GameState.select_item("")
			else:
				var hs := _pick_hotspot(event.position)
				if hs:
					activate(hs, "look")
			get_viewport().set_input_as_handled()


func _set_hover(h: Hotspot) -> void:
	if h == _hover_hs:
		return
	if _hover_hs and is_instance_valid(_hover_hs):
		_hover_hs.set_hover(false)
	_hover_hs = h
	if h:
		h.set_hover(true)
		Audio.play_sfx("ui_hover", -18.0)
		var item := GameState.selected_item
		if item != "":
			UI.set_tooltip("%s mit %s benutzen" % [Data.item_name(item), h.label], "Linksklick: benutzen · Rechtsklick: ablegen")
		else:
			UI.set_tooltip(h.label, "Linksklick: benutzen/sprechen · Rechtsklick: ansehen")
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	else:
		UI.set_tooltip("", "")
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _ray(screen_pos: Vector2, mask: int, areas: bool) -> Dictionary:
	var from := director.project_ray_origin(screen_pos)
	var to := from + director.project_ray_normal(screen_pos) * 200.0
	var q := PhysicsRayQueryParameters3D.create(from, to, mask)
	q.collide_with_areas = areas
	q.collide_with_bodies = not areas
	return get_world_3d().direct_space_state.intersect_ray(q)


func _pick_hotspot(screen_pos: Vector2) -> Hotspot:
	var r := _ray(screen_pos, Kit.LAYER_HOTSPOT, true)
	if r.is_empty():
		return null
	var c: Object = r["collider"]
	if c is Hotspot and (c as Hotspot).visible:
		return c
	return null


func _pick_ground(screen_pos: Vector2) -> Variant:
	var r := _ray(screen_pos, Kit.LAYER_WALK, false)
	var p: Vector3
	if not r.is_empty():
		p = r["position"]
	else:
		var from := director.project_ray_origin(screen_pos)
		var dir := director.project_ray_normal(screen_pos)
		if absf(dir.y) < 0.0001:
			return null
		var tt := -from.y / dir.y
		if tt < 0:
			return null
		p = from + dir * tt
	return nav_point(p)


func interact_point_for(h: Hotspot) -> Vector3:
	if h.has_meta("actor"):
		var a: Actor = h.get_meta("actor")
		var d := float(h.get_meta("distance"))
		var dir := player.global_position - a.global_position
		dir.y = 0
		if dir.length() < 0.05:
			dir = Vector3(0, 0, 1)
		return nav_point(a.global_position + dir.normalized() * d)
	return nav_point(h.interact_point)


func activate(h: Hotspot, verb: String, run: bool = false) -> void:
	var item := GameState.selected_item
	if verb == "use" and item != "":
		verb = "item"
	GameState.select_item("")
	if verb != "look" and h.walk:
		var target := interact_point_for(h)
		var ok := await player.move_to(target, run)
		if not ok:
			# Abgebrochen (neuer Klick) oder Ziel nicht ganz erreichbar: nah genug dran reicht.
			var flat := player.global_position - target
			flat.y = 0
			if player.is_moving() or flat.length() > 1.6:
				return
	if not is_instance_valid(h):
		return
	var fp: Vector3 = h.get_meta("actor").global_position if h.has_meta("actor") else h.global_position
	player.face_point(fp)
	player.set_look(fp + Vector3.UP * (0.0 if h.has_meta("actor") else 0.0))
	await Story.run_interaction(scene_id, h.hotspot_id, verb, item)
	if is_instance_valid(player):
		player.set_look(null)
	refresh_hotspots()
	apply_state()


## Für Tests: Interaktion ohne Maus auslösen
func test_activate(id: String, verb: String = "use", item: String = "") -> bool:
	if not hotspots.has(id):
		push_error("Hotspot fehlt: " + id)
		return false
	var h: Hotspot = hotspots[id]
	if not h.visible:
		push_error("Hotspot unsichtbar: " + id)
		return false
	if item != "":
		GameState.select_item(item)
	await activate(h, "use" if verb == "item" else verb)
	return true


# ---------- Regie (aus Story) ----------

func _actor_by_name(n: String) -> Actor:
	if n == "@player":
		return player
	if n == "@dog":
		return actors.get(GameState.first_meeting_dog())
	return actors.get(n)


func on_line_start(line: Dictionary) -> void:
	var sp := _actor_by_name(str(line.get("speaker", "")))
	if sp and not sp.is_dog:
		sp.rig.talking = not line.get("thought", false)
		if line.has("emotion"):
			sp.rig.set_emotion(str(line["emotion"]))
		if line.has("gesture"):
			sp.rig.play_gesture(str(line["gesture"]))
	elif sp and sp.is_dog:
		if line.get("bark", false):
			sp.rig.bark()
	if line.has("camera_cue") and str(line["camera_cue"]) != "":
		camera_cue(str(line["camera_cue"]))
	# Zuhörer schauen den Sprecher an (Blickkontakt)
	if sp and not line.get("thought", false):
		for a in actors.values():
			if a != sp and not a.is_dog and a.visible:
				a.set_look(sp.head_position())
		if line.has("look_at"):
			var tgt := _actor_by_name(str(line["look_at"]))
			if tgt:
				sp.set_look(tgt.head_position())
		else:
			var other := _nearest_listener(sp)
			if other:
				sp.set_look(other.head_position())
	for k in ["emotion_other"]:
		if line.has(k):
			var parts := str(line[k]).split("|")
			if parts.size() == 2:
				actor_cue(parts[0], "emotion", parts[1])


func on_line_end(line: Dictionary) -> void:
	var sp := _actor_by_name(str(line.get("speaker", "")))
	if sp and not sp.is_dog:
		sp.rig.talking = false


func _nearest_listener(sp: Actor) -> Actor:
	var best: Actor = null
	var bd := 6.0
	for a in actors.values():
		if a == sp or a.is_dog or not a.visible:
			continue
		var d: float = a.global_position.distance_to(sp.global_position)
		if d < bd:
			bd = d
			best = a
	return best


func actor_cue(actor_name: String, kind: String, value: String) -> void:
	var a := _actor_by_name(actor_name)
	if a == null:
		return
	match kind:
		"emotion":
			if not a.is_dog:
				a.rig.set_emotion(value)
			else:
				a.rig.excitement = 1.0 if value in ["happy", "excited"] else 0.4
		"gesture":
			if a.is_dog:
				match value:
					"bark":
						a.rig.bark()
					"tilt":
						a.rig.head_tilt()
			else:
				if value == "remove_sunglasses":
					a.rig.play_gesture(value, func(): a.rig.set_sunglasses(false))
				else:
					a.rig.play_gesture(value)
		"pose":
			match value:
				"phone_on":
					a.rig.set_phone(true)
				"phone_off":
					a.rig.set_phone(false)
				"sunglasses_on":
					a.rig.set_sunglasses(true)
				"sunglasses_off":
					a.rig.set_sunglasses(false)
				"paint_on":
					a.rig.painting = true
				"paint_off":
					a.rig.painting = false
				_:
					a.rig.set_pose(value)
		"look":
			if value == "none":
				a.set_look(null)
			else:
				var tgt := _actor_by_name(value)
				if tgt:
					a.set_look(tgt.head_position())
				elif hotspots.has(value):
					a.set_look((hotspots[value] as Hotspot).global_position)


func camera_cue(n: String) -> void:
	director.cue(n)


func camera_release() -> void:
	director.release()


## Kleine Hilfe für Cinematics
func walk(a: Actor, p: Vector3, run: bool = false) -> void:
	await a.move_to(p, run)


func pause(sec: float) -> void:
	await Story.wait(sec)


func say(speaker: String, text: String, emotion: String = "", extra: Dictionary = {}) -> void:
	var l := {"speaker": speaker, "text": text}
	if emotion != "":
		l["emotion"] = emotion
	l.merge(extra)
	await Story.say(l)

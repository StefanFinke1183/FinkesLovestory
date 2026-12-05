class_name Actor
extends CharacterBody3D
## Figur (Mensch oder Hund) mit NavMesh-Bewegung. Weiche Drehungen statt abrupter Richtungswechsel:
## Bei großem Winkel dreht die Figur zuerst auf der Stelle, dann geht sie los.

signal arrived
signal move_interrupted

var actor_id := ""
var is_dog := false
var rig: Node3D
var agent: NavigationAgent3D
var walk_speed := 1.45
var run_speed := 2.8
var turn_rate := 6.5
var _moving := false
var _running := false
var _target := Vector3.ZERO
var _yaw := 0.0
var _move_id := 0
var follow_target: Actor = null
var follow_offset := Vector3(0.8, 0, -0.4)
var follow_distance := 1.4
var _follow_timer := 0.0
var _step_timer := 0.0
var face_override: Variant = null
var footsteps := false


static func create(id: String, outfit: String = "") -> Actor:
	var a := Actor.new()
	a.actor_id = id
	a.name = id
	var c: Dictionary = Data.character(id)
	a.is_dog = str(c.get("kind", "human")) == "dog"
	a.collision_layer = Kit.LAYER_ACTOR
	a.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := CapsuleShape3D.new()
	if a.is_dog:
		sh.radius = 0.22
		sh.height = 0.6
		cs.position = Vector3(0, 0.3, 0)
	else:
		sh.radius = 0.25
		sh.height = 1.7
		cs.position = Vector3(0, 0.85, 0)
	cs.shape = sh
	a.add_child(cs)
	if a.is_dog:
		var d := DogRig.new()
		d.setup(c)
		a.rig = d
		a.walk_speed = 1.5
		a.run_speed = 3.2
	else:
		var r := CharacterRig.new()
		r.setup(c, outfit)
		a.rig = r
		a.walk_speed = float(c.get("walk_speed", 1.4))
	a.add_child(a.rig)
	a.agent = NavigationAgent3D.new()
	a.agent.path_desired_distance = 0.35
	a.agent.target_desired_distance = 0.25
	a.agent.radius = 0.3 if not a.is_dog else 0.25
	a.agent.height = 1.7
	a.agent.path_max_distance = 2.0
	a.agent.avoidance_enabled = false
	a.add_child(a.agent)
	# Hotspot-Fläche zum Anklicken der Figur
	return a


func _ready() -> void:
	_yaw = rotation.y


func set_yaw(y: float) -> void:
	_yaw = y
	rotation.y = y


func face_point(p: Vector3, instant: bool = false) -> void:
	var d := p - global_position
	d.y = 0
	if d.length() < 0.01:
		return
	var y := atan2(d.x, d.z)
	if instant:
		set_yaw(y)
	else:
		face_override = y


func is_moving() -> bool:
	return _moving


func stop() -> void:
	if _moving:
		_moving = false
		move_interrupted.emit()
	velocity = Vector3.ZERO
	_set_rig_speed(0.0)


## Bewegt die Figur zum Ziel; gibt true zurück, wenn sie ankam (false bei Abbruch).
func move_to(target: Vector3, run: bool = false) -> bool:
	var nav_map := get_world_3d().navigation_map
	var snapped := NavigationServer3D.map_get_closest_point(nav_map, target)
	if not is_dog and rig and rig.get("pose") != "stand":
		rig.set_pose("stand")
	if Story.fast_mode:
		global_position = snapped
		return true
	_move_id += 1
	var my_id := _move_id
	if _moving:
		move_interrupted.emit()
	_target = snapped
	_running = run
	agent.target_position = snapped
	_moving = true
	if global_position.distance_to(snapped) < 0.2:
		_moving = false
		return true
	await _wait_move_end()
	if not is_instance_valid(self) or not is_inside_tree():
		return false
	return my_id == _move_id and global_position.distance_to(snapped) < 0.6


func _wait_move_end() -> void:
	var done := [false]
	var on_done := func(): done[0] = true
	arrived.connect(on_done, CONNECT_ONE_SHOT)
	move_interrupted.connect(on_done, CONNECT_ONE_SHOT)
	# Szenenwechsel während des Laufens: Figur verlässt den Baum -> Warten abbrechen statt abzustürzen
	var tree := get_tree()
	while not done[0]:
		if tree == null or not is_instance_valid(self) or not is_inside_tree():
			return
		await tree.process_frame
	if arrived.is_connected(on_done):
		arrived.disconnect(on_done)
	if move_interrupted.is_connected(on_done):
		move_interrupted.disconnect(on_done)


func teleport(p: Vector3, yaw: float = NAN) -> void:
	stop()
	global_position = p
	if not is_nan(yaw):
		set_yaw(yaw)


func _physics_process(delta: float) -> void:
	if follow_target != null:
		if not _moving:
			_update_follow(delta)
		else:
			_follow_timer -= delta
			if _follow_timer <= 0.0:
				_follow_timer = 0.3
				var want := follow_target.global_position + Basis(Vector3.UP, follow_target.rotation.y) * follow_offset
				var snapped := NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, want)
				_target = snapped
				agent.target_position = snapped
				_running = global_position.distance_to(snapped) > 3.0
	if _moving:
		if agent.is_navigation_finished():
			_finish()
		else:
			var next := agent.get_next_path_position()
			var dir := next - global_position
			dir.y = 0
			if dir.length() < 0.001:
				_finish()
			else:
				dir = dir.normalized()
				var want := atan2(dir.x, dir.z)
				var diff := wrapf(want - _yaw, -PI, PI)
				var max_turn := turn_rate * delta * (1.6 if absf(diff) > 1.6 else 1.0)
				_yaw += clampf(diff, -max_turn, max_turn)
				rotation.y = _yaw
				var align := cos(clampf(absf(diff), 0.0, PI / 2))
				var spd := (run_speed if _running else walk_speed)
				# Bei großem Winkel erst drehen, dann gehen – keine seitlichen "Gleitschritte"
				if absf(diff) > 1.2:
					spd *= 0.08
				else:
					spd *= clampf(align, 0.35, 1.0)
				var fwd := Vector3(sin(_yaw), 0, cos(_yaw))
				velocity = fwd * spd
				move_and_slide()
				global_position.y = next.y if absf(next.y - global_position.y) < 0.5 else global_position.y
				_set_rig_speed(velocity.length())
				if footsteps and not is_dog:
					_step_timer -= delta * spd
					if _step_timer <= 0.0:
						_step_timer = 0.62
						Audio.play_sfx("step", -14.0, randf_range(0.9, 1.1))
				if global_position.distance_to(_target) < 0.3:
					_finish()
	else:
		if face_override != null:
			var diff := wrapf(float(face_override) - _yaw, -PI, PI)
			var step := turn_rate * 0.7 * delta
			if absf(diff) < step:
				_yaw = float(face_override)
				face_override = null
			else:
				_yaw += signf(diff) * step
			rotation.y = _yaw
			_set_rig_speed(0.25 if face_override != null else 0.0)
		elif follow_target == null or not _moving:
			if velocity.length() < 0.01:
				_set_rig_speed(0.0)


func _finish() -> void:
	_moving = false
	velocity = Vector3.ZERO
	_set_rig_speed(0.0)
	arrived.emit()


func _set_rig_speed(s: float) -> void:
	if rig:
		rig.set("speed", s)


func _update_follow(delta: float) -> void:
	_follow_timer -= delta
	var ft := follow_target
	var basis := Basis(Vector3.UP, ft.rotation.y)
	var want := ft.global_position + basis * follow_offset
	var dist := global_position.distance_to(want)
	if dist > follow_distance and _follow_timer <= 0.0:
		_follow_timer = 0.35
		var run := dist > 4.0
		move_to(want, run)
	elif dist <= follow_distance and not _moving:
		# neben der Bezugsperson ausrichten
		if not ft.is_moving() and face_override == null:
			var dyaw := wrapf(ft.rotation.y - _yaw, -PI, PI)
			if absf(dyaw) > 0.6:
				face_override = ft.rotation.y


func set_follow(target: Actor, offset: Vector3, distance: float = 1.4) -> void:
	follow_target = target
	follow_offset = offset
	follow_distance = distance


func set_look(target: Variant) -> void:
	if rig:
		rig.set("look_target", target)


func head_position() -> Vector3:
	if rig and rig.has_method("head_world_position"):
		return rig.head_world_position()
	return global_position + Vector3.UP * (0.6 if is_dog else 1.6)

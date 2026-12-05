class_name CameraDirector
extends Camera3D
## Filmische, aber bedienbare Kameraführung:
## - Zonen-Shots: abhängig von der Spielerposition wird sanft zur passenden Einstellung geblendet.
## - Cues: Dialoge/Skripte können benannte Einstellungen anfordern (Over-the-Shoulder, Close-up ...).
## - Leichtes Mitschwenken zur Spielfigur + subtiles "Handkamera"-Atmen.

var shots: Dictionary = {}      # name -> {pos, look, fov, zone: AABB (optional), track: float}
var zone_order: Array = []
var player: Node3D
var _current := ""
var _cue := ""
var _from_xf: Transform3D
var _from_fov := 50.0
var _blend := 1.0
var _blend_time := 1.6
var _t := 0.0
var breathe := 0.012
var dynamic_targets: Dictionary = {}   # shot -> Callable, die {pos, look} liefert
## Spielersteuerung: Orbit um die Spielfigur (nur in freien Szenen, nicht in Cinematics)
var user_yaw := 0.0
var user_pitch := 0.0
var user_zoom := 1.0
var user_enabled := true
## Optionale Begrenzung (Innenräume), damit die Kamera nicht hinter Wände dreht
var bounds: Variant = null
var _dragging := false
## Sicherheitsnetz: Kamera-Cues werden automatisch freigegeben, sobald keine Story-Sequenz mehr läuft.
## So ist die freie Kamera in jeder Szene einheitlich bedienbar, auch wenn ein Skript release() vergisst.
const AUTO_RELEASE_DELAY := 0.6
var _idle_t := 0.0


func add_shot(n: String, pos: Vector3, look: Vector3, fov: float = 50.0, zone: Variant = null, track: float = 0.25) -> void:
	shots[n] = {"pos": pos, "look": look, "fov": fov, "zone": zone, "track": track}
	if zone != null:
		zone_order.append(n)


func add_dynamic_shot(n: String, provider: Callable, fov: float = 40.0) -> void:
	shots[n] = {"pos": Vector3.ZERO, "look": Vector3.FORWARD, "fov": fov, "zone": null, "track": 0.0}
	dynamic_targets[n] = provider


func start(n: String) -> void:
	_current = n
	_blend = 1.0
	_apply_shot_now()


func cue(n: String, time: float = 1.2) -> void:
	if not shots.has(n):
		push_warning("Kamera-Cue fehlt: " + n)
		return
	if _cue == n:
		return
	_begin_blend(time)
	_cue = n


func cut(n: String) -> void:
	if not shots.has(n):
		return
	_cue = n
	_blend = 1.0
	_apply_shot_now()


func release(time: float = 1.4) -> void:
	if _cue == "":
		return
	_begin_blend(time)
	_cue = ""


func active_shot() -> String:
	return _cue if _cue != "" else _current


func _begin_blend(time: float) -> void:
	_from_xf = global_transform
	_from_fov = fov
	_blend = 0.0
	_blend_time = maxf(time, 0.01)


func _shot_target(n: String) -> Dictionary:
	var s: Dictionary = shots[n]
	var pos: Vector3 = s["pos"]
	var look: Vector3 = s["look"]
	if dynamic_targets.has(n):
		var d: Dictionary = dynamic_targets[n].call()
		pos = d["pos"]
		look = d["look"]
	elif player and float(s.get("track", 0.0)) > 0.0:
		var pp := player.global_position + Vector3.UP * 1.1
		look = look.lerp(pp, float(s["track"]))
	return {"pos": pos, "look": look, "fov": float(s["fov"])}


func _target_xf(n: String) -> Array:
	var st := _shot_target(n)
	if n == _current and _cue == "" and player:
		st = _apply_user_orbit(st)
	var xf := Transform3D(Basis(), st["pos"])
	var dir: Vector3 = st["look"] - st["pos"]
	if dir.length() > 0.001:
		xf = xf.looking_at(st["look"], Vector3.UP)
	return [xf, st["fov"]]


func _apply_shot_now() -> void:
	var n := active_shot()
	if n == "" or not shots.has(n):
		return
	var r := _target_xf(n)
	global_transform = r[0]
	fov = r[1]


func _process(delta: float) -> void:
	_t += delta
	# Zonenwahl
	if _cue == "" and player:
		var p := player.global_position
		var best := _current
		for n in zone_order:
			var z: AABB = shots[n]["zone"]
			if z.has_point(p + Vector3(0, 0.5, 0)):
				best = n
				break
		if best != _current:
			_begin_blend(1.6)
			_current = best
	_auto_release(delta)
	if _user_input_allowed():
		var ky := Input.get_axis("cam_left", "cam_right")
		var kp := Input.get_axis("cam_down", "cam_up")
		user_yaw = wrapf(user_yaw + ky * delta * 1.4, -PI, PI)
		user_pitch = clampf(user_pitch + kp * delta * 0.8, -0.35, 0.6)
	var n := active_shot()
	if n == "" or not shots.has(n):
		return
	var r := _target_xf(n)
	var target_xf: Transform3D = r[0]
	var target_fov: float = r[1]
	# Atmende Kamera
	var off := Vector3(sin(_t * 0.6) * breathe, sin(_t * 0.8 + 1.3) * breathe * 0.6, 0)
	target_xf.origin += target_xf.basis * off
	if _blend < 1.0:
		_blend = minf(1.0, _blend + delta / _blend_time)
		var e := _ease(_blend)
		global_transform = _from_xf.interpolate_with(target_xf, e)
		fov = lerpf(_from_fov, target_fov, e)
	else:
		# weiches Nachführen (Tracking-Shots)
		global_transform = global_transform.interpolate_with(target_xf, clampf(delta * 4.0, 0.0, 1.0))
		fov = lerpf(fov, target_fov, clampf(delta * 4.0, 0.0, 1.0))


func _apply_user_orbit(st: Dictionary) -> Dictionary:
	if is_zero_approx(user_yaw) and is_zero_approx(user_pitch) and is_equal_approx(user_zoom, 1.0):
		return st
	var pivot: Vector3 = player.global_position + Vector3.UP * 1.0
	var pos: Vector3 = st["pos"]
	var look: Vector3 = st["look"]
	var v := pos - pivot
	v = v.rotated(Vector3.UP, user_yaw)
	var right := Vector3.UP.cross(v).normalized()
	if right.length() > 0.01:
		var pv := v.rotated(right, -user_pitch)
		if absf(pv.normalized().y) < 0.95:
			v = pv
	v *= user_zoom
	var new_pos := pivot + v
	if pivot.distance_to(new_pos) < 1.2:
		new_pos = pivot + v.normalized() * 1.2
	new_pos.y = maxf(new_pos.y, 0.35)
	if bounds is AABB:
		var b: AABB = bounds
		new_pos = new_pos.clamp(b.position, b.end)
	var new_look := pivot + (look - pivot).rotated(Vector3.UP, user_yaw)
	new_look = new_look.lerp(pivot, clampf(absf(user_yaw) * 0.5 + absf(user_pitch), 0.0, 0.6))
	return {"pos": new_pos, "look": new_look, "fov": st["fov"]}


func _auto_release(delta: float) -> void:
	if _cue == "" or player == null:
		_idle_t = 0.0
		return
	if Story.is_busy() or UI.is_modal_open() or get_tree().paused:
		_idle_t = 0.0
		return
	_idle_t += delta
	if _idle_t >= AUTO_RELEASE_DELAY:
		_idle_t = 0.0
		release(1.2)


func reset_user_view() -> void:
	user_yaw = 0.0
	user_pitch = 0.0
	user_zoom = 1.0


func _user_input_allowed() -> bool:
	return user_enabled and _cue == "" and player != null and not get_tree().paused and not UI.is_modal_open() and not Story.is_busy()


func _unhandled_input(event: InputEvent) -> void:
	if not _user_input_allowed():
		_dragging = false
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging = mb.pressed
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			user_zoom = clampf(user_zoom - 0.08, 0.45, 1.5)
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			user_zoom = clampf(user_zoom + 0.08, 0.45, 1.5)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		user_yaw = wrapf(user_yaw - mm.relative.x * 0.006, -PI, PI)
		user_pitch = clampf(user_pitch + mm.relative.y * 0.004, -0.35, 0.6)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cam_reset"):
		reset_user_view()


func _ease(x: float) -> float:
	return x * x * (3.0 - 2.0 * x)

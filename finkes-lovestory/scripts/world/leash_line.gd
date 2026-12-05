class_name LeashLine
extends MeshInstance3D
## Locker durchhängende Leine zwischen Hand einer Figur und Halsband eines Hundes.
## Wird pro Frame als dünnes Band (ImmediateMesh) neu erzeugt. "slack" steuert das Durchhängen,
## "tangle" > 0 erzeugt eine sichtbare Schlaufe (Rätsel "Die lange Leine").

var holder: Actor
var dog: Actor
var color := Color("#c0392b")
var slack := 0.35
var tangle := 0.0
var tangle_anchor := Vector3.ZERO
var _im := ImmediateMesh.new()
const SEGMENTS := 18


static func attach(parent: Node, h: Actor, d: Actor, col: String = "#c0392b") -> LeashLine:
	var l := LeashLine.new()
	l.holder = h
	l.dog = d
	l.color = Color(col)
	l.mesh = l._im
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var m := StandardMaterial3D.new()
	m.albedo_color = l.color
	m.roughness = 0.7
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	l.material_override = m
	l.top_level = true
	parent.add_child(l)
	return l


func _hand_pos() -> Vector3:
	var r: Node = holder.rig
	if r and r.get("hand_l") and r.hand_l is Node3D:
		return (r.hand_l as Node3D).global_position
	return holder.global_position + Vector3(0, 0.9, 0)


func _collar_pos() -> Vector3:
	var r: Node = dog.rig
	if r and r.get("neck") and r.neck is Node3D:
		return (r.neck as Node3D).global_position
	return dog.global_position + Vector3(0, 0.45, 0)


func _process(_delta: float) -> void:
	if not is_instance_valid(holder) or not is_instance_valid(dog) or not holder.visible or not dog.visible:
		_im.clear_surfaces()
		return
	global_transform = Transform3D.IDENTITY
	var a := _hand_pos()
	var b := _collar_pos()
	var pts: Array = []
	var dist := a.distance_to(b)
	var sag := slack * clampf(1.6 - dist * 0.25, 0.15, 1.2)
	for i in SEGMENTS + 1:
		var tt := float(i) / SEGMENTS
		var p := a.lerp(b, tt)
		p.y -= sin(tt * PI) * sag
		if tangle > 0.0:
			# Schlaufe um einen Punkt (z. B. Baumstumpf / Bein)
			var w := sin(tt * PI)
			p = p.lerp(tangle_anchor + Vector3(cos(tt * TAU * 2.0) * 0.18, 0.12 + w * 0.05, sin(tt * TAU * 2.0) * 0.18), w * tangle)
		pts.append(p)
	var cam := get_viewport().get_camera_3d()
	var view := cam.global_position if cam else a + Vector3(0, 2, 2)
	_im.clear_surfaces()
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in pts.size():
		var p: Vector3 = pts[i]
		var dir: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side := dir.cross((view - p).normalized()).normalized() * 0.008
		_im.surface_set_normal((view - p).normalized())
		_im.surface_add_vertex(p - side)
		_im.surface_add_vertex(p + side)
	_im.surface_end()

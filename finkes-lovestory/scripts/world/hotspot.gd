class_name Hotspot
extends Area3D
## Interaktiver Bereich in der 3D-Welt. Texte & Logik kommen aus data/interactions/<szene>.json.

var hotspot_id := ""
var label := ""
var interact_point := Vector3.ZERO     # Weltposition, zu der die Figur läuft
var face_point := Vector3.ZERO
var highlight_meshes: Array = []
var visible_if: Variant = null
var marker: Node3D
var _hover := false
var _overlay: ShaderMaterial
var walk := true
var props: Array = []          # zugehörige Requisiten (werden mit dem Hotspot aus-/eingeblendet)
var hide_props := false

static var _rim_mat: ShaderMaterial


static func create(id: String, center: Vector3, size: Vector3, interact: Vector3, meshes: Array = []) -> Hotspot:
	var h := Hotspot.new()
	h.hotspot_id = id
	h.name = "HS_" + id
	h.collision_layer = Kit.LAYER_HOTSPOT
	h.collision_mask = 0
	h.monitoring = false
	h.monitorable = true
	h.input_ray_pickable = true
	h.position = center
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	h.add_child(cs)
	h.interact_point = interact
	h.face_point = center
	h.props = meshes
	for m in meshes:
		h._collect_geo(m)
	return h


func _collect_geo(n: Node) -> void:
	if n is GeometryInstance3D:
		highlight_meshes.append(n)
	for c in n.get_children():
		_collect_geo(c)


func _ready() -> void:
	if _rim_mat == null:
		_rim_mat = ShaderMaterial.new()
		_rim_mat.shader = load("res://shaders/hotspot_rim.gdshader")
	# Kleiner Marker (nur sichtbar bei "Hotspots anzeigen")
	marker = Node3D.new()
	add_child(marker)
	var q := Kit.sphere(marker, 0.06, Vector3.ZERO, Kit.mat("#ffd27a", 0.2, 0.0, {"emission": "#ffcc66", "emission_energy": 3.0, "unshaded": true}), Vector3.ONE, 12)
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	marker.visible = false


func set_hover(on: bool) -> void:
	if on == _hover:
		return
	_hover = on
	for m in highlight_meshes:
		if is_instance_valid(m) and m is GeometryInstance3D:
			(m as GeometryInstance3D).material_overlay = _rim_mat if on else null


func show_marker(on: bool) -> void:
	if marker:
		marker.visible = on and visible
		if on:
			var tw := create_tween().set_loops(3)
			tw.tween_property(marker, "scale", Vector3.ONE * 1.6, 0.35)
			tw.tween_property(marker, "scale", Vector3.ONE, 0.35)


func refresh() -> void:
	var vis := GameState.check(visible_if) if visible_if != null else true
	visible = vis
	input_ray_pickable = vis
	monitorable = vis
	set_deferred("collision_layer", Kit.LAYER_HOTSPOT if vis else 0)
	if hide_props:
		for p in props:
			if is_instance_valid(p):
				p.visible = vis
	if not vis:
		set_hover(false)

class_name DogRig
extends Node3D
## Stilisierter Hund (Smoky / Racker / Rocky): Trab-Gangart, Schwanzwedeln, Hecheln, Sitzen,
## Schnüffeln, Kopfneigung, Blickziel. Vorne = +Z.

var cfg: Dictionary = {}
var body: Node3D
var neck: Node3D
var head: Node3D
var jaw: Node3D
var tongue: Node3D
var tail: Array = []
var legs: Dictionary = {}   # name -> [upper, lower]
var ears: Array = []

var speed := 0.0
var phase := 0.0
var t := 0.0
var pose := "stand"   # stand, sit, lie, sniff
var excitement := 0.5
var panting := true
var look_target: Variant = null
var _yaw := 0.0
var _pitch := 0.0
var _bark_t := 0.0
var _tilt_t := 0.0
var _blend := {}

# Modellmodus (Labrador-GLB aus tools/blender/make_dog.py)
var model_mode := false
var _skel: Skeleton3D
var _model: Node3D
var _bi := {}          # Schlüssel -> Bone-Index
var _grest := {}       # Bone-Index -> globale Ruhe-Basis (Skelettraum)
var _tail_bones: Array = []
var _ear_bones: Array = []
var _jaw_shape := []   # [MeshInstance3D, Blend-Shape-Index] falls vorhanden
const MODEL_TOP := 0.72   # Kopfoberkante in Metern bei size = 1
const FOOT_DROP := 0.715  # Pfote unterhalb des Unterschenkel-Endes (Modelleinheiten)
const LOWER_LEN := 0.36   # Länge Unterschenkel vorn (Modelleinheiten)


func setup(config: Dictionary) -> void:
	cfg = config
	scale = Vector3.ONE * float(cfg.get("size", 1.0))
	var mp: String = str(cfg.get("model", ""))
	if mp != "" and ResourceLoader.exists(mp):
		_build_model(mp)
	else:
		_build()


func _build() -> void:
	var coat := Kit.mat(str(cfg.get("coat", "#b07a3e")), 0.85, 0.0, {"noise": true, "noise_seed": 13, "noise_freq": 0.9, "noise_dark": 0.82, "noise_scale": 5.0, "rim": true, "rim_amount": 0.35})
	var second := Kit.mat(str(cfg.get("secondary", "#d6a66a")), 0.85, 0.0, {"rim": true, "rim_amount": 0.35})
	var ear_m := Kit.mat(str(cfg.get("ear", cfg.get("coat", "#8a5a2b"))), 0.85)
	var paw_m := Kit.mat(str(cfg.get("paws", cfg.get("coat", "#b07a3e"))), 0.85)
	var dark := Kit.mat("#141210", 0.3)
	var collar := Kit.mat(str(cfg.get("collar", "#3a2a20")), 0.5)
	var pattern: String = str(cfg.get("pattern", "solid"))

	body = _node(self, "body", Vector3(0, 0.46, 0))
	# Rumpf als glatter Loft entlang +Z (Brust tiefer, Bauch aufgezogen)
	var torso := [[-0.34, 0.06, 0.06, -0.01], [-0.29, 0.115, 0.12, -0.005], [-0.17, 0.125, 0.125, -0.012], [-0.03, 0.112, 0.112, -0.02],
		[0.1, 0.125, 0.14, 0.0], [0.22, 0.132, 0.155, 0.012], [0.3, 0.115, 0.13, 0.0], [0.35, 0.06, 0.07, -0.01]]
	Kit.mi(body, MeshGen.loft(torso, 22), Vector3.ZERO, coat, Vector3(PI / 2, 0, 0))
	if pattern in ["black_white", "chest"]:
		# heller Latz an Brust und Bauch
		var bib := [[0.05, 0.07, 0.09, 0.07], [0.18, 0.09, 0.12, 0.05], [0.3, 0.075, 0.1, 0.04], [0.345, 0.04, 0.05, 0.02]]
		Kit.mi(body, MeshGen.loft(bib, 18), Vector3(0, -0.012, 0.006), second, Vector3(PI / 2, 0, 0))
	# Hals
	neck = _node(body, "neck", Vector3(0, 0.07, 0.26))
	Kit.mi(neck, MeshGen.loft([[-0.06, 0.09, 0.1], [0.06, 0.074, 0.082, -0.004], [0.17, 0.066, 0.072, -0.006]], 18, false, false), Vector3(0, 0.0, 0.02), coat, Vector3(-0.6, 0, 0))
	if pattern == "black_white":
		Kit.capsule(neck, 0.062, 0.19, Vector3(0, 0.04, 0.075), second, Vector3(-0.6, 0, 0), Vector3(1, 1, 0.8))
	Kit.torus(neck, 0.074, 0.09, Vector3(0, 0.07, 0.04), collar, Vector3(-0.95, 0, 0))
	Kit.sphere(neck, 0.018, Vector3(0, 0.0, 0.11), Kit.mat("#c9a646", 0.3, 0.8))
	head = _node(neck, "head", Vector3(0, 0.19, 0.08))
	# Animationsfilm-Proportionen: etwas größerer Kopf, große Augen
	head.scale = Vector3.ONE * 1.2
	# Schädel mit Stirnabsatz und Wangen
	var skull := MeshGen.blob("dog_skull", func(d: Vector3) -> Vector3:
		var p := Vector3(d.x * 0.092, d.y * 0.084, d.z * 0.1)
		p.x *= 1.0 + 0.12 * maxf(-d.y, 0.0) * maxf(d.z, 0.0)
		if d.y > 0.0:
			p.y *= 1.0 - 0.15 * maxf(d.z, 0.0)
		return p + Vector3(0, 0.02, 0), Callable(), 20, 28)
	Kit.mi(head, skull, Vector3.ZERO, coat)
	# Schnauze
	var muzzle := second if pattern != "solid" or cfg.get("light_muzzle", false) else coat
	Kit.mi(head, MeshGen.loft([[0.0, 0.058, 0.052, 0.006], [0.07, 0.05, 0.044, 0.01], [0.13, 0.04, 0.034, 0.008], [0.165, 0.03, 0.026, 0.006]], 18), Vector3(0, -0.012, 0.045), muzzle, Vector3(PI / 2, 0, 0))
	Kit.sphere(head, 0.022, Vector3(0, -0.004, 0.212), dark, Vector3(1.25, 0.85, 0.85), 14)
	if pattern == "black_white":
		Kit.box(head, Vector3(0.022, 0.012, 0.12), Vector3(0, 0.075, 0.04), second, Vector3(-0.35, 0, 0))
	jaw = _node(head, "jaw", Vector3(0, -0.055, 0.085))
	Kit.capsule(jaw, 0.032, 0.11, Vector3(0, 0, 0.04), muzzle, Vector3(PI / 2, 0, 0), Vector3(1.0, 0.6, 1))
	tongue = _node(jaw, "tongue", Vector3(0, 0.0, 0.07))
	Kit.capsule(tongue, 0.022, 0.08, Vector3(0, -0.02, 0.0), Kit.mat("#e07a86", 0.4), Vector3(PI / 2 + 0.9, 0, 0), Vector3(1.0, 1.0, 0.4))
	# Augen
	var eye_m := Kit.mat(Kit.col(str(cfg.get("eye", "#3a2416"))).darkened(0.35), 0.15)
	var iris_m := Kit.mat(Kit.col(str(cfg.get("eye", "#3a2416"))).lightened(0.25), 0.2)
	var shine := Kit.mat("#ffffff", 0.1, 0.0, {"unshaded": true})
	for sx: int in [1, -1]:
		var ec := Vector3(0.047 * sx, 0.044, 0.078)
		Kit.sphere(head, 0.022, ec, eye_m, Vector3(1, 1, 0.85), 18)
		Kit.sphere(head, 0.0155, ec + Vector3(0, 0, 0.0155), iris_m, Vector3(1, 1, 0.35), 18)
		Kit.sphere(head, 0.0095, ec + Vector3(0, 0, 0.0185), Kit.mat("#080605", 0.1), Vector3(1, 1, 0.3), 14)
		Kit.sphere(head, 0.0055, ec + Vector3(0.006 * sx, 0.007, 0.0205), shine, Vector3.ONE, 8)
		Kit.sphere(head, 0.0024, ec + Vector3(-0.005 * sx, -0.006, 0.02), shine, Vector3.ONE, 6)
		Kit.capsule(head, 0.008, 0.035, Vector3(0.048 * sx, 0.07, 0.078), ear_m if pattern == "solid" else coat, Vector3(0, 0, PI / 2 - 0.3 * sx))
	# Ohren
	var ear_type: String = str(cfg.get("ears", "floppy"))
	for sx: int in [1, -1]:
		var ep := _node(head, "ear", Vector3(0.068 * sx, 0.075, -0.01))
		if ear_type == "floppy":
			Kit.capsule(ep, 0.038, 0.13, Vector3(0.015 * sx, -0.05, 0), ear_m, Vector3(0, 0, 0.35 * sx), Vector3(1.0, 1.0, 0.35))
			ep.rotation = Vector3(0, 0, 0.25 * sx)
		else:
			Kit.capsule(ep, 0.033, 0.11, Vector3(0, 0.04, 0), ear_m, Vector3(0, 0, -0.25 * sx), Vector3(1.0, 1.0, 0.35))
			Kit.sphere(ep, 0.026, Vector3(0.025 * sx, 0.085, 0.012), ear_m, Vector3(1.0, 0.6, 0.4))
		ep.set_meta("side", sx)
		ears.append(ep)
	# Beine
	var leg_pos := {"fl": Vector3(0.085, -0.03, 0.2), "fr": Vector3(-0.085, -0.03, 0.2), "bl": Vector3(0.09, -0.02, -0.24), "br": Vector3(-0.09, -0.02, -0.24)}
	for k in leg_pos:
		var up := _node(body, k, leg_pos[k])
		var back: bool = k.begins_with("b")
		var ur := 0.056 if back else 0.046
		Kit.mi(up, MeshGen.loft([[-0.24, ur * 0.6, ur * 0.62], [-0.12, ur * 0.78, ur * 0.85], [0.02, ur, ur * 1.15]], 14), Vector3(0, 0, -0.012 if back else 0.0), coat)
		var lo := _node(up, k + "_lo", Vector3(0, -0.22, 0))
		var lower_m := coat
		if pattern == "black_white":
			lower_m = second
		Kit.mi(lo, MeshGen.loft([[-0.2, 0.03, 0.032], [-0.1, 0.033, 0.035], [0.02, 0.037, 0.039]], 12), Vector3.ZERO, lower_m)
		Kit.sphere(lo, 0.046, Vector3(0, -0.205, 0.024), paw_m, Vector3(1.0, 0.6, 1.25), 14)
		legs[k] = [up, lo]
	# Schwanz
	var tp := _node(body, "tail", Vector3(0, 0.08, -0.36))
	var parent := tp
	for i in 4:
		var seg := _node(parent, "seg", Vector3(0, 0.0, -0.07) if i > 0 else Vector3.ZERO)
		var tip := i == 3
		Kit.capsule(seg, 0.036 - i * 0.006, 0.11, Vector3(0, 0, -0.04), second if (tip and pattern != "solid") else coat, Vector3(PI / 2, 0, 0))
		tail.append(seg)
		parent = seg


func _node(parent: Node3D, n: String, pos: Vector3) -> Node3D:
	var nd := Node3D.new()
	nd.name = n
	nd.position = pos
	parent.add_child(nd)
	return nd


func bark() -> void:
	_bark_t = 0.35
	Audio.play_sfx("bark", -4.0, randf_range(0.95, 1.1) * float(cfg.get("bark_pitch", 1.0)))


func head_tilt() -> void:
	_tilt_t = 1.4


func _process(delta: float) -> void:
	if body == null and not model_mode:
		return
	t += delta
	var amt := clampf(speed / 1.6, 0.0, 1.8)
	phase += delta * TAU * (0.6 + speed * 0.95)
	var r := {}
	for k in ["body", "neck", "head", "jaw", "fl", "fr", "bl", "br", "fl_lo", "fr_lo", "bl_lo", "br_lo"]:
		r[k] = Vector3.ZERO
	var body_y := 0.46
	match pose:
		"sit":
			r["body"] = Vector3(-0.55, 0, 0)
			body_y = 0.36
			r["bl"] = Vector3(-0.9, 0, 0)
			r["br"] = Vector3(-0.9, 0, 0)
			r["bl_lo"] = Vector3(1.9, 0, 0)
			r["br_lo"] = Vector3(1.9, 0, 0)
			r["fl"] = Vector3(0.55, 0, 0)
			r["fr"] = Vector3(0.55, 0, 0)
			r["neck"] = Vector3(0.35, 0, 0)
		"lie":
			body_y = 0.17
			r["fl"] = Vector3(-1.45, 0, 0)
			r["fr"] = Vector3(-1.45, 0, 0)
			r["bl"] = Vector3(-1.2, 0, 0.3)
			r["br"] = Vector3(-1.2, 0, -0.3)
			r["bl_lo"] = Vector3(2.2, 0, 0)
			r["br_lo"] = Vector3(2.2, 0, 0)
			r["neck"] = Vector3(0.45, 0, 0)
		"sniff":
			r["neck"] = Vector3(0.9, 0, 0)
			r["head"] = Vector3(0.35, sin(t * 3.0) * 0.2, 0)
	if amt > 0.02 and pose == "stand":
		var s := sin(phase)
		var c := cos(phase)
		r["fl"] += Vector3(-s * 0.5 * amt, 0, 0)
		r["br"] += Vector3(-s * 0.45 * amt, 0, 0)
		r["fr"] += Vector3(s * 0.5 * amt, 0, 0)
		r["bl"] += Vector3(s * 0.45 * amt, 0, 0)
		r["fl_lo"] += Vector3(maxf(0.0, c) * 0.7 * amt, 0, 0)
		r["br_lo"] += Vector3(-maxf(0.0, c) * 0.5 * amt, 0, 0)
		r["fr_lo"] += Vector3(maxf(0.0, -c) * 0.7 * amt, 0, 0)
		r["bl_lo"] += Vector3(-maxf(0.0, -c) * 0.5 * amt, 0, 0)
		body_y += absf(sin(phase * 2.0)) * 0.015 * amt
		r["head"] += Vector3(sin(phase * 2.0) * 0.05 * amt, 0, 0)
	else:
		r["body"] += Vector3(sin(t * 2.2) * 0.008, 0, 0)
	# Blick
	var wy := 0.0
	var wp := 0.0
	if look_target != null and look_target is Vector3 and pose != "sniff":
		var local := global_transform.basis.inverse() * ((look_target as Vector3) - head.global_position)
		wy = clampf(atan2(local.x, local.z), -1.0, 1.0)
		wp = clampf(-atan2(local.y, Vector2(local.x, local.z).length()), -0.5, 0.5)
	_yaw = lerpf(_yaw, wy, clampf(delta * 4.0, 0.0, 1.0))
	_pitch = lerpf(_pitch, wp, clampf(delta * 4.0, 0.0, 1.0))
	r["neck"] += Vector3(_pitch * 0.4, _yaw * 0.5, 0)
	r["head"] += Vector3(_pitch * 0.5, _yaw * 0.5, 0)
	if _tilt_t > 0.0:
		_tilt_t -= delta
		r["head"] += Vector3(0, 0, sin(clampf(_tilt_t / 1.4, 0.0, 1.0) * PI) * 0.4)
	if model_mode:
		_apply_model(r, body_y, amt, delta)
		return
	# Bellen / Hecheln
	var jaw_open := 0.0
	if _bark_t > 0.0:
		_bark_t -= delta
		jaw_open = 0.5
		r["head"] += Vector3(-0.15, 0, 0)
	elif panting:
		jaw_open = 0.18 + absf(sin(t * 9.0)) * 0.08
	r["jaw"] = Vector3(jaw_open, 0, 0)
	tongue.visible = panting or _bark_t > 0.0
	var k := clampf(delta * 9.0, 0.0, 1.0)
	_rot(body, "body", r["body"], k)
	_rot(neck, "neck", r["neck"] + Vector3(-0.0, 0, 0), k)
	_rot(head, "head", r["head"], k)
	_rot(jaw, "jaw", r["jaw"], k)
	for leg in ["fl", "fr", "bl", "br"]:
		_rot(legs[leg][0], leg, r[leg], k)
		_rot(legs[leg][1], leg + "_lo", r[leg + "_lo"], k)
	body.position.y = lerpf(body.position.y, body_y, clampf(delta * 6.0, 0.0, 1.0))
	# Schwanz wedelt abhängig von Aufregung
	var wag_speed := 6.0 + excitement * 12.0
	var wag_amp := 0.15 + excitement * 0.55
	for i in tail.size():
		var seg: Node3D = tail[i]
		var base_up := 0.65 if i == 0 else 0.18
		if pose == "lie":
			base_up = -0.2 if i == 0 else 0.05
		seg.rotation = Vector3(base_up - (0.1 if pose == "sit" else 0.0), sin(t * wag_speed - i * 0.6) * wag_amp * (0.5 + i * 0.25), 0)
	for ep in ears:
		var sx: int = ep.get_meta("side")
		ep.rotation.x = sin(t * 7.0 + sx) * 0.05 * (1.0 + amt)


func _rot(n: Node3D, key: String, v: Vector3, k: float) -> void:
	var cur: Vector3 = _blend.get(key, v)
	cur = cur.lerp(v, k)
	_blend[key] = cur
	n.rotation = cur


# --- Modellmodus -------------------------------------------------------------
# Die Posen oben (r[...]) sind Euler-Winkel im Skelettraum des Hundes (vorne = +Z, seitlich = X).
# Sie werden je Knochen in dessen lokales System umgerechnet und auf die Ruhepose aufgesetzt.

const BONES := {"body": "Back", "torso": "Torso2", "neck": "Neck1", "neck2": "Neck2", "head": "Neck3", "jaw": "Neck3.001",
	"fl": "FrontUpperLeg.L", "fr": "FrontUpperLeg.R", "fl_lo": "FrontLowerLeg.L", "fr_lo": "FrontLowerLeg.R",
	"bl": "BackLeg.L", "br": "BackLeg.R", "bl_lo": "BackUpperLeg.L", "br_lo": "BackUpperLeg.R",
	"bl_ft": "BackLowerLeg.L", "br_ft": "BackLowerLeg.R"}


func _find_bone(prefix: String) -> int:
	for i in _skel.get_bone_count():
		var n := _skel.get_bone_name(i)
		if n == prefix or (n.begins_with(prefix + "_") and n.substr(prefix.length() + 1).is_valid_int()):
			return i
	return -1


func _build_model(path: String) -> void:
	model_mode = true
	_model = (load(path) as PackedScene).instantiate()
	_model.name = "Model"
	add_child(_model)
	_skel = _model.find_children("*", "Skeleton3D", true, false)[0]
	var top := 2.76
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if m.mesh and m.get_blend_shape_count() > 0 and str(m.name) == "mesh_0":
			top = m.get_aabb().end.y
	_model.scale = Vector3.ONE * (MODEL_TOP / top)
	for k in BONES:
		var i := _find_bone(BONES[k])
		if i >= 0:
			_bi[k] = i
			_grest[i] = _skel.get_bone_global_rest(i).basis.orthonormalized()
	for n in 6:
		var i := _find_bone("Tail%d" % (n + 1))
		if i >= 0:
			_tail_bones.append(i)
			_grest[i] = _skel.get_bone_global_rest(i).basis.orthonormalized()
	for side in ["L", "R"]:
		var i := _find_bone("Ear1." + side)
		if i >= 0:
			_ear_bones.append([i, 1 if side == "L" else -1])
			_grest[i] = _skel.get_bone_global_rest(i).basis.orthonormalized()
	# Blickanker am Kopf, ausgerichtet wie der Hund
	var ba := BoneAttachment3D.new()
	ba.bone_name = _skel.get_bone_name(_bi.get("head", 0))
	_skel.add_child(ba)
	head = Node3D.new()
	head.name = "head_anchor"
	ba.add_child(head)
	head.basis = _skel.get_bone_global_rest(_bi.get("head", 0)).basis.orthonormalized().inverse()


func _pose_bone(key_or_idx: Variant, euler: Vector3) -> void:
	var i: int = _bi.get(key_or_idx, -1) if key_or_idx is String else int(key_or_idx)
	if i < 0:
		return
	var g: Basis = _grest[i]
	var d := Basis.from_euler(euler)
	var local := g.inverse() * d * g
	_skel.set_bone_pose_rotation(i, (_skel.get_bone_rest(i).basis.orthonormalized() * local).get_rotation_quaternion())


func _apply_model(r: Dictionary, body_y: float, amt: float, delta: float) -> void:
	var k := clampf(delta * 9.0, 0.0, 1.0)
	r["bl_ft"] = -r["bl_lo"] * 0.35
	r["br_ft"] = -r["br_lo"] * 0.35
	# Sitzen/Liegen: Beinknochen auf feste Richtungen in der Seitenansicht stellen
	# (Winkel in Grad, 0 = nach vorn, -90 = senkrecht nach unten), unabhängig von der Ruhepose des Modells
	var legs_target := {}
	match pose:
		"sit":
			r["body"] = Vector3(-0.85, 0, 0)
			legs_target = {"f": [-94.0, -86.0], "b": [-10.0, -165.0, -3.0]}
		"lie":
			legs_target = {"f": [-4.0, -2.0], "b": [-28.0, -172.0, -4.0]}
	if not legs_target.is_empty():
		var tilt_t: float = r["body"].x
		for sx in ["l", "r"]:
			var acc := tilt_t
			var spread := 0.0 if pose == "sit" else (0.2 if sx == "l" else -0.2)
			var keys := ["f" + sx, "f" + sx + "_lo"]
			for i in keys.size():
				var th := _rest_angle(keys[i]) - deg_to_rad(legs_target["f"][i]) - acc
				acc += th
				r[keys[i]] = Vector3(th + (tilt_t if i == 0 else 0.0), 0, 0)
			acc = tilt_t
			keys = ["b" + sx, "b" + sx + "_lo", "b" + sx + "_ft"]
			for i in keys.size():
				var th := _rest_angle(keys[i]) - deg_to_rad(legs_target["b"][i]) - acc
				acc += th
				r[keys[i]] = Vector3(th + (tilt_t if i == 0 else 0.0), 0, spread if i == 0 else 0.0)
	var e := {}
	for key in r:
		var cur: Vector3 = _blend.get("m_" + key, r[key])
		cur = cur.lerp(r[key], k)
		_blend["m_" + key] = cur
		e[key] = cur
	# Rumpf: Neigung um die Hüfte; Beine gleichen die Neigung aus, damit sie senkrecht bleiben
	var tilt: Vector3 = e["body"]
	_pose_bone("body", tilt)
	var front_comp := Vector3(-tilt.x, 0, 0)
	_pose_bone("fl", e["fl"] + front_comp)
	_pose_bone("fr", e["fr"] + front_comp)
	_pose_bone("fl_lo", e["fl_lo"])
	_pose_bone("fr_lo", e["fr_lo"])
	_pose_bone("bl", e["bl"] + front_comp)
	_pose_bone("br", e["br"] + front_comp)
	_pose_bone("bl_lo", e["bl_lo"] * (1.0 if pose in ["sit", "lie"] else 0.8))
	_pose_bone("br_lo", e["br_lo"] * (1.0 if pose in ["sit", "lie"] else 0.8))
	_pose_bone("bl_ft", e["bl_ft"])
	_pose_bone("br_ft", e["br_ft"])
	_pose_bone("neck", e["neck"] * 0.5)
	_pose_bone("neck2", e["neck"] * 0.5)
	_pose_bone("head", e["head"])
	# Bellen / Hecheln (Unterkiefer)
	var jaw_open := 0.0
	if _bark_t > 0.0:
		_bark_t -= delta
		jaw_open = 0.35
	elif panting:
		jaw_open = 0.08 + absf(sin(t * 9.0)) * 0.06
	var jc: float = lerpf(float(_blend.get("m_jawopen", 0.0)), jaw_open, k)
	_blend["m_jawopen"] = jc
	_pose_bone("jaw", Vector3(jc, 0, 0))
	# Schwanz
	var wag_speed := 6.0 + excitement * 12.0
	var wag_amp := 0.1 + excitement * 0.35
	for n in _tail_bones.size():
		var up := 0.25 if n == 0 else 0.04
		if pose == "lie":
			up = -0.35 if n == 0 else 0.0
		elif pose == "sit":
			up = -0.5 if n == 0 else 0.05
		_pose_bone(_tail_bones[n], Vector3(up, sin(t * wag_speed - n * 0.6) * wag_amp * (0.4 + n * 0.15), 0))
	for eb in _ear_bones:
		_pose_bone(eb[0], Vector3(sin(t * 7.0 + eb[1]) * 0.05 * (1.0 + amt), 0, 0))
	# Höhe: Vorderpfoten bleiben am Boden (Sitzen/Liegen senkt die Hüfte automatisch ab)
	var drop := 0.0
	if _bi.has("fl_lo") and pose != "lie":
		var lo := INF
		for key in ["fl_lo", "fr_lo"]:
			var gp := _skel.get_bone_global_pose(_bi[key])
			lo = minf(lo, (gp.origin + gp.basis.y.normalized() * LOWER_LEN).y - FOOT_DROP)
		drop = -lo
	elif pose == "lie":
		drop = -1.05
	var bob := (body_y - 0.46) if pose == "stand" else 0.0
	var sk_y: float = drop + bob / maxf(_model.scale.y, 0.001)
	_skel.position.y = lerpf(_skel.position.y, sk_y, clampf(delta * 10.0, 0.0, 1.0))


## Ruhewinkel eines Knochens in der Seitenansicht (Grad-Konvention wie oben, in Radiant)
func _rest_angle(key: String) -> float:
	var i: int = _bi.get(key, -1)
	if i < 0:
		return 0.0
	var d: Vector3 = _skel.get_bone_global_rest(i).basis.y
	return atan2(d.y, d.z)

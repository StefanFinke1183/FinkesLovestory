class_name CharacterRig
extends Node3D
## Prozedural aufgebaute, stilisierte Menschfigur (Animationsfilm-Look) mit:
## Gehzyklus, Atmung, Blickkontakt (Kopf + Augen), Blinzeln, Mimik (Brauen, Mund, Wangenröte),
## Sprechanimation und Gesten. Vorne = +Z. Ursprung = zwischen den Füßen.

var cfg: Dictionary = {}
var outfit: Dictionary = {}

# Knochen
var hips: Node3D
var spine: Node3D
var neck: Node3D
var head: Node3D
var sh_l: Node3D
var sh_r: Node3D
var el_l: Node3D
var el_r: Node3D
var hand_r: Node3D
var hand_l: Node3D
var hip_l: Node3D
var hip_r: Node3D
var kn_l: Node3D
var kn_r: Node3D
var eye_l: Node3D
var eye_r: Node3D
var brow_l: Node3D
var brow_r: Node3D
var mouth_c: Node3D
var corner_l: Node3D
var corner_r: Node3D
var mouth_open_mesh: Node3D
var lower_lip: Node3D
var blush_l: MeshInstance3D
var blush_r: MeshInstance3D
var blush_mat: StandardMaterial3D
var sunglasses: Node3D
var phone_prop: Node3D
var held_prop: Node3D

var hip_height := 0.95
var female := false

# Animationszustand
var speed := 0.0
var phase := 0.0
var t := 0.0
var pose := "stand"
var idle_style := "relaxed"
var talking := false
var look_target: Variant = null
var holding_phone := false
var painting := false
var gesture := ""
var gesture_t := 0.0
var gesture_len := 1.0
var _gesture_cb: Callable
var _gesture_cb_done := false

var face := {"brow_raise": 0.0, "brow_angle": 0.0, "smile": 0.15, "open": 0.0, "squint": 0.0, "blush": 0.0, "tilt": 0.0, "eyes_down": 0.0}
var face_target := face.duplicate()
var _blink_timer := 2.0
var _blink := 0.0
var _look_yaw := 0.0
var _look_pitch := 0.0
var _talk_phase := 0.0
var _pose_blend := {}  # Knochen -> aktuelle Rotation (geglättet)

const EMOTIONS := {
	"neutral": {"brow_raise": 0.0, "brow_angle": 0.0, "smile": 0.15, "open": 0.0, "squint": 0.0, "blush": 0.0, "tilt": 0.0, "eyes_down": 0.0},
	"happy": {"brow_raise": 0.25, "brow_angle": 0.0, "smile": 0.75, "open": 0.05, "squint": 0.2, "blush": 0.1, "tilt": 0.04, "eyes_down": 0.0},
	"smile": {"brow_raise": 0.1, "brow_angle": 0.0, "smile": 0.5, "open": 0.0, "squint": 0.12, "blush": 0.05, "tilt": 0.03, "eyes_down": 0.0},
	"laugh": {"brow_raise": 0.35, "brow_angle": 0.0, "smile": 1.0, "open": 0.55, "squint": 0.55, "blush": 0.2, "tilt": -0.06, "eyes_down": 0.0},
	"shy": {"brow_raise": 0.15, "brow_angle": 0.35, "smile": 0.45, "open": 0.0, "squint": 0.15, "blush": 0.65, "tilt": 0.12, "eyes_down": 0.6},
	"nervous": {"brow_raise": 0.2, "brow_angle": 0.55, "smile": 0.1, "open": 0.05, "squint": 0.0, "blush": 0.3, "tilt": -0.04, "eyes_down": 0.3},
	"surprised": {"brow_raise": 1.0, "brow_angle": 0.1, "smile": 0.0, "open": 0.5, "squint": -0.15, "blush": 0.0, "tilt": 0.0, "eyes_down": 0.0},
	"thinking": {"brow_raise": 0.1, "brow_angle": -0.35, "smile": 0.0, "open": 0.0, "squint": 0.2, "blush": 0.0, "tilt": 0.1, "eyes_down": -0.4},
	"tender": {"brow_raise": 0.15, "brow_angle": 0.25, "smile": 0.6, "open": 0.0, "squint": 0.3, "blush": 0.45, "tilt": 0.08, "eyes_down": 0.1},
	"relieved": {"brow_raise": 0.2, "brow_angle": 0.4, "smile": 0.8, "open": 0.1, "squint": 0.35, "blush": 0.35, "tilt": -0.08, "eyes_down": 0.0},
	"amused": {"brow_raise": 0.3, "brow_angle": -0.1, "smile": 0.6, "open": 0.0, "squint": 0.25, "blush": 0.05, "tilt": 0.1, "eyes_down": 0.0},
	"determined": {"brow_raise": 0.0, "brow_angle": -0.45, "smile": 0.2, "open": 0.0, "squint": 0.15, "blush": 0.0, "tilt": 0.0, "eyes_down": 0.0},
	"sad": {"brow_raise": 0.1, "brow_angle": 0.7, "smile": -0.35, "open": 0.0, "squint": 0.0, "blush": 0.0, "tilt": 0.05, "eyes_down": 0.4},
	"love": {"brow_raise": 0.3, "brow_angle": 0.3, "smile": 0.9, "open": 0.1, "squint": 0.4, "blush": 0.7, "tilt": 0.1, "eyes_down": 0.0},
}

const GESTURE_LEN := {"wave": 1.8, "nod": 0.9, "shake": 1.0, "shrug": 1.3, "laugh": 1.6, "scratch_head": 1.8,
	"point": 1.6, "hug": 2.6, "remove_sunglasses": 1.6, "startle": 0.6, "sigh": 1.8, "pet": 2.2, "give": 1.4,
	"lean_in": 1.6, "type": 2.4, "stretch": 2.2}


func setup(config: Dictionary, outfit_name: String) -> void:
	cfg = config
	outfit = cfg.get("outfits", {}).get(outfit_name, {})
	if outfit.is_empty():
		var outs: Dictionary = cfg.get("outfits", {})
		if not outs.is_empty():
			outfit = outs.values()[0]
	female = str(cfg.get("build", "male")) == "female"
	idle_style = str(cfg.get("idle_style", "relaxed"))
	var s := float(cfg.get("height", 1.8)) / 1.8
	_proc_scale = s
	# Bevorzugt: in Blender erzeugtes Modell (MPFB, siehe tools/blender/make_character.py)
	var models: Dictionary = cfg.get("models", {})
	var model_path := str(models.get(outfit_name, models.values()[0] if not models.is_empty() else ""))
	if model_path != "" and ResourceLoader.exists(model_path):
		_build_model(model_path)
		return
	scale = Vector3.ONE * s
	_build()


# ---------- Modell-Modus (Skelett aus GLB) ----------

var model_mode := false
var _skel: Skeleton3D
var _proc_scale := 1.0
var _model_scale := 1.0
var _pelvis := -1
var _pelvis_rest := Vector3.ZERO
var _root_basis_inv := Basis()
var _gv: Array[Basis] = []          # "virtuelle" Ruhe-Orientierung je Knochen (Arme hängend)
var _bone_key: Dictionary = {}       # Knochenindex -> Schlüssel der Posen-Rotation
var _face_meshes: Array = []         # [MeshInstance3D, {shape_name: index}]

const BONE_MAP := {"pelvis": "hips", "spine_01": "spine", "spine_02": "spine", "spine_03": "spine", "neck_01": "neck", "head": "head",
	"upperarm_l": "sh_l", "upperarm_r": "sh_r", "lowerarm_l": "el_l", "lowerarm_r": "el_r",
	"thigh_l": "hip_l", "thigh_r": "hip_r", "calf_l": "kn_l", "calf_r": "kn_r"}
const SPLIT_KEYS := {"spine": 3.0}
const FACE_SHAPES := ["blink_l", "blink_r", "squint_l", "squint_r", "brow_up_l", "brow_up_r", "brow_inner_l", "brow_inner_r",
	"brow_down_l", "brow_down_r", "smile", "frown", "mouth_open"]


func _build_model(path: String) -> void:
	model_mode = true
	var inst: Node3D = (load(path) as PackedScene).instantiate()
	inst.name = "Model"
	add_child(inst)
	_skel = inst.find_children("*", "Skeleton3D", true, false)[0]
	# Größe aus der Konfiguration (Körper-Mesh ohne Haare)
	var top := 0.0
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if str(m.name).ends_with("_body"):
			top = m.get_aabb().end.y
		var idx := {}
		for sname in FACE_SHAPES:
			var bi := m.find_blend_shape_by_name(sname)
			if bi >= 0:
				idx[sname] = bi
		if not idx.is_empty():
			_face_meshes.append([m, idx])
	if top <= 0.0:
		top = 1.8
	_model_scale = float(cfg.get("height", 1.8)) / top
	scale = Vector3.ONE * _model_scale
	_compute_virtual_rest()
	_pelvis = _skel.find_bone("pelvis")
	_pelvis_rest = _skel.get_bone_rest(_pelvis).origin
	var rp := _skel.get_bone_parent(_pelvis)
	if rp >= 0:
		_root_basis_inv = _skel.get_bone_global_rest(rp).basis.orthonormalized().inverse()
	# Ankerpunkte (ausgerichtet wie die Figur, damit Requisiten/Blick wie beim prozeduralen Rig funktionieren)
	head = _aligned_attachment("head")
	hand_r = _aligned_attachment("hand_r")
	hand_l = _aligned_attachment("hand_l")
	phone_prop = _node(hand_r, "phone", Vector3(0.0, -0.08, 0.03))
	Kit.box(phone_prop, Vector3(0.072, 0.145, 0.009), Vector3.ZERO, Kit.mat("#1b1d22", 0.25, 0.3))
	Kit.box(phone_prop, Vector3(0.064, 0.13, 0.002), Vector3(0, 0, 0.0052), Kit.mat("#cfe9de", 0.2, 0.0, {"emission": "#cfe9de", "emission_energy": 0.8}))
	phone_prop.rotation = Vector3(-0.4, 0, 0)
	phone_prop.visible = false
	held_prop = _node(hand_r, "held", Vector3(0, -0.09, 0.03))
	# Sonnenbrille vor den Augen (Augen-Mesh als Bezug)
	sunglasses = _node(head, "sunglasses", Vector3.ZERO)
	for mi in inst.find_children("*high-poly*", "MeshInstance3D", true, false):
		var ab: AABB = (mi as MeshInstance3D).get_aabb()
		var head_origin := _skel.get_bone_global_rest(_skel.find_bone("head")).origin
		var c := ab.get_center() - head_origin
		var z := ab.end.z - head_origin.z + 0.012
		var dark := Kit.mat("#16181a", 0.15, 0.4, {"transparent": true, "alpha": 0.9})
		var frame := Kit.mat("#101012", 0.3, 0.3)
		for sx: int in [1, -1]:
			var lx := c.x + sx * ab.size.x * 0.27
			Kit.box(sunglasses, Vector3(0.05, 0.034, 0.004), Vector3(lx, c.y, z), dark)
			Kit.box(sunglasses, Vector3(0.054, 0.005, 0.006), Vector3(lx, c.y + 0.018, z), frame)
			var arm := Kit.box(sunglasses, Vector3(0.004, 0.005, 0.11), Vector3(c.x + sx * (ab.size.x * 0.5 + 0.02), c.y + 0.012, z - 0.055), frame)
			arm.rotation.y = sx * 0.12
		Kit.box(sunglasses, Vector3(0.02, 0.005, 0.005), Vector3(c.x, c.y + 0.01, z), frame)
		break
	sunglasses.visible = false
	hip_height = 0.95


func _aligned_attachment(bone: String) -> Node3D:
	var bi := _skel.find_bone(bone)
	var ba := BoneAttachment3D.new()
	ba.bone_name = bone
	_skel.add_child(ba)
	var al := Node3D.new()
	al.name = "aligned_" + bone
	al.transform = Transform3D(_gv[bi].inverse(), Vector3.ZERO)
	ba.add_child(al)
	return al


func _compute_virtual_rest() -> void:
	var n := _skel.get_bone_count()
	_gv.resize(n)
	var corr: Array[Basis] = []
	corr.resize(n)
	var order := _bone_order()
	for i in order:
		var p := _skel.get_bone_parent(i)
		var c: Basis = corr[p] if p >= 0 else Basis()
		var bname := _skel.get_bone_name(i)
		if bname in ["upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r"]:
			# Arme in der Ruhehaltung gerade nach unten (MPFB-Grundpose ist eine A-Pose)
			var child := -1
			for k in n:
				if _skel.get_bone_parent(k) == i:
					child = k
					break
			if child >= 0:
				var dir := c * (_skel.get_bone_global_rest(child).origin - _skel.get_bone_global_rest(i).origin).normalized()
				c = Basis(Quaternion(dir, Vector3.DOWN)) * c
		corr[i] = c
		_gv[i] = c * _skel.get_bone_global_rest(i).basis.orthonormalized()
		var key: String = BONE_MAP.get(bname, "")
		if key != "":
			_bone_key[i] = key


func _bone_order() -> Array:
	var out := []
	var todo := []
	for i in _skel.get_bone_count():
		if _skel.get_bone_parent(i) < 0:
			todo.append(i)
	while not todo.is_empty():
		var b: int = todo.pop_front()
		out.append(b)
		for k in _skel.get_bone_count():
			if _skel.get_bone_parent(k) == b:
				todo.append(k)
	return out


func _apply_model(r: Dictionary, hip_y: float, delta: float) -> void:
	var k := clampf(delta * 10.0, 0.0, 1.0)
	var rot := {}
	for key in r:
		var cur: Vector3 = _pose_blend.get(key, r[key])
		cur = cur.lerp(r[key], k)
		_pose_blend[key] = cur
		rot[key] = Basis.from_euler(cur / float(SPLIT_KEYS.get(key, 1.0)))
	for i in _skel.get_bone_count():
		var p := _skel.get_bone_parent(i)
		var rb: Basis = rot.get(_bone_key.get(i, ""), Basis())
		var parent_gv: Basis = _gv[p] if p >= 0 else Basis()
		var local := parent_gv.inverse() * rb * _gv[i]
		_skel.set_bone_pose_rotation(i, local.get_rotation_quaternion())
	# Hüfthöhe (z. B. Sitzen) – Werte stammen aus dem prozeduralen Maßstab
	var cur_y: float = _pose_blend.get("_hip_y", hip_y)
	cur_y = lerpf(cur_y, hip_y, clampf(delta * 8.0, 0.0, 1.0))
	_pose_blend["_hip_y"] = cur_y
	var dy := (cur_y - hip_height) * _proc_scale / _model_scale
	_skel.set_bone_pose_position(_pelvis, _pelvis_rest + _root_basis_inv * Vector3(0, dy, 0))


func _update_face_model(delta: float) -> void:
	var k := clampf(delta * 6.0, 0.0, 1.0)
	for key in face:
		face[key] = lerpf(float(face[key]), float(face_target.get(key, 0.0)), k)
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink = 1.0
		_blink_timer = randf_range(2.2, 5.0)
	_blink = maxf(0.0, _blink - delta * 9.0)
	var sq := clampf(float(face["squint"]), 0.0, 1.0)
	var blink := clampf(sin(_blink * PI) + sq * 0.25, 0.0, 1.0)
	var br := clampf(float(face["brow_raise"]), 0.0, 1.0)
	var ba := float(face["brow_angle"])
	var sm := float(face["smile"])
	var op := float(face["open"])
	if talking:
		op += (0.35 + 0.3 * sin(_talk_phase * 1.7)) * absf(sin(_talk_phase))
	var vals := {
		"blink_l": blink, "blink_r": blink, "squint_l": sq * 0.7, "squint_r": sq * 0.7,
		"brow_up_l": br, "brow_up_r": br,
		"brow_inner_l": clampf(ba, 0.0, 1.0), "brow_inner_r": clampf(ba, 0.0, 1.0),
		"brow_down_l": clampf(-ba, 0.0, 1.0), "brow_down_r": clampf(-ba, 0.0, 1.0),
		"smile": clampf(sm, 0.0, 1.0) * 0.8, "frown": clampf(-sm, 0.0, 1.0),
		"mouth_open": clampf(op, 0.0, 1.0) * 0.6,
	}
	for entry in _face_meshes:
		var m: MeshInstance3D = entry[0]
		var idx: Dictionary = entry[1]
		for sname in idx:
			m.set_blend_shape_value(idx[sname], vals.get(sname, 0.0))


static var _hair_mats: Dictionary = {}


## Haar mit Strähnen: Rauschtextur quer zur Wuchsrichtung stark gestaucht (UV der Kugel: u rundherum, v von unten nach oben)
static func _hair_material(c: String) -> StandardMaterial3D:
	if _hair_mats.has(c):
		return _hair_mats[c]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c)
	m.roughness = 0.42
	# breite Strähnenbündel statt feiner Einzelhaare (Animationsfilm-Look)
	m.albedo_texture = Kit.noise_texture(23, 0.035, 0.8)
	m.normal_enabled = true
	m.normal_texture = Kit.noise_texture(29, 0.035, 0.5, true)
	m.normal_scale = 0.3
	m.uv1_scale = Vector3(9, 1.0, 1)
	m.subsurf_scatter_enabled = true
	m.subsurf_scatter_strength = 0.2
	m.rim_enabled = true
	m.rim = 0.3
	m.rim_tint = 0.6
	_hair_mats[c] = m
	return m


func _m(key: String, fallback: String, rough: float = 0.8, extra: Dictionary = {}) -> StandardMaterial3D:
	var c: String = str(outfit.get(key, cfg.get(key, fallback)))
	return Kit.mat(c, rough, 0.0, extra)


func _build() -> void:
	for c in get_children():
		c.queue_free()
	var skin := Kit.mat(str(cfg.get("skin", "#e9bb9b")), 0.55, 0.0, {"sss": true, "sss_strength": 0.55, "rim": true, "rim_amount": 0.18})
	var hair := _hair_material(str(cfg.get("hair", "#8a5d36")))
	var hair_light := Kit.mat(str(cfg.get("hair_light", cfg.get("hair", "#8a5d36"))), 0.55, 0.0, {"rim": true, "rim_amount": 0.3})
	var top_style: String = str(outfit.get("top_style", "tshirt"))
	var top := _m("top", "#7a7a80", 0.85, {"noise": true, "noise_seed": 3, "noise_freq": 0.6, "noise_dark": 0.9, "noise_scale": 4.0, "normal_noise": true, "normal_scale": 0.18, "local_tri": true})
	var jacket := _m("jacket", "#2a2a2e", 0.42, {"clearcoat": false, "rim": true, "rim_amount": 0.15, "noise": true, "noise_seed": 8, "noise_freq": 0.25, "noise_dark": 0.86, "noise_scale": 3.0, "normal_noise": true, "normal_scale": 0.12, "local_tri": true})
	var pants := _m("pants", "#3b5a85", 0.9, {"noise": true, "noise_seed": 5, "noise_freq": 0.8, "noise_dark": 0.8, "noise_scale": 5.0, "normal_noise": true, "normal_scale": 0.25, "local_tri": true})
	var shoes := _m("shoes", "#6b4428", 0.6)
	var dark := Kit.mat("#141414", 0.4)
	var lip := Kit.mat(str(cfg.get("lip", "#b86e64")), 0.5)

	var sw := 0.152 if female else 0.19      # Schulterbreite (halb)
	var hw := 0.095 if female else 0.09     # Hüftgelenk-Abstand
	hip_height = 0.95
	var open_jacket := top_style == "jacket_open"
	var long_sleeves: bool = open_jacket or outfit.get("long_sleeves", false)

	hips = _node(self, "hips", Vector3(0, hip_height, 0))
	# Becken (Jeans) – glatter Loft
	var pel := [[-0.13, 0.12, 0.085], [-0.07, 0.15 if female else 0.14, 0.1], [0.0, 0.158 if female else 0.145, 0.1], [0.07, 0.14 if female else 0.138, 0.095]]
	Kit.mi(hips, MeshGen.loft(pel, 24, true, false), Vector3.ZERO, pants)
	# Gürtel
	Kit.mi(hips, MeshGen.loft([[0.045, 0.148 if female else 0.142, 0.1], [0.075, 0.143 if female else 0.14, 0.097]], 24, false, false), Vector3.ZERO, Kit.mat("#3a2a1e", 0.5))
	spine = _node(hips, "spine", Vector3(0, 0.04, 0))
	# Oberkörper (Shirt) – Taille, Brust, Schultern
	var torso: Array
	if female:
		torso = [[0.0, 0.135, 0.092], [0.1, 0.118, 0.085], [0.2, 0.122, 0.088], [0.3, 0.14, 0.1, 0.012], [0.37, 0.148, 0.104, 0.014],
			[0.44, 0.148, 0.094, 0.006], [0.5, 0.15, 0.085], [0.54, 0.138, 0.075], [0.572, 0.088, 0.056], [0.59, 0.055, 0.048]]
	else:
		torso = [[0.0, 0.14, 0.095], [0.1, 0.142, 0.096], [0.22, 0.155, 0.1], [0.34, 0.175, 0.108, 0.006], [0.44, 0.188, 0.106, 0.004],
			[0.5, 0.19, 0.098], [0.545, 0.172, 0.088], [0.575, 0.1, 0.066], [0.592, 0.066, 0.056]]
	for r in torso:
		r[1] = float(r[1]) * 1.02
		r[2] = float(r[2]) * 1.08
	Kit.mi(spine, MeshGen.loft(torso, 28, false, true), Vector3.ZERO, top)
	if open_jacket:
		# Offene Jacke: etwas größerer Loft mit Öffnung vorne, länger als das Shirt
		var jk: Array = []
		jk.append([-0.12, torso[0][1] * 1.1 + 0.012, torso[0][2] * 1.12 + 0.01])
		for r in torso:
			var zo: float = r[3] if r.size() > 3 else 0.0
			jk.append([r[0], float(r[1]) * 1.07 + 0.008, float(r[2]) * 1.1 + 0.008, zo])
		var jmat := jacket.duplicate() as StandardMaterial3D
		jmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		Kit.mi(spine, MeshGen.loft(jk, 28, false, false, 0.42), Vector3.ZERO, jmat)
		# Kragen
		Kit.mi(spine, MeshGen.loft([[0.545, 0.135, 0.09, -0.01], [0.6, 0.085, 0.07, -0.012]], 24, false, false, 0.9), Vector3.ZERO, jmat)
		# Umgelegter Hemdkragen der Lederjacke
		for sx: int in [1, -1]:
			var col := Kit.box(spine, Vector3(0.058, 0.05, 0.006), Vector3(0.062 * sx, 0.575, 0.06), jmat)
			col.rotation = Vector3(-0.55, 0.5 * sx, -0.5 * sx)
			var zip_mat := Kit.mat("#a9a9ad", 0.3, 0.8)
			Kit.box(spine, Vector3(0.004, 0.42, 0.004), Vector3(0.066 * sx, 0.24, 0.118), zip_mat)
		# Reißverschluss-Kanten
		for sx: int in [1, -1]:
			Kit.box(spine, Vector3(0.008, 0.5, 0.008), Vector3(0.062 * sx, 0.22, 0.112), Kit.mat("#1c1c1e", 0.4))
	elif str(outfit.get("neckline", "round")) == "round":
		Kit.torus(spine, 0.05, 0.064, Vector3(0, 0.575, 0.004), top, Vector3(0.12, 0, 0))
	elif str(outfit.get("neckline", "")) == "v":
		Kit.box(spine, Vector3(0.05, 0.06, 0.01), Vector3(0, 0.55, 0.075), skin, Vector3(-0.3, 0, PI / 4))
	if outfit.get("paint_speckles", false):
		var rng := RandomNumberGenerator.new()
		rng.seed = 77
		for i in 12:
			Kit.sphere(spine, 0.007, Vector3(rng.randf_range(-0.1, 0.1), rng.randf_range(0.05, 0.45), 0.11), Kit.mat(["#f4efe6", "#b9d3c9", "#e8d9a8"][i % 3], 0.9), Vector3(1, 1, 0.3), 8)
	# Hals & Kopf
	neck = _node(spine, "neck", Vector3(0, 0.555, 0))
	var nr := 0.051 if female else 0.06
	Kit.mi(neck, MeshGen.loft([[-0.03, nr * 1.15, nr * 1.05], [0.04, nr, nr * 0.95, 0.004], [0.11, nr * 0.95, nr * 0.92, 0.008]], 18, false, false), Vector3.ZERO, skin)
	head = _node(neck, "head", Vector3(0, 0.05, 0.01))
	head.scale = Vector3.ONE * 1.2
	_build_head(skin, hair, hair_light, dark, lip)
	# Arme
	sh_l = _node(spine, "sh_l", Vector3(sw, 0.482, 0))
	sh_r = _node(spine, "sh_r", Vector3(-sw, 0.482, 0))
	var ar := 0.047 if female else 0.056
	for side: int in [1, -1]:
		var sh: Node3D = sh_l if side == 1 else sh_r
		var up_mat: StandardMaterial3D = jacket if open_jacket else (top if long_sleeves else skin)
		# Schulterkappe + Oberarm (verjüngt)
		Kit.sphere(sh, ar * 1.02, Vector3(-0.008 * side, -0.004, 0), jacket if open_jacket else top, Vector3(0.95, 0.85, 0.95), 20)
		Kit.mi(sh, MeshGen.loft([[-0.3, ar * 0.82, ar * 0.82], [-0.2, ar * 0.92, ar * 0.9], [-0.06, ar * 1.02, ar], [0.02, ar * 1.0, ar * 0.95]], 16, true, false), Vector3.ZERO, up_mat)
		if not long_sleeves:
			# kurzer Ärmel mit leichtem Saum
			Kit.mi(sh, MeshGen.loft([[-0.146, ar * 0.95, ar * 0.92], [-0.142, ar * 1.08, ar * 1.04], [-0.13, ar * 1.13, ar * 1.09], [-0.05, ar * 1.14, ar * 1.1], [0.0, ar * 1.08, ar * 1.04], [0.03, ar * 0.95, ar * 0.92], [0.05, ar * 0.72, ar * 0.7], [0.062, ar * 0.4, ar * 0.4]], 18, false, true), Vector3.ZERO, top)
		var el := _node(sh, "el", Vector3(0, -0.29, 0))
		var lo_mat: StandardMaterial3D = jacket if open_jacket else (top if long_sleeves else skin)
		Kit.sphere(el, ar * 0.84, Vector3.ZERO, up_mat, Vector3.ONE, 14)
		Kit.mi(el, MeshGen.loft([[-0.26, ar * 0.62, ar * 0.56], [-0.15, ar * 0.74, ar * 0.7], [-0.02, ar * 0.84, ar * 0.8]], 16, true, false), Vector3.ZERO, lo_mat)
		if long_sleeves:
			# Bündchen
			Kit.mi(el, MeshGen.loft([[-0.265, ar * 0.7, ar * 0.65], [-0.235, ar * 0.72, ar * 0.67]], 16, false, false), Vector3.ZERO, jacket if open_jacket else top)
		var hand := _node(el, "hand", Vector3(0, -0.28, 0.0))
		# Hand: Handfläche + angedeutete Finger + Daumen
		var hs := 1.0 if female else 1.1
		# Handfläche zeigt zum Körper; vier leicht gekrümmte Finger und Daumen
		Kit.sphere(hand, 1.0, Vector3(0, -0.038 * hs, 0.002), skin, Vector3(0.0165, 0.046, 0.04) * hs, 16)
		var flen := [0.068, 0.076, 0.072, 0.06]
		var fz := [0.026, 0.009, -0.008, -0.024]
		for k in 4:
			var fl: float = flen[k] * hs
			var fing := Kit.capsule(hand, 0.0082 * hs, fl, Vector3(-0.002 * side, -0.074 * hs - fl * 0.42, float(fz[k]) * hs), skin, Vector3(0.0, 0.0, -0.22 * side))
			fing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Kit.capsule(hand, 0.0095 * hs, 0.055 * hs, Vector3(-0.012 * side, -0.045 * hs, 0.034 * hs), skin, Vector3(-0.45, 0.0, -0.35 * side))
		if side == 1 and cfg.get("watch", false):
			# Armbanduhr am linken Handgelenk
			Kit.torus(el, ar * 0.6, ar * 0.6 + 0.007, Vector3(0, -0.248, 0), Kit.mat("#5a3d28", 0.6))
			Kit.cyl(el, 0.011, 0.011, 0.006, Vector3(ar * 0.6 + 0.005, -0.248, 0), Kit.mat("#c9c3b8", 0.25, 0.8), Vector3(0, 0, PI / 2), 20)
		if side == 1:
			el_l = el
			hand_l = hand
		else:
			el_r = el
			hand_r = hand
	# Beine
	hip_l = _node(hips, "hip_l", Vector3(hw, -0.04, 0))
	hip_r = _node(hips, "hip_r", Vector3(-hw, -0.04, 0))
	var lr := 0.082 if female else 0.09
	for side: int in [1, -1]:
		var hp: Node3D = hip_l if side == 1 else hip_r
		Kit.mi(hp, MeshGen.loft([[-0.47, lr * 0.68, lr * 0.68, 0.004], [-0.3, lr * 0.82, lr * 0.82], [-0.12, lr * 0.98, lr * 0.98], [0.04, lr * 1.08, lr * 1.04]], 18, false, true), Vector3.ZERO, pants)
		var kn := _node(hp, "kn", Vector3(0, -0.46, 0))
		Kit.sphere(kn, lr * 0.7, Vector3.ZERO, pants, Vector3.ONE, 14)
		# Unterschenkel, Jeans leicht ausgestellt
		Kit.mi(kn, MeshGen.loft([[-0.4, lr * 0.74, lr * 0.74], [-0.25, lr * 0.62, lr * 0.62], [-0.08, lr * 0.66, lr * 0.68], [0.02, lr * 0.7, lr * 0.7]], 18, true, false), Vector3.ZERO, pants)
		# Schuh: weicher Blob mit flacher Sohle
		var shoe_len := 0.115 if female else 0.13
		var shoe := MeshGen.blob("shoe_%s" % ("f" if female else "m"), func(d: Vector3) -> Vector3:
			var p := Vector3(d.x * 0.048, d.y * 0.04, d.z * shoe_len)
			if d.y < 0.0:
				p.y *= 0.35
			if d.z < 0.0:
				p.z *= 0.55
				p.y *= 1.0 + 0.3 * absf(d.z)
			return p, Callable(), 14, 20)
		Kit.mi(kn, shoe, Vector3(0, -0.43, 0.045), shoes)
		Kit.box(kn, Vector3(0.096, 0.014, shoe_len * 1.55), Vector3(0, -0.442, 0.06), Kit.mat(str(outfit.get("sole", "#3a2a1c")), 0.8))
		if side == 1:
			kn_l = kn
		else:
			kn_r = kn
	# Requisiten
	phone_prop = _node(hand_r, "phone", Vector3(0.0, -0.05, 0.035))
	Kit.box(phone_prop, Vector3(0.072, 0.145, 0.009), Vector3.ZERO, Kit.mat("#1b1d22", 0.25, 0.3))
	Kit.box(phone_prop, Vector3(0.064, 0.13, 0.002), Vector3(0, 0, 0.0052), Kit.mat("#cfe9de", 0.2, 0.0, {"emission": "#cfe9de", "emission_energy": 0.8}))
	phone_prop.rotation = Vector3(-0.4, 0, 0)
	phone_prop.visible = false
	held_prop = _node(hand_r, "held", Vector3(0, -0.06, 0.03))


const HEAD_C := Vector3(0, 0.125, 0)
const EYE_X_M := 0.042
const EYE_X_F := 0.041
const EYE_Y := 0.134
var _brow_y := 0.17
var _hrx := 0.106
var _hry := 0.128
var _hrz := 0.114
var _face_samples: Array = []


## Kopfform: Richtungsvektor -> Punkt auf der Kopfoberfläche (Kopf-lokal)
func _head_shape(d: Vector3) -> Vector3:
	var p := Vector3(d.x * _hrx, d.y * _hry, d.z * _hrz)
	var lower := smoothstep(0.05, -0.9, d.y)
	var front := maxf(d.z, 0.0)
	# Animationsfilm-Look: weiche, runde Formen; Männer mit kräftigerem Kiefer
	p.x *= lerpf(1.0, 0.8 if female else 0.8, lower)
	p.z *= lerpf(1.0, 1.0 + 0.1 * front, lower)
	p.y -= (0.004 if female else 0.014) * lower * front
	# Gesicht vorne leicht abflachen (Augenpartie), Hinterkopf runder
	p.z *= 1.0 - 0.06 * pow(front, 3.0) * (1.0 - lower)
	if d.z < 0.0:
		p.z *= 1.0 + 0.05 * (1.0 - absf(d.y))
	# Wangen
	var cheek := exp(-pow((d.y + 0.28) / 0.24, 2.0)) * front * smoothstep(0.15, 0.55, absf(d.x))
	p.x *= 1.0 + 0.07 * cheek
	# Gesichtsrelief direkt in der Oberfläche (statt aufgesetzter Teile)
	var fm := smoothstep(0.3, 0.7, d.z)
	if fm > 0.0:
		p.z += _face_relief(p.x, p.y + HEAD_C.y) * fm
	return HEAD_C + p


static func _g(dx: float, dy: float, sx: float, sy: float) -> float:
	return exp(-(dx * dx / (sx * sx) + dy * dy / (sy * sy)))


## Vorwölbung (+z) an Kopf-lokaler Position (x, y): Brauenbogen, Augenhöhlen, Nase, Lippen, Kinn
func _face_relief(x: float, y: float) -> float:
	var ax := absf(x)
	var f := 0.0
	var ex := EYE_X_F if female else EYE_X_M
	# Stil: Animationsfilm – weiche Übergänge, runde Nase, volle Wangen, flache Augenhöhlen
	# sanfter Brauenbogen
	f += (0.002 if female else 0.0035) * _g(ax - 0.035, y - 0.162, 0.034, 0.012)
	# flache Mulden, in denen die großen Augen sitzen
	f -= 0.005 * _g(ax - ex, y - EYE_Y, 0.024, 0.017)
	# volle, runde Wangen
	f += 0.0065 * _g(ax - 0.05, y - 0.098, 0.026, 0.022)
	# Nase: kurzer weicher Rücken, runde Knollenspitze (Denise kleine Stupsnase)
	var t := clampf((0.15 - y) / 0.05, 0.0, 1.0)
	var nh := lerpf(0.002, 0.009 if female else 0.012, pow(t, 1.3)) * smoothstep(0.09, 0.1, y) * smoothstep(0.162, 0.148, y)
	var nw := lerpf(0.008, 0.012, t)
	f += nh * exp(-x * x / (nw * nw))
	f += (0.0085 if female else 0.0125) * _g(x, y - (0.102 if female else 0.099), 0.0105 if female else 0.0135, 0.0095 if female else 0.0115)
	# Nasenflügel
	f += 0.004 * _g(ax - (0.012 if female else 0.0145), y - 0.093, 0.007, 0.006)
	# Mundpartie, Lippen, Kinn
	f += 0.0035 * _g(x, y - 0.071, 0.02, 0.011)
	f += 0.003 * _g(x, y - 0.0635, 0.018, 0.0045)
	f += 0.0035 * _g(x, y - 0.0535, 0.016, 0.0055)
	f -= 0.0015 * _g(x, y - 0.043, 0.016, 0.005)
	f += (0.004 if female else 0.0075) * _g(x, y - 0.026, 0.024 if female else 0.03, 0.015)
	return f


func _sample_face() -> void:
	_face_samples.clear()
	for i in 70:
		for j in 70:
			var th := lerpf(-1.2, 1.2, i / 69.0)
			var ph := lerpf(-1.3, 1.3, j / 69.0)
			var d := Vector3(sin(ph) * cos(th), sin(th), cos(ph) * cos(th))
			_face_samples.append(_head_shape(d))


## z der Gesichtsoberfläche an (x, y)
func _face_z(x: float, y: float) -> float:
	var best := INF
	var bz := 0.1
	for p in _face_samples:
		var dd: float = (p.x - x) * (p.x - x) + (p.y - y) * (p.y - y)
		if dd < best and p.z > 0.0:
			best = dd
			bz = p.z
	return bz


func _build_head(skin: Material, hair: Material, hair_light: Material, dark: Material, lip: Material) -> void:
	_hrx = 0.1 if female else 0.106
	_hry = 0.126 if female else 0.13
	_hrz = 0.112 if female else 0.116
	_sample_face()
	var key := "head8_%s" % ("f" if female else "m")
	# feines Gitter, damit Nase, Lippen und Augenhöhlen sauber modelliert sind
	Kit.mi(head, MeshGen.blob(key, _head_shape, Callable(), 110, 160), Vector3.ZERO, skin)
	# Ohren
	for sx: int in [1, -1]:
		Kit.sphere(head, 0.027, Vector3((_hrx - 0.004) * sx, 0.118, -0.008), skin, Vector3(0.42, 1.0, 0.72), 14)
		Kit.sphere(head, 0.012, Vector3((_hrx + 0.002) * sx, 0.115, 0.0), skin, Vector3(0.5, 1.0, 0.8), 10)
	# Augen: groß und ausdrucksstark (Animationsfilm-Stil), mit Glanzlichtern
	var white := Kit.mat("#f4f0ea", 0.2, 0.0, {"sss": true, "sss_strength": 0.15})
	var iris_rim := Kit.mat(Kit.col(str(cfg.get("eyes", "#6f8aa0"))).darkened(0.55), 0.3)
	var iris := Kit.mat(str(cfg.get("eyes", "#6f8aa0")), 0.25, 0.0, {"emission": str(cfg.get("eyes", "#6f8aa0")), "emission_energy": 0.15})
	var pupil := Kit.mat("#0a0a0a", 0.1)
	var shine := Kit.mat("#ffffff", 0.05, 0.0, {"unshaded": true})
	var ex := EYE_X_F if female else EYE_X_M
	var ey := EYE_Y
	var r_eye := 0.023
	for sx: int in [1, -1]:
		var ez := _face_z(ex, ey) - 0.014
		var e := _node(head, "eye", Vector3(ex * sx, ey, ez))
		Kit.sphere(e, r_eye, Vector3.ZERO, white, Vector3(1.0, 1.0, 1.0), 24)
		Kit.sphere(e, 0.0148, Vector3(0, 0, r_eye - 0.0048), iris_rim, Vector3(1, 1, 0.34), 24)
		Kit.sphere(e, 0.0134, Vector3(0, 0, r_eye - 0.0036), iris, Vector3(1, 1, 0.34), 24)
		Kit.sphere(e, 0.0064, Vector3(0, 0, r_eye - 0.0006), pupil, Vector3(1, 1, 0.32), 18)
		Kit.sphere(e, 0.0032, Vector3(0.0052 * sx, 0.0056, r_eye + 0.0002), shine, Vector3.ONE, 10)
		Kit.sphere(e, 0.0014, Vector3(-0.0038 * sx, -0.0042, r_eye + 0.0001), shine, Vector3.ONE, 8)
		# Ober- und Unterlid als Haut über dem Augapfel, dunkler Wimpernrand am Oberlid
		var lr := r_eye + 0.0008
		var lid_up := MeshGen.blob("lid_up4", func(d: Vector3) -> Vector3: return d * lr * (1.0 + 0.05 * smoothstep(0.5, 0.8, d.y)),
			func(d: Vector3) -> bool: return d.y > 0.4 - 0.12 * absf(d.x) and d.z > -0.3, 32, 48)
		var lid_lo := MeshGen.blob("lid_lo4", func(d: Vector3) -> Vector3: return d * lr,
			func(d: Vector3) -> bool: return d.y < -0.72 + 0.1 * absf(d.x) and d.z > -0.3, 32, 48)
		Kit.mi(head, lid_up, Vector3(ex * sx, ey, ez), skin)
		Kit.mi(head, lid_lo, Vector3(ex * sx, ey, ez), skin)
		var l0 := 0.3 if female else 0.36
		var lash := MeshGen.blob("lash2_%s" % ("f" if female else "m"), func(d: Vector3) -> Vector3: return d * (lr + 0.0007),
			func(d: Vector3) -> bool: return d.y > l0 - 0.12 * absf(d.x) and d.y < 0.5 - 0.12 * absf(d.x) and d.z > 0.0, 32, 48)
		Kit.mi(head, lash, Vector3(ex * sx, ey, ez), dark).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if female and not cfg.get("glasses", false):
			for k in 2:
				var fl := Kit.capsule(head, 0.0014, 0.011 - k * 0.003, Vector3((ex + 0.02 + k * 0.002) * sx, ey + 0.011 - k * 0.005, ez + 0.012), dark, Vector3(0, 0, -(0.9 + k * 0.35) * sx))
				fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if sx == 1:
			eye_l = e
		else:
			eye_r = e
	# Augenbrauen
	var brow_mat := Kit.mat(str(cfg.get("brow", cfg.get("hair", "#6b4a2c"))), 0.75)
	var by := _brow_y
	var bx := ex + 0.002
	brow_l = _node(head, "brow_l", Vector3(bx, by, _face_z(bx, by)))
	brow_r = _node(head, "brow_r", Vector3(-bx, by, _face_z(-bx, by)))
	# Brauen als glatter, gebogener Strang: innen kräftig, außen spitz auslaufend
	for b: Node3D in [brow_l, brow_r]:
		var sx := signf(b.position.x)
		var pts: Array = []
		var rad: Array = []
		for i in 15:
			var t := lerpf(-1.0, 1.0, i / 14.0)
			var dx := t * 0.024 * sx
			var dy := 0.0045 * (1.0 - t * t) - 0.002 * t
			var th := lerpf(0.0042 if female else 0.0062, 0.0016, (t + 1.0) * 0.5)
			th *= clampf(1.0 - pow(absf(t), 10.0), 0.15, 1.0)
			var z := _face_z(b.position.x + dx, by + dy) - b.position.z + 0.001
			pts.append(Vector3(dx, dy, z))
			rad.append(Vector2(th, 0.0022))
		var bkey := "brow_%s_%d" % ["f" if female else "m", int(sx)]
		var bmi := Kit.mi(b, MeshGen.tube(bkey, pts, rad, 14), Vector3.ZERO, brow_mat)
		bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Mund
	var my := 0.06
	mouth_c = _node(head, "mouth", Vector3(0, my, _face_z(0.0, my) + 0.001))
	# Oberlippe als leichter Bogen aus zwei flachen Hälften
	for sx: int in [-1, 1]:
		var ul := Kit.sphere(mouth_c, 1.0, Vector3(0.0062 * sx, 0.0006, 0.0), lip, Vector3(0.0105, 0.0032 if female else 0.0028, 0.0032), 14)
		ul.rotation.z = 0.16 * sx
		ul.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	corner_l = _node(mouth_c, "cl", Vector3(0.012, 0, -0.002))
	corner_r = _node(mouth_c, "cr", Vector3(-0.012, 0, -0.002))
	var crease := Kit.mat("#7e4640", 0.6)
	Kit.capsule(corner_l, 0.0011, 0.005, Vector3(0.0005, 0, 0), crease, Vector3(0, 0, PI / 2))
	Kit.capsule(corner_r, 0.0011, 0.005, Vector3(-0.0005, 0, 0), crease, Vector3(0, 0, PI / 2))
	mouth_open_mesh = Kit.sphere(mouth_c, 0.013, Vector3(0, -0.006, -0.004), Kit.mat("#4a1e1e", 0.6), Vector3(1.3, 0.1, 0.5))
	lower_lip = _node(mouth_c, "lower", Vector3(0, -0.0075, 0.0005))
	Kit.sphere(lower_lip, 1.0, Vector3(0, 0, -0.0005), lip, Vector3(0.0122, 0.0046 if female else 0.004, 0.0036), 14).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Wangenröte
	blush_mat = StandardMaterial3D.new()
	blush_mat.albedo_color = Color(0.95, 0.45, 0.45, 0.0)
	blush_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blush_mat.roughness = 0.6
	blush_l = Kit.sphere(head, 0.022, Vector3(0.056, 0.092, _face_z(0.056, 0.092) - 0.006), blush_mat, Vector3(1.2, 0.7, 0.4), 12)
	blush_r = Kit.sphere(head, 0.022, Vector3(-0.056, 0.092, _face_z(-0.056, 0.092) - 0.006), blush_mat, Vector3(1.2, 0.7, 0.4), 12)
	blush_l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blush_r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Bart
	if cfg.get("beard", false):
		var bm := _hair_material(str(cfg.get("beard_color", "#7a4f2c"))).duplicate() as StandardMaterial3D
		bm.uv1_scale = Vector3(22, 1.5, 1)
		bm.roughness = 0.75
		var beard := MeshGen.blob("beard12", func(d: Vector3) -> Vector3:
			var p := _head_shape(d) - HEAD_C
			var w := _beard_weight(d)
			var lower := smoothstep(-0.2, -0.9, d.y)
			var ang := atan2(d.x, d.z)
			# feine Haarsträhnen, damit der Bart nicht wie eine glatte Fläche wirkt
			var strands := (0.0009 * sin(ang * 46.0 + d.y * 9.0) + 0.0006 * sin(ang * 27.0 - d.y * 21.0)) * smoothstep(-0.97, -0.72, d.y)
			return HEAD_C + p + d * ((0.0022 + 0.0032 * lower + 0.6 * strands * smoothstep(0.6, 1.0, w)) * w - 0.006 * (1.0 - w)), func(d: Vector3) -> bool: return _beard_weight(d) > 0.0001, 96, 144)
		Kit.mi(head, beard, Vector3.ZERO, bm)
		# Schnurrbart
		for sx: int in [-1, 1]:
			Kit.capsule(head, 0.0048, 0.03, Vector3(0.0135 * sx, 0.0735, _face_z(0.0135, 0.0735) + 0.0035), bm, Vector3(0, 0.25 * sx, PI / 2 - 0.32 * sx))
	# Haare
	var hair_mat := (hair as StandardMaterial3D).duplicate() as StandardMaterial3D
	hair_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	match str(cfg.get("hair_style", "short_wavy")):
		"long_wavy":
			_hair_long(hair_mat, hair_light)
		"side_pony":
			_hair_side_pony(hair_mat)
		_:
			_hair_short(hair_mat, hair_light)
	# Brille
	if cfg.get("glasses", false):
		if str(cfg.get("glasses_style", "round")) == "rect":
			_glasses_rect(head, Kit.mat("#0e0e10", 0.3, 0.1))
		else:
			_glasses(head, Kit.mat("#0e0e10", 0.3, 0.1), true)
	sunglasses = _node(head, "sunglasses", Vector3.ZERO)
	_glasses(sunglasses, Kit.mat("#18181a", 0.3, 0.3), false)
	sunglasses.visible = false


## Weicher Übergang: Gewicht 1 = Haar/Bart liegt auf, 0 = verschwindet unter der Haut (keine Treppenkanten)
func _beard_weight(d: Vector3) -> float:
	var limit := lerpf(-0.4, -0.16, smoothstep(0.38, 0.8, absf(d.x)))
	var w := smoothstep(limit + 0.13, limit - 0.13, d.y) * smoothstep(-0.45, -0.1, d.z)
	# Mund frei lassen
	var hole := exp(-(pow(d.x / 0.21, 2.0) + pow((d.y + 0.53) / 0.085, 2.0))) * smoothstep(0.4, 0.8, d.z)
	return clampf(w * (1.0 - 1.6 * hole), 0.0, 1.0) * smoothstep(-0.97, -0.86, d.y)


func _hairline_short(d: Vector3) -> float:
	var f := smoothstep(0.1, 0.5, d.z)
	var yt := lerpf(0.04, 0.5 + 0.05 * absf(d.x), f)
	yt = lerpf(yt, -0.55, smoothstep(-0.1, -0.45, d.z))
	return smoothstep(yt - 0.12, yt + 0.12, d.y)


func _hair_short(hair: Material, hl: Material) -> void:
	var m := MeshGen.blob("hair_curly1", func(d: Vector3) -> Vector3:
		var p := _head_shape(d) - HEAD_C
		var w := _hairline_short(d)
		var up := smoothstep(0.1, 0.95, d.y)
		var ang := atan2(d.x, d.z)
		var pole := 1.0 - pow(absf(d.y), 6.0)
		var wave := (0.005 * sin(ang * 6.0 + d.y * 6.0) + 0.003 * sin(ang * 3.0 - d.y * 9.0)) * pole
		# Locken: kleine, voneinander abgesetzte Wölbungen
		var curl := 0.0065 * absf(sin(ang * 12.0 + 2.2 * sin(d.y * 7.0)) * sin(d.y * 14.0 + 1.8 * sin(ang * 5.0))) * smoothstep(-0.2, 0.3, d.y) * pole
		# Tolle: vorne oben etwas mehr Volumen, leicht nach vorn
		var quiff := exp(-pow((d.y - 0.62) / 0.22, 2.0)) * smoothstep(0.0, 0.6, d.z)
		var off := (0.015 + 0.02 * up + 0.016 * quiff + wave + curl) * w - 0.007 * (1.0 - w)
		p += d * off
		p.z += 0.01 * quiff * w
		return HEAD_C + p, func(d: Vector3) -> bool: return _hairline_short(d) > 0.0001, 96, 144)
	Kit.mi(head, m, Vector3.ZERO, hair)


func _hairline_long(d: Vector3) -> float:
	# unterhalb der Schläfen: Grenze entlang eines Längengrads (sauberer Vorhang statt Treppenkante)
	if d.y < 0.2:
		return 1.0 if absf(atan2(d.x, d.z)) > 1.05 else 0.0
	# Stirn mit seitlichem Scheitel; Schläfen, Ohren, Seiten und Rücken bedeckt (offenes langes Haar)
	var side := smoothstep(0.6, 0.82, absf(d.x))
	var front := smoothstep(-0.05, 0.3, d.z)
	var yt := lerpf(-2.0, lerpf(0.36 - 0.13 * d.x, -2.0, side), front)
	return smoothstep(yt - 0.1, yt + 0.1, d.y)


func _hair_long(hair: Material, hl: Material) -> void:
	var m := MeshGen.blob("hair_long13", func(d: Vector3) -> Vector3:
		var p := _head_shape(d) - HEAD_C
		var w := _hairline_long(d)
		var up := smoothstep(0.1, 0.95, d.y)
		var ang := atan2(d.x, d.z)
		var pole := 1.0 - pow(absf(d.y), 6.0)
		# Pony seitlich über die Stirn gekämmt
		var fringe := exp(-pow((d.y - 0.45) / 0.14, 2.0)) * smoothstep(0.35, 0.8, d.z) * smoothstep(0.5, -0.4, d.x)
		var off := (0.012 + 0.012 * up + 0.012 * fringe + 0.0025 * sin(ang * 9.0) * pole) * w - 0.007 * (1.0 - w)
		p += d * off
		# unterhalb der Ohren fallen die Haare schulterlang, leicht nach außen und wellig
		var hang := smoothstep(0.15, -1.0, d.y) * (1.0 if absf(ang) > 1.05 else 0.0)
		if hang > 0.0:
			var length := 0.3 + 0.02 * sin(ang * 3.0)
			p.y = lerpf(p.y, -length, pow(hang, 0.85))
			var spread := 1.0 + 0.3 * hang
			p.x = (p.x + signf(d.x) * 0.014 * hang) * spread
			p.z = p.z * (1.0 + 0.1 * hang) - 0.025 * hang
			p.x += 0.005 * sin(p.y * 15.0 + ang * 2.0) * hang
			p.z += 0.004 * cos(p.y * 12.0 + ang * 3.0) * hang
		return HEAD_C + p, func(d: Vector3) -> bool: return _hairline_long(d) > 0.0001, 96, 144)
	Kit.mi(head, m, Vector3.ZERO, hair)


func _hairline_pony(d: Vector3) -> float:
	# unten: Grenze entlang eines Längengrads und einer Breitenlinie (Nacken), oben: hoher Haaransatz mit Seitenscheitel
	if d.y < 0.2:
		return smoothstep(-0.62, -0.42, d.y) if absf(atan2(d.x, d.z)) > 1.05 and d.y > -0.64 else 0.0
	var side := smoothstep(0.6, 0.82, absf(d.x))
	var front := smoothstep(-0.05, 0.3, d.z)
	var yt := lerpf(-2.0, lerpf(0.56 - 0.12 * d.x, -2.0, side), front)
	return smoothstep(yt - 0.1, yt + 0.1, d.y)


## Gewellte Haare, seitlich zu einem lockeren Zopf zusammengenommen, der über die rechte Schulter nach vorn fällt.
func _hair_side_pony(hair: Material) -> void:
	var m := MeshGen.blob("hair_pony1", func(d: Vector3) -> Vector3:
		var p := _head_shape(d) - HEAD_C
		var w := _hairline_pony(d)
		var up := smoothstep(0.1, 0.95, d.y)
		var ang := atan2(d.x, d.z)
		var pole := 1.0 - pow(absf(d.y), 6.0)
		# Volumen am Scheitel, seitlich nach rechts geschwungen; weiche Wellen
		var sweep := exp(-pow((d.y - 0.62) / 0.2, 2.0)) * smoothstep(0.2, 0.8, d.z) * smoothstep(0.6, -0.5, d.x)
		var wave := (0.004 * sin(ang * 7.0 + d.y * 8.0) + 0.003 * sin(ang * 13.0 - d.y * 5.0)) * pole
		var off := (0.012 + 0.014 * up + 0.014 * sweep + wave) * w - 0.007 * (1.0 - w)
		p += d * off
		# Haare hinten leicht zur rechten Seite (Zopfansatz) gezogen
		var back := smoothstep(0.1, -0.6, d.z) * smoothstep(0.3, -0.6, d.y)
		p.x -= 0.012 * back * w
		return HEAD_C + p, func(d: Vector3) -> bool: return _hairline_pony(d) > 0.0001, 96, 144)
	Kit.mi(head, m, Vector3.ZERO, hair)
	# Zopf aus drei umeinander gedrehten Strähnen (wirkt lockig)
	var path: Array[Vector3] = [Vector3(-0.06, 0.1, -0.075), Vector3(-0.09, 0.05, -0.06), Vector3(-0.112, 0.0, -0.025), Vector3(-0.124, -0.05, 0.025),
		Vector3(-0.122, -0.1, 0.075), Vector3(-0.112, -0.155, 0.103), Vector3(-0.1, -0.21, 0.112), Vector3(-0.088, -0.265, 0.104), Vector3(-0.078, -0.3, 0.092)]
	var n := 40
	for k in 3:
		var pts: Array = []
		var rad: Array = []
		for i in n:
			var s := float(i) / (n - 1)
			var f := s * (path.size() - 1)
			var i0 := mini(int(f), path.size() - 2)
			var c: Vector3 = path[i0].lerp(path[i0 + 1], f - i0)
			var taper := lerpf(1.0, 0.35, pow(s, 1.6)) * (0.8 + 0.25 * sin(s * PI))
			var phi := s * 11.0 + k * TAU / 3.0
			pts.append(c + Vector3(cos(phi) * 0.011, 0.0, sin(phi) * 0.011) * taper)
			var r := 0.0155 * taper
			rad.append(Vector2(r, r))
		Kit.mi(head, MeshGen.tube("pony_%d" % k, pts, rad, 12), Vector3.ZERO, hair)
	# Haargummi
	Kit.torus(head, 0.018, 0.026, path[1], Kit.mat("#3a2a24", 0.6), Vector3(0.5, 0, 0.6))


func _glasses_rect(parent: Node3D, frame: Material) -> void:
	# Eckige, schwarze Fassung mit abgerundeten Ecken
	var hw := 0.031
	var hh := 0.021
	var cr := 0.008
	var th := 0.0042
	var y := EYE_Y + 0.002
	var z := _face_z(0.042, y) + 0.02
	for sx: int in [1, -1]:
		var cx := 0.045 * sx
		var pts: Array = []
		var rad: Array = []
		var corners := [Vector2(hw - cr, hh - cr), Vector2(-hw + cr, hh - cr), Vector2(-hw + cr, -hh + cr), Vector2(hw - cr, -hh + cr)]
		for ci in 4:
			for j in 5:
				var a := PI * 0.5 * ci + PI * 0.5 * float(j) / 4.0
				var c: Vector2 = corners[ci]
				pts.append(Vector3(cx + c.x + cos(a) * cr, y + c.y + sin(a) * cr, z))
				rad.append(Vector2(th * (1.25 if ci < 2 else 0.85), th * 0.9))
		pts.append(pts[0])
		rad.append(rad[0])
		Kit.mi(parent, MeshGen.tube("rect_glass_%d" % sx, pts, rad, 10), Vector3.ZERO, frame)
		var lens := Kit.box(parent, Vector3(hw * 2.0 - 0.002, hh * 2.0 - 0.002, 0.0012), Vector3(cx, y, z), Kit.mat("#dfe9ef", 0.05, 0.0, {"transparent": true, "alpha": 0.1}))
		lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ear_x := (_hrx + 0.004) * sx
		var a := Vector3(cx + hw * sx, y + hh * 0.6, z - 0.002)
		var b := Vector3(ear_x, y - 0.006, -0.01)
		var mid := (a + b) / 2.0
		var arm := Kit.box(parent, Vector3(th * 0.8, th * 1.1, (b - a).length()), mid, frame)
		arm.look_at_from_position(mid, b, Vector3.UP)
	Kit.box(parent, Vector3(0.03, th * 0.9, th * 0.9), Vector3(0, y + 0.007, z + 0.001), frame)


func _glasses(parent: Node3D, frame: Material, clear_lens: bool) -> void:
	# Runde, leicht ovale Fassung (passend zum Animationsfilm-Stil)
	var rr := 0.027
	var th := 0.0048
	var squash := 0.84 if clear_lens else 0.8
	var y := EYE_Y
	var z := _face_z(0.042, y) + 0.02
	for sx: int in [1, -1]:
		var cx := 0.045 * sx
		var ring := Kit.torus(parent, rr - th * 0.5, rr + th * 0.5, Vector3(cx, y, z), frame, Vector3(PI / 2, 0, 0))
		ring.scale = Vector3(1, 1, squash)
		var lens_mat: Material
		if clear_lens:
			lens_mat = Kit.mat("#dfe9ef", 0.05, 0.0, {"transparent": true, "alpha": 0.1})
		else:
			lens_mat = Kit.mat("#1d2a2a", 0.05, 0.4, {"transparent": true, "alpha": 0.88})
		var lens := Kit.cyl(parent, rr, rr, 0.0015, Vector3(cx, y, z), lens_mat, Vector3(PI / 2, 0, 0), 32)
		lens.scale = Vector3(1, 1, squash)
		lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Bügel bis zum Ohr
		var ear_x := (_hrx + 0.004) * sx
		var a := Vector3(cx + rr * sx, y + 0.004, z - 0.002)
		var b := Vector3(ear_x, y - 0.01, -0.01)
		var mid := (a + b) / 2.0
		var dv := b - a
		var arm := Kit.box(parent, Vector3(th * 0.8, th * 0.8, dv.length()), mid, frame)
		arm.look_at_from_position(mid, b, Vector3.UP)
	Kit.box(parent, Vector3(0.037, th * 0.8, th * 0.8), Vector3(0, y + 0.006, z + 0.001), frame)


func _node(parent: Node3D, n: String, pos: Vector3) -> Node3D:
	var nd := Node3D.new()
	nd.name = n
	nd.position = pos
	parent.add_child(nd)
	return nd


# ---------- Öffentliche Steuerung ----------

func set_emotion(e: String) -> void:
	face_target = EMOTIONS.get(e, EMOTIONS["neutral"]).duplicate()


func play_gesture(g: String, on_mid: Callable = Callable()) -> void:
	gesture = g
	gesture_t = 0.0
	gesture_len = GESTURE_LEN.get(g, 1.5)
	_gesture_cb = on_mid
	_gesture_cb_done = false
	if g == "laugh":
		set_emotion("laugh")


func set_pose(p: String) -> void:
	pose = p


func set_phone(on: bool) -> void:
	holding_phone = on
	if phone_prop:
		phone_prop.visible = on


func set_sunglasses(on: bool) -> void:
	if sunglasses:
		sunglasses.visible = on


func head_world_position() -> Vector3:
	return head.global_position + head.global_transform.basis.y * 0.12 * scale.y if head else global_position + Vector3.UP * 1.6


# ---------- Animation ----------

func _process(delta: float) -> void:
	if hips == null and not model_mode:
		return
	t += delta
	var amt := clampf(speed / 1.5, 0.0, 1.6)
	phase = fmod(phase + delta * TAU * speed / 1.25, TAU * 100.0)
	if gesture != "":
		gesture_t += delta
		if gesture_t >= gesture_len:
			gesture = ""
			if not _gesture_cb_done and _gesture_cb.is_valid():
				_gesture_cb.call()
		elif not _gesture_cb_done and gesture_t >= gesture_len * 0.5 and _gesture_cb.is_valid():
			_gesture_cb_done = true
			_gesture_cb.call()

	var r := {}  # Knochen -> Vector3 Rotation
	for b in ["hips", "spine", "neck", "head", "sh_l", "sh_r", "el_l", "el_r", "hip_l", "hip_r", "kn_l", "kn_r"]:
		r[b] = Vector3.ZERO
	var hip_y := hip_height

	# --- Grundhaltung ---
	match pose:
		"sit", "sit_lean", "drive":
			hip_y = 0.5
			r["hip_l"] = Vector3(-1.45, 0, 0.06)
			r["hip_r"] = Vector3(-1.45, 0, -0.06)
			r["kn_l"] = Vector3(1.4, 0, 0)
			r["kn_r"] = Vector3(1.4, 0, 0)
			if pose == "drive":
				# Autofahrer: Beine nach vorn in den Fußraum gestreckt, Hände am Lenkrad
				r["hip_l"] = Vector3(-1.5, 0, 0.08)
				r["hip_r"] = Vector3(-1.5, 0, -0.08)
				r["kn_l"] = Vector3(0.22, 0, 0)
				r["kn_r"] = Vector3(0.18, 0, 0)
				r["spine"] = Vector3(-0.1, 0, 0)
				r["sh_l"] = Vector3(-1.0, 0, 0.18)
				r["sh_r"] = Vector3(-1.0, 0, -0.18)
				r["el_l"] = Vector3(-0.55, 0, 0)
				r["el_r"] = Vector3(-0.55, 0, 0)
			elif pose == "sit_lean":
				r["spine"] = Vector3(-0.28, 0, 0)
				r["sh_l"] = Vector3(0.1, 0, 0.95)
				r["sh_r"] = Vector3(0.1, 0, -0.95)
				r["el_l"] = Vector3(-0.3, 0, 0)
				r["el_r"] = Vector3(-0.3, 0, 0)
				r["head"] = Vector3(-0.08, 0, 0)
			else:
				r["spine"] = Vector3(0.08, 0, 0)
				r["sh_l"] = Vector3(-0.45, 0, 0.12)
				r["sh_r"] = Vector3(-0.45, 0, -0.12)
				r["el_l"] = Vector3(-0.75, 0, 0)
				r["el_r"] = Vector3(-0.75, 0, 0)
		"crouch":
			hip_y = 0.5
			r["hip_l"] = Vector3(-1.5, 0, 0.15)
			r["hip_r"] = Vector3(-0.9, 0, -0.1)
			r["kn_l"] = Vector3(2.2, 0, 0)
			r["kn_r"] = Vector3(1.9, 0, 0)
			r["spine"] = Vector3(0.45, 0, 0)
			r["head"] = Vector3(-0.2, 0, 0)
			r["sh_r"] = Vector3(-1.0, 0, -0.1)
			r["sh_l"] = Vector3(-0.5, 0, 0.2)
			r["el_r"] = Vector3(-0.4, 0, 0)
			r["el_l"] = Vector3(-0.8, 0, 0)
		_:
			# Stehen: Ruhehaltung abhängig vom Figurentyp
			if idle_style == "pockets" and amt < 0.1:
				r["sh_l"] = Vector3(0.12, 0, 0.16)
				r["sh_r"] = Vector3(0.12, 0, -0.16)
				r["el_l"] = Vector3(-0.42, 0.0, -0.1)
				r["el_r"] = Vector3(-0.42, 0.0, 0.1)
			elif idle_style == "behind" and amt < 0.1:
				r["sh_l"] = Vector3(0.28, 0, 0.1)
				r["sh_r"] = Vector3(0.28, 0, -0.1)
				r["el_l"] = Vector3(-0.35, 0, -0.3)
				r["el_r"] = Vector3(-0.35, 0, 0.3)
			else:
				r["sh_l"] = Vector3(0.0, 0, 0.11)
				r["sh_r"] = Vector3(0.0, 0, -0.11)
				r["el_l"] = Vector3(-0.15, 0, 0)
				r["el_r"] = Vector3(-0.15, 0, 0)
			# Atmung + Gewichtsverlagerung
			r["spine"] += Vector3(sin(t * 1.5) * 0.012, 0, 0)
			r["hips"] += Vector3(0, 0, sin(t * 0.45) * 0.018)
			r["hip_l"] += Vector3(0, 0, -sin(t * 0.45) * 0.018)
			r["hip_r"] += Vector3(0, 0, -sin(t * 0.45) * 0.018)

	# --- Gehzyklus ---
	if amt > 0.02 and pose == "stand":
		var s := sin(phase)
		var c := cos(phase)
		r["hip_l"] += Vector3(-s * 0.42 * amt, 0, 0)
		r["hip_r"] += Vector3(s * 0.42 * amt, 0, 0)
		r["kn_l"] += Vector3(maxf(0.0, c) * 0.85 * amt + 0.06, 0, 0)
		r["kn_r"] += Vector3(maxf(0.0, -c) * 0.85 * amt + 0.06, 0, 0)
		r["sh_l"] = r["sh_l"].lerp(Vector3(s * 0.38 * amt, 0, 0.11), clampf(amt * 2.0, 0.0, 1.0))
		r["sh_r"] = r["sh_r"].lerp(Vector3(-s * 0.38 * amt, 0, -0.11), clampf(amt * 2.0, 0.0, 1.0))
		r["el_l"] = r["el_l"].lerp(Vector3(-0.25 - 0.2 * amt - maxf(0.0, -s) * 0.2, 0, 0), clampf(amt * 2.0, 0.0, 1.0))
		r["el_r"] = r["el_r"].lerp(Vector3(-0.25 - 0.2 * amt - maxf(0.0, s) * 0.2, 0, 0), clampf(amt * 2.0, 0.0, 1.0))
		r["hips"] += Vector3(0, s * 0.07 * amt, 0)
		r["spine"] += Vector3(0.04 * amt, -s * 0.1 * amt, 0)
		hip_y -= absf(c) * 0.025 * amt

	# --- Telefon / Streichen (dauerhaft) ---
	if holding_phone:
		r["sh_r"] = Vector3(-0.55, 0.0, 0.22)
		r["el_r"] = Vector3(-1.75, 0.35, 0)
		if pose == "stand":
			r["sh_l"] = Vector3(-0.3, 0, -0.15)
			r["el_l"] = Vector3(-1.2, -0.4, 0)
	if painting:
		var p := sin(t * 2.6)
		r["sh_r"] = Vector3(-2.2 + p * 0.45, 0, -0.1)
		r["el_r"] = Vector3(-0.35 - p * 0.25, 0, 0)
		r["spine"] += Vector3(-0.05, 0.12, 0)

	# --- Gesten ---
	if gesture != "":
		var u := gesture_t / gesture_len
		var w := smoothstep(0.0, 0.18, u) * (1.0 - smoothstep(0.78, 1.0, u))
		_apply_gesture(r, gesture, gesture_t, w)

	# --- Blick ---
	var want_yaw := 0.0
	var want_pitch := 0.0
	if look_target != null and look_target is Vector3:
		var hp := head.global_position
		var local := global_transform.basis.inverse() * ((look_target as Vector3) - hp)
		var horiz := Vector2(local.x, local.z).length()
		want_yaw = clampf(atan2(local.x, local.z), -1.15, 1.15)
		want_pitch = clampf(-atan2(local.y, maxf(horiz, 0.01)), -0.45, 0.55)
	if holding_phone and look_target == null:
		want_pitch = 0.42
	want_pitch += float(face["eyes_down"]) * 0.12
	_look_yaw = lerpf(_look_yaw, want_yaw, clampf(delta * 5.0, 0.0, 1.0))
	_look_pitch = lerpf(_look_pitch, want_pitch, clampf(delta * 5.0, 0.0, 1.0))
	r["neck"] += Vector3(_look_pitch * 0.35, _look_yaw * 0.4, 0)
	r["head"] += Vector3(_look_pitch * 0.65, _look_yaw * 0.6, float(face["tilt"]))

	# --- Sprechen: leichtes Kopfnicken ---
	if talking:
		_talk_phase += delta * 11.0
		r["head"] += Vector3(sin(_talk_phase * 0.37) * 0.025, sin(_talk_phase * 0.21) * 0.02, 0)

	# --- Anwenden (geglättet, damit Posenwechsel weich bleiben) ---
	if model_mode:
		_apply_model(r, hip_y, delta)
		_update_face_model(delta)
		return
	var k := clampf(delta * 10.0, 0.0, 1.0)
	_apply(hips, "hips", r["hips"], k)
	_apply(spine, "spine", r["spine"], k)
	_apply(neck, "neck", r["neck"], k)
	_apply(head, "head", r["head"], k)
	_apply(sh_l, "sh_l", r["sh_l"], k)
	_apply(sh_r, "sh_r", r["sh_r"], k)
	_apply(el_l, "el_l", r["el_l"], k)
	_apply(el_r, "el_r", r["el_r"], k)
	_apply(hip_l, "hip_l", r["hip_l"], k)
	_apply(hip_r, "hip_r", r["hip_r"], k)
	_apply(kn_l, "kn_l", r["kn_l"], k)
	_apply(kn_r, "kn_r", r["kn_r"], k)
	hips.position.y = lerpf(hips.position.y, hip_y, clampf(delta * 8.0, 0.0, 1.0))
	_update_face(delta)


func _apply(n: Node3D, key: String, target: Vector3, k: float) -> void:
	var cur: Vector3 = _pose_blend.get(key, target)
	cur = cur.lerp(target, k)
	_pose_blend[key] = cur
	n.rotation = cur


func _apply_gesture(r: Dictionary, g: String, gt: float, w: float) -> void:
	match g:
		"wave":
			r["sh_r"] = r["sh_r"].lerp(Vector3(-0.3, 0, -2.45), w)
			r["el_r"] = r["el_r"].lerp(Vector3(0, 0, -0.35 + sin(gt * 11.0) * 0.45), w)
			r["head"] += Vector3(0, 0, 0.06 * w)
		"nod":
			r["head"] += Vector3(sin(gt * TAU * 2.2) * 0.16 * w, 0, 0)
		"shake":
			r["head"] += Vector3(0, sin(gt * TAU * 2.5) * 0.2 * w, 0)
		"shrug":
			r["sh_l"] = r["sh_l"].lerp(Vector3(-0.35, 0, 0.45), w)
			r["sh_r"] = r["sh_r"].lerp(Vector3(-0.35, 0, -0.45), w)
			r["el_l"] = r["el_l"].lerp(Vector3(-1.2, -0.6, 0), w)
			r["el_r"] = r["el_r"].lerp(Vector3(-1.2, 0.6, 0), w)
			r["head"] += Vector3(0, 0, 0.14 * w)
		"laugh":
			r["spine"] += Vector3(-0.08 * w + sin(gt * 18.0) * 0.025 * w, 0, 0)
			r["head"] += Vector3(-0.15 * w, 0, 0.05 * w)
		"scratch_head":
			r["sh_r"] = r["sh_r"].lerp(Vector3(-2.3, 0, -0.55), w)
			r["el_r"] = r["el_r"].lerp(Vector3(-2.0 + sin(gt * 14.0) * 0.12, 0, 0), w)
			r["head"] += Vector3(0.08 * w, 0, -0.1 * w)
		"point":
			r["sh_r"] = r["sh_r"].lerp(Vector3(-1.35, 0, -0.1), w)
			r["el_r"] = r["el_r"].lerp(Vector3(-0.1, 0, 0), w)
		"hug":
			r["sh_l"] = r["sh_l"].lerp(Vector3(-1.25, 0.0, -0.3), w)
			r["sh_r"] = r["sh_r"].lerp(Vector3(-1.25, 0.0, 0.3), w)
			r["el_l"] = r["el_l"].lerp(Vector3(-0.2, 0.9, 0), w)
			r["el_r"] = r["el_r"].lerp(Vector3(-0.2, -0.9, 0), w)
			r["spine"] += Vector3(0.12 * w, 0, 0)
			r["head"] += Vector3(0, 0.35 * w, 0.12 * w)
		"remove_sunglasses":
			r["sh_r"] = r["sh_r"].lerp(Vector3(-1.75, 0, 0.2), w)
			r["el_r"] = r["el_r"].lerp(Vector3(-2.15, 0, 0), w)
		"startle":
			r["spine"] += Vector3(-0.1 * w, 0, 0)
			r["head"] += Vector3(-0.12 * w, 0, 0)
			r["sh_l"] += Vector3(-0.2 * w, 0, 0.15 * w)
			r["sh_r"] += Vector3(-0.2 * w, 0, -0.15 * w)
		"sigh":
			r["spine"] += Vector3(-0.12 * w * sin(gt * 2.0), 0, 0)
			r["head"] += Vector3(-0.18 * w, 0, 0)
		"pet":
			r["sh_r"] = r["sh_r"].lerp(Vector3(-0.9, 0, -0.1), w)
			r["el_r"] = r["el_r"].lerp(Vector3(-0.3 + sin(gt * 6.0) * 0.15, 0, 0), w)
			r["spine"] += Vector3(0.35 * w, 0, 0)
			r["head"] += Vector3(0.25 * w, 0, 0)
		"give":
			r["sh_r"] = r["sh_r"].lerp(Vector3(-1.0, 0, 0.1), w)
			r["el_r"] = r["el_r"].lerp(Vector3(-0.4, 0, 0), w)
		"lean_in":
			r["spine"] += Vector3(0.14 * w, 0, 0)
			r["head"] += Vector3(0.05 * w, 0, 0.08 * w)
		"type":
			r["el_r"] += Vector3(sin(gt * 18.0) * 0.05 * w, 0, 0)
			r["el_l"] += Vector3(cos(gt * 16.0) * 0.05 * w, 0, 0)
		"stretch":
			r["sh_l"] = r["sh_l"].lerp(Vector3(-2.9, 0, 0.3), w)
			r["sh_r"] = r["sh_r"].lerp(Vector3(-2.9, 0, -0.3), w)
			r["spine"] += Vector3(-0.12 * w, 0, 0)


func _update_face(delta: float) -> void:
	var k := clampf(delta * 6.0, 0.0, 1.0)
	for key in face:
		face[key] = lerpf(float(face[key]), float(face_target.get(key, 0.0)), k)
	# Blinzeln
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink = 1.0
		_blink_timer = randf_range(2.2, 5.0)
	_blink = maxf(0.0, _blink - delta * 9.0)
	var lid := 1.0 - clampf(float(face["squint"]), -0.2, 0.6) * 0.5
	var blink_scale := 1.0 - sin(_blink * PI) * 0.92
	for e in [eye_l, eye_r]:
		e.scale = Vector3(1, maxf(0.06, lid * blink_scale), 1)
	# Augen leicht zur Blickrichtung
	var ey := clampf(_look_yaw * 0.3, -0.3, 0.3)
	var ep := clampf(_look_pitch * 0.25 + float(face["eyes_down"]) * 0.25, -0.3, 0.4)
	eye_l.rotation = Vector3(ep, ey, 0)
	eye_r.rotation = Vector3(ep, ey, 0)
	# Brauen
	var br := float(face["brow_raise"])
	var ba := float(face["brow_angle"])
	brow_l.position.y = _brow_y + br * 0.008
	brow_r.position.y = _brow_y + br * 0.008
	brow_l.rotation.z = -ba * 0.38
	brow_r.rotation.z = ba * 0.38
	# Mund
	var sm := float(face["smile"])
	var op := float(face["open"])
	if talking:
		op += (0.35 + 0.3 * sin(_talk_phase * 1.7)) * absf(sin(_talk_phase))
	corner_l.position.y = sm * 0.005
	corner_r.position.y = sm * 0.005
	corner_l.rotation.z = sm * 0.55
	corner_r.rotation.z = -sm * 0.55
	mouth_open_mesh.scale = Vector3(1.3 + sm * 0.2, 0.1 + clampf(op, 0.0, 1.2) * 0.9, 0.5)
	lower_lip.position.y = -0.008 - clampf(op, 0.0, 1.2) * 0.011
	# Röte
	blush_mat.albedo_color.a = clampf(float(face["blush"]), 0.0, 1.0) * 0.45

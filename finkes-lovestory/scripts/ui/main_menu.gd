extends Node3D
## Startmenü mit lebendiger 3D-Kulisse (Waldweg im Abendlicht), Kapitelauswahl, Laden, Optionen,
## Galerie, Abspann.

var cam: Camera3D
var ui: Control
var menu_box: VBoxContainer
var panel: PanelContainer
var content: VBoxContainer
var _t := 0.0
var stefan: Actor
var denise: Actor


func _ready() -> void:
	GameState.scene_id = ""
	Story.controller = null
	UI.set_mode("menu")
	_build_world()
	_build_ui()
	UI.fade_in(1.2)
	Audio.play_music("theme")
	Audio.set_ambience(["amb_forest"])
	if SceneFlow.has_meta("show_credits"):
		SceneFlow.remove_meta("show_credits")
		_credits()


func _build_world() -> void:
	var e := EnvBuilder.build(self, "golden_forest", false)
	(e["env"] as WorldEnvironment).environment.volumetric_fog_density = 0.018
	var w := Node3D.new()
	add_child(w)
	Nature.ground(w, Vector2(160, 160), Vector3.ZERO, "#4a5428")
	var path := [Vector3(0, 0, 8), Vector3(0.5, 0, -2), Vector3(-1.5, 0, -14), Vector3(1.0, 0, -30), Vector3(0, 0, -50)]
	Nature.path_strip(w, path, 2.6)
	var avoid := func(p: Vector3) -> bool: return Nature.dist_to_polyline(p, path) < 2.8
	Nature.forest(w, Rect2(-40, -70, 80, 85), 140, 11, avoid)
	Nature.conifers(w, Rect2(-50, -80, 100, 20), 25, 12, avoid)
	Nature.bushes(w, Rect2(-20, -40, 40, 50), 60, 13, avoid)
	Nature.ferns(w, Rect2(-14, -40, 28, 50), 220, 14, func(p): return Nature.dist_to_polyline(p, path) < 1.6)
	Nature.grass(w, Rect2(-12, -40, 24, 50), 9000, 15, func(p): return Nature.dist_to_polyline(p, path) < 1.25)
	Nature.motes(w, Vector3(0, 2, -4), Vector3(6, 2, 6), 90)
	stefan = Actor.create("Stefan", "meeting")
	add_child(stefan)
	stefan.global_position = Vector3(-0.45, 0, -3.0)
	stefan.set_yaw(PI)
	denise = Actor.create("Denise", "meeting")
	add_child(denise)
	denise.global_position = Vector3(0.6, 0, -3.2)
	denise.set_yaw(PI)
	var smoky := Actor.create("Smoky")
	add_child(smoky)
	smoky.global_position = Vector3(-1.3, 0, -3.6)
	smoky.set_yaw(PI + 0.3)
	var racker := Actor.create("Racker")
	add_child(racker)
	racker.global_position = Vector3(1.5, 0, -3.9)
	racker.set_yaw(PI - 0.4)
	cam = Camera3D.new()
	cam.fov = 42
	add_child(cam)
	cam.current = true


func _process(delta: float) -> void:
	_t += delta
	var p := Vector3(2.2 + sin(_t * 0.07) * 0.6, 1.45, 3.2 + sin(_t * 0.05) * 0.4)
	cam.global_position = p
	cam.look_at(Vector3(0.0, 1.1, -3.5), Vector3.UP)
	# Figuren werfen sich gelegentlich einen Blick zu
	var look := fmod(_t, 9.0) > 6.0
	stefan.set_look(denise.head_position() if look else null)
	denise.set_look(stefan.head_position() if look else null)
	stefan.rig.set_emotion("smile" if look else "neutral")
	denise.rig.set_emotion("shy" if look else "smile")


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	ui = Control.new()
	ui.theme = UITheme.get_theme()
	UITheme.full_rect(ui)
	layer.add_child(ui)
	var grad := TextureRect.new()
	var gt := GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.05, 0.06, 0.1, 0.85))
	g.set_color(1, Color(0.05, 0.06, 0.1, 0.0))
	gt.gradient = g
	gt.fill_to = Vector2(1, 0)
	grad.texture = gt
	grad.stretch_mode = TextureRect.STRETCH_SCALE
	grad.anchor_bottom = 1.0
	grad.anchor_right = 0.55
	grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(grad)
	var v := VBoxContainer.new()
	UITheme.pin(v, Vector2(0, 0.5), Vector2(110, -380), Vector2(760, 760))
	v.add_theme_constant_override("separation", 14)
	var t := UITheme.label("Alles begann mit\neinem Spaziergang", 86, Color("#fff1d8"), UITheme.title_font)
	t.add_theme_color_override("font_shadow_color", Color("#00000088"))
	t.add_theme_constant_override("shadow_offset_y", 4)
	v.add_child(t)
	v.add_child(UITheme.label("Stefan · Denise · Smoky · Racker — Sommer 2015", 24, Color("#f2dcb8")))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 24)
	v.add_child(sp)
	menu_box = VBoxContainer.new()
	menu_box.add_theme_constant_override("separation", 10)
	v.add_child(menu_box)
	ui.add_child(v)
	panel = PanelContainer.new()
	UITheme.pin(panel, Vector2(1, 0.5), Vector2(-80, -440), Vector2(1000, 880), false, true)
	panel.visible = false
	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	panel.add_child(content)
	ui.add_child(panel)
	var foot := UITheme.label("Für Denise – unsere Geschichte   ·   Godot %s · Forward+" % Engine.get_version_info()["string"], 16, Color("#d9cbb0"))
	UITheme.pin(foot, Vector2(0, 1), Vector2(110, -48), Vector2(900, 30))
	ui.add_child(foot)
	_main_buttons()


func _main_buttons() -> void:
	for c in menu_box.get_children():
		c.queue_free()
	if SaveManager.has_any_save():
		_btn("Fortsetzen", func(): SaveManager.load_slot(SaveManager.latest_slot()))
	_btn("Neues Spiel", func(): SceneFlow.new_game())
	_btn("Kapitel wählen", _chapters)
	_btn("Laden", _load)
	_btn("Optionen", _options)
	if _gallery_files().size() > 0:
		_btn("Galerie", _gallery)
	_btn("Abspann", _credits)
	_btn("Beenden", func(): get_tree().quit())


func _btn(t: String, cb: Callable) -> void:
	var b := UITheme.button(t, cb, 380)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 28)
	menu_box.add_child(b)


func _open_panel() -> void:
	for c in content.get_children():
		c.queue_free()
	panel.visible = true


func _close_btn() -> void:
	var b := UITheme.button("Schließen", func(): panel.visible = false, 260)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	content.add_child(b)


func _chapters() -> void:
	_open_panel()
	content.add_child(UITheme.label("Kapitel wählen", 44, UITheme.TEXT, UITheme.title_font))
	for c in Data.chapters:
		var cid: String = c["id"]
		var b := UITheme.button("%s  ·  %s" % [c["title"], c.get("date", "")], func(): SceneFlow.start_chapter(cid), 920)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		content.add_child(b)
	content.add_child(UITheme.label("Bei der Kapitelwahl wird ein passender Spielstand vorbereitet (Inventar, Chatverlauf).", 17, UITheme.TEXT_DIM))
	_close_btn()


func _load() -> void:
	_open_panel()
	content.add_child(UITheme.label("Laden", 44, UITheme.TEXT, UITheme.title_font))
	content.add_child(PauseMenu.LoadList.build(func(slot): SaveManager.load_slot(slot)))
	_close_btn()


func _options() -> void:
	_open_panel()
	var o := OptionsPanel.new()
	o.closed.connect(func(): panel.visible = false)
	content.add_child(o)


func _gallery_files() -> Array:
	var out: Array = []
	var d := DirAccess.open("user://gallery")
	if d:
		for f in d.get_files():
			if f.ends_with(".png"):
				out.append("user://gallery/" + f)
	out.sort()
	return out


func _gallery() -> void:
	_open_panel()
	content.add_child(UITheme.label("Galerie", 44, UITheme.TEXT, UITheme.title_font))
	content.add_child(UITheme.label("Momentaufnahmen aus deinem Durchgang (gespeichert unter user://gallery).", 18, UITheme.TEXT_DIM))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(940, 640)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	for f in _gallery_files():
		var img := Image.load_from_file(ProjectSettings.globalize_path(f))
		if img == null:
			continue
		var tr := TextureRect.new()
		tr.texture = ImageTexture.create_from_image(img)
		tr.custom_minimum_size = Vector2(450, 253)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		grid.add_child(tr)
	sc.add_child(grid)
	content.add_child(sc)
	_close_btn()


func _credits() -> void:
	_open_panel()
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.custom_minimum_size = Vector2(940, 740)
	rt.add_theme_font_size_override("normal_font_size", 22)
	rt.text = CreditsText.build()
	content.add_child(rt)
	_close_btn()
	rt.scroll_to_line(0)


class CreditsText:
	static func build() -> String:
		var c: Dictionary = Data.credits
		var t := "[center][font_size=54]%s[/font_size]\n\n" % str(c.get("dedication", "Für Denise – unsere Geschichte"))
		for sec in c.get("sections", []):
			t += "[color=#f2b35b][font_size=20]%s[/font_size][/color]\n" % str(sec["title"]).to_upper()
			for line in sec["lines"]:
				t += "%s\n" % str(line).replace("[", "[lb]")
			t += "\n"
		t += "[/center]"
		return t

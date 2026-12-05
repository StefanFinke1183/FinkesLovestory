extends CanvasLayer
## Globale UI-Schicht (Autoload "UI"): HUD, Dialog/Untertitel, Smartphone, Karte, Album, Tagebuch,
## Pausenmenü, Titelkarten, Überblendungen, Benachrichtigungen.

var root: Control
var hud: HUD
var dialogue: DialogueBox
var phone: PhoneUI
var map_ui: MapUI
var album_ui: AlbumUI
var journal_ui: JournalUI
var pause_menu: PauseMenu
var fade_rect: ColorRect
var title_layer: Control
var toast_box: VBoxContainer
var tooltip: PanelContainer
var tooltip_title: Label
var tooltip_sub: Label
var time_label: Label
var hint_panel: PanelContainer
var hint_label: RichTextLabel
var _modal_count := 0
var _mode := "menu"
var controller: Node = null


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.name = "Root"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UITheme.get_theme()
	add_child(root)
	UITheme.full_rect(root)

	hud = HUD.new()
	root.add_child(hud)
	dialogue = DialogueBox.new()
	root.add_child(dialogue)
	phone = PhoneUI.new()
	root.add_child(phone)
	map_ui = MapUI.new()
	root.add_child(map_ui)
	album_ui = AlbumUI.new()
	root.add_child(album_ui)
	journal_ui = JournalUI.new()
	root.add_child(journal_ui)
	# Dialog soll über Telefon/Karte liegen (innerer Monolog beim Lesen)
	dialogue.move_to_front()

	# Hinweis-Panel
	hint_panel = PanelContainer.new()
	hint_panel.add_theme_stylebox_override("panel", UITheme.box(Color("#2b2418ee"), 14, 18, UITheme.ACCENT))
	UITheme.pin(hint_panel, Vector2(0.5, 0), Vector2(-380, 110), Vector2(760, 0))
	hint_panel.custom_minimum_size = Vector2(760, 0)
	hint_panel.visible = false
	hint_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	hint_label = RichTextLabel.new()
	hint_label.bbcode_enabled = true
	hint_label.fit_content = true
	hint_label.custom_minimum_size = Vector2(720, 0)
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_panel.add_child(hint_label)
	hint_panel.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: hint_panel.visible = false)
	root.add_child(hint_panel)
	Story.hint_shown.connect(_on_hint)

	# Tooltip
	tooltip = PanelContainer.new()
	tooltip.add_theme_stylebox_override("panel", UITheme.box(Color("#151925dd"), 10, 12))
	tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tv := VBoxContainer.new()
	tooltip_title = UITheme.label("", 24, UITheme.TEXT, UITheme.mono_font)
	tooltip_sub = UITheme.label("", 16, UITheme.TEXT_DIM)
	tv.add_child(tooltip_title)
	tv.add_child(tooltip_sub)
	tooltip.add_child(tv)
	tooltip.visible = false
	root.add_child(tooltip)

	# Toasts
	toast_box = VBoxContainer.new()
	UITheme.pin(toast_box, Vector2(1, 0), Vector2(-24, 24), Vector2(490, 0), false, true)
	toast_box.custom_minimum_size = Vector2(490, 0)
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	root.add_child(toast_box)

	# Titelkarten-Ebene
	title_layer = Control.new()
	title_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.full_rect(title_layer)
	root.add_child(title_layer)

	# Große Uhrzeit-Einblendung
	time_label = UITheme.label("", 150, Color("#fff6e8"), UITheme.mono_font)
	time_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.add_theme_color_override("font_outline_color", Color("#00000088"))
	time_label.add_theme_constant_override("outline_size", 18)
	time_label.modulate.a = 0.0
	time_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(time_label)

	pause_menu = PauseMenu.new()
	root.add_child(pause_menu)

	fade_rect = ColorRect.new()
	fade_rect.color = Color.BLACK
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.full_rect(fade_rect)
	fade_rect.modulate.a = 0.0
	root.add_child(fade_rect)
	set_mode("menu")


func _process(_delta: float) -> void:
	if tooltip.visible:
		var mp := root.get_local_mouse_position()
		tooltip.position = mp + Vector2(22, 22)
		var vs := root.size
		if tooltip.position.x + tooltip.size.x > vs.x:
			tooltip.position.x = mp.x - tooltip.size.x - 12
		if tooltip.position.y + tooltip.size.y > vs.y:
			tooltip.position.y = mp.y - tooltip.size.y - 12


func _unhandled_input(event: InputEvent) -> void:
	if _mode != "game":
		return
	if event.is_action_pressed("pause"):
		if pause_menu.visible:
			pause_menu.close()
		elif journal_ui.visible:
			journal_ui.close()
		elif not is_modal_open():
			pause_menu.open()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("hint") and not is_modal_open():
		Story.request_hint()
	elif event.is_action_pressed("journal") and not is_modal_open() and not Story.is_busy():
		journal_ui.open()
	elif event.is_action_pressed("phone") and not is_modal_open() and not Story.is_busy() and not GameState.chat_unlocked.is_empty():
		open_phone("archive")
	elif event.is_action_pressed("quicksave"):
		if SaveManager.save(1):
			toast("Schnellspeicherung in Slot 1")
	elif event.is_action_pressed("quickload"):
		if SaveManager.read_slot(1).is_empty():
			toast("Slot 1 ist leer")
		else:
			SaveManager.load_slot(1)


func set_mode(m: String) -> void:
	_mode = m
	hud.visible = m == "game"
	if m != "game":
		set_tooltip("", "")


func enter_game(c: Node) -> void:
	controller = c
	set_mode("game")
	hud.refresh_all()


func push_modal() -> void:
	_modal_count += 1
	set_tooltip("", "")


func pop_modal() -> void:
	_modal_count = maxi(0, _modal_count - 1)


func is_modal_open() -> bool:
	return _modal_count > 0 or pause_menu.visible


func close_all_overlays() -> void:
	phone.force_close()
	map_ui.force_close()
	album_ui.force_close()
	journal_ui.close()
	pause_menu.close()
	dialogue.hide_all()
	hint_panel.visible = false
	_modal_count = 0
	for c in title_layer.get_children():
		c.queue_free()
	time_label.modulate.a = 0.0
	set_tooltip("", "")


# ---------- Tooltip / Feedback ----------

func set_tooltip(title: String, sub: String) -> void:
	tooltip.visible = title != ""
	tooltip_title.text = title
	tooltip_sub.text = sub
	tooltip.reset_size()


func click_feedback(pos: Vector2) -> void:
	var ring := Panel.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := UITheme.box(Color(0, 0, 0, 0), 20, 0, Color("#ffe3b0cc"))
	ring.add_theme_stylebox_override("panel", sb)
	ring.size = Vector2(40, 40)
	ring.pivot_offset = Vector2(20, 20)
	ring.position = root.get_global_transform().affine_inverse() * pos - Vector2(20, 20)
	root.add_child(ring)
	var tw := ring.create_tween().set_parallel(true)
	tw.tween_property(ring, "scale", Vector2(1.8, 1.8), 0.35)
	tw.tween_property(ring, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(ring.queue_free)


func toast(text: String) -> void:
	if Story.fast_mode:
		return
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme.box(Color("#1b2030dd"), 12, 14, Color("#f2b35b66")))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UITheme.label(text, 20)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(450, 0)
	p.add_child(l)
	toast_box.add_child(p)
	p.modulate.a = 0.0
	var tw := p.create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.3)
	tw.tween_interval(3.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.6)
	tw.tween_callback(p.queue_free)


func _on_hint(text: String, tier: int) -> void:
	var tier_txt := ["", "Hinweis 1/3 · sanft", "Hinweis 2/3 · deutlicher", "Hinweis 3/3 · Lösung"]
	hint_label.text = "[color=#f2b35b][font_size=18]%s[/font_size][/color]\n%s\n[color=#c9c0b0][font_size=16](klicken zum Schließen · H für den nächsten Hinweis)[/font_size][/color]" % [tier_txt[clampi(tier, 0, 3)], text]
	hint_panel.visible = true
	Audio.play_sfx("page", -8.0)


# ---------- Überblendungen & Titel ----------

func fade_out(t: float = 0.8) -> void:
	if Story.fast_mode:
		fade_rect.modulate.a = 1.0
		return
	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", 1.0, t)
	await tw.finished


func fade_in(t: float = 0.8) -> void:
	if Story.fast_mode:
		fade_rect.modulate.a = 0.0
		return
	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", 0.0, t)
	await tw.finished


func title_card(title: String, sub: String = "", hold: float = 2.6) -> void:
	if Story.fast_mode:
		return
	var c := VBoxContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := UITheme.label(title, 84, Color("#fff4e0"), UITheme.title_font)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_shadow_color", Color("#00000099"))
	t.add_theme_constant_override("shadow_offset_x", 3)
	t.add_theme_constant_override("shadow_offset_y", 3)
	c.add_child(t)
	if sub != "":
		var s := UITheme.label(sub, 30, Color("#f2dcb8"))
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.add_theme_color_override("font_shadow_color", Color("#00000099"))
		s.add_theme_constant_override("shadow_offset_x", 2)
		s.add_theme_constant_override("shadow_offset_y", 2)
		c.add_child(s)
	title_layer.add_child(c)
	c.reset_size()
	c.position = (root.size - c.size) / 2.0
	c.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(c, "modulate:a", 1.0, 0.9)
	tw.tween_interval(hold)
	tw.tween_property(c, "modulate:a", 0.0, 0.9)
	tw.tween_callback(c.queue_free)
	await tw.finished


func time_overlay(text: String, hold: float = 1.8) -> void:
	if Story.fast_mode:
		return
	time_label.text = text
	time_label.reset_size()
	time_label.position = (root.size - time_label.size) / 2.0 - Vector2(0, 120)
	var tw := create_tween()
	tw.tween_property(time_label, "modulate:a", 1.0, 0.5)
	tw.tween_interval(hold)
	tw.tween_property(time_label, "modulate:a", 0.0, 0.8)
	await tw.finished


## Ganzseitiger Text (Abschluss, Quellenhinweis) – wartet auf Klick
func fullscreen_text(text: String, sub: String = "") -> void:
	if Story.fast_mode:
		return
	push_modal()
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.03, 0.05, 0.0)
	UITheme.full_rect(bg)
	root.add_child(bg)
	fade_rect.move_to_front()
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	UITheme.full_rect(v)
	v.add_theme_constant_override("separation", 30)
	bg.add_child(v)
	var l := UITheme.label(text, 46, Color("#fff4e0"), UITheme.title_font)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	if sub != "":
		var s := UITheme.label(sub, 24, UITheme.TEXT_DIM)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(s)
	var cont := UITheme.label("(Klicken zum Fortfahren)", 18, Color("#9a9286"))
	cont.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(cont)
	var tw := create_tween()
	tw.tween_property(bg, "color:a", 0.92, 1.2)
	await tw.finished
	await _wait_click(bg)
	var tw2 := create_tween()
	tw2.tween_property(bg, "modulate:a", 0.0, 0.8)
	await tw2.finished
	bg.queue_free()
	pop_modal()


func _wait_click(c: Control) -> void:
	var done := [false]
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	var cb := func(e: InputEvent):
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed):
			done[0] = true
	c.gui_input.connect(cb)
	while not done[0]:
		if Input.is_action_just_pressed("advance"):
			done[0] = true
		await get_tree().process_frame
	c.gui_input.disconnect(cb)


# ---------- Overlays ----------

func open_phone(view_id: String) -> void:
	await phone.run(view_id)


func open_map(mode: String) -> void:
	await map_ui.run(mode)


func open_album() -> void:
	await album_ui.run()


## Galerie-Schnappschuss (nur im Fenster-Modus)
func snapshot(n: String) -> void:
	if Story.fast_mode or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		return
	img.resize(960, 540, Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute("user://gallery")
	img.save_png("user://gallery/%s.png" % n)

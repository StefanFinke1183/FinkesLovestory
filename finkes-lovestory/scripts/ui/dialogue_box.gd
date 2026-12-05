class_name DialogueBox
extends Control
## Untertitel-/Dialogbox mit Schreibmaschinen-Effekt, Sprecherfarbe, Quellen-Kennzeichnung
## (Originalnachricht vs. dramaturgische Fiktion) und Antwortauswahl.

var catcher: Control
var panel: PanelContainer
var name_label: Label
var badge: Label
var text_label: RichTextLabel
var cont_label: Label
var choices_box: VBoxContainer
var _typing := false
var _full_len := 0
var _chars := 0.0
var _auto_timer := -1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.full_rect(self)
	catcher = Control.new()
	UITheme.full_rect(catcher)
	catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	catcher.visible = false
	catcher.gui_input.connect(_on_catcher_input)
	add_child(catcher)

	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UITheme.box(Color("#141824ee"), 18, 26, Color("#ffffff18")))
	panel.custom_minimum_size = Vector2(1180, 170)
	UITheme.pin(panel, Vector2(0.5, 1), Vector2(-590, -40), Vector2(1180, 170), true)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	var top := HBoxContainer.new()
	name_label = UITheme.label("", 26, UITheme.ACCENT, UITheme.mono_font)
	top.add_child(name_label)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	badge = UITheme.label("", 15, Color("#c9c0b0"))
	top.add_child(badge)
	v.add_child(top)
	text_label = RichTextLabel.new()
	text_label.bbcode_enabled = true
	text_label.fit_content = true
	text_label.scroll_active = false
	text_label.custom_minimum_size = Vector2(1120, 60)
	text_label.add_theme_font_size_override("normal_font_size", 28)
	text_label.add_theme_font_size_override("italics_font_size", 28)
	text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(text_label)
	cont_label = UITheme.label("▼  Klick / Leertaste", 15, Color("#9a9286"))
	cont_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(cont_label)
	panel.add_child(v)
	panel.visible = false
	add_child(panel)

	choices_box = VBoxContainer.new()
	choices_box.custom_minimum_size = Vector2(1000, 0)
	UITheme.pin(choices_box, Vector2(0.5, 1), Vector2(-500, -280), Vector2(1000, 0), true)
	choices_box.add_theme_constant_override("separation", 10)
	choices_box.visible = false
	add_child(choices_box)

	Story.line_requested.connect(_on_line)
	Story.line_closed.connect(_on_line_closed)
	Story.choices_requested.connect(_on_choices)


func hide_all() -> void:
	panel.visible = false
	choices_box.visible = false
	catcher.visible = false
	_typing = false
	_auto_timer = -1.0


func _on_line(line: Dictionary) -> void:
	var sp := str(line.get("speaker", ""))
	var thought: bool = line.get("thought", false)
	var hist: bool = line.get("is_historical_quote", false)
	name_label.text = Data.speaker_display(sp) + ("  (denkt)" if thought else "")
	name_label.add_theme_color_override("font_color", Data.speaker_color(sp))
	if Settings.get_value("show_source_badges"):
		if hist:
			badge.text = "✉ Originalnachricht · %s" % str(line.get("source_date", ""))
			badge.add_theme_color_override("font_color", Color("#9fd8a8"))
		elif sp in ["Erzähler", "Hinweis", "System"]:
			badge.text = ""
		else:
			badge.text = "✎ dramaturgische Fiktion"
			badge.add_theme_color_override("font_color", Color("#c9c0b0"))
	else:
		badge.text = ""
	var t := str(line.get("text", ""))
	var safe := t.replace("[", "[lb]")
	text_label.text = ("[i]%s[/i]" % safe) if thought else safe
	_full_len = text_label.get_total_character_count()
	text_label.visible_characters = 0
	_chars = 0.0
	_typing = true
	cont_label.modulate.a = 0.0
	panel.visible = true
	catcher.visible = true
	_auto_timer = -1.0


func _on_line_closed() -> void:
	panel.visible = false
	catcher.visible = false
	_typing = false


func _process(delta: float) -> void:
	if _typing:
		_chars += delta * 55.0 * float(Settings.get_value("text_speed"))
		text_label.visible_characters = int(_chars)
		if _chars >= _full_len:
			_finish_typing()
	elif _auto_timer > 0.0:
		_auto_timer -= delta
		if _auto_timer <= 0.0 and panel.visible:
			_auto_timer = -1.0
			Story.advance()
	if panel.visible and not _typing:
		cont_label.modulate.a = 0.6 + 0.4 * sin(Time.get_ticks_msec() / 300.0)


func _finish_typing() -> void:
	_typing = false
	text_label.visible_characters = -1
	if Settings.get_value("auto_advance"):
		_auto_timer = 1.6 + _full_len * 0.045


func _advance_pressed() -> void:
	if not panel.visible:
		return
	if _typing:
		_finish_typing()
	else:
		Audio.play_sfx("ui_click", -16.0)
		Story.advance()


func _on_catcher_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		_advance_pressed()
		accept_event()


func _unhandled_input(e: InputEvent) -> void:
	if panel.visible and e.is_action_pressed("advance"):
		_advance_pressed()
		get_viewport().set_input_as_handled()
	elif choices_box.visible and e is InputEventKey and e.pressed:
		var n: int = e.keycode - KEY_1
		if n >= 0 and n < choices_box.get_child_count():
			_pick(n)
			get_viewport().set_input_as_handled()


func _on_choices(options: Array) -> void:
	for c in choices_box.get_children():
		c.queue_free()
	for i in options.size():
		var b := UITheme.button("%d.  %s" % [i + 1, str(options[i])], _pick.bind(i))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 25)
		b.custom_minimum_size = Vector2(1000, 58)
		choices_box.add_child(b)
	choices_box.visible = true
	UI.push_modal()


func _pick(i: int) -> void:
	if not choices_box.visible:
		return
	choices_box.visible = false
	UI.pop_modal()
	Story.pick(i)

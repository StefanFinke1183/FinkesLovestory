class_name PhoneUI
extends Control
## Smartphone mit Messenger-Ansicht. Alle Texte kommen aus data/chats/*.json und werden als echte
## UI-Schrift gesetzt (keine Textur). Originalnachrichten sind unverändert und gekennzeichnet.

signal _closed
signal _composed(index: int)
signal _clues_done

var dim: ColorRect
var phone_root: Control
var screen: PanelContainer
var header_name: Label
var header_sub: Label
var status_time: Label
var scroll: ScrollContainer
var list: VBoxContainer
var compose_box: VBoxContainer
var input_label: Label
var options_box: VBoxContainer
var banner: Label
var close_btn: Button
var _view: Dictionary = {}
var _owner := "Stefan"
var _active := false
var _clues: Array = []
var _found: Array = []
var _bubbles: Dictionary = {}   # msg_id -> RichTextLabel
var _last_date := ""
var _zoom := 1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.full_rect(self)
	visible = false
	dim = ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.06, 0.55)
	UITheme.full_rect(dim)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	phone_root = Control.new()
	phone_root.custom_minimum_size = Vector2(500, 980)
	phone_root.size = Vector2(500, 980)
	UITheme.pin(phone_root, Vector2(0.5, 0.5), Vector2(-250, -490), Vector2(500, 980))
	phone_root.pivot_offset = Vector2(250, 490)
	add_child(phone_root)
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", UITheme.box(Color("#15171c"), 58, 0, Color("#3a3d44")))
	frame.size = Vector2(500, 980)
	phone_root.add_child(frame)
	screen = PanelContainer.new()
	var sb := UITheme.box(Color("#ece5dd"), 44, 0)
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	screen.add_theme_stylebox_override("panel", sb)
	screen.position = Vector2(16, 16)
	screen.size = Vector2(468, 948)
	screen.clip_contents = true
	phone_root.add_child(screen)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	screen.add_child(v)
	# Statusleiste
	var status := PanelContainer.new()
	status.add_theme_stylebox_override("panel", _flat(Color("#1f5e55"), 0, Vector4(28, 10, 28, 2)))
	var sh := HBoxContainer.new()
	status_time = UITheme.label("12:00", 17, Color.WHITE, UITheme.mono_font)
	sh.add_child(status_time)
	var spc := Control.new()
	spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sh.add_child(spc)
	sh.add_child(UITheme.label("▂▄▆  ⚡ 78%", 15, Color.WHITE))
	status.add_child(sh)
	v.add_child(status)
	# Kopfzeile
	var head := PanelContainer.new()
	head.add_theme_stylebox_override("panel", _flat(Color("#1f6f63"), 0, Vector4(14, 8, 14, 12)))
	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 12)
	hh.add_child(UITheme.label("←", 28, Color.WHITE))
	var avatar := Avatar.new()
	avatar.custom_minimum_size = Vector2(52, 52)
	hh.add_child(avatar)
	var hv := VBoxContainer.new()
	header_name = UITheme.label("Denise", 24, Color.WHITE, UITheme.mono_font)
	header_sub = UITheme.label("online", 15, Color("#d3efe9"))
	hv.add_child(header_name)
	hv.add_child(header_sub)
	hh.add_child(hv)
	head.add_child(hh)
	v.add_child(head)
	# Verlauf
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var bgp := ChatBackground.new()
	bgp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bgp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list = VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(list)
	scroll.add_child(margin)
	var stack := Control.new()
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(bgp)
	UITheme.full_rect(bgp)
	stack.add_child(scroll)
	UITheme.full_rect(scroll)
	v.add_child(stack)
	# Eingabe
	compose_box = VBoxContainer.new()
	var cpanel := PanelContainer.new()
	cpanel.add_theme_stylebox_override("panel", _flat(Color("#e3ddd5"), 0, Vector4(10, 8, 10, 14)))
	options_box = VBoxContainer.new()
	options_box.add_theme_constant_override("separation", 6)
	compose_box.add_child(options_box)
	var ih := HBoxContainer.new()
	var inp := PanelContainer.new()
	inp.add_theme_stylebox_override("panel", UITheme.box(Color.WHITE, 24, 14))
	inp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input_label = UITheme.label("Nachricht", 19, Color("#8a8a8a"))
	input_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	input_label.custom_minimum_size = Vector2(340, 0)
	inp.add_child(input_label)
	ih.add_child(inp)
	var send := Panel.new()
	send.custom_minimum_size = Vector2(48, 48)
	send.add_theme_stylebox_override("panel", UITheme.box(Color("#1f8f78"), 24, 0))
	var arrow := UITheme.label("➤", 22, Color.WHITE)
	arrow.position = Vector2(14, 8)
	send.add_child(arrow)
	ih.add_child(send)
	compose_box.add_child(ih)
	cpanel.add_child(compose_box)
	v.add_child(cpanel)

	# Bedienelemente neben dem Telefon
	var side := VBoxContainer.new()
	UITheme.pin(side, Vector2(0.5, 0.5), Vector2(280, -200), Vector2(260, 0))
	side.add_theme_constant_override("separation", 10)
	side.add_child(UITheme.button("🔍 +  Vergrößern", func(): _set_zoom(_zoom + 0.1)))
	side.add_child(UITheme.button("🔍 −  Verkleinern", func(): _set_zoom(_zoom - 0.1)))
	close_btn = UITheme.button("Handy weglegen", _on_close)
	side.add_child(close_btn)
	add_child(side)
	banner = UITheme.label("", 22, Color("#ffe1b0"))
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UITheme.pin(banner, Vector2(0.5, 0.0), Vector2(-500, 18), Vector2(1000, 0))
	banner.add_theme_color_override("font_outline_color", Color("#000000aa"))
	banner.add_theme_constant_override("outline_size", 8)
	add_child(banner)


func _flat(c: Color, r: int, m: Vector4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.content_margin_left = m.x
	s.content_margin_top = m.y
	s.content_margin_right = m.z
	s.content_margin_bottom = m.w
	return s


func _set_zoom(z: float) -> void:
	_zoom = clampf(z, 0.7, 1.35)
	var vs := get_viewport_rect().size
	var max_z := (vs.y - 40.0) / 980.0
	phone_root.scale = Vector2.ONE * minf(_zoom, maxf(max_z, 0.7))


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.ctrl_pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_zoom(_zoom + 0.05)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_zoom(_zoom - 0.05)


func force_close() -> void:
	if _active:
		_active = false
		visible = false
		_closed.emit()


func _on_close() -> void:
	if not close_btn.disabled:
		Audio.play_sfx("page", -10.0)
		_active = false
		visible = false
		_closed.emit()


# ---------- Ablauf ----------

func run(view_id: String) -> void:
	_view = Data.phone_views.get(view_id, {})
	if _view.is_empty():
		push_warning("Phone-View fehlt: " + view_id)
		return
	_owner = str(_view.get("owner", "Stefan"))
	if Story.fast_mode:
		await _run_fast()
		return
	UI.push_modal()
	_active = true
	visible = true
	_zoom = 1.0
	_set_zoom(1.0)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.3)
	_clear()
	var contact := str(_view.get("contact", "Denise"))
	header_name.text = contact
	header_sub.text = str(_view.get("status", "online"))
	status_time.text = str(_view.get("clock", "12:00"))
	input_label.text = "Nachricht"
	banner.text = str(_view.get("banner", ""))
	_clues = []
	_found = []
	# Bisheriger Verlauf
	var seq_ids: Array = []
	for s in _view.get("sequence", []):
		if s.has("msg"):
			seq_ids.append(s["msg"])
		if s.has("compose"):
			seq_ids.append(s["compose"]["msg"])
	if str(_view.get("history", "unlocked")) == "unlocked":
		for id in Data.chat_order:
			if id in GameState.chat_unlocked and id not in seq_ids:
				_add_message(id, false)
	await get_tree().process_frame
	_scroll_end()
	close_btn.disabled = true
	for step in _view.get("sequence", []):
		if not _active:
			break
		if step.has("if") and not GameState.check(step["if"]):
			continue
		await _step(step)
	close_btn.disabled = false
	close_btn.text = str(_view.get("close_label", "Handy weglegen"))
	if _view.get("auto_close", false) and _active:
		await Story.wait(float(_view.get("auto_close_delay", 1.5)))
		_on_close()
	elif _active:
		await _closed
	UI.pop_modal()
	visible = false
	banner.text = ""
	await Story.run_effects(_view.get("on_complete", []))


func _run_fast() -> void:
	for step in _view.get("sequence", []):
		if step.has("if") and not GameState.check(step["if"]):
			continue
		if step.has("msg"):
			GameState.unlock_chat(step["msg"])
		elif step.has("compose"):
			var c: Dictionary = step["compose"]
			var idx := await Story.choose(c.get("options", ["Senden"]))
			GameState.set_flag("compose:%s:%d" % [str(c["msg"]), idx])
			GameState.unlock_chat(c["msg"])
			await Story.run_effects(c.get("effects", []))
		elif step.has("line"):
			await Story.say(step["line"])
		elif step.has("effects"):
			await Story.run_effects(step["effects"])
	await Story.run_effects(_view.get("on_complete", []))


func _step(step: Dictionary) -> void:
	if step.has("delay"):
		await get_tree().create_timer(float(step["delay"])).timeout
	if step.has("msg"):
		var m: Dictionary = Data.chat(step["msg"])
		var outgoing := str(m.get("speaker", "")) == _owner
		if step.get("vibrate", false):
			Audio.play_sfx("phone_vibrate", -4.0)
		if not outgoing and str(m.get("kind", "message")) == "message":
			header_sub.text = "schreibt …"
			var typing := _typing_bubble()
			await get_tree().create_timer(float(step.get("typing", 1.4))).timeout
			typing.queue_free()
			header_sub.text = str(_view.get("status", "online"))
		_add_message(step["msg"], true)
		GameState.unlock_chat(step["msg"])
		if str(m.get("kind", "message")) == "message":
			Audio.play_sfx("msg_out" if outgoing else "msg_in", -4.0)
		if m.has("time") and str(m["time"]) != "":
			status_time.text = str(m["time"])
		await get_tree().create_timer(0.5).timeout
	elif step.has("compose"):
		await _compose(step["compose"])
	elif step.has("clues"):
		await _clue_mode(step["clues"], str(step.get("banner", "")))
	elif step.has("line"):
		await Story.say(step["line"])
	elif step.has("time_overlay"):
		await UI.time_overlay(str(step["time_overlay"]))
	elif step.has("wait"):
		await get_tree().create_timer(float(step["wait"])).timeout
	elif step.has("effects"):
		await Story.run_effects(step["effects"])
	elif step.has("banner"):
		banner.text = str(step["banner"])
	if step.has("clock"):
		status_time.text = str(step["clock"])


func _compose(c: Dictionary) -> void:
	var m: Dictionary = Data.chat(c["msg"])
	for ch in options_box.get_children():
		ch.queue_free()
	var prompt := UITheme.label(str(c.get("prompt", "Antwort wählen:")), 16, Color("#3a3a3a"), UITheme.mono_font)
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.custom_minimum_size = Vector2(420, 0)
	options_box.add_child(prompt)
	var opts: Array = c.get("options", ["Senden"])
	for i in opts.size():
		var b := Button.new()
		b.text = str(opts[i])
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(420, 44)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 18)
		b.add_theme_color_override("font_color", Color("#1d3b35"))
		b.add_theme_color_override("font_hover_color", Color("#0d2b25"))
		b.add_theme_stylebox_override("normal", UITheme.box(Color("#ffffff"), 14, 10, Color("#1f8f7855")))
		b.add_theme_stylebox_override("hover", UITheme.box(Color("#e6f7f2"), 14, 10, Color("#1f8f78")))
		b.add_theme_stylebox_override("pressed", UITheme.box(Color("#d1efe6"), 14, 10, Color("#1f8f78")))
		b.pressed.connect(func():
			Audio.play_sfx("ui_click", -6.0)
			_composed.emit(i))
		options_box.add_child(b)
	await get_tree().process_frame
	_scroll_end()
	var idx: int = await _composed
	GameState.set_flag("compose:%s:%d" % [str(c["msg"]), idx])
	for ch in options_box.get_children():
		ch.queue_free()
	var fiction: bool = c.get("options_are_fiction", opts.size() > 1)
	if fiction:
		input_label.text = "„%s“" % str(opts[idx])
		input_label.add_theme_color_override("font_color", Color("#7a7a7a"))
		await get_tree().create_timer(0.9).timeout
		banner.text = "Historisch gesendet wurde – unabhängig von deiner Wahl – diese Originalnachricht:"
	# Originaltext "tippen"
	var original := str(m.get("text", ""))
	input_label.add_theme_color_override("font_color", Color("#1a1a1a"))
	var n := original.length()
	var steps := mini(n, 40)
	for k in steps + 1:
		input_label.text = original.substr(0, int(float(n) * k / steps))
		await get_tree().create_timer(0.03).timeout
	await get_tree().create_timer(0.5).timeout
	input_label.text = "Nachricht"
	input_label.add_theme_color_override("font_color", Color("#8a8a8a"))
	_add_message(c["msg"], true)
	GameState.unlock_chat(c["msg"])
	Audio.play_sfx("msg_out", -4.0)
	if m.has("time") and str(m["time"]) != "":
		status_time.text = str(m["time"])
	await Story.run_effects(c.get("effects", []))
	await get_tree().create_timer(0.6).timeout
	if fiction:
		banner.text = ""


func _clue_mode(clues: Array, text: String) -> void:
	_clues = clues.duplicate()
	_found = []
	_refresh_clue_markup()
	_update_clue_banner(text)
	if _clues.is_empty():
		return
	await _clues_done
	await get_tree().create_timer(0.6).timeout


func _update_clue_banner(base: String) -> void:
	var parts: Array = []
	for c in _clues:
		parts.append(("✔ " if c in _found else "○ ") + c)
	banner.text = "%s\n%s   (%d/%d)" % [base if base != "" else "Klicke die Hinweise im Chat an:", "  ·  ".join(parts), _found.size(), _clues.size()]
	banner.set_meta("base", base)


func _refresh_clue_markup() -> void:
	for id in _bubbles:
		var rt: RichTextLabel = _bubbles[id]
		rt.text = _markup(str(Data.chat(id).get("text", "")), str(Data.chat(id).get("kind", "message")) == "note")


func _markup(text: String, italic: bool) -> String:
	var out := text.replace("[", "[lb]")
	for c in _clues:
		var idx := out.findn(c)
		if idx < 0:
			continue
		var orig := out.substr(idx, c.length())
		var rep: String
		if c in _found:
			rep = "[bgcolor=#ffe08a][color=#5a3b00]%s[/color][/bgcolor]" % orig
		else:
			rep = "[url=%s][color=#1f6fb2][u]%s[/u][/color][/url]" % [c, orig]
		out = out.substr(0, idx) + rep + out.substr(idx + c.length())
	return ("[i]%s[/i]" % out) if italic else out


func _on_meta(meta: Variant) -> void:
	var c := str(meta)
	if c in _clues and c not in _found:
		_found.append(c)
		Audio.play_sfx("pickup", -6.0)
		_refresh_clue_markup()
		_update_clue_banner(str(banner.get_meta("base", "")))
		if _found.size() == _clues.size():
			_clues_done.emit()


# ---------- Darstellung ----------

func _clear() -> void:
	for c in list.get_children():
		c.queue_free()
	for c in options_box.get_children():
		c.queue_free()
	_bubbles.clear()
	_last_date = ""


func _scroll_end() -> void:
	await get_tree().process_frame
	scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)


func _date_chip(d: String) -> void:
	var cc := CenterContainer.new()
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme.box(Color("#d9eef7"), 10, 10))
	p.add_child(UITheme.label(d, 15, Color("#3c5560"), UITheme.mono_font))
	cc.add_child(p)
	list.add_child(cc)


func _typing_bubble() -> Control:
	var h := HBoxContainer.new()
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme.box(Color.WHITE, 14, 12))
	p.add_child(UITheme.label("● ● ●", 18, Color("#9a9a9a")))
	h.add_child(p)
	list.add_child(h)
	_scroll_end()
	return h


func _add_message(id: String, animate: bool) -> void:
	var m: Dictionary = Data.chat(id)
	if m.is_empty():
		return
	if not GameState.check(m.get("conditions", [])) and str(m.get("kind", "")) == "note":
		return
	var date := str(m.get("date_label", ""))
	if date != "" and date != _last_date:
		_last_date = date
		_date_chip(date)
	var kind := str(m.get("kind", "message"))
	var outgoing := str(m.get("speaker", "")) == _owner
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bubble := PanelContainer.new()
	var col := Color("#d9fdd3") if outgoing else Color.WHITE
	if kind == "note":
		col = Color("#fff4c9")
	var sb := UITheme.box(col, 14, 14)
	if kind != "note":
		if outgoing:
			sb.corner_radius_top_right = 3
		else:
			sb.corner_radius_top_left = 3
	sb.shadow_color = Color(0, 0, 0, 0.12)
	sb.shadow_size = 2
	sb.shadow_offset = Vector2(0, 1)
	bubble.add_theme_stylebox_override("panel", sb)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 2)
	if kind == "note":
		bv.add_child(UITheme.label("ⓘ Zusammenfassung – kein Originalwortlaut", 13, Color("#8a6d1a"), UITheme.mono_font))
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rt.custom_minimum_size = Vector2(300 if kind != "note" else 380, 0)
	rt.add_theme_color_override("default_color", Color("#1b1b1b"))
	rt.add_theme_font_size_override("normal_font_size", 21)
	rt.add_theme_font_size_override("italics_font_size", 19)
	rt.meta_clicked.connect(_on_meta)
	rt.meta_underlined = false
	rt.text = _markup(str(m.get("text", "")), kind == "note")
	bv.add_child(rt)
	_bubbles[id] = rt
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	if kind == "message" and m.get("is_historical_quote", false) and Settings.get_value("show_source_badges"):
		var orig := UITheme.label("Original", 12, Color("#3f8f5a"), UITheme.mono_font)
		orig.tooltip_text = "Unveränderter Wortlaut aus dem Chat vom %s" % str(m.get("source_date", ""))
		orig.mouse_filter = Control.MOUSE_FILTER_PASS
		foot.add_child(orig)
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(8, 0)
		foot.add_child(gap)
	if kind == "message":
		var tm := str(m.get("time", ""))
		var tl := UITheme.label(tm if tm != "" else "", 13, Color("#7b8a8f"))
		if tm == "":
			tl.text = "Uhrzeit n. b."
			tl.tooltip_text = "Uhrzeit im Story-Dokument nicht angegeben"
			tl.mouse_filter = Control.MOUSE_FILTER_PASS
		foot.add_child(tl)
		if outgoing:
			foot.add_child(UITheme.label(" ✓✓", 13, Color("#4fb6ec")))
		bv.add_child(foot)
	bubble.add_child(bv)
	if kind == "note":
		var cc := CenterContainer.new()
		cc.add_child(bubble)
		list.add_child(cc)
	else:
		if outgoing:
			row.add_child(spacer)
			row.add_child(bubble)
		else:
			row.add_child(bubble)
			row.add_child(spacer)
		list.add_child(row)
	if animate:
		bubble.modulate.a = 0.0
		bubble.create_tween().tween_property(bubble, "modulate:a", 1.0, 0.25)
		_scroll_end()


class Avatar extends Control:
	func _draw() -> void:
		var c := size / 2.0
		draw_circle(c, size.x / 2.0, Color("#f2c9a0"))
		draw_circle(c + Vector2(0, -4), size.x * 0.18, Color("#ffffffcc"))
		draw_arc(c + Vector2(0, size.y * 0.42), size.x * 0.3, PI, TAU, 16, Color("#ffffffcc"), size.x * 0.18)


class ChatBackground extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#efe7dc"))
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for i in 140:
			var p := Vector2(rng.randf() * size.x, rng.randf() * size.y)
			draw_circle(p, rng.randf_range(1.0, 3.0), Color("#e2d8c9"))
		for i in 18:
			var p := Vector2(rng.randf() * size.x, rng.randf() * size.y)
			draw_arc(p, rng.randf_range(6, 12), 0, TAU, 12, Color("#e0d5c4"), 1.5)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			queue_redraw()

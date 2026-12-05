class_name MapUI
extends Control
## Schematische Karte (bewusst kein exakter realer Privatstandort).
## Modus "prolog": Überblick, kein falscher Weg möglich.
## Modus "meeting": Rätsel I.2 – Ender Talstraße + scharfe Kurve + rotes Backsteinhaus kombinieren.

signal _done

var dim: ColorRect
var panel: PanelContainer
var canvas: MapCanvas
var info: Label
var title: Label
var btn: Button
var _mode := ""
var _active := false
var _solved := false
var _clues: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.full_rect(self)
	visible = false
	dim = ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.6)
	UITheme.full_rect(dim)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UITheme.box(Color("#f3e9d2"), 18, 22, Color("#8a6d3b")))
	UITheme.pin(panel, Vector2(0.5, 0.5), Vector2(-620, -440), Vector2(1240, 880))
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	title = UITheme.label("Karte", 38, Color("#4a3218"), UITheme.title_font)
	v.add_child(title)
	canvas = MapCanvas.new()
	canvas.custom_minimum_size = Vector2(1190, 640)
	canvas.owner_ui = self
	v.add_child(canvas)
	info = UITheme.label("", 21, Color("#3a2a18"))
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(1190, 60)
	v.add_child(info)
	var h := HBoxContainer.new()
	var note := UITheme.label("Schematische Spielkarte – keine exakte Ortsangabe.", 15, Color("#7a6040"))
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(note)
	btn = UITheme.button("Karte schließen", _close, 260)
	h.add_child(btn)
	v.add_child(h)
	panel.add_child(v)


func force_close() -> void:
	if _active:
		_active = false
		visible = false
		_done.emit()


func run(mode: String) -> void:
	_mode = mode
	_solved = false
	_clues = []
	if Story.fast_mode:
		_apply_result()
		return
	UI.push_modal()
	_active = true
	visible = true
	canvas.mode = mode
	canvas.selected = ""
	canvas.found = []
	if mode == "prolog":
		title.text = "Gut Schede – zwischen Wetter und Herdecke"
		info.text = "Klicke auf die drei markierten Hinweise aus dem Chat: Wald, Parkplatz, rotes Steinhaus."
		btn.disabled = true
	else:
		title.text = "Wo genau treffen wir uns?"
		info.text = "Markiere zuerst die Hinweise aus dem Chat (Ender Talstraße, scharfe Kurve, rotes Backsteinhaus) und wähle dann einen der drei Parkplätze P1–P3."
		btn.disabled = false
		btn.text = "Später entscheiden"
	canvas.queue_redraw()
	await _done
	UI.pop_modal()
	visible = false


func _close() -> void:
	_active = false
	visible = false
	_done.emit()


func on_clue(c: String) -> void:
	if c in canvas.found:
		return
	canvas.found.append(c)
	Audio.play_sfx("pickup", -8.0)
	canvas.queue_redraw()
	if _mode == "prolog":
		info.text = "Gefunden: %s (%d/3)" % [", ".join(canvas.found), canvas.found.size()]
		if canvas.found.size() >= 3:
			info.text = "Der Wald zwischen Wetter und Herdecke – mit kleinem Parkplatz am roten Steinhaus. Klingt nach einem Plan."
			btn.disabled = false
			btn.text = "Treffpunkt merken"
			_solved = true
			_apply_result()
	else:
		info.text = "Hinweis markiert: %s. Jetzt passt nur noch ein Parkplatz zu allen Hinweisen." % c


func on_parking(p: String) -> void:
	if _mode != "meeting" or _solved:
		return
	canvas.selected = p
	canvas.queue_redraw()
	match p:
		"P3":
			if canvas.found.size() < 3:
				info.text = "P3 sieht gut aus – aber markiere vorher noch alle drei Hinweise, damit du sicher bist."
				Audio.play_sfx("deny", -6.0)
				return
			Audio.play_sfx("success", -4.0)
			info.text = "Richtig: Der kleine Parkplatz an der scharfen Kurve, direkt am roten Backsteinhaus. Dort treffen wir uns."
			_solved = true
			btn.text = "Treffpunkt steht!"
			_apply_result()
		"P1":
			Audio.play_sfx("deny", -6.0)
			info.text = "P1 liegt zwar an der Ender Talstraße – aber da ist keine scharfe Kurve und kein rotes Backsteinhaus."
		"P2":
			Audio.play_sfx("deny", -6.0)
			info.text = "P2 ist an einer Kurve, aber weit und breit kein rotes Backsteinhaus. Denise meinte ausdrücklich das Steinhaus."


func _apply_result() -> void:
	if _mode == "prolog":
		GameState.set_flag("prolog_map_done")
	elif _mode == "meeting":
		GameState.set_flag("ch1_meeting_point")


class MapCanvas extends Control:
	var mode := "prolog"
	var found: Array = []
	var selected := ""
	var owner_ui: MapUI
	var _targets := {}

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _draw() -> void:
		var s := size
		draw_rect(Rect2(Vector2.ZERO, s), Color("#efe3c4"))
		# Wald
		var rng := RandomNumberGenerator.new()
		rng.seed = 3
		for i in 260:
			var p := Vector2(rng.randf_range(0.18, 0.72) * s.x, rng.randf_range(0.08, 0.62) * s.y)
			draw_circle(p, rng.randf_range(10, 22), Color("#9cb27a") if i % 3 else Color("#89a466"))
		# Fluss
		var river := PackedVector2Array()
		for i in 40:
			var x := float(i) / 39.0 * s.x
			river.append(Vector2(x, s.y * 0.86 + sin(i * 0.4) * 18.0))
		draw_polyline(river, Color("#7fb0d6"), 16.0, true)
		# Straßen
		var road := PackedVector2Array([Vector2(0.05, 0.75) * s, Vector2(0.35, 0.72) * s, Vector2(0.55, 0.7) * s, Vector2(0.62, 0.64) * s,
			Vector2(0.63, 0.55) * s, Vector2(0.7, 0.5) * s, Vector2(0.95, 0.47) * s])
		draw_polyline(road, Color("#ffffff"), 12.0, true)
		draw_polyline(road, Color("#c9a46a"), 6.0, true)
		_text("Ender Talstraße", Vector2(0.2, 0.7) * s, Color("#5a4630"), 18)
		_text("Wetter", Vector2(0.03, 0.93) * s, Color("#3a2a18"), 22)
		_text("Herdecke", Vector2(0.82, 0.93) * s, Color("#3a2a18"), 22)
		_text("Gut Schede", Vector2(0.42, 0.33) * s, Color("#3c5a28"), 24)
		_text("Ruhr", Vector2(0.48, 0.97) * s, Color("#3f6f96"), 16)
		# Kurve markieren
		var curve_pt := Vector2(0.625, 0.6) * s
		# Rotes Backsteinhaus
		var house := Vector2(0.67, 0.6) * s
		draw_rect(Rect2(house - Vector2(14, 10), Vector2(28, 20)), Color("#b5452f"))
		draw_colored_polygon(PackedVector2Array([house + Vector2(-17, -10), house + Vector2(17, -10), house + Vector2(0, -24)]), Color("#6a2a1f"))
		# Parkplätze
		var parks := {"P1": Vector2(0.3, 0.77) * s, "P2": Vector2(0.58, 0.75) * s, "P3": Vector2(0.655, 0.66) * s}
		_targets.clear()
		if mode == "prolog":
			_clue("Wald", Vector2(0.45, 0.25) * s)
			_clue("Parkplatz", parks["P3"])
			_clue("rotes Steinhaus", house + Vector2(0, -36))
		else:
			_clue("Ender Talstraße", Vector2(0.3, 0.66) * s)
			_clue("scharfe Kurve", curve_pt)
			_clue("rotes Backsteinhaus", house + Vector2(0, -36))
		if mode != "prolog":
			for k in parks:
				var p: Vector2 = parks[k]
				var col := Color("#2f6fb2")
				if selected == k:
					col = Color("#2f9a5a") if k == "P3" and found.size() >= 3 else Color("#b23a2f")
				draw_rect(Rect2(p - Vector2(20, 20), Vector2(40, 40)), col)
				_text(k, p + Vector2(-14, 9), Color.WHITE, 22)
				_targets["park:" + k] = Rect2(p - Vector2(26, 26), Vector2(52, 52))
		else:
			var p: Vector2 = parks["P3"]
			draw_rect(Rect2(p - Vector2(16, 16), Vector2(32, 32)), Color("#2f6fb2"))
			_text("P", p + Vector2(-7, 9), Color.WHITE, 22)

	func _clue(n: String, p: Vector2) -> void:
		var done := n in found
		draw_circle(p, 26, Color("#f2b35b") if done else Color("#ffffff"))
		draw_arc(p, 26, 0, TAU, 32, Color("#8a5a1a"), 3.0)
		_text("✔" if done else "?", p + Vector2(-8, 9), Color("#5a3a10"), 24)
		_text(n, p + Vector2(32, 6), Color("#5a3a10") if done else Color("#2a2a2a"), 19)
		_targets["clue:" + n] = Rect2(p - Vector2(30, 30), Vector2(60, 60))

	func _text(t: String, p: Vector2, c: Color, sz: int) -> void:
		draw_string(UITheme.body_font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for k in _targets:
				if (_targets[k] as Rect2).has_point(e.position):
					var parts: PackedStringArray = k.split(":")
					if parts[0] == "clue":
						owner_ui.on_clue(parts[1])
					else:
						owner_ui.on_parking(parts[1])
					return

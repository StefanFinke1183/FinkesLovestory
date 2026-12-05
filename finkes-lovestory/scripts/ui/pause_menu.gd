class_name PauseMenu
extends Control
## Pausenmenü: Fortsetzen, Speichern, Laden, Optionen, Steuerung, Hauptmenü.

var dim: ColorRect
var panel: PanelContainer
var content: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.full_rect(self)
	visible = false
	dim = ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.7)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.full_rect(dim)
	add_child(dim)
	panel = PanelContainer.new()
	UITheme.pin(panel, Vector2(0.5, 0.5), Vector2(-500, -420), Vector2(1000, 840))
	add_child(panel)
	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)


func open() -> void:
	visible = true
	get_tree().paused = true
	UI.set_tooltip("", "")
	_main()


func close() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = false


func _clear() -> void:
	for c in content.get_children():
		c.queue_free()


func _main() -> void:
	_clear()
	content.add_child(UITheme.label("Pause", 52, UITheme.TEXT, UITheme.title_font))
	var e: Dictionary = Data.scene_entry(GameState.scene_id)
	content.add_child(UITheme.label("%s · Spielzeit %s" % [str(e.get("title", "")), _fmt_time(GameState.playtime)], 18, UITheme.TEXT_DIM))
	for item in [["Weiterspielen", close], ["Speichern", _save_screen], ["Laden", _load_screen], ["Optionen", _options],
			["Steuerung", _controls], ["Zum Hauptmenü", _to_menu]]:
		var b := UITheme.button(item[0], item[1], 420)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		content.add_child(b)


func _fmt_time(t: float) -> String:
	return "%d:%02d" % [int(t) / 60, int(t) % 60]


func _save_screen() -> void:
	_clear()
	content.add_child(UITheme.label("Speichern", 44, UITheme.TEXT, UITheme.title_font))
	for slot in range(1, SaveManager.SLOTS + 1):
		var d := SaveManager.read_slot(slot)
		var txt := "Slot %d – leer" % slot
		if not d.is_empty():
			txt = "Slot %d – %s (%s)" % [slot, str(d["meta"].get("title", "")), str(d["meta"].get("saved_at", "")).replace("T", " ")]
		var s := slot
		content.add_child(UITheme.button(txt, func():
			if SaveManager.save(s):
				UI.toast("Gespeichert in Slot %d" % s)
			_save_screen(), 900))
	content.add_child(UITheme.button("Zurück", _main, 300))


func _load_screen() -> void:
	_clear()
	content.add_child(UITheme.label("Laden", 44, UITheme.TEXT, UITheme.title_font))
	content.add_child(LoadList.build(func(slot):
		close()
		SaveManager.load_slot(slot)))
	content.add_child(UITheme.button("Zurück", _main, 300))


func _options() -> void:
	_clear()
	var o := OptionsPanel.new()
	o.closed.connect(_main)
	content.add_child(o)


func _controls() -> void:
	_clear()
	content.add_child(UITheme.label("Steuerung", 44, UITheme.TEXT, UITheme.title_font))
	var l := UITheme.label(ControlsText.TEXT, 21)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(920, 0)
	content.add_child(l)
	content.add_child(UITheme.button("Zurück", _main, 300))


func _to_menu() -> void:
	close()
	SceneFlow.goto_menu()


class LoadList:
	static func build(on_pick: Callable) -> VBoxContainer:
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 10)
		var any := false
		for slot in range(0, SaveManager.SLOTS + 1):
			var d := SaveManager.read_slot(slot)
			if d.is_empty():
				continue
			any = true
			var slot_name := "Checkpoint" if slot == 0 else "Slot %d" % slot
			var txt := "%s – %s (%s)" % [slot_name, str(d["meta"].get("title", "")), str(d["meta"].get("saved_at", "")).replace("T", " ")]
			var s := slot
			v.add_child(UITheme.button(txt, func(): on_pick.call(s), 900))
		if not any:
			v.add_child(UITheme.label("Noch keine Spielstände vorhanden.", 22, UITheme.TEXT_DIM))
		return v


class ControlsText:
	const TEXT := "Linksklick: gehen · benutzen · sprechen\nDoppelklick: schneller gehen\nRechtsklick: ansehen / ausgewählten Gegenstand ablegen\nInventar: Gegenstand anklicken, dann Ziel in der Welt anklicken\nTab (halten): alle interaktiven Stellen anzeigen\nKamera drehen: Q / E, Pfeiltasten oder mittlere Maustaste ziehen · Zoom: Mausrad · R: zurücksetzen\nLeertaste / Enter / Klick: Dialog weiter\n1–9: Antwort wählen\nH: Hinweis (3 Stufen) · J: Tagebuch · P: Handy-Verlauf\nF5: Schnellspeichern (Slot 1) · F9: Schnellladen\nEsc: Pause / Optionen / Speichern"

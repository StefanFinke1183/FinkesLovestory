class_name JournalUI
extends Control
## Tagebuch: aktuelles Ziel, freigeschaltete Notizen, Gesprächsprotokoll, Quellenhinweis.

var dim: ColorRect
var panel: PanelContainer
var body: RichTextLabel


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.full_rect(self)
	visible = false
	dim = ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.full_rect(dim)
	dim.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: close())
	add_child(dim)
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UITheme.box(Color("#f5ecda"), 18, 30, Color("#8a6d3b")))
	UITheme.pin(panel, Vector2(0.5, 0.5), Vector2(-620, -430), Vector2(1240, 860))
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_child(UITheme.label("Tagebuch", 48, Color("#4a3218"), UITheme.title_font))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(1180, 680)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body = RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.custom_minimum_size = Vector2(1150, 0)
	body.add_theme_color_override("default_color", Color("#2e2418"))
	body.add_theme_font_size_override("normal_font_size", 21)
	body.add_theme_font_size_override("bold_font_size", 23)
	sc.add_child(body)
	v.add_child(sc)
	var b := UITheme.button("Schließen", close, 220)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	v.add_child(b)
	panel.add_child(v)


func open() -> void:
	if visible:
		return
	UI.push_modal()
	visible = true
	Audio.play_sfx("page", -6.0)
	var t := ""
	var o := Story.current_objective()
	t += "[b]Aktuelles Ziel[/b]\n%s\n\n" % (str(o.get("text", "–")) if not o.is_empty() else "Keins – genieß die Szene.")
	t += "[b]Notizen[/b]\n"
	if GameState.journal.is_empty():
		t += "[i]Noch keine Einträge.[/i]\n"
	for id in GameState.journal:
		var e: Dictionary = Data.journal_entries.get(id, {})
		t += "• [b]%s[/b] – %s\n" % [_esc(str(e.get("title", id))), _esc(str(e.get("text", "")))]
	t += "\n[b]Gesprächsprotokoll[/b] [font_size=16](letzte 60 Zeilen)[/font_size]\n"
	var dlog: Array = GameState.dialogue_log
	for i in range(maxi(0, dlog.size() - 60), dlog.size()):
		var l: Dictionary = dlog[i]
		var mark := " [color=#3f8f5a][font_size=15](Original)[/font_size][/color]" if l.get("historical", false) else ""
		t += "[color=#7a4a1a]%s:[/color] %s%s\n" % [Data.speaker_display(str(l["speaker"])), _esc(str(l["text"])), mark]
	t += "\n[font_size=16][color=#6a5a48]Quellen: Mit „Original“ markierte Nachrichten sind unverändert aus dem WhatsApp-Verlauf vom Juli 2015 übernommen. Alle übrigen Szenen, Wege, Rätsel und Gespräche sind dramaturgische Fiktion.[/color][/font_size]"
	body.text = t


func _esc(s: String) -> String:
	return s.replace("[", "[lb]")


func close() -> void:
	if not visible:
		return
	visible = false
	UI.pop_modal()

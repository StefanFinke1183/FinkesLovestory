class_name AlbumUI
extends Control
## Rätsel IV.1 – Erinnerungsalbum: drei verdiente Erinnerungsstücke in passende Seiten einsortieren.

signal _done

const SLOTS := [
	{"id": "interests", "title": "Gemeinsame Interessen", "desc": "Hunde, Spaziergänge, Natur", "item": "memory_treat"},
	{"id": "reunion", "title": "Erstes Wiedersehen", "desc": "Der Weg, den wir zusammen gegangen sind", "item": "memory_map"},
	{"id": "trust", "title": "Vertrautheit", "desc": "Nachrichten, auf die man sich freut", "item": "memory_chat"},
]

var dim: ColorRect
var panel: PanelContainer
var slot_buttons: Dictionary = {}
var item_row: HBoxContainer
var info: Label
var close_btn: Button
var _picked := ""
var _active := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.full_rect(self)
	visible = false
	dim = ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	UITheme.full_rect(dim)
	add_child(dim)
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UITheme.box(Color("#f6eedf"), 20, 26, Color("#8c3b3b")))
	UITheme.pin(panel, Vector2(0.5, 0.5), Vector2(-640, -380), Vector2(1280, 760))
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	v.add_child(UITheme.label("Unser kleines Gesprächsalbum", 44, Color("#6a2a2a"), UITheme.title_font))
	info = UITheme.label("Wähle unten ein Erinnerungsstück und klicke dann auf die passende Albumseite.", 22, Color("#3a2a20"))
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(1200, 0)
	v.add_child(info)
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 24)
	slots.alignment = BoxContainer.ALIGNMENT_CENTER
	for s in SLOTS:
		var b := Button.new()
		b.custom_minimum_size = Vector2(370, 360)
		b.add_theme_stylebox_override("normal", UITheme.box(Color("#fffaf0"), 14, 16, Color("#c9b48a")))
		b.add_theme_stylebox_override("hover", UITheme.box(Color("#fff3da"), 14, 16, UITheme.ACCENT))
		b.add_theme_stylebox_override("pressed", UITheme.box(Color("#ffeccc"), 14, 16, UITheme.ACCENT))
		var bv := VBoxContainer.new()
		bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UITheme.full_rect(bv)
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		var t := UITheme.label(s["title"], 28, Color("#5a2a2a"), UITheme.title_font)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bv.add_child(t)
		var d := UITheme.label(s["desc"], 18, Color("#6a5a4a"))
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bv.add_child(d)
		var icon := ItemIcon.new()
		icon.custom_minimum_size = Vector2(140, 140)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon.name = "Icon"
		bv.add_child(icon)
		b.add_child(bv)
		b.pressed.connect(_on_slot.bind(s["id"]))
		slots.add_child(b)
		slot_buttons[s["id"]] = b
	v.add_child(slots)
	item_row = HBoxContainer.new()
	item_row.alignment = BoxContainer.ALIGNMENT_CENTER
	item_row.add_theme_constant_override("separation", 16)
	v.add_child(item_row)
	close_btn = UITheme.button("Album schließen", func(): _finish(), 280)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	v.add_child(close_btn)
	panel.add_child(v)


func force_close() -> void:
	if _active:
		_active = false
		visible = false
		_done.emit()


func run() -> void:
	if Story.fast_mode:
		for s in SLOTS:
			if GameState.has_item(s["item"]):
				GameState.album[s["id"]] = s["item"]
		_check_complete()
		return
	UI.push_modal()
	_active = true
	visible = true
	_picked = ""
	_refresh()
	await _done
	UI.pop_modal()
	visible = false


func _refresh() -> void:
	for s in SLOTS:
		var b: Button = slot_buttons[s["id"]]
		var icon: ItemIcon = b.find_child("Icon", true, false)
		icon.item_id = str(GameState.album.get(s["id"], ""))
		icon.visible = icon.item_id != ""
		icon.queue_redraw()
	for c in item_row.get_children():
		c.queue_free()
	for s in SLOTS:
		var it: String = s["item"]
		if not GameState.has_item(it) or GameState.album.values().has(it):
			continue
		var b := Button.new()
		b.custom_minimum_size = Vector2(110, 110)
		b.tooltip_text = Data.item_name(it)
		var sel := it == _picked
		b.add_theme_stylebox_override("normal", UITheme.box(Color("#5a4326") if sel else Color("#2a3145"), 14, 6, UITheme.ACCENT if sel else Color("#ffffff22")))
		var icon := ItemIcon.new()
		icon.item_id = it
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UITheme.full_rect(icon)
		b.add_child(icon)
		b.pressed.connect(func():
			Audio.play_sfx("ui_click", -6.0)
			_picked = it
			info.text = "%s ausgewählt – wohin gehört es?" % Data.item_name(it)
			_refresh())
		item_row.add_child(b)
	if item_row.get_child_count() == 0 and not _complete():
		info.text = "Es fehlen noch Erinnerungsstücke. Sprich mit Racker, schau aufs Handy und an die Pinnwand."


func _on_slot(slot_id: String) -> void:
	if _picked == "":
		info.text = "Wähle zuerst unten ein Erinnerungsstück."
		return
	var want := ""
	for s in SLOTS:
		if s["id"] == slot_id:
			want = s["item"]
	if want == _picked:
		GameState.album[slot_id] = _picked
		Audio.play_sfx("pickup", -4.0)
		info.text = "Passt. %s klebt jetzt im Album." % Data.item_name(_picked)
		_picked = ""
		_refresh()
		_check_complete()
		if _complete():
			info.text = "Alle drei Seiten sind gefüllt. Aus einem Spaziergang ist etwas Echtes geworden."
			Audio.play_sfx("success", -4.0)
			close_btn.text = "Album zuklappen"
	else:
		Audio.play_sfx("deny", -6.0)
		info.text = "Hm, %s passt eher auf eine andere Seite. Lies die Überschriften noch mal." % Data.item_name(_picked)


func _complete() -> bool:
	for s in SLOTS:
		if GameState.album.get(s["id"], "") != s["item"]:
			return false
	return true


func _check_complete() -> void:
	if _complete():
		GameState.set_flag("ch4_album_done")


func _finish() -> void:
	_active = false
	visible = false
	_done.emit()

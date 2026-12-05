class_name HUD
extends Control
## Ziel-Anzeige, Inventarleiste (Gegenstand auswählen → auf Hotspot anwenden), Schnelltasten.

var objective_label: Label
var objective_panel: PanelContainer
var inv_bar: HBoxContainer
var inv_panel: PanelContainer
var buttons: HBoxContainer
var selected_label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.full_rect(self)
	# Ziel
	objective_panel = PanelContainer.new()
	objective_panel.add_theme_stylebox_override("panel", UITheme.box(Color("#1b2030bb"), 14, 16))
	objective_panel.position = Vector2(24, 24)
	objective_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ov := VBoxContainer.new()
	ov.add_child(UITheme.label("AKTUELLES ZIEL", 14, UITheme.ACCENT, UITheme.mono_font))
	objective_label = UITheme.label("", 22)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.custom_minimum_size = Vector2(430, 0)
	ov.add_child(objective_label)
	objective_panel.add_child(ov)
	add_child(objective_panel)
	# Knöpfe oben rechts
	buttons = HBoxContainer.new()
	UITheme.pin(buttons, Vector2(1, 1), Vector2(-24, -24), Vector2.ZERO, true, true)
	buttons.add_theme_constant_override("separation", 10)
	buttons.add_child(_small_btn("💡 Hinweis (H)", func(): if _free(): Story.request_hint()))
	buttons.add_child(_small_btn("📱 Handy (P)", func(): if _free() and not GameState.chat_unlocked.is_empty(): UI.open_phone("archive")))
	buttons.add_child(_small_btn("📖 Tagebuch (J)", func(): if _free(): UI.journal_ui.open()))
	buttons.add_child(_small_btn("☰", func(): if not UI.is_modal_open(): UI.pause_menu.open()))
	add_child(buttons)
	# Inventar unten links
	inv_panel = PanelContainer.new()
	inv_panel.add_theme_stylebox_override("panel", UITheme.box(Color("#1b2030bb"), 16, 12))
	UITheme.pin(inv_panel, Vector2(0, 1), Vector2(24, -24), Vector2.ZERO, true)
	var iv := VBoxContainer.new()
	selected_label = UITheme.label("Inventar", 14, UITheme.ACCENT, UITheme.mono_font)
	iv.add_child(selected_label)
	inv_bar = HBoxContainer.new()
	inv_bar.add_theme_constant_override("separation", 8)
	iv.add_child(inv_bar)
	inv_panel.add_child(iv)
	add_child(inv_panel)
	GameState.inventory_changed.connect(refresh_inventory)
	GameState.selected_item_changed.connect(func(_i): refresh_inventory())
	Story.objective_changed.connect(refresh_objective)
	GameState.state_changed.connect(refresh_objective)
	Story.busy_changed.connect(func(b): buttons.modulate.a = 0.45 if b else 1.0)


func _free() -> bool:
	return not UI.is_modal_open() and not Story.is_busy()


func _small_btn(t: String, cb: Callable) -> Button:
	var b := UITheme.button(t, cb)
	b.add_theme_font_size_override("font_size", 18)
	b.custom_minimum_size = Vector2(0, 46)
	b.focus_mode = Control.FOCUS_NONE
	return b


func refresh_all() -> void:
	refresh_inventory()
	refresh_objective()


func refresh_objective() -> void:
	var o := Story.current_objective()
	objective_panel.visible = not o.is_empty()
	objective_label.text = str(o.get("text", ""))


func refresh_inventory() -> void:
	for c in inv_bar.get_children():
		c.queue_free()
	inv_panel.visible = not GameState.inventory.is_empty()
	var sel := GameState.selected_item
	selected_label.text = ("Ausgewählt: %s – auf ein Objekt klicken (Rechtsklick: ablegen)" % Data.item_name(sel)) if sel != "" else "Inventar – Gegenstand anklicken, dann Ziel wählen"
	for id in GameState.inventory:
		var b := Button.new()
		b.custom_minimum_size = Vector2(72, 72)
		b.tooltip_text = "%s\n%s" % [Data.item_name(id), str(Data.item(id).get("desc", ""))]
		b.focus_mode = Control.FOCUS_NONE
		var style := UITheme.box(Color("#2a3145") if id != sel else Color("#5a4326"), 12, 4, UITheme.ACCENT if id == sel else Color("#ffffff22"))
		b.add_theme_stylebox_override("normal", style)
		b.add_theme_stylebox_override("hover", UITheme.box(Color("#3a4360"), 12, 4, UITheme.ACCENT))
		b.add_theme_stylebox_override("pressed", style)
		var icon := ItemIcon.new()
		icon.item_id = id
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UITheme.full_rect(icon)
		b.add_child(icon)
		b.pressed.connect(func():
			Audio.play_sfx("ui_click", -8.0)
			if UI.is_modal_open() or Story.is_busy():
				return
			GameState.select_item("" if GameState.selected_item == id else id))
		b.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT and not Story.is_busy():
				Story.run_effects([{"speaker": "@player", "text": str(Data.item(id).get("look", Data.item(id).get("desc", "")))}]))
		inv_bar.add_child(b)

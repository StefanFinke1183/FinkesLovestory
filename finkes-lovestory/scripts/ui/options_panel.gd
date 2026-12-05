class_name OptionsPanel
extends VBoxContainer
## Optionen: Grafikprofil + Einzeleffekte, Render-Skalierung, Fenster, Lautstärken (getrennt),
## Text/Untertitel, Quellenkennzeichnung, Hundezuordnung beim ersten Treffen.

signal closed

var _rows: VBoxContainer
var _building := false


func _ready() -> void:
	add_theme_constant_override("separation", 10)
	add_child(UITheme.label("Optionen", 40, UITheme.TEXT, UITheme.title_font))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(900, 640)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 8)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_rows)
	add_child(sc)
	var b := UITheme.button("Zurück", func(): closed.emit(), 220)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	add_child(b)
	rebuild()


func rebuild() -> void:
	_building = true
	for c in _rows.get_children():
		c.queue_free()
	_section("Grafik")
	var prof := OptionButton.new()
	for p in Settings.PROFILES:
		prof.add_item(Settings.PROFILE_NAMES[p])
	prof.selected = Settings.PROFILES.find(Settings.get_value("profile"))
	prof.item_selected.connect(func(i):
		if _building: return
		Settings.set_profile(Settings.PROFILES[i])
		rebuild())
	_row("Qualitätsprofil", prof)
	_slider("Render-Skalierung (%)", 50, 100, 5, float(Settings.gfx("render_scale")) * 100.0, func(v): Settings.set_gfx("render_scale", v / 100.0))
	_check("FSR-Hochskalierung (bei < 100 %)", Settings.gfx("fsr"), func(v): Settings.set_gfx("fsr", v))
	_check("Umgebungsverdeckung (SSAO)", Settings.gfx("ssao"), func(v): Settings.set_gfx("ssao", v))
	_check("Indirektes Licht (SSIL)", Settings.gfx("ssil"), func(v): Settings.set_gfx("ssil", v))
	_check("Globale Beleuchtung (SDFGI)", Settings.gfx("sdfgi"), func(v): Settings.set_gfx("sdfgi", v))
	_check("Volumetrischer Nebel / Lichtstrahlen", Settings.gfx("volumetric_fog"), func(v): Settings.set_gfx("volumetric_fog", v))
	_check("Glow", Settings.gfx("glow"), func(v): Settings.set_gfx("glow", v))
	var aa := OptionButton.new()
	for t in ["Aus", "FXAA", "MSAA 2×", "MSAA 4×"]:
		aa.add_item(t)
	var cur := 0
	if int(Settings.gfx("msaa")) >= 4:
		cur = 3
	elif int(Settings.gfx("msaa")) >= 2:
		cur = 2
	elif Settings.gfx("fxaa"):
		cur = 1
	aa.selected = cur
	aa.item_selected.connect(func(i):
		if _building: return
		Settings.set_gfx("fxaa", i == 1)
		Settings.set_gfx("msaa", [0, 0, 2, 4][i]))
	_row("Kantenglättung", aa)
	var sh := OptionButton.new()
	for t in ["2048", "4096", "8192"]:
		sh.add_item(t)
	sh.selected = [2048, 4096, 8192].find(int(Settings.gfx("shadow_size")))
	sh.item_selected.connect(func(i):
		if _building: return
		Settings.set_gfx("shadow_size", [2048, 4096, 8192][i]))
	_row("Schattenauflösung", sh)
	_slider("Grasdichte (%, ab nächstem Szenenwechsel)", 0, 100, 5, float(Settings.gfx("grass_density")) * 100.0, func(v): Settings.set_gfx("grass_density", v / 100.0))
	_section("Anzeige")
	_check("Vollbild", Settings.get_value("fullscreen"), func(v): Settings.set_value("fullscreen", v))
	_check("V-Sync", Settings.get_value("vsync"), func(v): Settings.set_value("vsync", v))
	_slider("UI-Skalierung (%)", 75, 150, 5, float(Settings.get_value("ui_scale")) * 100.0, func(v): Settings.set_value("ui_scale", v / 100.0))
	_section("Audio")
	_slider("Gesamt", 0, 100, 5, float(Settings.get_value("vol_master")) * 100.0, func(v): Settings.set_value("vol_master", v / 100.0))
	_slider("Musik", 0, 100, 5, float(Settings.get_value("vol_music")) * 100.0, func(v): Settings.set_value("vol_music", v / 100.0))
	_slider("Effekte", 0, 100, 5, float(Settings.get_value("vol_sfx")) * 100.0, func(v): Settings.set_value("vol_sfx", v / 100.0))
	_slider("Atmosphäre", 0, 100, 5, float(Settings.get_value("vol_ambience")) * 100.0, func(v): Settings.set_value("vol_ambience", v / 100.0))
	_section("Text & Geschichte")
	_slider("Textgeschwindigkeit (%)", 50, 300, 10, float(Settings.get_value("text_speed")) * 100.0, func(v): Settings.set_value("text_speed", v / 100.0))
	_check("Untertitel automatisch weiterschalten", Settings.get_value("auto_advance"), func(v): Settings.set_value("auto_advance", v))
	_check("Quellen kennzeichnen (Original / Fiktion)", Settings.get_value("show_source_badges"), func(v): Settings.set_value("show_source_badges", v))
	var dog := OptionButton.new()
	dog.add_item("Rocky (laut Chat historisch)")
	dog.add_item("Racker (filmische Dramatisierung)")
	dog.selected = 0 if Settings.get_value("first_meeting_dog") == "Rocky" else 1
	dog.item_selected.connect(func(i):
		if _building: return
		Settings.set_value("first_meeting_dog", "Rocky" if i == 0 else "Racker"))
	_row("Hund beim ersten Treffen (ab Szenenwechsel)", dog)
	_building = false


func _section(t: String) -> void:
	var l := UITheme.label(t.to_upper(), 16, UITheme.ACCENT, UITheme.mono_font)
	_rows.add_child(l)


func _row(label_text: String, ctrl: Control) -> void:
	var h := HBoxContainer.new()
	var l := UITheme.label(label_text, 21)
	l.custom_minimum_size = Vector2(460, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	ctrl.custom_minimum_size = Vector2(380, 44)
	ctrl.focus_mode = Control.FOCUS_NONE
	h.add_child(ctrl)
	_rows.add_child(h)


func _check(label_text: String, value: Variant, cb: Callable) -> void:
	var c := CheckButton.new()
	c.button_pressed = bool(value)
	c.toggled.connect(func(v):
		if _building: return
		Audio.play_sfx("ui_click", -10.0)
		cb.call(v))
	_row(label_text, c)


func _slider(label_text: String, mn: float, mx: float, st: float, value: float, cb: Callable) -> void:
	var h := HBoxContainer.new()
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = st
	s.value = value
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var vl := UITheme.label("%d" % int(value), 18, UITheme.TEXT_DIM)
	vl.custom_minimum_size = Vector2(50, 0)
	s.value_changed.connect(func(v):
		vl.text = "%d" % int(v)
		if _building: return
		cb.call(v))
	h.add_child(s)
	h.add_child(vl)
	_row(label_text, h)
